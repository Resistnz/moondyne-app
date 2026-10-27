import 'dart:convert';
import 'dart:math';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/app_constants.dart';

class SecureStorageService {
  final FlutterSecureStorage _storage;

  SecureStorageService({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(),
              iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
            );

  /// Retrieves or generates a robust 256-bit encryption key for SQLCipher
  Future<String> getOrCreateDatabaseKey() async {
    String? key = await _storage.read(key: AppConstants.keyDbEncryptionPass);
    if (key == null || key.isEmpty) {
      final random = Random.secure();
      final values = List<int>.generate(32, (i) => random.nextInt(256));
      key = base64UrlEncode(values);
      await _storage.write(key: AppConstants.keyDbEncryptionPass, value: key);
    }
    return key;
  }

  /// Gemini API Key
  Future<String?> getGeminiApiKey() async {
    return await _storage.read(key: AppConstants.keyGeminiApiKey);
  }

  Future<void> setGeminiApiKey(String apiKey) async {
    await _storage.write(key: AppConstants.keyGeminiApiKey, value: apiKey.trim());
  }

  /// Sync Server URL
  Future<String> getServerUrl() async {
    final url = await _storage.read(key: AppConstants.keyServerUrl);
    return url ?? AppConstants.defaultServerUrl;
  }

  Future<void> setServerUrl(String url) async {
    await _storage.write(key: AppConstants.keyServerUrl, value: url.trim());
  }

  /// Sync Server Auth Token / Band Password
  Future<String> getServerAuthToken() async {
    final token = await _storage.read(key: AppConstants.keyServerAuthToken);
    return token ?? AppConstants.defaultBandPassword;
  }

  Future<String> getServerToken() => getServerAuthToken();

  Future<void> setServerAuthToken(String token) async {
    await _storage.write(key: AppConstants.keyServerAuthToken, value: token.trim());
  }

  /// Active Band Member ID
  Future<String?> getActiveMemberId() async {
    return await _storage.read(key: AppConstants.keyActiveMemberId);
  }

  Future<void> setActiveMemberId(String memberId) async {
    await _storage.write(key: AppConstants.keyActiveMemberId, value: memberId);
  }

  /// Persistent Last Sync Time
  Future<DateTime?> getLastSyncTime() async {
    final str = await _storage.read(key: AppConstants.keyLastSyncTime);
    if (str == null) return null;
    return DateTime.tryParse(str);
  }

  Future<void> setLastSyncTime(DateTime time) async {
    await _storage.write(key: AppConstants.keyLastSyncTime, value: time.toIso8601String());
  }

  /// Wipe all secure keys if needed
  Future<void> clearAll() async {
    await _storage.deleteAll();
  }
}
