import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import '../constants/app_constants.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  void Function(String? payload)? onNotificationClick;

  Future<void> initialize({void Function(String? payload)? onSelectNotification}) async {
    if (_initialized) return;

    onNotificationClick = onSelectNotification;

    tz.initializeTimeZones();

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notificationsPlugin.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        if (onNotificationClick != null) {
          onNotificationClick!(response.payload);
        }
      },
    );

    // Create Android Notification Channels
    final androidImplementation =
        _notificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    if (androidImplementation != null) {
      await androidImplementation.createNotificationChannel(
        const AndroidNotificationChannel(
          AppConstants.gigChannelId,
          AppConstants.gigChannelName,
          description: AppConstants.gigChannelDesc,
          importance: Importance.high,
          playSound: true,
        ),
      );

      await androidImplementation.createNotificationChannel(
        const AndroidNotificationChannel(
          AppConstants.emailChannelId,
          AppConstants.emailChannelName,
          description: AppConstants.emailChannelDesc,
          importance: Importance.max,
          playSound: true,
        ),
      );

      await androidImplementation.createNotificationChannel(
        const AndroidNotificationChannel(
          AppConstants.taskChannelId,
          AppConstants.taskChannelName,
          description: AppConstants.taskChannelDesc,
          importance: Importance.defaultImportance,
          playSound: true,
        ),
      );
    }

    _initialized = true;
  }

  /// Request permissions for iOS and Android 13+
  Future<bool> requestPermissions() async {
    final androidImpl = _notificationsPlugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidImpl != null) {
      final granted = await androidImpl.requestNotificationsPermission();
      return granted ?? false;
    }

    final iosImpl = _notificationsPlugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    if (iosImpl != null) {
      final granted = await iosImpl.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      return granted ?? false;
    }
    return true;
  }

  /// Triggers notification when an incoming email has been auto-drafted by Gemini AI
  Future<void> showEmailDraftNotification({
    required int id,
    required String emailId,
    required String sender,
    required String subject,
    required String draftSnippet,
  }) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      AppConstants.emailChannelId,
      AppConstants.emailChannelName,
      channelDescription: AppConstants.emailChannelDesc,
      importance: Importance.max,
      priority: Priority.high,
      ticker: 'AI Draft Ready',
      styleInformation: BigTextStyleInformation(''),
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notificationsPlugin.show(
      id: id,
      title: 'AI Draft: $subject',
      body: 'From $sender: Tap to review & approve reply.\n"$draftSnippet"',
      notificationDetails: details,
      payload: 'email_draft:$emailId',
    );
  }

  /// Triggers or schedules an alert for an upcoming gig & call time
  Future<void> showGigReminderNotification({
    required int id,
    required String gigId,
    required String gigTitle,
    required String venue,
    required String timeDescription,
  }) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      AppConstants.gigChannelId,
      AppConstants.gigChannelName,
      channelDescription: AppConstants.gigChannelDesc,
      importance: Importance.high,
      priority: Priority.high,
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notificationsPlugin.show(
      id: id,
      title: 'Gig Alert: $gigTitle',
      body: '$venue - $timeDescription',
      notificationDetails: details,
      payload: 'gig:$gigId',
    );
  }

  /// Triggers alert for an assigned band task
  Future<void> showTaskReminderNotification({
    required int id,
    required String taskId,
    required String title,
    required String assignedTo,
    required String dueStatus,
  }) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      AppConstants.taskChannelId,
      AppConstants.taskChannelName,
      channelDescription: AppConstants.taskChannelDesc,
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notificationsPlugin.show(
      id: id,
      title: 'Task Reminder: $title',
      body: 'Assigned to $assignedTo ($dueStatus)',
      notificationDetails: details,
      payload: 'task:$taskId',
    );
  }

  /// Cancel notification by id
  Future<void> cancel(int id) async {
    await _notificationsPlugin.cancel(id: id);
  }

  /// Cancel all notifications
  Future<void> cancelAll() async {
    await _notificationsPlugin.cancelAll();
  }
}
