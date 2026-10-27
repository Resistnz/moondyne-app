import 'dart:convert';
import 'dart:io';
import 'package:drift/drift.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/database/app_database.dart';
import '../../../core/security/secure_storage_service.dart';
import '../services/google_drive_photo_service.dart';

class PhotoFeedItem {
  final String id;
  final String? gigId;
  final String? venue;
  final DateTime? gigDate;
  final String fileName;
  final String originalName;
  final int fileSize;
  final String mimeType;
  final String type; // 'IMAGE' or 'VIDEO'
  final String? duration;
  final String uploadedBy;
  final DateTime uploadedAt;
  final List<String> tags;
  final String? thumbnailUrl;
  final String? previewUrl;
  final String? downloadUrl;
  final String source; // 'gdrive', 'immich', 'server', 'local'

  PhotoFeedItem({
    required this.id,
    this.gigId,
    this.venue,
    this.gigDate,
    required this.fileName,
    required this.originalName,
    required this.fileSize,
    required this.mimeType,
    this.type = 'IMAGE',
    this.duration,
    required this.uploadedBy,
    required this.uploadedAt,
    required this.tags,
    this.thumbnailUrl,
    this.previewUrl,
    this.downloadUrl,
    this.source = 'server',
  });

  bool get isVideo => type == 'VIDEO' || mimeType.startsWith('video/');

  factory PhotoFeedItem.fromJson(Map<String, dynamic> json) {
    List<String> parsedTags = [];
    if (json['tags'] is List) {
      parsedTags = List<String>.from(json['tags']);
    } else if (json['tags'] is String) {
      try {
        final decoded = jsonDecode(json['tags']);
        if (decoded is List) parsedTags = List<String>.from(decoded);
      } catch (_) {}
    }

    final id = json['id'] as String? ?? '';
    final immichId = json['immichAssetId'] as String?;

    return PhotoFeedItem(
      id: id,
      gigId: json['gigId'] as String?,
      venue: json['venue'] as String?,
      gigDate: json['gigDate'] != null ? DateTime.tryParse(json['gigDate']) : null,
      fileName: json['fileName'] as String? ?? 'photo.jpg',
      originalName: json['originalName'] as String? ?? json['fileName'] as String? ?? 'photo.jpg',
      fileSize: (json['fileSize'] as num?)?.toInt() ?? 0,
      mimeType: json['mimeType'] as String? ?? 'image/jpeg',
      type: json['type'] as String? ?? 'IMAGE',
      duration: json['duration'] as String?,
      uploadedBy: json['uploadedBy'] as String? ?? 'Band Member',
      uploadedAt: DateTime.tryParse(json['uploadedAt'] as String? ?? '') ?? DateTime.now(),
      tags: parsedTags,
      thumbnailUrl: json['thumbnailUrl'] as String?,
      previewUrl: json['previewUrl'] as String?,
      downloadUrl: json['downloadUrl'] as String?,
      source: json['source'] as String? ?? (id.startsWith('gdrive_') ? 'gdrive' : (immichId != null || id.startsWith('immich_') ? 'immich' : 'server')),
    );
  }

  factory PhotoFeedItem.fromGigPhoto(GigPhoto p, {String? venue, String? gigTitle}) {
    final isVid = p.mimeType.startsWith('video/');
    final isGdrive = p.id.startsWith('gdrive_');
    final isImmich = p.immichAssetId != null || p.id.startsWith('immich_');
    return PhotoFeedItem(
      id: p.id,
      gigId: p.gigId,
      venue: venue ?? p.venue,
      fileName: p.fileName,
      originalName: p.originalName ?? p.fileName,
      fileSize: p.fileSize,
      mimeType: p.mimeType,
      type: isVid ? 'VIDEO' : 'IMAGE',
      uploadedBy: p.uploadedBy,
      uploadedAt: p.uploadedAt,
      tags: gigTitle != null ? [gigTitle] : [],
      source: isGdrive ? 'gdrive' : (isImmich ? 'immich' : 'local'),
    );
  }
}

class PhotoFeedResult {
  final List<PhotoFeedItem> photos;
  final int total;
  final int page;
  final int totalPages;
  final bool hasImmichConnected;
  final String? userEmail;

  PhotoFeedResult({
    required this.photos,
    required this.total,
    required this.page,
    required this.totalPages,
    required this.hasImmichConnected,
    this.userEmail,
  });
}

class PhotoRepository {
  final AppDatabase _db;
  final SecureStorageService _storage;
  final GoogleDrivePhotoService? googleDriveService;
  final void Function()? onDataChanged;

  PhotoRepository(this._db, this._storage, {this.googleDriveService, this.onDataChanged});

  // Backward compatibility streams for local SQLite table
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

  /// On-Demand Unified Photo & Video Feed across Google Drive & Immich (ZERO permanent storage on phone)
  Future<PhotoFeedResult> fetchFeed({
    int page = 1,
    int limit = 100,
    String? gigId,
    String? venue,
    String? search,
    String? tag,
    String? type,
  }) async {
    final Map<String, PhotoFeedItem> mergedMap = {};

    // 1. Try companion sync server feed (proxies Immich with facial recognition, albums, and tags)
    try {
      final serverUrl = await _storage.getServerUrl();
      final token = await _storage.getServerAuthToken();
      final immichToken = await _storage.getImmichToken();
      final immichUrl = await _storage.getImmichUrl();

      final queryParams = <String, String>{
        'page': '1',
        'limit': '500',
      };
      if (gigId != null && gigId.isNotEmpty) queryParams['gigId'] = gigId;
      if (venue != null && venue.isNotEmpty) queryParams['venue'] = venue;
      if (search != null && search.isNotEmpty) queryParams['search'] = search;
      if (tag != null && tag.isNotEmpty) queryParams['tag'] = tag;
      if (type != null && type.isNotEmpty) queryParams['type'] = type;

      final headers = <String, String>{
        'Authorization': 'Bearer $token',
      };
      if (immichToken != null && immichToken.isNotEmpty) {
        headers['x-immich-api-key'] = immichToken;
      }
      if (immichUrl.isNotEmpty) {
        headers['x-immich-url'] = immichUrl;
      }

      final uri = Uri.parse('$serverUrl/api/photos/feed').replace(queryParameters: queryParams);
      final res = await http.get(
        uri,
        headers: headers,
      ).timeout(const Duration(seconds: 12));

      final body = res.body.trim();
      if (res.statusCode == 200 && (body.startsWith('{') || body.startsWith('['))) {
        final data = jsonDecode(body);
        final rawList = data['photos'] as List<dynamic>? ?? [];
        for (final j in rawList) {
          final item = PhotoFeedItem.fromJson(j as Map<String, dynamic>);
          mergedMap[item.id] = item;
        }
      }
    } catch (_) {}

    // 2. Direct Immich connection if user configured Immich credentials
    if (mergedMap.isEmpty) {
      try {
        final immichToken = await _storage.getImmichToken();
        final immichUrl = await _storage.getImmichUrl();
        final immichEmail = await _storage.getImmichUserEmail();

        if (immichToken != null && immichToken.isNotEmpty) {
          final searchUri = Uri.parse('$immichUrl/api/search/metadata');
          http.Response? res;

          try {
            res = await http.post(
              searchUri,
              headers: {
                'x-api-key': immichToken,
                'Authorization': 'Bearer $immichToken',
                'Content-Type': 'application/json',
                'Accept': 'application/json',
              },
              body: jsonEncode({
                'take': 1000,
                'order': 'desc',
                'withExif': true,
                if (type != null && type.isNotEmpty) 'type': type,
              }),
            ).timeout(const Duration(seconds: 10));
          } catch (_) {}

          // Fallback to /api/asset if search/metadata fails or returns error
          if (res == null || res.statusCode != 200) {
            try {
              res = await http.get(
                Uri.parse('$immichUrl/api/asset'),
                headers: {
                  'x-api-key': immichToken,
                  'Authorization': 'Bearer $immichToken',
                  'Accept': 'application/json',
                },
              ).timeout(const Duration(seconds: 10));
            } catch (_) {}
          }

          if (res != null && res.statusCode == 200) {
            final data = jsonDecode(res.body);
            List<dynamic> itemsJson = [];
            if (data is Map && data['assets'] is Map && data['assets']['items'] is List) {
              itemsJson = data['assets']['items'] as List<dynamic>;
            } else if (data is List) {
              itemsJson = data;
            }

            for (final item in itemsJson) {
              final m = item as Map<String, dynamic>;
              final id = m['id'] as String? ?? '';
              final assetType = m['type'] as String? ?? 'IMAGE';
              final fileName = m['originalFileName'] as String? ?? 'media_$id.jpg';
              final size = (m['originalFileSize'] as num?)?.toInt() ?? 0;
              final createdAt = DateTime.tryParse(m['fileCreatedAt'] as String? ?? '') ?? DateTime.now();
              final duration = m['duration'] as String?;

              final feedItem = PhotoFeedItem(
                id: id,
                fileName: fileName,
                originalName: fileName,
                fileSize: size,
                mimeType: assetType == 'VIDEO' ? 'video/mp4' : 'image/jpeg',
                type: assetType,
                duration: duration,
                uploadedBy: immichEmail ?? 'Immich Vault',
                uploadedAt: createdAt,
                tags: [],
                thumbnailUrl: '$immichUrl/api/assets/$id/thumbnail?size=thumbnail',
                previewUrl: '$immichUrl/api/assets/$id/thumbnail?size=preview',
                downloadUrl: '$immichUrl/api/assets/$id/original',
                source: 'immich',
              );
              mergedMap[id] = feedItem;
            }
          }
        }
      } catch (_) {}
    }

    // 3. Google Drive fallback if Immich returned no photos or is unreachable
    if (mergedMap.isEmpty && googleDriveService != null) {
      try {
        final driveItems = await googleDriveService!.fetchDrivePhotos(maxResults: 1000);
        for (final item in driveItems) {
          mergedMap[item.id] = item;
        }
      } catch (_) {}
    }
    // 4. Local SQLite table fallback/merge
    try {
      final local = await getAllPhotos();
      for (final p in local) {
        if (!mergedMap.containsKey(p.id)) {
          mergedMap[p.id] = PhotoFeedItem.fromGigPhoto(p);
        }
      }
    } catch (_) {}

    // Filter, sort, and paginate merged dataset
    var list = mergedMap.values.toList();

    if (type != null && type.isNotEmpty) {
      list = list.where((p) => p.type == type).toList();
    }
    if (gigId != null && gigId.isNotEmpty) {
      list = list.where((p) => p.gigId == gigId || p.tags.contains('#gig:$gigId')).toList();
    }
    if (venue != null && venue.isNotEmpty) {
      final vLower = venue.toLowerCase();
      list = list.where((p) =>
          (p.venue != null && p.venue!.toLowerCase().contains(vLower)) ||
          p.tags.any((t) => t.toLowerCase().contains(vLower))).toList();
    }
    if (tag != null && tag.isNotEmpty) {
      list = list.where((p) => p.tags.contains(tag)).toList();
    }
    if (search != null && search.isNotEmpty) {
      final q = search.toLowerCase();
      list = list.where((p) =>
          (p.venue != null && p.venue!.toLowerCase().contains(q)) ||
          p.fileName.toLowerCase().contains(q) ||
          p.originalName.toLowerCase().contains(q) ||
          p.uploadedBy.toLowerCase().contains(q) ||
          p.tags.any((t) => t.toLowerCase().contains(q))).toList();
    }

    // Sort descending by date
    list.sort((a, b) => b.uploadedAt.compareTo(a.uploadedAt));

    final total = list.length;
    final totalPages = (total / limit).ceil().clamp(1, 9999);
    final startIndex = (page - 1) * limit;
    final paginated = startIndex < total
        ? list.sublist(startIndex, (startIndex + limit).clamp(0, total))
        : <PhotoFeedItem>[];

    final hasImmich = (await _storage.getImmichToken()) != null;
    final userEmail = await _storage.getImmichUserEmail() ?? googleDriveService?.currentUserEmail;

    return PhotoFeedResult(
      photos: paginated,
      total: total,
      page: page,
      totalPages: totalPages,
      hasImmichConnected: hasImmich || (googleDriveService?.isSignedIn ?? false),
      userEmail: userEmail,
    );
  }

  /// URL for streaming thumbnail on-demand
  Future<String> getThumbnailUrl(dynamic photoOrId) async {
    if (photoOrId is PhotoFeedItem) {
      if (photoOrId.thumbnailUrl != null && photoOrId.thumbnailUrl!.isNotEmpty) {
        return photoOrId.thumbnailUrl!;
      }
      return _buildThumbnailUrl(photoOrId.id);
    }
    return _buildThumbnailUrl(photoOrId.toString());
  }

  Future<String> _buildThumbnailUrl(String photoId) async {
    if (photoId.startsWith('gdrive_')) {
      final actualId = photoId.replaceFirst('gdrive_', '');
      return 'https://drive.google.com/thumbnail?id=$actualId&sz=w400';
    }
    final immichToken = await _storage.getImmichToken();
    final immichUrl = await _storage.getImmichUrl();
    if (immichToken != null && immichToken.isNotEmpty) {
      return '$immichUrl/api/assets/$photoId/thumbnail?size=thumbnail';
    }
    final serverUrl = await _storage.getServerUrl();
    return '$serverUrl/api/photos/asset/$photoId/thumbnail';
  }

  /// URL for streaming crisp high-resolution display preview on-demand (e.g. 1440p / 1600px)
  Future<String> getPreviewUrl(dynamic photoOrId) async {
    if (photoOrId is PhotoFeedItem) {
      if (photoOrId.previewUrl != null && photoOrId.previewUrl!.isNotEmpty) {
        return photoOrId.previewUrl!;
      }
      return _buildPreviewUrl(photoOrId.id);
    }
    return _buildPreviewUrl(photoOrId.toString());
  }

  Future<String> _buildPreviewUrl(String photoId) async {
    if (photoId.startsWith('gdrive_')) {
      final actualId = photoId.replaceFirst('gdrive_', '');
      return 'https://drive.google.com/thumbnail?id=$actualId&sz=w1600';
    }
    final immichToken = await _storage.getImmichToken();
    final immichUrl = await _storage.getImmichUrl();
    if (immichToken != null && immichToken.isNotEmpty) {
      return '$immichUrl/api/assets/$photoId/thumbnail?size=preview';
    }
    final serverUrl = await _storage.getServerUrl();
    return '$serverUrl/api/photos/asset/$photoId/preview';
  }

  /// URL for streaming full-res original on-demand
  Future<String> getOriginalUrl(dynamic photoOrId) async {
    if (photoOrId is PhotoFeedItem) {
      if (photoOrId.downloadUrl != null && photoOrId.downloadUrl!.isNotEmpty) {
        return photoOrId.downloadUrl!;
      }
      return _buildOriginalUrl(photoOrId.id);
    }
    return _buildOriginalUrl(photoOrId.toString());
  }

  Future<String> _buildOriginalUrl(String photoId) async {
    if (photoId.startsWith('gdrive_')) {
      final actualId = photoId.replaceFirst('gdrive_', '');
      return 'https://drive.google.com/uc?export=download&id=$actualId';
    }
    final immichToken = await _storage.getImmichToken();
    final immichUrl = await _storage.getImmichUrl();
    if (immichToken != null && immichToken.isNotEmpty) {
      return '$immichUrl/api/assets/$photoId/original';
    }
    final serverUrl = await _storage.getServerUrl();
    return '$serverUrl/api/photos/asset/$photoId/original';
  }

  /// HTTP Headers for streaming media (handles direct Immich, companion server, and Drive)
  Future<Map<String, String>> getAuthHeaders([PhotoFeedItem? photo]) async {
    if (photo != null && photo.source == 'gdrive') {
      return {};
    }
    final immichToken = await _storage.getImmichToken();
    if (immichToken != null && immichToken.isNotEmpty) {
      return {
        'x-api-key': immichToken,
        'Authorization': 'Bearer $immichToken',
      };
    }
    final serverToken = await _storage.getServerAuthToken();
    return serverToken.isNotEmpty ? {'Authorization': 'Bearer $serverToken'} : {};
  }

  /// Returns cached file immediately if already downloaded, avoiding redundant downloads
  Future<File?> getCachedFile(String photoId, String fileName) async {
    try {
      final tempDir = await getTemporaryDirectory();
      final cacheDir = Directory('${tempDir.path}/moondyne_temp_photos');
      if (!await cacheDir.exists()) return null;

      final original = File('${cacheDir.path}/${photoId}_original.jpg');
      if (await original.exists() && await original.length() > 0) return original;

      final preview = File('${cacheDir.path}/${photoId}_preview.jpg');
      if (await preview.exists() && await preview.length() > 0) return preview;

      final named = File('${cacheDir.path}/$fileName');
      if (await named.exists() && await named.length() > 0) return named;
    } catch (_) {}
    return null;
  }

  /// Downloads full-res file ONLY on-demand to volatile OS temporary cache (zero permanent phone bloat)
  Future<File?> downloadToTempCache(dynamic photoOrId, String fileName, {String? mimeType}) async {
    try {
      final photoId = photoOrId is PhotoFeedItem ? photoOrId.id : photoOrId.toString();

      // Check if already in temp cache
      final existing = await getCachedFile(photoId, fileName);
      if (existing != null) return existing;

      final tempDir = await getTemporaryDirectory();
      final cacheDir = Directory('${tempDir.path}/moondyne_temp_photos');
      if (!await cacheDir.exists()) {
        await cacheDir.create(recursive: true);
      }

      // If Google Drive photo, download via Drive service
      if (photoId.startsWith('gdrive_') && googleDriveService != null) {
        final downloaded = await googleDriveService!.downloadDriveFile(photoId, fileName);
        if (downloaded != null) {
          pruneTempCache();
          return downloaded;
        }
      }

      final originalUrl = await getOriginalUrl(photoOrId);
      final headers = await getAuthHeaders(photoOrId is PhotoFeedItem ? photoOrId : null);

      final res = await http.get(
        Uri.parse(originalUrl),
        headers: headers,
      ).timeout(const Duration(seconds: 40));

      if (res.statusCode == 200) {
        final targetFile = File('${cacheDir.path}/${photoId}_original.jpg');
        await targetFile.writeAsBytes(res.bodyBytes);
        pruneTempCache();
        return targetFile;
      }
    } catch (_) {}
    return null;
  }

  /// Saves downloaded high-resolution preview to volatile temporary cache
  Future<File?> savePreviewToCache(String photoId, List<int> bytes) async {
    try {
      final tempDir = await getTemporaryDirectory();
      final cacheDir = Directory('${tempDir.path}/moondyne_temp_photos');
      if (!await cacheDir.exists()) {
        await cacheDir.create(recursive: true);
      }
      final file = File('${cacheDir.path}/${photoId}_preview.jpg');
      await file.writeAsBytes(bytes);
      pruneTempCache();
      return file;
    } catch (_) {
      return null;
    }
  }

  /// Protects device storage by trimming volatile cache if it exceeds 150MB
  Future<void> pruneTempCache() async {
    try {
      final tempDir = await getTemporaryDirectory();
      final cacheDir = Directory('${tempDir.path}/moondyne_temp_photos');
      if (!await cacheDir.exists()) return;

      final files = await cacheDir.list().where((e) => e is File).cast<File>().toList();
      int totalSize = 0;
      for (final f in files) {
        totalSize += await f.length();
      }

      const maxBytes = 150 * 1024 * 1024; // 150 MB
      const targetBytes = 80 * 1024 * 1024; // 80 MB

      if (totalSize > maxBytes) {
        files.sort((a, b) => a.lastModifiedSync().compareTo(b.lastModifiedSync()));
        for (final f in files) {
          if (totalSize <= targetBytes) break;
          try {
            final len = await f.length();
            await f.delete();
            totalSize -= len;
          } catch (_) {}
        }
      }
    } catch (_) {}
  }

  /// 1-tap share full resolution original to social media / Instagram / WhatsApp / TikTok
  Future<bool> shareToSocials(PhotoFeedItem photo) async {
    final tempFile = await downloadToTempCache(photo, photo.fileName, mimeType: photo.mimeType);
    if (tempFile != null && await tempFile.exists()) {
      final gigCaption = photo.venue != null ? 'Moondyne live at ${photo.venue}' : 'Moondyne live';
      // ignore: deprecated_member_use
      await Share.shareXFiles(
        [XFile(tempFile.path, mimeType: photo.mimeType)],
        text: gigCaption,
      );
      return true;
    }
    return false;
  }

  /// Immich Account Login: authenticate with Immich directly, safe from FormatException
  Future<Map<String, dynamic>> loginToImmich({
    required String email,
    required String password,
    String? immichUrl,
  }) async {
    String rawUrl = (immichUrl != null && immichUrl.trim().isNotEmpty)
        ? immichUrl.trim()
        : await _storage.getImmichUrl();
    if (!rawUrl.startsWith('http://') && !rawUrl.startsWith('https://')) {
      rawUrl = 'http://$rawUrl';
    }
    final effectiveImmichUrl = rawUrl.replaceAll(RegExp(r'/+$'), '');

    // 1. Direct Immich authentication
    try {
      final loginUri = Uri.parse('$effectiveImmichUrl/api/auth/login');
      final immichRes = await http.post(
        loginUri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email.trim(),
          'password': password,
        }),
      ).timeout(const Duration(seconds: 10));

      final body = immichRes.body.trim();
      if ((immichRes.statusCode == 200 || immichRes.statusCode == 201) &&
          (body.startsWith('{') || body.startsWith('['))) {
        final immichData = jsonDecode(body) as Map<String, dynamic>;
        final token = immichData['accessToken'] as String? ?? '';
        if (token.isNotEmpty) {
          await _storage.setImmichToken(token);
          await _storage.setImmichUrl(effectiveImmichUrl);
          await _storage.setImmichUserEmail(email.trim());

          // Inform sync server in background
          try {
            final serverUrl = await _storage.getServerUrl();
            final serverToken = await _storage.getServerAuthToken();
            await http.post(
              Uri.parse('$serverUrl/api/photos/config'),
              headers: {
                'Authorization': 'Bearer $serverToken',
                'Content-Type': 'application/json',
              },
              body: jsonEncode({
                'immichUrl': effectiveImmichUrl,
                'apiKey': token,
                'userEmail': email.trim(),
              }),
            ).timeout(const Duration(seconds: 5));
          } catch (_) {}

          onDataChanged?.call();
          return {
            'success': true,
            'message': 'Connected to Immich successfully!',
            'userEmail': email.trim(),
          };
        }
      } else if (body.startsWith('{') || body.startsWith('[')) {
        try {
          final errJson = jsonDecode(body) as Map<String, dynamic>;
          final msg = errJson['message'] ?? errJson['error'];
          if (msg != null && msg.toString().isNotEmpty) {
            return {'success': false, 'error': msg.toString()};
          }
        } catch (_) {}
      } else if (immichRes.statusCode == 401) {
        return {'success': false, 'error': 'Incorrect Immich email or password'};
      }
    } catch (_) {}

    // 2. Sync server proxy fallback
    try {
      final serverUrl = await _storage.getServerUrl();
      final token = await _storage.getServerAuthToken();

      final res = await http.post(
        Uri.parse('$serverUrl/api/photos/immich-login'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'email': email.trim(),
          'password': password,
          'immichUrl': effectiveImmichUrl,
        }),
      ).timeout(const Duration(seconds: 12));

      final body = res.body.trim();
      if (body.startsWith('{') || body.startsWith('[')) {
        final data = jsonDecode(body) as Map<String, dynamic>;
        if (res.statusCode == 200) {
          final apiKey = data['apiKey'] as String?;
          if (apiKey != null && apiKey.isNotEmpty) {
            await _storage.setImmichToken(apiKey);
            await _storage.setImmichUrl(effectiveImmichUrl);
            await _storage.setImmichUserEmail(email.trim());
          }
          onDataChanged?.call();
          return {
            'success': true,
            'message': data['message'] ?? 'Connected to Immich',
            'total': data['totalAssets'],
            'userEmail': email.trim(),
          };
        } else {
          return {'success': false, 'error': data['error'] ?? 'Login failed (${res.statusCode})'};
        }
      } else {
        return {
          'success': false,
          'error': 'Cannot connect to Immich at $effectiveImmichUrl. Check URL and credentials.',
        };
      }
    } catch (e) {
      return {'success': false, 'error': 'Connection error: $e'};
    }
  }

  /// Force Immich library re-indexing
  Future<int> triggerImmichSync() async {
    try {
      final serverUrl = await _storage.getServerUrl();
      final token = await _storage.getServerAuthToken();
      final immichToken = await _storage.getImmichToken();
      final immichUrl = await _storage.getImmichUrl();
      final immichEmail = await _storage.getImmichUserEmail();

      final res = await http.post(
        Uri.parse('$serverUrl/api/photos/sync-immich'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          if (immichToken != null && immichToken.isNotEmpty) 'apiKey': immichToken,
          if (immichUrl.isNotEmpty) 'immichUrl': immichUrl,
          if (immichEmail != null && immichEmail.isNotEmpty) 'userEmail': immichEmail,
        }),
      ).timeout(const Duration(seconds: 20));

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final count = (data['totalAssets'] as num?)?.toInt() ?? 0;
        if (count > 0) return count;
      }
    } catch (_) {}

    // Fallback: direct Immich check on phone if server returned 0
    try {
      final immichToken = await _storage.getImmichToken();
      final immichUrl = await _storage.getImmichUrl();
      if (immichToken != null && immichToken.isNotEmpty) {
        final res = await http.post(
          Uri.parse('$immichUrl/api/search/metadata'),
          headers: {
            'x-api-key': immichToken,
            'Authorization': 'Bearer $immichToken',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'take': 1000,
            'order': 'desc',
            'withExif': true,
          }),
        ).timeout(const Duration(seconds: 10));

        if (res.statusCode == 200) {
          final data = jsonDecode(res.body);
          final items = (data['assets']?['items'] as List?) ?? (data is List ? data : []);
          return items.length;
        }
      }
    } catch (_) {}

    return 0;
  }

  /// Upload multiple photos/videos taken after or during a gig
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
    final token = await _storage.getServerAuthToken();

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
      final streamedResponse = await request.send().timeout(const Duration(seconds: 60));
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final photosList = data['photos'] as List<dynamic>? ?? [];

        for (final p in photosList) {
          final id = p['id'] as String;
          uploadedIds.add(id);
        }
      }
    } catch (_) {}

    onDataChanged?.call();
    return uploadedIds;
  }

  /// Delete a photo from server & Immich
  Future<void> deletePhoto(String photoId) async {
    await (_db.delete(_db.gigPhotos)..where((t) => t.id.equals(photoId))).go();

    await _db.into(_db.syncQueue).insert(
          SyncQueueCompanion.insert(
            entityTable: 'photos',
            recordId: photoId,
            action: 'delete',
            payloadJson: jsonEncode({'id': photoId}),
          ),
        );

    try {
      final serverUrl = await _storage.getServerUrl();
      final token = await _storage.getServerAuthToken();
      await http.delete(
        Uri.parse('$serverUrl/api/photos/asset/$photoId'),
        headers: {'Authorization': 'Bearer $token'},
      ).timeout(const Duration(seconds: 5));
    } catch (_) {}

    onDataChanged?.call();
  }

  /// Fetch Immich connection status and server info
  Future<Map<String, dynamic>?> getImmichConfig() async {
    try {
      final serverUrl = await _storage.getServerUrl();
      final token = await _storage.getServerAuthToken();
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

  /// Configure Immich URL and API key directly
  Future<bool> saveImmichConfig({required String immichUrl, required String apiKey, String? userEmail}) async {
    try {
      final serverUrl = await _storage.getServerUrl();
      final token = await _storage.getServerAuthToken();
      final res = await http.post(
        Uri.parse('$serverUrl/api/photos/config'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'immichUrl': immichUrl,
          'apiKey': apiKey,
          'userEmail': ?userEmail,
        }),
      ).timeout(const Duration(seconds: 8));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}
