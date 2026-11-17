import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/constants/app_colors.dart';
import 'core/constants/app_constants.dart';
import 'core/notifications/notification_service.dart';
import 'core/providers/feature_providers.dart';
import 'core/theme/app_theme.dart';
import 'features/home/presentation/main_scaffold.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Dark immersive status & nav bars
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.surface,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  // Initialize Local Notifications
  final notificationService = NotificationService();
  await notificationService.initialize();
  await notificationService.requestPermissions();

  runApp(
    const ProviderScope(
      child: MoondyneBandApp(),
    ),
  );
}

class MoondyneBandApp extends ConsumerStatefulWidget {
  const MoondyneBandApp({super.key});

  @override
  ConsumerState<MoondyneBandApp> createState() => _MoondyneBandAppState();
}

class _MoondyneBandAppState extends ConsumerState<MoondyneBandApp> {
  @override
  void initState() {
    super.initState();
    _bootstrapData();
  }

  Future<void> _bootstrapData() async {
    final songsRepo = ref.read(songRepositoryProvider);
    final gigsRepo = ref.read(gigRepositoryProvider);
    final sync = ref.read(syncServiceProvider);

    // Only seed repertoire & historical gigs ONCE on the very first install
    final prefs = await SharedPreferences.getInstance();
    final hasBootstrapped = prefs.getBool('moondyne_app_bootstrapped_v3') ?? false;
    if (!hasBootstrapped) {
      await prefs.setBool('moondyne_app_bootstrapped_v3', true);
      await songsRepo?.seedMoondyneRepertoire();
      await gigsRepo?.seedInitialGigs();
    }

    // Start background sync & WebSocket connection
    await sync?.connectWebSocket();
    // Auto-pull live records from Moondyne sync server by default always
    await sync?.syncNow();

    // Detect new Dropbox demos in the background (no-op until connected).
    _scanDropboxDemos();
  }

  Future<void> _scanDropboxDemos() async {
    // Give the encrypted database a moment to finish opening.
    await Future.delayed(const Duration(seconds: 4));
    if (!mounted) return;
    final repo = ref.read(demoRepositoryProvider);
    final dropbox = ref.read(dropboxServiceProvider);
    if (repo == null || !await dropbox.isConfigured) return;
    try {
      await repo.importFromDropbox(dropbox);
    } catch (_) {
      // Invalid token / offline — the Demos tab surfaces the connect state.
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const MainScaffold(),
    );
  }
}
