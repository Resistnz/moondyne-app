import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
    // Seed initial Moondyne catalog, gigs, finances, tasks, and demo emails
    final songsRepo = ref.read(songRepositoryProvider);
    final gigsRepo = ref.read(gigRepositoryProvider);
    final financeRepo = ref.read(financeRepositoryProvider);
    final taskRepo = ref.read(taskRepositoryProvider);
    final gmail = ref.read(gmailServiceProvider);
    final sync = ref.read(syncServiceProvider);

    await songsRepo?.seedMoondyneRepertoire();
    await gigsRepo?.seedInitialGigs();
    await financeRepo?.seedInitialFinances();
    await taskRepo?.seedInitialTasks();
    await gmail?.seedInitialEmails();

    // Start background sync & WebSocket connection
    await sync?.connectWebSocket();
    // Auto-pull latest records from Moondyne sync server by default always
    await sync?.syncNow();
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
