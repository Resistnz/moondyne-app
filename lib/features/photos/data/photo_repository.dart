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
      for (final t in json['tags'] as List) {
        if (t is String && t.trim().isNotEmpty) {
          parsedTags.add(t.trim());
        } else if (t is Map) {
          final name = (t['name'] ?? t['value'] ?? t['tag'])?.toString().trim();
          if (name != null && name.isNotEmpty) parsedTags.add(name);
        }
      }
    } else if (json['tags'] is String) {
      try {
        final decoded = jsonDecode(json['tags']);
        if (decoded is List) {
          for (final t in decoded) {
            if (t is String && t.trim().isNotEmpty) {
              parsedTags.add(t.trim());
            } else if (t is Map) {
              final name = (t['name'] ?? t['value'])?.toString().trim();
              if (name != null && name.isNotEmpty) parsedTags.add(name);
            }
          }
        }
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

  /// Hardcoded canonical band members and their known Immich facial recognition aliases
  static const Map<String, List<String>> bandMemberAliases = {
    'toby': ['tobias', 'toby'],
    'tobias': ['tobias', 'toby'],
    'taya': ['taya'],
    'zeke': ['zeke'],
    'rhys': ['ryan', 'rhys'],
    'ryan': ['ryan', 'rhys'],
    'ewen': ['ewen'],
  };

  /// Known venue location tags from the band's Immich server
  static const List<String> knownVenueTags = [
    'Indi Bar',
    'Milk Bar',
    'Photoshoot',
    'Promo',
    'Sea Shepherd',
    'South Street',
    'SWA Party',
    'The Bird',
  ];

  // In-memory cache for Immich tags and asset-tag associations
  final Map<String, String> _assetIdToImmichTag = {};
  List<Map<String, dynamic>> _immichTagsList = [];
  DateTime? _lastTagSyncTime;

  // In-memory cache for Immich recognized people (facial recognition)
  List<Map<String, dynamic>> _immichPeopleList = [];
  DateTime? _lastPeopleSyncTime;

  PhotoRepository(this._db, this._storage, {this.googleDriveService, this.onDataChanged});

  /// Unified extractor for Immich search responses across v1.x and v2.x (SearchAssetResponseDto)
  static List<dynamic> extractImmichAssetList(dynamic data) {
    if (data == null) return [];
    if (data is List) return data;
    if (data is Map) {
      if (data['items'] is List) return data['items'] as List;
      if (data['assets'] is List) return data['assets'] as List;
      if (data['assets'] is Map && data['assets']['items'] is List) {
        return data['assets']['items'] as List;
      }
      if (data['results'] is List) return data['results'] as List;
    }
    return [];
  }

  /// Available venue tags configured in Immich
  List<String> get availableVenueTags {
    final list = _immichTagsList
        .map((t) => t['name']?.toString().trim())
        .whereType<String>()
        .where((name) =>
            name.isNotEmpty &&
            !name.startsWith('#gig:') &&
            !name.startsWith('#by:') &&
            !name.startsWith('#person:'))
        .toSet()
        .toList();

    for (final kt in knownVenueTags) {
      if (!list.contains(kt)) list.add(kt);
    }
    return list;
  }

  /// Resolves a query string to matching person ID(s) on Immich.
  /// Matches Toby <-> Tobias, Rhys <-> Ryan, Zeke, Taya, Ewen, or any named person in Immich.
  List<Map<String, dynamic>> findMatchingPeople(String query) {
    final qClean = query.toLowerCase().trim().replaceAll(RegExp(r"['’]s$"), '');
    if (qClean.isEmpty) return [];

    final targetAliases = bandMemberAliases[qClean] ?? [qClean];
    final matches = <Map<String, dynamic>>[];

    for (final person in _immichPeopleList) {
      final name = person['name']?.toString().trim();
      if (name == null || name.isEmpty) continue;
      final nameLower = name.toLowerCase();

      final isAliasMatch = targetAliases.any((alias) =>
          nameLower == alias ||
          nameLower.contains(alias) ||
          alias.contains(nameLower));

      if (isAliasMatch) {
        matches.add(person);
      }
    }
    return matches;
  }

  /// Resolves a query string to matching tag ID(s) on Immich.
  /// Matches "Indi Bar", "Milk Bar", "The Bird", "South Street", etc.
  List<Map<String, dynamic>> findMatchingTags(String query) {
    final qClean = query.toLowerCase().trim();
    if (qClean.isEmpty) return [];
    final qWithoutThe = qClean.startsWith('the ') ? qClean.substring(4) : qClean;

    final matches = <Map<String, dynamic>>[];

    for (final tag in _immichTagsList) {
      final name = tag['name']?.toString().trim();
      if (name == null || name.isEmpty) continue;
      final nameLower = name.toLowerCase();
      final tagWithoutThe = nameLower.startsWith('the ') ? nameLower.substring(4) : nameLower;

      final isMatch = nameLower == qClean ||
          nameLower == qWithoutThe ||
          tagWithoutThe == qClean ||
          tagWithoutThe == qWithoutThe ||
          nameLower.contains(qClean) ||
          qClean.contains(nameLower);

      if (isMatch) {
        matches.add(tag);
      }
    }
    return matches;
  }

  /// Indexes Immich recognized people (facial recognition)
  Future<void> _ensureImmichPeopleIndexed(
    String cleanBaseUrl,
    Map<String, String> immichHeaders,
  ) async {
    if (_lastPeopleSyncTime != null &&
        DateTime.now().difference(_lastPeopleSyncTime!).inMinutes < 5 &&
        _immichPeopleList.isNotEmpty) {
      return;
    }
    try {
      http.Response? res;
      try {
        res = await http.get(
          Uri.parse('$cleanBaseUrl/api/people?withHidden=true'),
          headers: immichHeaders,
        ).timeout(const Duration(seconds: 8));
      } catch (_) {}

      if (res == null || res.statusCode != 200) {
        try {
          res = await http.get(
            Uri.parse('$cleanBaseUrl/api/people'),
            headers: immichHeaders,
          ).timeout(const Duration(seconds: 8));
        } catch (_) {}
      }

      if (res != null && res.statusCode == 200) {
        final data = jsonDecode(res.body);
        List<dynamic> list = [];
        if (data is Map && data['people'] is List) {
          list = data['people'] as List<dynamic>;
        } else if (data is List) {
          list = data;
        }
        _immichPeopleList = list.whereType<Map<String, dynamic>>().toList();
        _lastPeopleSyncTime = DateTime.now();
      }
    } catch (_) {}
  }

  /// Indexes Immich venue tags and maps each asset ID to its assigned Immich location tag
  Future<void> _ensureImmichTagsIndexed(
    String cleanBaseUrl,
    Map<String, String> immichHeaders,
  ) async {
    if (_lastTagSyncTime != null &&
        DateTime.now().difference(_lastTagSyncTime!).inMinutes < 5 &&
        _immichTagsList.isNotEmpty) {
      return;
    }
    try {
      final tagsUri = Uri.parse('$cleanBaseUrl/api/tags');
      final tagsRes = await http.get(tagsUri, headers: immichHeaders).timeout(const Duration(seconds: 8));
      if (tagsRes.statusCode == 200) {
        final data = jsonDecode(tagsRes.body);
        final list = (data is List) ? data : (data is Map && data['tags'] is List ? data['tags'] as List : []);
        _immichTagsList = list.whereType<Map<String, dynamic>>().toList();
        _lastTagSyncTime = DateTime.now();

        // Index assets for each tag so every tagged photo gets its venue tag
        for (final tag in _immichTagsList) {
          final tagId = tag['id']?.toString();
          final tagName = tag['name']?.toString().trim();
          if (tagId != null && tagId.isNotEmpty && tagName != null && tagName.isNotEmpty) {
            try {
              final tagSearchRes = await http.post(
                Uri.parse('$cleanBaseUrl/api/search/metadata'),
                headers: immichHeaders,
                body: jsonEncode({
                  'tagIds': [tagId],
                  'size': 1000,
                  'withExif': true,
                }),
              ).timeout(const Duration(seconds: 8));

              if (tagSearchRes.statusCode == 200) {
                final tagData = jsonDecode(tagSearchRes.body);
                final tagAssets = extractImmichAssetList(tagData);
                for (final a in tagAssets) {
                  if (a is Map) {
                    final aId = a['id']?.toString() ?? '';
                    if (aId.isNotEmpty) {
                      _assetIdToImmichTag[aId] = tagName;
                    }
                  }
                }
              }
            } catch (_) {}
          }
        }
      }
    } catch (_) {}
  }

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
    final explicitSearchMatchIds = <String>{};
    final isSearching = search != null && search.trim().isNotEmpty;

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
          if (isSearching) {
            explicitSearchMatchIds.add(item.id);
          }
        }
      }
    } catch (_) {}

    // 2. Direct Immich connection if user configured Immich credentials
    final immichToken = await _storage.getImmichToken();
    final immichUrl = await _storage.getImmichUrl();
    final immichEmail = await _storage.getImmichUserEmail();

    if (immichToken != null && immichToken.isNotEmpty && immichUrl.isNotEmpty) {
      try {
        final cleanBaseUrl = immichUrl.replaceAll(RegExp(r'/+$'), '');
        final immichHeaders = {
          'x-api-key': immichToken,
          'Authorization': 'Bearer $immichToken',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        };

        // Ensure Immich venue tags and recognized people are indexed
        await _ensureImmichTagsIndexed(cleanBaseUrl, immichHeaders);
        await _ensureImmichPeopleIndexed(cleanBaseUrl, immichHeaders);

        // A. If searching, actively route query based on type: Person -> Tag -> CLIP Object
        if (isSearching) {
          final qTrimmed = search.trim();
          final qLower = qTrimmed.toLowerCase();
          final qPersonKey = qLower.replaceAll(RegExp(r"['’]s$"), '');

          final matchedPeople = findMatchingPeople(qPersonKey);
          final matchedTags = findMatchingTags(qLower);

          final isPersonSearch = matchedPeople.isNotEmpty || bandMemberAliases.containsKey(qPersonKey);
          final isTagSearch = matchedTags.isNotEmpty || knownVenueTags.any((t) => t.toLowerCase() == qLower);

          if (isPersonSearch) {
            // 1. Direct Facial Recognition search for recognized band members & people
            for (final p in matchedPeople) {
              final personId = p['id']?.toString();
              final personName = p['name']?.toString().trim() ?? qTrimmed;
              final personLower = personName.toLowerCase();
              final aliases = bandMemberAliases[personLower] ?? [personLower];

              if (personId != null && personId.isNotEmpty) {
                try {
                  final pSearchRes = await http.post(
                    Uri.parse('$cleanBaseUrl/api/search/metadata'),
                    headers: immichHeaders,
                    body: jsonEncode({
                      'personIds': [personId],
                      'size': 1000,
                      'withExif': true,
                    }),
                  ).timeout(const Duration(seconds: 10));

                  if (pSearchRes.statusCode == 200) {
                    final psData = jsonDecode(pSearchRes.body);
                    final pItems = extractImmichAssetList(psData);
                    for (final item in pItems) {
                      if (item is Map<String, dynamic>) {
                        final id = item['id'] as String? ?? '';
                        if (id.isNotEmpty) {
                          explicitSearchMatchIds.add(id);
                          final cleanId = id.startsWith('immich_') ? id.replaceFirst('immich_', '') : id;
                          final knownVenue = _assetIdToImmichTag[cleanId] ?? _assetIdToImmichTag[id];
                          mergedMap[id] = _mapImmichAssetToFeedItem(
                            item,
                            cleanBaseUrl,
                            immichEmail,
                            knownVenue: knownVenue,
                            extraTags: [
                              personName,
                              personLower,
                              ...aliases,
                              ...aliases.map((a) => '#$a'),
                              ...aliases.map((a) => '#person:$a'),
                            ],
                          );
                        }
                      }
                    }
                  }
                } catch (_) {}
              }
            }
          } else if (isTagSearch) {
            // 2. Direct Tag / Location search for recognized venue tags
            for (final t in matchedTags) {
              final tagId = t['id']?.toString();
              final tagName = t['name']?.toString().trim() ?? qTrimmed;
              final tagLower = tagName.toLowerCase();

              if (tagId != null && tagId.isNotEmpty) {
                try {
                  final tagSearchRes = await http.post(
                    Uri.parse('$cleanBaseUrl/api/search/metadata'),
                    headers: immichHeaders,
                    body: jsonEncode({
                      'tagIds': [tagId],
                      'size': 1000,
                      'withExif': true,
                    }),
                  ).timeout(const Duration(seconds: 10));

                  if (tagSearchRes.statusCode == 200) {
                    final tsData = jsonDecode(tagSearchRes.body);
                    final tagItems = extractImmichAssetList(tsData);
                    for (final item in tagItems) {
                      if (item is Map<String, dynamic>) {
                        final id = item['id'] as String? ?? '';
                        if (id.isNotEmpty) {
                          explicitSearchMatchIds.add(id);
                          _assetIdToImmichTag[id] = tagName;
                          mergedMap[id] = _mapImmichAssetToFeedItem(
                            item,
                            cleanBaseUrl,
                            immichEmail,
                            knownVenue: tagName,
                            extraTags: [tagName, tagLower, '#$tagLower'],
                          );
                        }
                      }
                    }
                  }
                } catch (_) {}
              }
            }
          } else {
            // 3. Object / Visual Concept search via CLIP Machine Learning AI (e.g. "drums", "guitar", "crowd", "stage")
            try {
              final smartUri = Uri.parse('$cleanBaseUrl/api/search/smart');
              final smartRes = await http.post(
                smartUri,
                headers: immichHeaders,
                body: jsonEncode({
                  'query': qTrimmed,
                  'size': 500,
                  'withExif': true,
                }),
              ).timeout(const Duration(seconds: 10));

              if (smartRes.statusCode == 200) {
                final smartData = jsonDecode(smartRes.body);
                List<dynamic> smartItems = extractImmichAssetList(smartData);

                // If few or no results, check alternate singular/plural form
                if (smartItems.isEmpty) {
                  String? altQuery;
                  if (qTrimmed.length > 3 && qTrimmed.endsWith('s')) {
                    altQuery = qTrimmed.substring(0, qTrimmed.length - 1);
                  } else if (!qTrimmed.endsWith('s')) {
                    altQuery = '${qTrimmed}s';
                  }
                  if (altQuery != null) {
                    try {
                      final altRes = await http.post(
                        smartUri,
                        headers: immichHeaders,
                        body: jsonEncode({
                          'query': altQuery,
                          'size': 500,
                          'withExif': true,
                        }),
                      ).timeout(const Duration(seconds: 8));
                      if (altRes.statusCode == 200) {
                        final altData = jsonDecode(altRes.body);
                        smartItems = extractImmichAssetList(altData);
                      }
                    } catch (_) {}
                  }
                }

                for (final item in smartItems) {
                  if (item is Map<String, dynamic>) {
                    final id = item['id'] as String? ?? '';
                    if (id.isNotEmpty) {
                      explicitSearchMatchIds.add(id);
                      final cleanId = id.startsWith('immich_') ? id.replaceFirst('immich_', '') : id;
                      final knownVenue = _assetIdToImmichTag[cleanId] ?? _assetIdToImmichTag[id];
                      mergedMap[id] = _mapImmichAssetToFeedItem(
                        item,
                        cleanBaseUrl,
                        immichEmail,
                        knownVenue: knownVenue,
                        extraTags: [qTrimmed, qLower, 'smart:$qLower'],
                      );
                    }
                  }
                }
              }
            } catch (_) {}

            // 4. Immich Text & Metadata Search (originalFileName)
            try {
              final metaSearchRes = await http.post(
                Uri.parse('$cleanBaseUrl/api/search/metadata'),
                headers: immichHeaders,
                body: jsonEncode({
                  'originalFileName': qTrimmed,
                  'size': 500,
                  'withExif': true,
                }),
              ).timeout(const Duration(seconds: 8));

              if (metaSearchRes.statusCode == 200) {
                final mData = jsonDecode(metaSearchRes.body);
                final mItems = extractImmichAssetList(mData);
                for (final item in mItems) {
                  if (item is Map<String, dynamic>) {
                    final id = item['id'] as String? ?? '';
                    if (id.isNotEmpty) {
                      explicitSearchMatchIds.add(id);
                      final cleanId = id.startsWith('immich_') ? id.replaceFirst('immich_', '') : id;
                      final knownVenue = _assetIdToImmichTag[cleanId] ?? _assetIdToImmichTag[id];
                      mergedMap[id] = _mapImmichAssetToFeedItem(
                        item,
                        cleanBaseUrl,
                        immichEmail,
                        knownVenue: knownVenue,
                        extraTags: [qTrimmed, qLower],
                      );
                    }
                  }
                }
              }
            } catch (_) {}
          }
        }

        // B. Fetch general library photos with complete pagination loop ONLY when not searching
        if (!isSearching && mergedMap.isEmpty) {
          final searchUri = Uri.parse('$cleanBaseUrl/api/search/metadata');
          int pageNum = 1;
          bool hasMore = true;

          while (hasMore && pageNum <= 10) {
            try {
              final res = await http.post(
                searchUri,
                headers: immichHeaders,
                body: jsonEncode({
                  'size': 1000,
                  'page': pageNum,
                  'order': 'desc',
                  'withExif': true,
                  if (type != null && type.isNotEmpty) 'type': type,
                }),
              ).timeout(const Duration(seconds: 12));

              if (res.statusCode == 200) {
                final data = jsonDecode(res.body);
                final itemsJson = extractImmichAssetList(data);

                for (final item in itemsJson) {
                  if (item is Map<String, dynamic>) {
                    final id = item['id'] as String? ?? '';
                    if (id.isNotEmpty) {
                      final cleanId = id.startsWith('immich_') ? id.replaceFirst('immich_', '') : id;
                      final knownVenue = _assetIdToImmichTag[cleanId] ?? _assetIdToImmichTag[id];
                      mergedMap[id] = _mapImmichAssetToFeedItem(
                        item,
                        cleanBaseUrl,
                        immichEmail,
                        knownVenue: knownVenue,
                      );
                    }
                  }
                }

                if (itemsJson.length < 1000) {
                  hasMore = false;
                } else {
                  pageNum++;
                }
              } else {
                hasMore = false;
              }
            } catch (_) {
              hasMore = false;
            }
          }
        }
      } catch (_) {}
    }

    // 3. Google Drive fallback if Immich returned no photos or is unreachable
    if (!isSearching && mergedMap.isEmpty && googleDriveService != null) {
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
      final tClean = tag.toLowerCase().replaceAll(RegExp(r'^#'), '');
      list = list.where((p) => p.tags.any((t) {
        final ptClean = t.toLowerCase().replaceAll(RegExp(r'^#'), '');
        return ptClean == tClean;
      })).toList();
    }
    if (search != null && search.isNotEmpty) {
      final q = search.toLowerCase().trim();
      final qPersonKey = q.replaceAll(RegExp(r"['’]s$"), '');
      final isPersonQuery = bandMemberAliases.containsKey(qPersonKey);
      final targetAliases = bandMemberAliases[qPersonKey] ?? [q];
      final words = q.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();

      list = list.where((p) {
        // Direct hit from Immich search engines (smart CLIP search, person search, tag search)
        if (explicitSearchMatchIds.contains(p.id)) {
          return true;
        }

        // If searching a known person, check if any alias is present in their tags
        if (isPersonQuery) {
          if (p.tags.any((t) {
            final tClean = t.toLowerCase().replaceAll(RegExp(r'^#'), '').replaceAll(RegExp(r'^person:'), '');
            return targetAliases.contains(tClean);
          })) {
            return true;
          }
        }

        final corpusParts = <String>[
          if (p.venue != null) p.venue!,
          p.fileName,
          p.originalName,
          p.uploadedBy,
          ...p.tags,
        ];
        final corpus = corpusParts.join(' ').toLowerCase();

        // 1. Full phrase match (e.g. "south street" in "south street alehouse")
        if (corpus.contains(q)) return true;

        // 2. All query words match anywhere in the corpus
        if (words.length > 1 && words.every((w) => corpus.contains(w))) return true;

        // 3. Tag exact or prefix match (Tag contains query, NEVER arbitrary small tag inside query!)
        if (p.tags.any((t) {
          final tClean = t.toLowerCase().replaceAll(RegExp(r'^#'), '');
          return tClean == q || tClean.contains(q);
        })) {
          return true;
        }

        return false;
      }).toList();
    }

    // Preserve CLIP similarity relevance ranking for direct AI/People matches, sort by date for general
    if (isSearching && explicitSearchMatchIds.isNotEmpty) {
      final matchOrderMap = <String, int>{};
      int rank = 0;
      for (final id in explicitSearchMatchIds) {
        matchOrderMap[id] = rank++;
      }
      list.sort((a, b) {
        final rankA = matchOrderMap[a.id] ?? 99999;
        final rankB = matchOrderMap[b.id] ?? 99999;
        if (rankA != rankB) return rankA.compareTo(rankB);
        return b.uploadedAt.compareTo(a.uploadedAt);
      });
    } else {
      list.sort((a, b) => b.uploadedAt.compareTo(a.uploadedAt));
    }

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

  /// Maps raw Immich asset JSON into PhotoFeedItem with rich tags, people, and locations
  static PhotoFeedItem _mapImmichAssetToFeedItem(
    Map<String, dynamic> m,
    String immichUrl,
    String? immichEmail, {
    String? knownVenue,
    List<String>? extraTags,
  }) {
    final id = m['id'] as String? ?? '';
    final assetType = m['type'] as String? ?? 'IMAGE';
    final fileName = m['originalFileName'] as String? ?? 'media_$id.jpg';
    final size = (m['originalFileSize'] as num?)?.toInt() ??
        (m['exifInfo'] is Map ? (m['exifInfo']['fileSizeInByte'] as num?)?.toInt() ?? 0 : 0);
    final createdAt = DateTime.tryParse(m['fileCreatedAt'] as String? ?? '') ??
        DateTime.tryParse(m['createdAt'] as String? ?? '') ??
        DateTime.now();
    final duration = m['duration'] as String?;

    final meta = extractImmichMetadata(
      m,
      defaultUploader: immichEmail ?? 'Immich Vault',
      knownVenue: knownVenue,
    );
    final tags = (meta['tags'] as List<String>?) ?? [];
    if (extraTags != null && extraTags.isNotEmpty) {
      for (final et in extraTags) {
        final trimmed = et.trim();
        if (trimmed.isNotEmpty && !tags.contains(trimmed)) {
          tags.add(trimmed);
        }
      }
    }
    final venue = meta['venue'] as String?;
    final gigId = meta['gigId'] as String?;
    final uploadedBy = meta['uploadedBy'] as String? ?? (immichEmail ?? 'Immich Vault');

    final cleanId = id.startsWith('immich_') ? id.replaceFirst('immich_', '') : id;

    return PhotoFeedItem(
      id: id,
      gigId: gigId,
      venue: venue,
      fileName: fileName,
      originalName: fileName,
      fileSize: size,
      mimeType: assetType == 'VIDEO' ? 'video/mp4' : 'image/jpeg',
      type: assetType,
      duration: duration,
      uploadedBy: uploadedBy,
      uploadedAt: createdAt,
      tags: tags,
      thumbnailUrl: '$immichUrl/api/assets/$cleanId/thumbnail?size=thumbnail',
      previewUrl: '$immichUrl/api/assets/$cleanId/thumbnail?size=preview',
      downloadUrl: '$immichUrl/api/assets/$cleanId/original',
      source: 'immich',
    );
  }

  /// Robust Immich metadata extractor: tags, recognized people, CLIP AI tags, albums, and folder paths
  static Map<String, dynamic> extractImmichMetadata(
    Map<String, dynamic> m, {
    String? defaultUploader,
    String? knownVenue,
  }) {
    final tags = <String>{};
    String? venue = knownVenue;
    String? gigId;
    String uploader = defaultUploader ?? 'Band Member';

    // 1. Tags array (handles Tag objects, string[], and sidecar tags)
    if (m['tags'] is List) {
      for (final t in m['tags'] as List) {
        String? tagText;
        if (t is String && t.trim().isNotEmpty) {
          tagText = t.trim();
        } else if (t is Map) {
          tagText = (t['name'] ?? t['value'] ?? t['tag'])?.toString().trim();
        }
        if (tagText != null && tagText.isNotEmpty) {
          tags.add(tagText);
          tags.add(tagText.toLowerCase());
          if (!tagText.startsWith('#')) tags.add('#$tagText');
          if (tagText.startsWith('#venue:')) {
            venue ??= tagText.substring(7).trim().replaceAll('_', ' ');
          } else if (!tagText.startsWith('#gig:') &&
              !tagText.startsWith('#by:') &&
              !tagText.startsWith('#person:') &&
              !tagText.startsWith('#smart:') &&
              !tagText.startsWith('#folder:')) {
            // Immich assigned tags are the venue tags!
            venue ??= tagText;
          }
        }
      }
    }

    if (venue != null && venue.isNotEmpty) {
      final vClean = venue.trim();
      final vLower = vClean.toLowerCase();
      tags.add(vClean);
      tags.add(vLower);
      tags.add('#$vLower');
      tags.add('#venue:$vLower');
    }

    // 2. People / Facial Recognition (e.g. Toby/Tobias, Zeke, Taya, Rhys/Ryan, Ewen)
    if (m['people'] is List) {
      for (final p in m['people'] as List) {
        if (p is Map && p['name'] != null) {
          final pName = p['name'].toString().trim();
          if (pName.isNotEmpty) {
            final pLower = pName.toLowerCase();
            tags.add(pName);
            tags.add(pLower);
            tags.add('#$pLower');
            tags.add('#person:$pLower');

            // Add all canonical aliases (e.g. Toby <-> Tobias, Rhys <-> Ryan)
            final aliases = bandMemberAliases[pLower];
            if (aliases != null) {
              for (final alias in aliases) {
                tags.add(alias);
                tags.add('#$alias');
                tags.add('#person:$alias');
              }
            }
          }
        }
      }
    }

    // 3. Smart Info (CLIP AI visual items e.g. "drum", "guitar", "stage", "crowd", "microphone")
    if (m['smartInfo'] is Map) {
      final s = m['smartInfo'] as Map<String, dynamic>;
      if (s['tags'] is List) {
        for (final st in s['tags'] as List) {
          if (st is String && st.trim().isNotEmpty) {
            tags.add(st.trim().toLowerCase());
          }
        }
      }
      if (s['objects'] is List) {
        for (final obj in s['objects'] as List) {
          if (obj is String && obj.trim().isNotEmpty) {
            tags.add(obj.trim().toLowerCase());
          }
        }
      }
    }

    // 4. Albums / Collections
    if (m['albums'] is List) {
      for (final a in m['albums'] as List) {
        if (a is Map) {
          final aName = (a['albumName'] ?? a['title'] ?? a['name'])?.toString().trim();
          if (aName != null && aName.isNotEmpty) {
            tags.add(aName);
            tags.add(aName.toLowerCase());
            tags.add('#album:${aName.toLowerCase()}');
          }
        }
      }
    }

    // 5. Parent Folder Path - do NOT use Google Drive parent folder as venue label
    final origPath = (m['originalPath'] ?? m['path'])?.toString();
    if (origPath != null && origPath.isNotEmpty) {
      final parts = origPath.split(RegExp(r'[/\\]')).where((s) => s.trim().isNotEmpty).toList();
      if (parts.length > 1) {
        String candidateDir = parts[parts.length - 2].trim();
        final isDateFolder = RegExp(r'^\d{4}[-_/.]\d{2}[-_/.]\d{2}').hasMatch(candidateDir) ||
            RegExp(r'^\d{8}$').hasMatch(candidateDir);
        if (isDateFolder && parts.length > 2) {
          candidateDir = parts[parts.length - 3].trim();
        }

        final parentDirLower = candidateDir.toLowerCase();
        if (candidateDir.length > 2 &&
            !['photos', 'images', 'uploads', 'drive', 'google drive', 'dcim', 'camera'].contains(parentDirLower)) {
          tags.add('#folder:$parentDirLower');
        }
      }
    }

    // 6. EXIF Metadata (Description hashtags)
    if (m['exifInfo'] is Map) {
      final exif = m['exifInfo'] as Map<String, dynamic>;
      final desc = (exif['description'] ?? m['description'])?.toString().trim() ?? '';

      if (desc.isNotEmpty) {
        final matches = RegExp(r'#[\w-]+').allMatches(desc);
        for (final match in matches) {
          final tagText = match.group(0)!;
          tags.add(tagText.toLowerCase());
          tags.add(tagText.substring(1).toLowerCase());
        }
      }
    }

    // 7. Parse Gig ID, Venue, and Uploader from tags
    for (final t in tags) {
      if (t.startsWith('#gig:') && gigId == null) {
        gigId = t.substring(5).trim();
      } else if (t.startsWith('#venue:') && venue == null) {
        venue = t.substring(7).trim().replaceAll('_', ' ');
      } else if (t.startsWith('#by:')) {
        uploader = t.substring(4).trim();
      }
    }

    return {
      'tags': tags.toList(),
      'venue': venue,
      'gigId': gigId,
      'uploadedBy': uploader,
    };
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
    final cleanId = photoId.startsWith('immich_') ? photoId.replaceFirst('immich_', '') : photoId;
    if (photoId.startsWith('gdrive_')) {
      final actualId = photoId.replaceFirst('gdrive_', '');
      return 'https://drive.google.com/thumbnail?id=$actualId&sz=w400';
    }
    final immichToken = await _storage.getImmichToken();
    final immichUrl = await _storage.getImmichUrl();
    if (immichToken != null && immichToken.isNotEmpty) {
      return '$immichUrl/api/assets/$cleanId/thumbnail?size=thumbnail';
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
    final cleanId = photoId.startsWith('immich_') ? photoId.replaceFirst('immich_', '') : photoId;
    if (photoId.startsWith('gdrive_')) {
      final actualId = photoId.replaceFirst('gdrive_', '');
      return 'https://drive.google.com/thumbnail?id=$actualId&sz=w1600';
    }
    final immichToken = await _storage.getImmichToken();
    final immichUrl = await _storage.getImmichUrl();
    if (immichToken != null && immichToken.isNotEmpty) {
      return '$immichUrl/api/assets/$cleanId/thumbnail?size=preview';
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
    final cleanId = photoId.startsWith('immich_') ? photoId.replaceFirst('immich_', '') : photoId;
    if (photoId.startsWith('gdrive_')) {
      final actualId = photoId.replaceFirst('gdrive_', '');
      return 'https://drive.google.com/uc?export=download&id=$actualId';
    }
    final immichToken = await _storage.getImmichToken();
    final immichUrl = await _storage.getImmichUrl();
    if (immichToken != null && immichToken.isNotEmpty) {
      return '$immichUrl/api/assets/$cleanId/original';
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
        final cleanBaseUrl = immichUrl.replaceAll(RegExp(r'/+$'), '');
        final immichHeaders = {
          'x-api-key': immichToken,
          'Authorization': 'Bearer $immichToken',
          'Content-Type': 'application/json',
        };
        _lastTagSyncTime = null;
        await _ensureImmichTagsIndexed(cleanBaseUrl, immichHeaders);

        final res = await http.post(
          Uri.parse('$cleanBaseUrl/api/search/metadata'),
          headers: immichHeaders,
          body: jsonEncode({
            'size': 1000,
            'order': 'desc',
            'withExif': true,
          }),
        ).timeout(const Duration(seconds: 10));

        if (res.statusCode == 200) {
          final data = jsonDecode(res.body);
          final items = extractImmichAssetList(data);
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
