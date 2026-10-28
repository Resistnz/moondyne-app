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

    test('extractImmichAssetList extracts items across all Immich response formats', () {
      // 1. SearchAssetResponseDto format (Immich 2.x standard)
      final v2Format = {
        'count': 2,
        'items': [
          {'id': 'asset_1', 'originalFileName': 'drum_solo.jpg'},
          {'id': 'asset_2', 'originalFileName': 'guitar_riff.jpg'},
        ],
      };
      final v2Items = PhotoRepository.extractImmichAssetList(v2Format);
      expect(v2Items.length, 2);
      expect(v2Items.first['id'], 'asset_1');

      // 2. Legacy nested assets.items format
      final legacyFormat = {
        'assets': {
          'items': [
            {'id': 'asset_3', 'originalFileName': 'crowd_shot.jpg'},
          ],
        },
      };
      final legacyItems = PhotoRepository.extractImmichAssetList(legacyFormat);
      expect(legacyItems.length, 1);
      expect(legacyItems.first['id'], 'asset_3');

      // 3. Direct array format
      final arrayFormat = [
        {'id': 'asset_4', 'originalFileName': 'stage_wide.jpg'},
      ];
      final arrayItems = PhotoRepository.extractImmichAssetList(arrayFormat);
      expect(arrayItems.length, 1);
      expect(arrayItems.first['id'], 'asset_4');
    });

    test('extractImmichMetadata does NOT use Google Drive parent folder as venue and uses Immich tags', () {
      // Photo with Google Drive parent folder and NO Immich tags -> venue MUST be null (blank)
      final driveOnlyPhoto = {
        'id': 'asset_drive_1',
        'originalPath': '/Google Drive/Band Photos/Unorganized Gigs/2024-05-12/IMG_9999.jpg',
        'originalFileName': 'IMG_9999.jpg',
      };
      final driveMeta = PhotoRepository.extractImmichMetadata(driveOnlyPhoto);
      expect(driveMeta['venue'], null, reason: 'Google Drive parent folder must never be used as venue label');

      // Photo with Immich venue tag assigned -> venue is the Immich tag
      final taggedPhoto = {
        'id': 'asset_tagged_1',
        'originalPath': '/Google Drive/Random Folder/IMG_1234.jpg',
        'tags': [
          {'id': 'tag_settlers', 'name': 'Settlers Tavern'},
        ],
      };
      final taggedMeta = PhotoRepository.extractImmichMetadata(taggedPhoto);
      expect(taggedMeta['venue'], 'Settlers Tavern');

      // Photo with knownVenue passed from repository index
      final indexedPhoto = {
        'id': 'asset_indexed_1',
        'originalPath': '/Google Drive/Folder/IMG_5678.jpg',
      };
      final indexedMeta = PhotoRepository.extractImmichMetadata(indexedPhoto, knownVenue: 'The Bird');
      expect(indexedMeta['venue'], 'The Bird');
    });

    test('extractImmichMetadata expands facial recognition alias for Tobias/Toby and keeps Ryan/Rhys distinct', () {
      final tobyPhoto = {
        'id': 'asset_toby',
        'people': [
          {'id': 'p_tobias_id', 'name': 'Tobias'},
        ],
      };
      final tobyMeta = PhotoRepository.extractImmichMetadata(tobyPhoto);
      final tobyTags = tobyMeta['tags'] as List<String>;
      expect(tobyTags.contains('tobias'), true);
      expect(tobyTags.contains('toby'), true);
      expect(tobyTags.contains('#person:toby'), true);
      expect(tobyTags.contains('#person:tobias'), true);

      final ryanPhoto = {
        'id': 'asset_ryan',
        'people': [
          {'id': 'p_ryan_id', 'name': 'Ryan'},
        ],
      };
      final ryanMeta = PhotoRepository.extractImmichMetadata(ryanPhoto);
      final ryanTags = ryanMeta['tags'] as List<String>;
      expect(ryanTags.contains('ryan'), true);
      expect(ryanTags.contains('#person:ryan'), true);
      expect(ryanTags.contains('rhys'), false, reason: 'Ryan and Rhys are distinct band members');

      final rhysPhoto = {
        'id': 'asset_rhys',
        'people': [
          {'id': 'p_rhys_id', 'name': 'Rhys'},
        ],
      };
      final rhysMeta = PhotoRepository.extractImmichMetadata(rhysPhoto);
      final rhysTags = rhysMeta['tags'] as List<String>;
      expect(rhysTags.contains('rhys'), true);
      expect(rhysTags.contains('#person:rhys'), true);
      expect(rhysTags.contains('ryan'), false, reason: 'Rhys and Ryan are distinct band members');
    });

    test('availableVenueTags includes hardcoded known venue tags', () {
      final tags = photoRepo.availableVenueTags;
      expect(tags.contains('The Bird'), true);
      expect(tags.contains('Indi Bar'), true);
      expect(tags.contains('Milk Bar'), true);
      expect(tags.contains('South Street'), true);
      expect(tags.contains('Sea Shepherd'), true);
      expect(tags.contains('SWA Party'), true);
    });
  });
}
