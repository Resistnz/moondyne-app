import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:moondyne_band/core/database/app_database.dart';
import 'package:moondyne_band/core/security/secure_storage_service.dart';
import 'package:moondyne_band/features/photos/data/photo_repository.dart';

void main() {
  late AppDatabase db;
  late PhotoRepository photoRepo;
  int changeCount = 0;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    changeCount = 0;
    photoRepo = PhotoRepository(
      db,
      SecureStorageService(),
      onDataChanged: () => changeCount++,
    );
  });

  tearDown(() async {
    await db.close();
  });

  group('PhotoRepository Local Database & Sync Tests', () {
    test('Stores photo record and watches photos by gig', () async {
      final now = DateTime.now();
      await db.into(db.gigPhotos).insert(
            GigPhotosCompanion.insert(
              id: 'photo_test_1',
              gigId: const Value('gig_bird_1'),
              venue: const Value('The Bird'),
              gigDate: Value(now),
              fileName: 'stage_wide.jpg',
              originalName: const Value('stage_wide.jpg'),
              fileSize: const Value(3500000),
              uploadedBy: const Value('Toby'),
              uploadedAt: Value(now),
              syncStatus: const Value('synced'),
            ),
          );

      await db.into(db.gigPhotos).insert(
            GigPhotosCompanion.insert(
              id: 'photo_test_2',
              gigId: const Value('gig_prince_2'),
              venue: const Value('Prince of Wales'),
              gigDate: Value(now),
              fileName: 'solo.jpg',
              originalName: const Value('solo.jpg'),
              fileSize: const Value(4200000),
              uploadedBy: const Value('Zeke'),
              uploadedAt: Value(now),
              syncStatus: const Value('synced'),
            ),
          );

      final allPhotos = await photoRepo.getAllPhotos();
      expect(allPhotos.length, 2);

      final birdPhotos = await photoRepo.getPhotosForGig('gig_bird_1');
      expect(birdPhotos.length, 1);
      expect(birdPhotos.first.venue, 'The Bird');
      expect(birdPhotos.first.uploadedBy, 'Toby');
    });

    test('deletePhoto removes from database and enqueues deletion in syncQueue', () async {
      await db.into(db.gigPhotos).insert(
            GigPhotosCompanion.insert(
              id: 'photo_to_delete',
              fileName: 'delete_me.jpg',
              fileSize: const Value(1024),
              uploadedBy: const Value('Taya'),
              syncStatus: const Value('synced'),
            ),
          );

      expect((await photoRepo.getAllPhotos()).length, 1);

      await photoRepo.deletePhoto('photo_to_delete');
      expect(changeCount, 1);

      // Verify removed from SQLite
      expect((await photoRepo.getAllPhotos()).length, 0);

      // Verify enqueued in syncQueue
      final queueItems = await (db.select(db.syncQueue)..where((t) => t.recordId.equals('photo_to_delete'))).get();
      expect(queueItems.length, 1);
      expect(queueItems.first.action, 'delete');
      expect(queueItems.first.entityTable, 'photos');
    });
  });
}
