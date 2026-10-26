import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/initial_moondyne_data.dart';

class GigWithSetlist {
  final Gig gig;
  final List<GigSetlist> setlist;

  GigWithSetlist({required this.gig, required this.setlist});
}

class GigRepository {
  final AppDatabase _db;
  final _uuid = const Uuid();

  GigRepository(this._db);

  Stream<List<Gig>> watchAllGigs({bool upcomingOnly = false}) {
    final query = _db.select(_db.gigs);
    if (upcomingOnly) {
      final now = DateTime.now().subtract(const Duration(hours: 6));
      query.where((t) => t.gigDate.isBiggerOrEqualValue(now));
      query.orderBy([(t) => OrderingTerm.asc(t.gigDate)]);
    } else {
      query.orderBy([(t) => OrderingTerm.desc(t.gigDate)]);
    }
    return query.watch();
  }

  Future<List<Gig>> getAllGigs() {
    return (_db.select(_db.gigs)..orderBy([(t) => OrderingTerm.desc(t.gigDate)])).get();
  }

  Future<Gig?> getGigById(String id) {
    return (_db.select(_db.gigs)..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Stream<List<GigSetlist>> watchSetlistForGig(String gigId) {
    return (_db.select(_db.gigSetlists)
          ..where((t) => t.gigId.equals(gigId))
          ..orderBy([(t) => OrderingTerm.asc(t.orderIndex)]))
        .watch();
  }

  Future<List<GigSetlist>> getSetlistForGig(String gigId) {
    return (_db.select(_db.gigSetlists)
          ..where((t) => t.gigId.equals(gigId))
          ..orderBy([(t) => OrderingTerm.asc(t.orderIndex)]))
        .get();
  }

  Future<String> addGig({
    required String title,
    required String venueName,
    String? venueAddress,
    required DateTime gigDate,
    DateTime? callTime,
    DateTime? setStartTime,
    DateTime? setEndTime,
    double payAmount = 0.0,
    String status = 'confirmed',
    String? notes,
    String? googleCalendarEventId,
  }) async {
    final id = 'gig_${_uuid.v4()}';
    await _db.into(_db.gigs).insert(
          GigsCompanion.insert(
            id: id,
            title: title.trim(),
            venueName: venueName.trim(),
            venueAddress: Value(venueAddress?.trim()),
            gigDate: gigDate,
            callTime: Value(callTime),
            setStartTime: Value(setStartTime),
            setEndTime: Value(setEndTime),
            payAmount: Value(payAmount),
            status: Value(status),
            notes: Value(notes?.trim()),
            googleCalendarEventId: Value(googleCalendarEventId),
            updatedAt: Value(DateTime.now()),
            syncStatus: const Value('pending'),
          ),
        );
    return id;
  }

  Future<void> updateGig(GigsCompanion gig) async {
    await (_db.update(_db.gigs)..where((t) => t.id.equals(gig.id.value))).write(
      gig.copyWith(
        updatedAt: Value(DateTime.now()),
        syncStatus: const Value('pending'),
      ),
    );
  }

  Future<void> deleteGig(String gigId) async {
    // Delete setlists first
    await (_db.delete(_db.gigSetlists)..where((t) => t.gigId.equals(gigId))).go();
    await (_db.delete(_db.gigs)..where((t) => t.id.equals(gigId))).go();
  }

  /// Sets or replaces the complete setlist for a gig
  Future<void> saveSetlistForGig({
    required String gigId,
    required List<Map<String, dynamic>> items, // {songId, songTitle, notes, rawOcrText}
  }) async {
    await _db.transaction(() async {
      // Clear existing setlist items for this gig
      await (_db.delete(_db.gigSetlists)..where((t) => t.gigId.equals(gigId))).go();

      for (int i = 0; i < items.length; i++) {
        final item = items[i];
        final songId = item['songId'] as String?;
        await _db.into(_db.gigSetlists).insert(
              GigSetlistsCompanion.insert(
                id: 'setlist_${_uuid.v4()}',
                gigId: gigId,
                songId: Value(songId),
                songTitle: (item['songTitle'] as String).trim(),
                orderIndex: i + 1,
                notes: Value(item['notes'] as String?),
                rawOcrText: Value(item['rawOcrText'] as String?),
                updatedAt: Value(DateTime.now()),
                syncStatus: const Value('pending'),
              ),
            );

        // If matched to a song, increment play count
        if (songId != null && songId.isNotEmpty) {
          final song = await (_db.select(_db.songs)..where((t) => t.id.equals(songId))).getSingleOrNull();
          if (song != null) {
            await (_db.update(_db.songs)..where((t) => t.id.equals(songId))).write(
              SongsCompanion(
                timesPlayed: Value(song.timesPlayed + 1),
                updatedAt: Value(DateTime.now()),
              ),
            );
          }
        }
      }
    });
  }

  /// Seed gigs and past setlists from BandHQ database
  Future<void> seedInitialGigs() async {
    final count = await (_db.select(_db.gigs)..limit(1)).get();
    if (count.isNotEmpty) return;

    // 1. Insert all 16 historical gigs from BandHQ
    await _db.batch((batch) {
      for (final g in InitialMoondyneData.gigs) {
        final parsedDate = DateTime.tryParse(g['gigDate'] as String) ?? DateTime.now();
        batch.insert(
          _db.gigs,
          GigsCompanion.insert(
            id: g['id'] as String,
            title: g['title'] as String,
            venueName: g['venueName'] as String,
            gigDate: parsedDate,
            callTime: Value(parsedDate.subtract(const Duration(hours: 1, minutes: 30))),
            setStartTime: Value(parsedDate),
            setEndTime: Value(parsedDate.add(const Duration(hours: 3))),
            payAmount: const Value(0.0),
            status: const Value('completed'),
            notes: Value(g['notes'] as String?),
            updatedAt: Value(DateTime.now()),
            syncStatus: const Value('synced'),
          ),
        );
      }
    });

    // 2. Insert all 67 historical setlist songs linked to those gigs
    await _db.batch((batch) {
      for (final ss in InitialMoondyneData.setlistSongs) {
        batch.insert(
          _db.gigSetlists,
          GigSetlistsCompanion.insert(
            id: ss['id'] as String,
            gigId: ss['gigId'] as String,
            songId: Value(ss['songId'] as String?),
            songTitle: ss['songTitle'] as String,
            orderIndex: ss['orderIndex'] as int,
            notes: Value(ss['notes'] as String?),
            updatedAt: Value(DateTime.now()),
            syncStatus: const Value('synced'),
          ),
        );
      }
    });

    // 3. Add an upcoming gig for the dashboard countdown
    final now = DateTime.now();
    await addGig(
      title: 'Moondyne Live at Indi Bar',
      venueName: 'Indian Ocean Hotel (Indi Bar)',
      venueAddress: '23-27 Hastings St, Scarborough WA',
      gigDate: now.add(const Duration(days: 6, hours: 20)),
      callTime: now.add(const Duration(days: 6, hours: 18, minutes: 30)),
      setStartTime: now.add(const Duration(days: 6, hours: 21)),
      setEndTime: now.add(const Duration(days: 6, hours: 22, minutes: 30)),
      payAmount: 600.0,
      status: 'confirmed',
      notes: 'Headline 90 min slot. PA and sound tech provided by venue.',
    );
  }
}
