import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/initial_moondyne_data.dart';

class SongRepository {
  final AppDatabase _db;
  final void Function()? onDataChanged;
  final _uuid = const Uuid();

  SongRepository(this._db, {this.onDataChanged});

  Stream<List<Song>> watchAllSongs({bool includeArchived = false}) {
    final query = _db.select(_db.songs);
    if (!includeArchived) {
      query.where((t) => t.isArchived.equals(false));
    }
    query.orderBy([(t) => OrderingTerm.asc(t.title)]);
    return query.watch();
  }

  Stream<List<Song>> watchSongsFiltered({
    bool? isCover,
    String? searchQuery,
  }) {
    final query = _db.select(_db.songs)..where((t) => t.isArchived.equals(false));

    if (isCover != null) {
      query.where((t) => t.isCover.equals(isCover));
    }

    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final term = '%${searchQuery.trim().toLowerCase()}%';
      query.where((t) => t.title.lower().like(term) | t.artist.lower().like(term));
    }

    query.orderBy([(t) => OrderingTerm.asc(t.title)]);
    return query.watch();
  }

  Future<List<Song>> getAllSongs() {
    return (_db.select(_db.songs)
          ..where((t) => t.isArchived.equals(false))
          ..orderBy([(t) => OrderingTerm.asc(t.title)]))
        .get();
  }

  Future<Song?> getSongById(String id) {
    return (_db.select(_db.songs)..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<Song?> findSongByFuzzyTitle(String title) async {
    final clean = title.trim().toLowerCase();
    final all = await getAllSongs();
    for (final song in all) {
      if (song.title.trim().toLowerCase() == clean) {
        return song;
      }
    }
    // Partial match
    for (final song in all) {
      if (clean.contains(song.title.trim().toLowerCase()) ||
          song.title.trim().toLowerCase().contains(clean)) {
        return song;
      }
    }
    return null;
  }

  Future<String> addSong({
    required String title,
    required String artist,
    required bool isCover,
    String? songKey,
    int? tempo,
    String? tuning,
    String? notes,
    String? lyricsUrl,
    int? durationSeconds,
  }) async {
    final id = 'song_${_uuid.v4()}';
    await _db.into(_db.songs).insert(
          SongsCompanion.insert(
            id: id,
            title: title.trim(),
            artist: artist.trim(),
            isCover: Value(isCover),
            songKey: Value(songKey?.trim()),
            tempo: Value(tempo),
            tuning: Value(tuning?.trim()),
            notes: Value(notes?.trim()),
            lyricsUrl: Value(lyricsUrl?.trim()),
            durationSeconds: Value(durationSeconds),
            timesPlayed: const Value(0),
            isArchived: const Value(false),
            updatedAt: Value(DateTime.now()),
            syncStatus: const Value('pending'),
          ),
        );
    onDataChanged?.call();
    return id;
  }

  Future<void> updateSong(SongsCompanion song) async {
    await (_db.update(_db.songs)..where((t) => t.id.equals(song.id.value))).write(
      song.copyWith(
        updatedAt: Value(DateTime.now()),
        syncStatus: const Value('pending'),
      ),
    );
    onDataChanged?.call();
  }

  Future<void> incrementTimesPlayed(String id) async {
    final current = await getSongById(id);
    if (current != null) {
      await (_db.update(_db.songs)..where((t) => t.id.equals(id))).write(
        SongsCompanion(
          timesPlayed: Value(current.timesPlayed + 1),
          updatedAt: Value(DateTime.now()),
          syncStatus: const Value('pending'),
        ),
      );
      onDataChanged?.call();
    }
  }

  Future<void> archiveSong(String id) async {
    await (_db.update(_db.songs)..where((t) => t.id.equals(id))).write(
      SongsCompanion(
        isArchived: const Value(true),
        updatedAt: Value(DateTime.now()),
        syncStatus: const Value('pending'),
      ),
    );
    onDataChanged?.call();
  }

  Future<void> deleteSong(String id) async {
    // Record deletion in sync queue so it propagates to Oracle VM server and band members
    await _db.into(_db.syncQueue).insert(
          SyncQueueCompanion.insert(
            entityTable: 'songs',
            recordId: id,
            action: 'delete',
            payloadJson: '{}',
          ),
        );
    await (_db.delete(_db.songs)..where((t) => t.id.equals(id))).go();
    onDataChanged?.call();
  }

  /// Initial seed for Moondyne repertoire from BandHQ database
  Future<void> seedMoondyneRepertoire() async {
    final count = await (_db.select(_db.songs)..limit(1)).get();
    if (count.isNotEmpty) return;

    await _db.batch((batch) {
      for (final s in InitialMoondyneData.songs) {
        batch.insert(
          _db.songs,
          SongsCompanion.insert(
            id: s['id'] as String,
            title: s['title'] as String,
            artist: s['artist'] as String,
            isCover: Value(s['isCover'] as bool),
            songKey: Value(s['songKey'] as String?),
            tempo: Value(s['tempo'] as int?),
            tuning: Value(s['tuning'] as String?),
            notes: Value(s['notes'] as String?),
            timesPlayed: Value((s['timesPlayed'] as int?) ?? 0),
            isArchived: const Value(false),
            updatedAt: Value(DateTime.now()),
            syncStatus: const Value('synced'),
          ),
        );
      }
    });
  }
}
