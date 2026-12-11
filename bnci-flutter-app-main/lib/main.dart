import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bnci/controller/attendance_monitor_controller.dart';
import 'package:bnci/controller/auth_controller.dart';
import 'package:bnci/controller/home_controller.dart';
import 'package:bnci/controller/profile_controller.dart';
import 'package:bnci/firebase_options.dart';
import 'package:bnci/routes/api_routes.dart';
import 'package:bnci/routes/router.dart';
import 'package:bnci/utils/constants/app_theme.dart';
import 'package:bnci/utils/constants/keys.dart';
import 'package:bnci/utils/storage/session_manager.dart';

/// Flutter Local Notifications Plugin
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

const AndroidNotificationChannel bnciActivityChannel = AndroidNotificationChannel(
  'bnci_activity_channel',
  'BNCI Activity',
  description: 'Alerts for connections, meetings, and other member activity',
  importance: Importance.max,
  playSound: true,
  enableVibration: true,
);

Future<void> _ensureAndroidNotificationChannel() async {
  if (kIsWeb || !Platform.isAndroid) return;

  final androidPlugin = flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
  await androidPlugin?.createNotificationChannel(bnciActivityChannel);
}

/// Show a system notification banner (foreground / background fallback).
Future<void> showLocalNotification(RemoteMessage message) async {
  if (kIsWeb) return;

  final title = message.notification?.title ?? message.data['title'];
  final body = message.notification?.body ?? message.data['body'];

  if ((title == null || title.isEmpty) && (body == null || body.isEmpty)) {
    return;
  }

  const androidDetails = AndroidNotificationDetails(
    'bnci_activity_channel',
    'BNCI Activity',
    channelDescription: 'Alerts for connections, meetings, and other member activity',
    importance: Importance.max,
    priority: Priority.high,
    icon: '@mipmap/ic_launcher',
    playSound: true,
    enableVibration: true,
  );

  const platformDetails = NotificationDetails(android: androidDetails);

  await flutterLocalNotificationsPlugin.show(
    message.hashCode,
    title,
    body,
    platformDetails,
    payload: message.data.isNotEmpty ? message.data.toString() : null,
  );
}

/// Initialization for local notifications
Future<void> initializeLocalNotifications() async {
  if (kIsWeb) return;

  const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');

  const darwinSettings = DarwinInitializationSettings(
    requestAlertPermission: true,
    requestBadgePermission: true,
    requestSoundPermission: true,
  );

  const initSettings = InitializationSettings(
    android: androidSettings,
    iOS: darwinSettings,
  );

  await flutterLocalNotificationsPlugin.initialize(
    initSettings,
    onDidReceiveNotificationResponse: (response) async {
      debugPrint('Notification tapped: ${response.payload}');
    },
  );

  await _ensureAndroidNotificationChannel();
}

Future<void> requestPushPermissions(FirebaseMessaging firebaseMessaging) async {
  if (kIsWeb) return;

  if (Platform.isIOS) {
    final settings = await firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    if (settings.authorizationStatus != AuthorizationStatus.authorized) {
      debugPrint('User declined iOS notifications');
    }
  }
  // Android: request after login when UI is visible (see NotificationPermissionService).
}

Future<void> registerDeviceFcmToken(
  FirebaseMessaging firebaseMessaging,
  SharedPreferences sharedPrefs,
) async {
  if (kIsWeb) return;

  try {
    final initialToken = await firebaseMessaging.getToken();
    if (initialToken == null) return;

    await sharedPrefs.setString(Keys.fcmToken, initialToken);
    Future.microtask(() async {
      try {
        await AuthController().addFcmToken();
      } catch (e) {
        debugPrint('Error adding FCM token: $e');
      }
    });
  } catch (e) {
    debugPrint('Error getting FCM token: $e');
  }
}

/// Background message handler — runs when app is closed/background.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await initializeLocalNotifications();
  await showLocalNotification(message);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kDebugMode) {
    debugPrint('BNCI API: ${ApiRoutes.baseUrl}');
  }

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  if (!kIsWeb) {
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  }

  await initializeLocalNotifications();

  final sharedPrefs = await SessionManager.initialize();
  final firebaseMessaging = FirebaseMessaging.instance;

  await requestPushPermissions(firebaseMessaging);

  FirebaseMessaging.onMessage.listen((message) async {
    debugPrint('Foreground message: ${message.data}');
    await showLocalNotification(message);
  });

  FirebaseMessaging.onMessageOpenedApp.listen((message) {
    debugPrint('App opened from notification: ${message.messageId}');
  });

  firebaseMessaging.onTokenRefresh.listen((fcmToken) async {
    debugPrint('FCM token refreshed');
    await sharedPrefs.setString(Keys.fcmToken, fcmToken);
    await AuthController().addFcmToken();
  });

  if (!kIsWeb && Platform.isIOS) {
    Future.delayed(const Duration(seconds: 2), () {
      registerDeviceFcmToken(firebaseMessaging, sharedPrefs);
    });
  } else {
    await registerDeviceFcmToken(firebaseMessaging, sharedPrefs);
  }

  if (!kIsWeb) {
    await firebaseMessaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: AuthController()),
        ChangeNotifierProvider.value(value: HomeController()),
        ChangeNotifierProvider.value(value: ProfileController()),
        ChangeNotifierProvider.value(value: AttendanceMonitorController()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'BNCI Business Club',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.getAppTheme(context),
      routerConfig: AppRouter.router,
    );
  }
}
