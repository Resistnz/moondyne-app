import 'dart:convert';
import 'dart:io';
import 'package:drift/drift.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/app_database.dart';
import '../../../core/security/secure_storage_service.dart';

class PhotoRepository {
  final AppDatabase _db;
  final SecureStorageService _storage;
  final void Function()? onDataChanged;
  final _uuid = const Uuid();

  PhotoRepository(this._db, this._storage, {this.onDataChanged});

  Stream<List<GigPhoto>> watchAllPhotos() {
    return (_db.select(_db.gigPhotos)..orderBy([(t) => OrderingTerm.desc(t.uploadedAt)])).watch();
  }

  Stream<List<GigPhoto>> watchPhotosForGig(String gigId) {
    return (_db.select(_db.gigPhotos)
          ..where((t) => t.gigId.equals(gigId))
          ..orderBy([(t) => OrderingTerm.desc(t.uploadedAt)]))
        .watch();
  }

  Future<List<GigPhoto>> getPhotosForGig(String gigId) {
    return (_db.select(_db.gigPhotos)
          ..where((t) => t.gigId.equals(gigId))
          ..orderBy([(t) => OrderingTerm.desc(t.uploadedAt)]))
        .get();
  }

  Future<List<GigPhoto>> getAllPhotos() {
    return (_db.select(_db.gigPhotos)..orderBy([(t) => OrderingTerm.desc(t.uploadedAt)])).get();
  }

  /// Upload multiple photos taken after or during a gig.
  /// Automatically tags with gigId, venue, uploader, and connects to Immich.
  Future<List<String>> uploadPhotos({
    required List<XFile> files,
    String? gigId,
    String? venue,
    DateTime? gigDate,
    required String uploadedBy,
    List<String> tags = const [],
  }) async {
    if (files.isEmpty) return [];

    final serverUrl = await _storage.getServerUrl();
    final token = await _storage.getServerToken();

    final uploadedIds = <String>[];
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$serverUrl/api/photos/upload'),
    );
    request.headers['Authorization'] = 'Bearer $token';

    if (gigId != null && gigId.isNotEmpty) {
      request.fields['gigId'] = gigId;
    }
    if (venue != null && venue.isNotEmpty) {
      request.fields['venue'] = venue;
    }
    if (gigDate != null) {
      request.fields['gigDate'] = gigDate.toIso8601String();
    }
    request.fields['uploadedBy'] = uploadedBy;
    request.fields['tags'] = jsonEncode(tags);

    for (final xFile in files) {
      request.files.add(await http.MultipartFile.fromPath('photos', xFile.path));
    }

    try {
      final streamedResponse = await request.send().timeout(const Duration(seconds: 45));
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final photosList = data['photos'] as List<dynamic>? ?? [];

        for (final p in photosList) {
          final id = p['id'] as String;
          final fileName = p['fileName'] as String;
          final originalName = p['originalName'] as String?;
          final fileSize = (p['fileSize'] as num?)?.toInt() ?? 0;
          final mimeType = (p['mimeType'] as String?) ?? 'image/jpeg';
          final pUploadedBy = (p['uploadedBy'] as String?) ?? uploadedBy;
          final pUploadedAt = DateTime.tryParse(p['uploadedAt'] as String? ?? '') ?? DateTime.now();
          final pTags = p['tags'] is List ? jsonEncode(p['tags']) : null;
          final immichAssetId = p['immichAssetId'] as String?;

          await _db.into(_db.gigPhotos).insertOnConflictUpdate(
                GigPhotosCompanion.insert(
                  id: id,
                  gigId: Value(gigId),
                  venue: Value(venue),
                  gigDate: Value(gigDate),
                  fileName: fileName,
                  originalName: Value(originalName),
                  fileSize: Value(fileSize),
                  mimeType: Value(mimeType),
                  uploadedBy: Value(pUploadedBy),
                  uploadedAt: Value(pUploadedAt),
                  tags: Value(pTags),
                  immichAssetId: Value(immichAssetId),
                  updatedAt: Value(DateTime.now()),
                  syncStatus: const Value('synced'),
                ),
              );
          uploadedIds.add(id);
        }
      } else {
        // Fallback: save locally as pending if offline or server error
        for (final xFile in files) {
          final fallbackId = 'photo_${_uuid.v4()}';
          await _db.into(_db.gigPhotos).insertOnConflictUpdate(
                GigPhotosCompanion.insert(
                  id: fallbackId,
                  gigId: Value(gigId),
                  venue: Value(venue),
                  gigDate: Value(gigDate),
                  fileName: xFile.name,
                  originalName: Value(xFile.name),
                  fileSize: Value(await xFile.length()),
                  uploadedBy: Value(uploadedBy),
                  localFilePath: Value(xFile.path),
                  syncStatus: const Value('pending'),
                ),
              );
          uploadedIds.add(fallbackId);
        }
      }
    } catch (_) {
      // Offline fallback: persist local references
      for (final xFile in files) {
        final fallbackId = 'photo_${_uuid.v4()}';
        await _db.into(_db.gigPhotos).insertOnConflictUpdate(
              GigPhotosCompanion.insert(
                id: fallbackId,
                gigId: Value(gigId),
                venue: Value(venue),
                gigDate: Value(gigDate),
                fileName: xFile.name,
                originalName: Value(xFile.name),
                fileSize: Value(await xFile.length()),
                uploadedBy: Value(uploadedBy),
                localFilePath: Value(xFile.path),
                syncStatus: const Value('pending'),
              ),
            );
        uploadedIds.add(fallbackId);
      }
    }

    onDataChanged?.call();
    return uploadedIds;
  }

  /// Downloads and caches the full-resolution pristine original image
  Future<File?> downloadFullResOriginal(GigPhoto photo) async {
    // 1. Check if already locally cached
    if (photo.localFilePath != null) {
      final existingFile = File(photo.localFilePath!);
      if (await existingFile.exists()) {
        return existingFile;
      }
    }

    try {
      final serverUrl = await _storage.getServerUrl();
      final token = await _storage.getServerToken();

      final res = await http.get(
        Uri.parse('$serverUrl/api/photos/asset/${photo.id}/original'),
        headers: {'Authorization': 'Bearer $token'},
      ).timeout(const Duration(seconds: 30));

      if (res.statusCode == 200) {
        final tempDir = await getApplicationDocumentsDirectory();
        final photosFolder = Directory('${tempDir.path}/moondyne_photos');
        if (!await photosFolder.exists()) {
          await photosFolder.create(recursive: true);
        }

        final targetFile = File('${photosFolder.path}/${photo.fileName}');
        await targetFile.writeAsBytes(res.bodyBytes);

        // Update local file path in database
        await (_db.update(_db.gigPhotos)..where((t) => t.id.equals(photo.id))).write(
          GigPhotosCompanion(localFilePath: Value(targetFile.path)),
        );

        return targetFile;
      }
    } catch (e) {
      // Error fetching original
    }
    return null;
  }

  /// 1-tap share full resolution original to social media / Instagram / WhatsApp / etc.
  Future<bool> shareToSocials(GigPhoto photo) async {
    final file = await downloadFullResOriginal(photo);
    if (file != null && await file.exists()) {
      final gigCaption = photo.venue != null ? 'Moondyne live at ${photo.venue}' : 'Moondyne live';
      await Share.shareXFiles(
        [XFile(file.path, mimeType: photo.mimeType)],
        text: gigCaption,
      );
      return true;
    }
    return false;
  }

  /// Delete a photo from both local DB, Immich, and sync server
  Future<void> deletePhoto(String photoId) async {
    await (_db.delete(_db.gigPhotos)..where((t) => t.id.equals(photoId))).go();

    // Queue deletion for server sync
    await _db.into(_db.syncQueue).insert(
          SyncQueueCompanion.insert(
            entityTable: 'photos',
            recordId: photoId,
            action: 'delete',
            payloadJson: jsonEncode({'id': photoId}),
          ),
        );

    // Call server immediately
    try {
      final serverUrl = await _storage.getServerUrl();
      final token = await _storage.getServerToken();
      await http.delete(
        Uri.parse('$serverUrl/api/photos/asset/$photoId'),
        headers: {'Authorization': 'Bearer $token'},
      ).timeout(const Duration(seconds: 5));
    } catch (_) {}

    onDataChanged?.call();
  }

  /// URL for streaming thumbnail with auth headers
  Future<String> getThumbnailUrl(String photoId) async {
    final serverUrl = await _storage.getServerUrl();
    return '$serverUrl/api/photos/asset/$photoId/thumbnail';
  }

  /// Fetch Immich connection status and server info
  Future<Map<String, dynamic>?> getImmichConfig() async {
    try {
      final serverUrl = await _storage.getServerUrl();
      final token = await _storage.getServerToken();
      final res = await http.get(
        Uri.parse('$serverUrl/api/photos/config'),
        headers: {'Authorization': 'Bearer $token'},
      ).timeout(const Duration(seconds: 5));
      if (res.statusCode == 200) {
        return jsonDecode(res.body) as Map<String, dynamic>;
      }
    } catch (_) {}
    return null;
  }

  /// Configure Immich URL and API key
  Future<bool> saveImmichConfig({required String immichUrl, required String apiKey}) async {
    try {
      final serverUrl = await _storage.getServerUrl();
      final token = await _storage.getServerToken();
      final res = await http.post(
        Uri.parse('$serverUrl/api/photos/config'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'immichUrl': immichUrl,
          'apiKey': apiKey,
        }),
      ).timeout(const Duration(seconds: 8));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}
