import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../router/app_router.dart';

class NotificationService {

  NotificationService._internal();

  static final NotificationService instance =
  NotificationService._internal();


  final FlutterLocalNotificationsPlugin _localNotifications =
  FlutterLocalNotificationsPlugin();


  static const String channelId = 'taskflow_tasks_channel';

  static const String channelName =
      'TaskFlow Task Notifications';

  static const String channelDescription =
      'Notifications about new and updated tasks.';


  bool _isInitialized = false;

  String? _initialPayload;

  Map<String, dynamic>? _initialRemoteData;

  String? _fcmToken;


  String? get fcmToken => _fcmToken;


  Future<void> initialize() async {

    if (_isInitialized) return;


    const androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');


    const darwinSettings = DarwinInitializationSettings(

      requestAlertPermission: false,

      requestBadgePermission: false,

      requestSoundPermission: false,
    );

    await _localNotifications.initialize(

      settings: const InitializationSettings(

        android: androidSettings,

        iOS: darwinSettings,

        macOS: darwinSettings,
      ),

      onDidReceiveNotificationResponse: (response) {

        final payload = response.payload;

        if (payload != null && payload.isNotEmpty) {

          _handlePayloadString(payload);
        }
      },
    );


    final androidPlugin = _localNotifications
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();


    await androidPlugin?.createNotificationChannel(

      const AndroidNotificationChannel(

        channelId,

        channelName,

        description: channelDescription,

        importance: Importance.max,
      ),
    );



    await androidPlugin?.requestNotificationsPermission();



    final launchDetails =
    await _localNotifications.getNotificationAppLaunchDetails();


    if (launchDetails?.didNotificationLaunchApp ?? false) {

      _initialPayload =
          launchDetails?.notificationResponse?.payload;
    }


    final messaging = FirebaseMessaging.instance;


    final permission = await messaging.requestPermission(

      alert: true,

      badge: true,

      sound: true,
    );


    debugPrint(
      '[NotificationService] Permission: ${permission.authorizationStatus}',
    );


    await messaging.setForegroundNotificationPresentationOptions(

      alert: false,

      badge: false,

      sound: false,
    );



    FirebaseMessaging.onMessage.listen(
      _showLocalNotification,
    );


    FirebaseMessaging.onMessageOpenedApp.listen((message) {

      _handleRemoteMessageData(message.data);
    });


    final initialMessage = await messaging.getInitialMessage();


    if (initialMessage != null) {

      _initialRemoteData = initialMessage.data;
    }



    _fcmToken = await messaging.getToken();


    debugPrint(
      '[NotificationService] FCM Token: $_fcmToken',
    );


    messaging.onTokenRefresh.listen((token) {

      _fcmToken = token;

      debugPrint(
        '[NotificationService] FCM Token refreshed.',
      );
    });


    _isInitialized = true;
  }

  Future<String?> getFcmToken() async {

    _fcmToken ??= await FirebaseMessaging.instance.getToken();

    return _fcmToken;
  }


  Future<void> _showLocalNotification(
      RemoteMessage message,
      ) async {

    final notification = message.notification;

    final data = message.data;


    final title = notification?.title ??
        data['title']?.toString() ??
        'New Task';


    final body = notification?.body ??
        data['body']?.toString() ??
        'You have a new task in TaskFlow.';

    const androidDetails = AndroidNotificationDetails(

      channelId,

      channelName,

      channelDescription: channelDescription,

      importance: Importance.max,

      priority: Priority.high,

      icon: '@mipmap/ic_launcher',
    );

    const darwinDetails = DarwinNotificationDetails(

      presentAlert: true,

      presentBadge: true,

      presentSound: true,
    );

    await _localNotifications.show(

      id: DateTime.now()
          .millisecondsSinceEpoch
          .remainder(100000),

      title: title,

      body: body,

      notificationDetails: const NotificationDetails(

        android: androidDetails,

        iOS: darwinDetails,

        macOS: darwinDetails,
      ),

      payload: jsonEncode(data),
    );
  }



  void handleInitialNotification() {

    if (_initialPayload != null &&
        _initialPayload!.isNotEmpty) {

      _handlePayloadString(_initialPayload!);

      _initialPayload = null;
    }


    if (_initialRemoteData != null) {

      _handleRemoteMessageData(_initialRemoteData!);

      _initialRemoteData = null;
    }
  }

  void _handlePayloadString(String payload) {

    try {

      final data =
      jsonDecode(payload) as Map<String, dynamic>;

      _handleRemoteMessageData(data);

    } catch (e) {

      debugPrint(
        '[NotificationService] Invalid notification payload: $e',
      );

      AppRouter.router.go('/');
    }
  }


  void _handleRemoteMessageData(Map<String, dynamic> data) {

    final taskId = data['taskId']?.toString() ??
        data['task_id']?.toString();


    if (taskId != null && taskId.isNotEmpty) {

      AppRouter.router.go('/task/$taskId');

    } else {

      AppRouter.router.go('/');
    }
  }
}
