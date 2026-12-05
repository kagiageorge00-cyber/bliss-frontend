import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'firebase_bootstrap_service.dart';
import 'web_push_notification_stub.dart'
    if (dart.library.js_interop) 'web_push_notification_web.dart'
    as web_push_notification;

class FcmNotificationService {
  FcmNotificationService._();

  static final FcmNotificationService instance = FcmNotificationService._();
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static const _channel = AndroidNotificationChannel(
    'bliss_updates',
    'Bliss Connect updates',
    description: 'Important account, application, and service updates.',
    importance: Importance.max,
  );
  static const _androidDetails = AndroidNotificationDetails(
    'bliss_updates',
    'Bliss Connect updates',
    channelDescription: 'Important account, application, and service updates.',
    importance: Importance.max,
    priority: Priority.max,
    icon: 'ic_bliss_notification',
  );
  static const _supportedRoutes = {
    '/apply',
    '/visaTicketProcessing',
    '/travel_docs',
    '/travelPortal',
    '/office-appointment',
    '/candidate-login',
    '/candidate-portal',
    '/agentPortal',
    '/staffPortal',
    '/admin/login',
    '/admin/dashboard',
    '/admin/dashboard-shell',
    '/employer-login',
    '/global-marketplace',
    '/candidate-marketplace',
    '/support',
    '/messages',
  };

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  Future<void>? _initialization;

  Future<void> initialize() {
    if (_initialized) return Future<void>.value();
    return _initialization ??= _initialize().whenComplete(() {
      _initialization = null;
    });
  }

  Future<void> _initialize() async {
    if (_initialized) return;
    await FirebaseBootstrapService.ensureInitialized();

    if (kIsWeb) {
      FirebaseMessaging.onMessage.listen(_showWebNotification);
      FirebaseMessaging.onMessageOpenedApp.listen(_openMessageRoute);
      _initialized = true;
      return;
    }
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      await FirebaseMessaging.instance
          .setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
      FirebaseMessaging.onMessageOpenedApp.listen(_openMessageRoute);
      _initialized = true;
      final initialMessage =
          await FirebaseMessaging.instance.getInitialMessage();
      if (initialMessage != null) _openMessageRoute(initialMessage);
      return;
    }
    if (defaultTargetPlatform != TargetPlatform.android) return;

    await _localNotifications.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_bliss_notification'),
      ),
      onDidReceiveNotificationResponse: _handleLocalNotificationTap,
    );
    await _createAndroidChannel();

    FirebaseMessaging.onBackgroundMessage(
      firebaseMessagingBackgroundHandler,
    );
    FirebaseMessaging.onMessage.listen(_showForegroundNotification);
    FirebaseMessaging.onMessageOpenedApp.listen(_openMessageRoute);
    _initialized = true;

    final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) _openMessageRoute(initialMessage);
    final launchDetails =
        await _localNotifications.getNotificationAppLaunchDetails();
    if (launchDetails?.didNotificationLaunchApp == true) {
      final response = launchDetails?.notificationResponse;
      if (response != null) _handleLocalNotificationTap(response);
    }
  }

  Future<void> _showWebNotification(RemoteMessage message) async {
    final title =
        message.notification?.title ?? message.data['title']?.toString();
    final body = message.notification?.body ?? message.data['body']?.toString();
    if (title == null ||
        title.trim().isEmpty ||
        body == null ||
        body.trim().isEmpty) {
      return;
    }

    try {
      await web_push_notification.showWebNotification(
        title: title,
        body: body,
      );
    } catch (error, stackTrace) {
      debugPrint(
        '[FCM][Bliss Connect] Foreground web notification failed: $error',
      );
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<void> _createAndroidChannel() async {
    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);
  }

  Future<void> _showForegroundNotification(RemoteMessage message) async {
    await _showNotification(
      title: message.notification?.title ?? message.data['title']?.toString(),
      body: message.notification?.body ?? message.data['body']?.toString(),
      data: message.data,
      id: message.messageId?.hashCode,
    );
  }

  Future<void> _showNotification({
    required String? title,
    required String? body,
    required Map<String, dynamic> data,
    int? id,
  }) async {
    final resolvedTitle = title?.trim();
    final resolvedBody = body?.trim();
    if ((resolvedTitle == null || resolvedTitle.isEmpty) &&
        (resolvedBody == null || resolvedBody.isEmpty)) {
      return;
    }

    await _localNotifications.show(
      id: id ?? DateTime.now().millisecondsSinceEpoch.remainder(1 << 31),
      title: resolvedTitle ?? 'Bliss Connect',
      body: resolvedBody ?? 'You have a new update.',
      notificationDetails: const NotificationDetails(
        android: _androidDetails,
      ),
      payload: jsonEncode(data),
    );
  }

  void _handleLocalNotificationTap(NotificationResponse response) {
    final payload = response.payload;
    if (payload == null || payload.isEmpty) return;

    try {
      final data = jsonDecode(payload);
      if (data is Map) {
        _openRoute(_routeFromData(Map<String, dynamic>.from(data)));
      }
    } on FormatException catch (error) {
      debugPrint('Could not read notification route: $error');
    }
  }

  void _openMessageRoute(RemoteMessage message) {
    _openRoute(_routeFromData(message.data));
  }

  String? _routeFromData(Map<String, dynamic> data) {
    final rawValue = data['route'] ?? data['actionUrl'] ?? data['link'];
    final raw = rawValue?.toString().trim();
    if (raw == null || raw.isEmpty) return null;

    final uri = Uri.tryParse(raw);
    var route = uri?.hasScheme == true ? uri!.path : raw;
    if (route.startsWith('/#/')) {
      route = Uri.tryParse(route.substring(2))?.path ?? route;
    }
    if (route.endsWith('/') && route.length > 1) {
      route = route.substring(0, route.length - 1);
    }
    return _supportedRoutes.contains(route) ? route : null;
  }

  void _openRoute(String? route) {
    if (route == null || !_supportedRoutes.contains(route)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      navigatorKey.currentState?.pushNamed(route);
    });
  }
}

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await FirebaseBootstrapService.ensureInitialized();
  if (message.notification != null) return;

  final notifications = FlutterLocalNotificationsPlugin();
  await notifications.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('ic_bliss_notification'),
    ),
  );
  await notifications
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(FcmNotificationService._channel);

  await notifications.show(
    id: message.messageId?.hashCode ??
        DateTime.now().millisecondsSinceEpoch.remainder(1 << 31),
    title: message.data['title']?.toString() ?? 'Bliss Connect',
    body: message.data['body']?.toString() ?? 'You have a new update.',
    notificationDetails: const NotificationDetails(
      android: FcmNotificationService._androidDetails,
    ),
    payload: jsonEncode(message.data),
  );
}
