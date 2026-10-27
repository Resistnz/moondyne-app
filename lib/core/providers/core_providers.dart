import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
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

// Centralized Google Sign-In Provider (Gmail, Google Calendar, Google Drive Photo Vault)
final googleSignInProvider = Provider<GoogleSignIn>((ref) {
  return GoogleSignIn(
    scopes: [
      'email',
      'https://www.googleapis.com/auth/gmail.modify',
      'https://www.googleapis.com/auth/calendar',
      'https://www.googleapis.com/auth/drive.readonly',
    ],
  );
});
