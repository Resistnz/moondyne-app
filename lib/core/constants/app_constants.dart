class AppConstants {
  static const String appName = 'Moondyne BandHQ';
  static const String bandName = 'Moondyne';

  // Oracle VM Central Sync Defaults
  static const String defaultServerUrl = 'http://152.67.103.169:3001';
  static const String defaultBandHQUrl = 'http://152.67.103.169:3000';
  static const String defaultBandPassword = 'moondyne2026';

  // Secure Storage Keys
  static const String keyDbEncryptionPass = 'moondyne_db_sqlcipher_key';
  static const String keyGeminiApiKey = 'moondyne_gemini_api_key';
  static const String keyGeminiModel = 'moondyne_gemini_model';
  static const String keyServerUrl = 'moondyne_sync_server_url';
  static const String keyServerAuthToken = 'moondyne_sync_auth_token';
  static const String keyActiveMemberId = 'moondyne_active_member_id';
  static const String keyGoogleUserEmail = 'moondyne_google_user_email';
  static const String keyLastSyncTime = 'moondyne_last_sync_time';

  // Gemini Model Defaults
  static const String defaultGeminiModel = 'gemini-2.0-flash';
  static const String fallbackGeminiModel = 'gemini-1.5-flash';

  // Notification Channel IDs
  static const String gigChannelId = 'moondyne_gigs_channel';
  static const String gigChannelName = 'Gig & Rehearsal Reminders';
  static const String gigChannelDesc = 'Reminders for upcoming gigs and call times';

  static const String emailChannelId = 'moondyne_emails_channel';
  static const String emailChannelName = 'Email & AI Draft Alerts';
  static const String emailChannelDesc = 'Notifications for new band emails and AI draft reviews';

  static const String taskChannelId = 'moondyne_tasks_channel';
  static const String taskChannelName = 'Band Tasks & Deadlines';
  static const String taskChannelDesc = 'Notifications for assigned band tasks and deadlines';
}
