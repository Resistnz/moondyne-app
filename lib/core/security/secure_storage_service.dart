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

  /// Gemini Model (defaults to gemini-2.0-flash)
  Future<String> getGeminiModel() async {
    final model = await _storage.read(key: AppConstants.keyGeminiModel);
    return (model != null && model.trim().isNotEmpty) ? model.trim() : AppConstants.defaultGeminiModel;
  }

  Future<void> setGeminiModel(String model) async {
    await _storage.write(key: AppConstants.keyGeminiModel, value: model.trim());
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

  /// Immich Photo Vault URL (default http://152.67.103.169:2283)
  Future<String> getImmichUrl() async {
    final url = await _storage.read(key: 'moondyne_immich_url');
    return url ?? 'http://152.67.103.169:2283';
  }

  Future<void> setImmichUrl(String url) async {
    await _storage.write(key: 'moondyne_immich_url', value: url.trim());
  }

  /// Immich API Key / Access Token
  Future<String?> getImmichToken() async {
    return await _storage.read(key: 'moondyne_immich_api_key');
  }

  Future<void> setImmichToken(String token) async {
    await _storage.write(key: 'moondyne_immich_api_key', value: token.trim());
  }

  /// Immich Connected User Email
  Future<String?> getImmichUserEmail() async {
    return await _storage.read(key: 'moondyne_immich_user_email');
  }

  Future<void> setImmichUserEmail(String email) async {
    await _storage.write(key: 'moondyne_immich_user_email', value: email.trim());
  }

  // --- Persistent Invoice & ATO Settings ---

  Future<String> getInvoiceBandName() async {
    final val = await _storage.read(key: 'moondyne_invoice_band_name');
    return (val != null && val.trim().isNotEmpty) ? val.trim() : 'Moondyne';
  }

  Future<void> setInvoiceBandName(String name) async {
    await _storage.write(key: 'moondyne_invoice_band_name', value: name.trim());
  }

  Future<String> getInvoiceBandAbn() async {
    final val = await _storage.read(key: 'moondyne_invoice_band_abn');
    return (val != null && val.trim().isNotEmpty) ? val.trim() : '54 812 940 312';
  }

  Future<void> setInvoiceBandAbn(String abn) async {
    await _storage.write(key: 'moondyne_invoice_band_abn', value: abn.trim());
  }

  Future<String> getInvoiceBankName() async {
    final val = await _storage.read(key: 'moondyne_invoice_bank_name');
    return (val != null && val.trim().isNotEmpty) ? val.trim() : 'Commonwealth Bank of Australia';
  }

  Future<void> setInvoiceBankName(String bank) async {
    await _storage.write(key: 'moondyne_invoice_bank_name', value: bank.trim());
  }

  Future<String> getInvoiceAccountName() async {
    final val = await _storage.read(key: 'moondyne_invoice_account_name');
    return (val != null && val.trim().isNotEmpty) ? val.trim() : 'Moondyne Band';
  }

  Future<void> setInvoiceAccountName(String acc) async {
    await _storage.write(key: 'moondyne_invoice_account_name', value: acc.trim());
  }

  Future<String> getInvoiceBsb() async {
    final val = await _storage.read(key: 'moondyne_invoice_bsb');
    return (val != null && val.trim().isNotEmpty) ? val.trim() : '066-123';
  }

  Future<void> setInvoiceBsb(String bsb) async {
    await _storage.write(key: 'moondyne_invoice_bsb', value: bsb.trim());
  }

  Future<String> getInvoiceAccountNumber() async {
    final val = await _storage.read(key: 'moondyne_invoice_acc_number');
    return (val != null && val.trim().isNotEmpty) ? val.trim() : '1289 4567';
  }

  Future<void> setInvoiceAccountNumber(String num) async {
    await _storage.write(key: 'moondyne_invoice_acc_number', value: num.trim());
  }

  Future<int> getInvoiceNextNumber() async {
    final val = await _storage.read(key: 'moondyne_invoice_next_num');
    if (val != null) {
      final parsed = int.tryParse(val);
      if (parsed != null) return parsed;
    }
    return 1001;
  }

  Future<void> setInvoiceNextNumber(int num) async {
    await _storage.write(key: 'moondyne_invoice_next_num', value: num.toString());
  }

  Future<int> incrementInvoiceNextNumber() async {
    final current = await getInvoiceNextNumber();
    final next = current + 1;
    await setInvoiceNextNumber(next);
    return next;
  }

  Future<String> getInvoicePrefix() async {
    final val = await _storage.read(key: 'moondyne_invoice_prefix');
    return (val != null && val.trim().isNotEmpty) ? val.trim() : 'MD-';
  }

  Future<void> setInvoicePrefix(String prefix) async {
    await _storage.write(key: 'moondyne_invoice_prefix', value: prefix.trim());
  }

  Future<String> getInvoicePaymentTerms() async {
    final val = await _storage.read(key: 'moondyne_invoice_terms');
    return (val != null && val.trim().isNotEmpty) ? val.trim() : 'Net 7 Days';
  }

  Future<void> setInvoicePaymentTerms(String terms) async {
    await _storage.write(key: 'moondyne_invoice_terms', value: terms.trim());
  }

  Future<String> getInvoiceEmail() async {
    final val = await _storage.read(key: 'moondyne_invoice_email');
    return (val != null && val.trim().isNotEmpty) ? val.trim() : 'booking@moondyne.band';
  }

  Future<void> setInvoiceEmail(String email) async {
    await _storage.write(key: 'moondyne_invoice_email', value: email.trim());
  }

  /// Optional Google Drive Folder ID for Band Photos
  Future<String?> getGoogleDriveFolderId() async {
    return await _storage.read(key: 'moondyne_gdrive_folder_id');
  }

  Future<void> setGoogleDriveFolderId(String? folderId) async {
    if (folderId == null || folderId.trim().isEmpty) {
      await _storage.delete(key: 'moondyne_gdrive_folder_id');
    } else {
      await _storage.write(key: 'moondyne_gdrive_folder_id', value: folderId.trim());
    }
  }

  // --- Dropbox demo detection ---

  /// Dropbox API access token (generated in Dropbox App Console).
  Future<String?> getDropboxToken() async {
    final val = await _storage.read(key: 'moondyne_dropbox_token');
    return (val != null && val.trim().isNotEmpty) ? val.trim() : null;
  }

  Future<void> setDropboxToken(String? token) async {
    if (token == null || token.trim().isEmpty) {
      await _storage.delete(key: 'moondyne_dropbox_token');
    } else {
      await _storage.write(key: 'moondyne_dropbox_token', value: token.trim());
    }
  }

  /// Comma-separated Dropbox folder paths to watch for demos.
  Future<List<String>> getDropboxFolders() async {
    final val = await _storage.read(key: 'moondyne_dropbox_folders');
    final raw = (val != null && val.trim().isNotEmpty) ? val.trim() : '/Demos';
    return raw
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .map((s) => s.startsWith('/') ? s : '/$s')
        .toList();
  }

  Future<void> setDropboxFolders(String folders) async {
    await _storage.write(key: 'moondyne_dropbox_folders', value: folders.trim());
  }

  /// Wipe all secure keys if needed
  Future<void> clearAll() async {
    await _storage.deleteAll();
  }
}
