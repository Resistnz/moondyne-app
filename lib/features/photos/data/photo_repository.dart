import 'dart:convert';
import 'dart:io';
import 'package:drift/drift.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/database/app_database.dart';
import '../../../core/security/secure_storage_service.dart';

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

    return PhotoFeedItem(
      id: json['id'] as String? ?? '',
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
    );
  }

  factory PhotoFeedItem.fromGigPhoto(GigPhoto p, {String? venue, String? gigTitle}) {
    final isVid = p.mimeType.startsWith('video/');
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
  final void Function()? onDataChanged;

  PhotoRepository(this._db, this._storage, {this.onDataChanged});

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

  /// On-Demand Paginated Photo & Video Feed (ZERO permanent storage on phone)
  Future<PhotoFeedResult> fetchFeed({
    int page = 1,
    int limit = 36,
    String? gigId,
    String? venue,
    String? search,
    String? tag,
    String? type,
  }) async {
    try {
      final serverUrl = await _storage.getServerUrl();
      final token = await _storage.getServerAuthToken();

      final queryParams = <String, String>{
        'page': '$page',
        'limit': '$limit',
      };
      if (gigId != null && gigId.isNotEmpty) queryParams['gigId'] = gigId;
      if (venue != null && venue.isNotEmpty) queryParams['venue'] = venue;
      if (search != null && search.isNotEmpty) queryParams['search'] = search;
      if (tag != null && tag.isNotEmpty) queryParams['tag'] = tag;
      if (type != null && type.isNotEmpty) queryParams['type'] = type;

      final uri = Uri.parse('$serverUrl/api/photos/feed').replace(queryParameters: queryParams);
      final res = await http.get(
        uri,
        headers: {'Authorization': 'Bearer $token'},
      ).timeout(const Duration(seconds: 10));

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final rawList = data['photos'] as List<dynamic>? ?? [];
        final items = rawList.map((j) => PhotoFeedItem.fromJson(j as Map<String, dynamic>)).toList();

        return PhotoFeedResult(
          photos: items,
          total: (data['total'] as num?)?.toInt() ?? items.length,
          page: (data['page'] as num?)?.toInt() ?? page,
          totalPages: (data['totalPages'] as num?)?.toInt() ?? 1,
          hasImmichConnected: data['hasImmichConnected'] == true,
          userEmail: data['userEmail'] as String?,
        );
      }
    } catch (_) {}

    // Fallback to local photos if offline
    final local = await getAllPhotos();
    final items = local
        .map((p) => PhotoFeedItem(
              id: p.id,
              gigId: p.gigId,
              venue: p.venue,
              gigDate: p.gigDate,
              fileName: p.fileName,
              originalName: p.originalName ?? p.fileName,
              fileSize: p.fileSize,
              mimeType: p.mimeType,
              uploadedBy: p.uploadedBy,
              uploadedAt: p.uploadedAt,
              tags: p.tags != null ? [p.tags!] : [],
            ))
        .toList();

    return PhotoFeedResult(
      photos: items,
      total: items.length,
      page: 1,
      totalPages: 1,
      hasImmichConnected: false,
    );
  }

  /// URL for streaming thumbnail on-demand with auth headers
  Future<String> getThumbnailUrl(String photoId) async {
    final serverUrl = await _storage.getServerUrl();
    return '$serverUrl/api/photos/asset/$photoId/thumbnail';
  }

  /// URL for streaming full-res original on-demand
  Future<String> getOriginalUrl(String photoId) async {
    final serverUrl = await _storage.getServerUrl();
    return '$serverUrl/api/photos/asset/$photoId/original';
  }

  /// Downloads full-res file ONLY on-demand to volatile OS temporary cache (zero permanent phone bloat)
  Future<File?> downloadToTempCache(String photoId, String fileName, {String? mimeType}) async {
    try {
      final serverUrl = await _storage.getServerUrl();
      final token = await _storage.getServerAuthToken();

      final res = await http.get(
        Uri.parse('$serverUrl/api/photos/asset/$photoId/original'),
        headers: {'Authorization': 'Bearer $token'},
      ).timeout(const Duration(seconds: 40));

      if (res.statusCode == 200) {
        final tempDir = await getTemporaryDirectory();
        final cacheDir = Directory('${tempDir.path}/moondyne_temp_photos');
        if (!await cacheDir.exists()) {
          await cacheDir.create(recursive: true);
        }

        final targetFile = File('${cacheDir.path}/$fileName');
        await targetFile.writeAsBytes(res.bodyBytes);
        return targetFile;
      }
    } catch (_) {}
    return null;
  }

  /// 1-tap share full resolution original to social media / Instagram / WhatsApp / TikTok
  Future<bool> shareToSocials(PhotoFeedItem photo) async {
    final tempFile = await downloadToTempCache(photo.id, photo.fileName, mimeType: photo.mimeType);
    if (tempFile != null && await tempFile.exists()) {
      final gigCaption = photo.venue != null ? 'Moondyne live at ${photo.venue}' : 'Moondyne live';
      await Share.shareXFiles(
        [XFile(tempFile.path, mimeType: photo.mimeType)],
        text: gigCaption,
      );
      return true;
    }
    return false;
  }

  /// Immich Account Login: authenticate with Immich username/password once
  Future<Map<String, dynamic>> loginToImmich({
    required String email,
    required String password,
    String? immichUrl,
  }) async {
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
          if (immichUrl != null && immichUrl.isNotEmpty) 'immichUrl': immichUrl.trim(),
        }),
      ).timeout(const Duration(seconds: 15));

      final data = jsonDecode(res.body) as Map<String, dynamic>;
      if (res.statusCode == 200) {
        onDataChanged?.call();
        return {'success': true, 'message': data['message'] ?? 'Connected to Immich', 'total': data['totalAssets']};
      } else {
        return {'success': false, 'error': data['error'] ?? 'Login failed'};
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
      final res = await http.post(
        Uri.parse('$serverUrl/api/photos/sync-immich'),
        headers: {'Authorization': 'Bearer $token'},
      ).timeout(const Duration(seconds: 12));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        return (data['totalAssets'] as num?)?.toInt() ?? 0;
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
          if (userEmail != null) 'userEmail': userEmail,
        }),
      ).timeout(const Duration(seconds: 8));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}
