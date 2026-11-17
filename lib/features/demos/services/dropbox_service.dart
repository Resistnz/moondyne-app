import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/security/secure_storage_service.dart';

/// A file entry returned by the Dropbox listing API.
class DropboxFile {
  final String pathLower;
  final String name;
  final String rev;
  final int size;

  const DropboxFile({
    required this.pathLower,
    required this.name,
    required this.rev,
    required this.size,
  });
}

/// Thrown when the stored Dropbox token is missing/expired/invalid.
class DropboxAuthException implements Exception {
  final String message;
  DropboxAuthException([this.message = 'Dropbox token invalid or expired']);

  @override
  String toString() => message;
}

/// Minimal Dropbox API v2 client: lists watched folders recursively and
/// resolves short-lived playback links. Auth is a user-generated access token
/// stored in the device keystore (same pattern as Gemini / Immich keys).
class DropboxService {
  final SecureStorageService _storage;

  DropboxService(this._storage);

  static const String _apiBase = 'https://api.dropboxapi.com/2';

  static const Set<String> _audioExtensions = {
    'mp3', 'wav', 'm4a', 'aac', 'ogg', 'oga', 'flac', 'opus', 'wma', 'aif', 'aiff',
    'mp4', 'mov', 'webm', 'm4b',
  };

  static const Set<String> _chartExtensions = {
    'pdf', 'png', 'jpg', 'jpeg', 'webp', 'gif', 'txt', 'md', 'doc', 'docx',
  };

  static String _extension(String name) {
    final dot = name.lastIndexOf('.');
    return dot == -1 ? '' : name.substring(dot + 1).toLowerCase();
  }

  /// Whether a file is worth turning into a demo card.
  static bool isDemoFile(String name) {
    final ext = _extension(name);
    return _audioExtensions.contains(ext) || _chartExtensions.contains(ext);
  }

  /// 'audio' (playable recording) or 'chart' (document / image).
  static String fileTypeFor(String name) {
    return _chartExtensions.contains(_extension(name)) ? 'chart' : 'audio';
  }

  /// Best-effort kind guess from file/folder naming conventions.
  static String guessKind(String name, String pathLower) {
    if (fileTypeFor(name) == 'chart') return 'chart';
    final haystack = '$pathLower/$name'.toLowerCase();
    if (haystack.contains('live')) return 'live';
    if (haystack.contains('riff') || haystack.contains('idea') || haystack.contains('sketch') || haystack.contains('fragment')) {
      return 'idea';
    }
    if (haystack.contains('full') || haystack.contains('final') || haystack.contains('master')) return 'full';
    return 'rough';
  }

  /// Human-friendly card title from a file name.
  static String cleanTitle(String name) {
    final dot = name.lastIndexOf('.');
    final base = dot == -1 ? name : name.substring(0, dot);
    return base
        .replaceAll(RegExp(r'[_\-]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  Future<bool> get isConfigured async => (await _storage.getDropboxToken()) != null;

  /// Lists every demo-worthy file under the watched folders.
  /// Returns an empty list when no token is configured.
  Future<List<DropboxFile>> scanWatchedFolders() async {
    final token = await _storage.getDropboxToken();
    if (token == null) return [];
    final folders = await _storage.getDropboxFolders();

    final byPath = <String, DropboxFile>{};
    for (final folder in folders) {
      try {
        for (final file in await _listFolderRecursive(token, folder)) {
          if (isDemoFile(file.name)) {
            byPath[file.pathLower] = file;
          }
        }
      } on DropboxAuthException {
        rethrow;
      } catch (_) {
        // A single missing/unreadable folder shouldn't kill the whole scan.
      }
    }
    return byPath.values.toList();
  }

  Future<List<DropboxFile>> _listFolderRecursive(String token, String path) async {
    final files = <DropboxFile>[];
    var data = await _post(token, '/files/list_folder', {
      'path': path,
      'recursive': true,
      'limit': 2000,
    });

    while (true) {
      final entries = (data['entries'] as List?) ?? [];
      for (final e in entries) {
        if (e is Map && e['.tag'] == 'file') {
          files.add(DropboxFile(
            pathLower: (e['path_lower'] ?? e['path_display'] ?? '') as String,
            name: (e['name'] ?? '') as String,
            rev: (e['rev'] ?? '') as String,
            size: (e['size'] ?? 0) as int,
          ));
        }
      }
      if (data['has_more'] != true) break;
      final cursor = data['cursor'] as String?;
      if (cursor == null || cursor.isEmpty) break;
      data = await _post(token, '/files/list_folder/continue', {'cursor': cursor});
    }
    return files;
  }

  /// Short-lived (4h) direct link — opened in the system player / browser.
  Future<String> temporaryLink(String pathLower) async {
    final token = await _storage.getDropboxToken();
    if (token == null) throw DropboxAuthException('Dropbox not connected');
    final data = await _post(token, '/files/get_temporary_link', {'path': pathLower});
    final link = data['link'] as String?;
    if (link == null || link.isEmpty) throw Exception('Dropbox returned no link');
    return link;
  }

  /// Lightweight credential check for the Settings "Test" button.
  Future<String> currentAccountName() async {
    final token = await _storage.getDropboxToken();
    if (token == null) throw DropboxAuthException('Dropbox not connected');
    final data = await _post(token, '/users/get_current_account', null);
    final name = data['name'] as Map?;
    return (name?['display_name'] ?? 'Dropbox account') as String;
  }

  Future<Map<String, dynamic>> _post(String token, String endpoint, Map<String, dynamic>? body) async {
    final res = await http
        .post(
          Uri.parse('$_apiBase$endpoint'),
          headers: {
            'Authorization': 'Bearer $token',
            if (body != null) 'Content-Type': 'application/json',
          },
          body: body == null ? null : jsonEncode(body),
        )
        .timeout(const Duration(seconds: 20));

    if (res.statusCode == 401 || res.statusCode == 403) {
      throw DropboxAuthException();
    }
    if (res.statusCode != 200) {
      String summary = 'Dropbox error ${res.statusCode}';
      try {
        final decoded = jsonDecode(res.body);
        if (decoded is Map && decoded['error_summary'] != null) {
          summary = decoded['error_summary'].toString();
        }
      } catch (_) {}
      throw Exception(summary);
    }
    final decoded = jsonDecode(res.body);
    return decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
  }
}
