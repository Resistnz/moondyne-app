import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:moondyne_band/core/database/app_database.dart';
import 'package:moondyne_band/features/gigs/data/gig_repository.dart';
import 'package:moondyne_band/features/songs/data/song_repository.dart';
import 'package:moondyne_band/features/finances/data/finance_repository.dart';
import 'package:moondyne_band/features/tasks/data/task_repository.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('Immediate sync triggers & deletion queue tests', () {
    test('GigRepository fires onDataChanged and queues deletion in syncQueue', () async {
      int changeCount = 0;
      final repo = GigRepository(db, onDataChanged: () => changeCount++);

      // 1. Add gig
      final gigId = await repo.addGig(
        title: 'Headline at Indi Bar',
        venueName: 'Indi Bar',
        gigDate: DateTime.now().add(const Duration(days: 7)),
      );
      expect(changeCount, 1);

      // Verify stored
      final gig = await repo.getGigById(gigId);
      expect(gig, isNotNull);
      expect(gig!.title, 'Headline at Indi Bar');

      // 2. Delete gig
      await repo.deleteGig(gigId);
      expect(changeCount, 2);

      // Verify removed from SQLite
      final deletedGig = await repo.getGigById(gigId);
      expect(deletedGig, isNull);

      // Verify recorded in syncQueue
      final queueItems = await (db.select(db.syncQueue)..where((t) => t.recordId.equals(gigId))).get();
      expect(queueItems.length, 1);
      expect(queueItems.first.action, 'delete');
      expect(queueItems.first.entityTable, 'gigs');
    });

    test('SongRepository fires onDataChanged and queues deletion in syncQueue', () async {
      int changeCount = 0;
      final repo = SongRepository(db, onDataChanged: () => changeCount++);

      final songId = await repo.addSong(
        title: 'New Original',
        artist: 'Moondyne',
        isCover: false,
      );
      expect(changeCount, 1);

      await repo.deleteSong(songId);
      expect(changeCount, 2);

      final song = await repo.getSongById(songId);
      expect(song, isNull);

      final queueItems = await (db.select(db.syncQueue)..where((t) => t.recordId.equals(songId))).get();
      expect(queueItems.length, 1);
      expect(queueItems.first.action, 'delete');
      expect(queueItems.first.entityTable, 'songs');
    });

    test('FinanceRepository fires onDataChanged and queues deletion in syncQueue', () async {
      int changeCount = 0;
      final repo = FinanceRepository(db, onDataChanged: () => changeCount++);

      final finId = await repo.addRecord(
        title: 'Gig Fee',
        type: 'income',
        amount: 500.0,
        date: DateTime.now(),
        category: 'Gig',
      );
      expect(changeCount, 1);

      await repo.deleteRecord(finId);
      expect(changeCount, 2);

      final queueItems = await (db.select(db.syncQueue)..where((t) => t.recordId.equals(finId))).get();
      expect(queueItems.length, 1);
      expect(queueItems.first.action, 'delete');
      expect(queueItems.first.entityTable, 'finances');
    });

    test('TaskRepository fires onDataChanged and queues deletion in syncQueue', () async {
      int changeCount = 0;
      final repo = TaskRepository(db, onDataChanged: () => changeCount++);

      final taskId = await repo.addTask(
        title: 'Print Setlists',
        assignedTo: 'Toby',
      );
      expect(changeCount, 1);

      await repo.deleteTask(taskId);
      expect(changeCount, 2);

      final queueItems = await (db.select(db.syncQueue)..where((t) => t.recordId.equals(taskId))).get();
      expect(queueItems.length, 1);
      expect(queueItems.first.action, 'delete');
      expect(queueItems.first.entityTable, 'tasks');
    });
  });
}
