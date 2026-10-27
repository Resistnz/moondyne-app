import 'dart:io';
import 'package:drift/drift.dart';
import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:path_provider/path_provider.dart';
import '../../../core/database/app_database.dart';
import '../../../core/security/secure_storage_service.dart';
import '../data/photo_repository.dart';

class GoogleDrivePhotoService {
  final GoogleSignIn _googleSignIn;
  final SecureStorageService _storage;
  final AppDatabase? _db;

  drive.DriveApi? _driveApi;

  GoogleDrivePhotoService(this._googleSignIn, this._storage, [this._db]);

  bool get isSignedIn => _googleSignIn.currentUser != null;
  String? get currentUserEmail => _googleSignIn.currentUser?.email;

  Future<bool> initialize() async {
    try {
      if (_googleSignIn.currentUser != null) {
        final httpClient = await _googleSignIn.authenticatedClient();
        if (httpClient != null) {
          _driveApi = drive.DriveApi(httpClient);
          return true;
        }
      }
    } catch (_) {}
    return false;
  }

  /// Fetches ALL photos and videos stored across Google Drive without phone storage bloat
  Future<List<PhotoFeedItem>> fetchDrivePhotos({
    String? folderId,
    int maxResults = 1000,
  }) async {
    if (_driveApi == null) {
      final ok = await initialize();
      if (!ok || _driveApi == null) return [];
    }

    try {
      final effectiveFolderId = folderId ?? await _storage.getGoogleDriveFolderId();

      // Query Google Drive for all image & video media
      String query = "trashed = false and (mimeType contains 'image/' or mimeType contains 'video/')";
      if (effectiveFolderId != null && effectiveFolderId.isNotEmpty) {
        query = "'$effectiveFolderId' in parents and $query";
      }

      final allItems = <PhotoFeedItem>[];
      String? pageToken;

      // Load gigs from local DB to match photos to gigs automatically by date or venue
      List<Gig> localGigs = [];
      if (_db != null) {
        try {
          localGigs = await (_db.select(_db.gigs)..orderBy([(t) => OrderingTerm.desc(t.gigDate)])).get();
        } catch (_) {}
      }

      do {
        final res = await _driveApi!.files.list(
          q: query,
          spaces: 'drive',
          pageSize: 100,
          pageToken: pageToken,
          orderBy: 'createdTime desc',
          $fields: 'nextPageToken, files(id, name, mimeType, size, createdTime, thumbnailLink, webContentLink, description)',
        );

        final files = res.files ?? [];
        for (final f in files) {
          if (f.id == null) continue;

          final isVid = f.mimeType?.startsWith('video/') ?? false;
          final date = f.createdTime ?? DateTime.now();

          // Auto-match with existing gigs by date or description
          String? gigId;
          String? venue;
          final desc = (f.description ?? '').toLowerCase();
          final name = (f.name ?? '').toLowerCase();

          for (final g in localGigs) {
            final vLower = g.venueName.toLowerCase();
            final isDateMatch = (date.difference(g.gigDate).inHours.abs() < 28);
            final isTextMatch = (desc.contains(vLower) || name.contains(vLower));

            if (isTextMatch || isDateMatch) {
              gigId = g.id;
              venue = g.venueName;
              break;
            }
          }

          // Build high-resolution preview URL by replacing default =s220 thumbnail size
          final rawThumb = f.thumbnailLink;
          String? thumbUrl;
          String? prevUrl;
          if (rawThumb != null) {
            thumbUrl = rawThumb.replaceAll(RegExp(r'=s\d+'), '=s400');
            prevUrl = rawThumb.replaceAll(RegExp(r'=s\d+'), '=s1600');
          }

          allItems.add(
            PhotoFeedItem(
              id: 'gdrive_${f.id}',
              gigId: gigId,
              venue: venue,
              gigDate: date,
              fileName: f.name ?? 'drive_photo.jpg',
              originalName: f.name ?? 'drive_photo.jpg',
              fileSize: int.tryParse(f.size ?? '0') ?? 0,
              mimeType: f.mimeType ?? (isVid ? 'video/mp4' : 'image/jpeg'),
              type: isVid ? 'VIDEO' : 'IMAGE',
              uploadedBy: 'Google Drive (${currentUserEmail ?? "Band"})',
              uploadedAt: date,
              tags: gigId != null ? ['#gig:$gigId'] : (venue != null ? ['#venue:$venue'] : []),
              thumbnailUrl: thumbUrl,
              previewUrl: prevUrl,
              downloadUrl: f.webContentLink,
              source: 'gdrive',
            ),
          );

          if (allItems.length >= maxResults) break;
        }

        pageToken = res.nextPageToken;
      } while (pageToken != null && allItems.length < maxResults);

      return allItems;
    } catch (e) {
      return [];
    }
  }

  /// Downloads Google Drive photo on-demand to volatile OS temp cache
  Future<File?> downloadDriveFile(String driveId, String fileName) async {
    if (_driveApi == null) {
      await initialize();
    }
    if (_driveApi == null) return null;

    try {
      final actualId = driveId.replaceFirst('gdrive_', '');
      final tempDir = await getTemporaryDirectory();
      final cacheDir = Directory('${tempDir.path}/moondyne_temp_photos');
      if (!await cacheDir.exists()) {
        await cacheDir.create(recursive: true);
      }

      final targetFile = File('${cacheDir.path}/$fileName');
      if (await targetFile.exists() && await targetFile.length() > 0) {
        return targetFile;
      }

      final media = await _driveApi!.files.get(
        actualId,
        downloadOptions: drive.DownloadOptions.fullMedia,
      ) as drive.Media;

      final bytes = <int>[];
      await for (final chunk in media.stream) {
        bytes.addAll(chunk);
      }

      await targetFile.writeAsBytes(bytes);
      return targetFile;
    } catch (_) {
      return null;
    }
  }
}
