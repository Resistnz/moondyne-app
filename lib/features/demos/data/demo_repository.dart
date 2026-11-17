import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../services/dropbox_service.dart';

/// Local-first store for Dropbox-detected demos, band feedback and each
/// member's personal priority order. Edits sync through the band server;
/// detection itself runs independently on every device (ids are path-derived).
class DemoRepository {
  final AppDatabase _db;
  final void Function()? onDataChanged;

  DemoRepository(this._db, {this.onDataChanged});

  /// Deterministic id so every member's device creates the same card.
  static String demoIdForPath(String pathLower) {
    return 'demo_${sha1.convert(utf8.encode(pathLower)).toString()}';
  }

  static String feedbackIdFor(String demoId, String member) => 'fb_${demoId}_$member';

  static String rankingIdFor(String member) => 'rank_$member';

  // --- Streams ---

  Stream<List<Demo>> watchDemos() {
    return (_db.select(_db.demos)..orderBy([(t) => OrderingTerm.desc(t.detectedAt)])).watch();
  }

  Stream<List<DemoFeedbackData>> watchAllFeedback() {
    return _db.select(_db.demoFeedback).watch();
  }

  Stream<List<DemoRanking>> watchAllRankings() {
    return _db.select(_db.demoRankings).watch();
  }

  Future<Demo?> getDemo(String id) {
    return (_db.select(_db.demos)..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  // --- Dropbox detection ---

  /// Scans watched folders and upserts cards. Preserves user edits (kind,
  /// authors, song link). Returns the number of newly detected demos.
  /// Throws [DropboxAuthException] when the token is invalid.
  Future<int> importFromDropbox(DropboxService dropbox) async {
    final files = await dropbox.scanWatchedFolders();
    var newCount = 0;

    for (final file in files) {
      final id = demoIdForPath(file.pathLower);
      final existing = await getDemo(id);
      final title = DropboxService.cleanTitle(file.name);

      if (existing == null) {
        await _db.into(_db.demos).insert(
              DemosCompanion.insert(
                id: id,
                title: title.isEmpty ? file.name : title,
                dropboxPath: file.pathLower,
                dropboxRev: Value(file.rev),
                fileName: file.name,
                kind: Value(DropboxService.guessKind(file.name, file.pathLower)),
                fileType: Value(DropboxService.fileTypeFor(file.name)),
                sizeBytes: Value(file.size),
                detectedAt: Value(DateTime.now()),
                updatedAt: Value(DateTime.now()),
                // Detection happens on every device; only user edits sync.
                syncStatus: const Value('synced'),
              ),
            );
        newCount++;
      } else if (existing.dropboxRev != file.rev) {
        // File content changed in Dropbox — refresh metadata, keep user edits.
        await (_db.update(_db.demos)..where((t) => t.id.equals(id))).write(
          DemosCompanion(
            dropboxRev: Value(file.rev),
            fileName: Value(file.name),
            title: Value(title.isEmpty ? file.name : title),
            sizeBytes: Value(file.size),
          ),
        );
      }
    }

    if (newCount > 0) onDataChanged?.call();
    return newCount;
  }

  // --- Card edits (synced) ---

  Future<void> setKind(String demoId, String kind) async {
    await (_db.update(_db.demos)..where((t) => t.id.equals(demoId))).write(
      DemosCompanion(
        kind: Value(kind),
        updatedAt: Value(DateTime.now()),
        syncStatus: const Value('pending'),
      ),
    );
    onDataChanged?.call();
  }

  Future<void> setAuthors(String demoId, List<String> authors) async {
    await (_db.update(_db.demos)..where((t) => t.id.equals(demoId))).write(
      DemosCompanion(
        authors: Value(jsonEncode(authors)),
        updatedAt: Value(DateTime.now()),
        syncStatus: const Value('pending'),
      ),
    );
    onDataChanged?.call();
  }

  Future<void> linkSong(String demoId, String? songId) async {
    await (_db.update(_db.demos)..where((t) => t.id.equals(demoId))).write(
      DemosCompanion(
        songId: Value(songId),
        updatedAt: Value(DateTime.now()),
        syncStatus: const Value('pending'),
      ),
    );
    onDataChanged?.call();
  }

  Future<void> deleteDemo(String demoId) async {
    await (_db.delete(_db.demos)..where((t) => t.id.equals(demoId))).go();
    final feedback = await (_db.select(_db.demoFeedback)..where((t) => t.demoId.equals(demoId))).get();
    await (_db.delete(_db.demoFeedback)..where((t) => t.demoId.equals(demoId))).go();

    await _db.into(_db.syncQueue).insert(
          SyncQueueCompanion.insert(
            entityTable: 'demos',
            recordId: demoId,
            action: 'delete',
            payloadJson: '{}',
          ),
        );
    for (final f in feedback) {
      await _db.into(_db.syncQueue).insert(
            SyncQueueCompanion.insert(
              entityTable: 'demo_feedback',
              recordId: f.id,
              action: 'delete',
              payloadJson: '{}',
            ),
          );
    }
    onDataChanged?.call();
  }

  // --- Feedback ---

  Future<void> saveFeedback(String demoId, String member, String text) async {
    final id = feedbackIdFor(demoId, member);
    await _db.into(_db.demoFeedback).insertOnConflictUpdate(
          DemoFeedbackCompanion.insert(
            id: id,
            demoId: demoId,
            member: member,
            body: text.trim(),
            updatedAt: Value(DateTime.now()),
            syncStatus: const Value('pending'),
          ),
        );
    onDataChanged?.call();
  }

  Future<void> removeFeedback(String demoId, String member) async {
    final id = feedbackIdFor(demoId, member);
    await (_db.delete(_db.demoFeedback)..where((t) => t.id.equals(id))).go();
    await _db.into(_db.syncQueue).insert(
          SyncQueueCompanion.insert(
            entityTable: 'demo_feedback',
            recordId: id,
            action: 'delete',
            payloadJson: '{}',
          ),
        );
    onDataChanged?.call();
  }

  // --- Personal priority order ---

  Future<void> saveOrder(String member, List<String> orderedDemoIds) async {
    await _db.into(_db.demoRankings).insertOnConflictUpdate(
          DemoRankingsCompanion.insert(
            id: rankingIdFor(member),
            member: member,
            orderedIds: Value(jsonEncode(orderedDemoIds)),
            updatedAt: Value(DateTime.now()),
            syncStatus: const Value('pending'),
          ),
        );
    onDataChanged?.call();
  }

  /// The member's full ordered list, with any unranked demos appended
  /// (newest first). Always covers every current demo id exactly once.
  List<String> effectiveOrder(DemoRanking? ranking, List<Demo> demos) {
    final known = demos.map((d) => d.id).toSet();
    final ordered = <String>[];
    if (ranking != null) {
      try {
        final decoded = jsonDecode(ranking.orderedIds);
        if (decoded is List) {
          for (final id in decoded) {
            if (id is String && known.contains(id) && !ordered.contains(id)) {
              ordered.add(id);
            }
          }
        }
      } catch (_) {}
    }
    final remaining = demos.where((d) => !ordered.contains(d.id)).toList()
      ..sort((a, b) => b.detectedAt.compareTo(a.detectedAt));
    ordered.addAll(remaining.map((d) => d.id));
    return ordered;
  }
}
