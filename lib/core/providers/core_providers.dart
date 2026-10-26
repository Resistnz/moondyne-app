import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/app_database.dart';
import '../notifications/notification_service.dart';
import '../security/secure_storage_service.dart';

// Secure Storage Provider
final secureStorageProvider = Provider<SecureStorageService>((ref) {
  return SecureStorageService();
});

// Notifications Service Provider
final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

// Database Provider (Encrypted Drift + SQLCipher)
final databaseProvider = FutureProvider<AppDatabase>((ref) async {
  final storage = ref.watch(secureStorageProvider);
  final encryptionKey = await storage.getOrCreateDatabaseKey();
  final db = AppDatabase.openEncrypted(encryptionKey);
  
  ref.onDispose(() {
    db.close();
  });
  
  return db;
});
