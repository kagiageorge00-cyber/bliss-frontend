import 'dart:async';
import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart'
    show debugPrint, defaultTargetPlatform, kIsWeb;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import '../staff_portal/auth/staff_auth.dart';
import 'firebase_bootstrap_service.dart';
import 'fcm_notification_service.dart';

/// Push enrollment for authenticated portal accounts.
class PushOptInService {
  PushOptInService._();

  static StreamSubscription<String>? _registrationSubscription;

  static const _vapidKey = String.fromEnvironment(
    'FIREBASE_WEB_VAPID_KEY',
    defaultValue:
        'BA6vXBeqWEwA4TtDIEZoL2yvU5KqJTiyfDPsgaLxCPYCZB2OaY_ILYm7mv17vB7gmtgOfK8CRQxNDFB7ccIpIXY',
  );
  static Future<void> offer(
    BuildContext context, {
    required String userId,
    required String userType,
    String? authToken,
  }) async {
    if (userId.trim().isEmpty || !context.mounted) return;

    debugPrint(
      '[FCM][Bliss Connect] Push enrollment started '
      '(platform: ${kIsWeb ? 'web' : defaultTargetPlatform.name}, type: $userType).',
    );
    try {
      await FirebaseBootstrapService.ensureInitialized();
      await FcmNotificationService.instance.initialize();
    } catch (error) {
      debugPrint('[FCM][Bliss Connect] Firebase initialization failed: $error');
      if (context.mounted) _showError(context, error);
      return;
    }

    final messaging = FirebaseMessaging.instance;
    try {
      final settings = await messaging.getNotificationSettings();
      debugPrint(
        '[FCM][Bliss Connect] Current notification permission: '
        '${settings.authorizationStatus.name}',
      );
      if (!context.mounted) return;
      if (settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional) {
        await _registerToken(
          messaging,
          userId: userId.trim(),
          userType: userType,
          authToken: authToken,
        );
        await _watchTokenRefresh(
          messaging,
          userId: userId.trim(),
          userType: userType,
          authToken: authToken,
        );
        return;
      }
    } catch (error) {
      debugPrint('[FCM][Bliss Connect] Permission status check failed: $error');
      if (context.mounted) _showError(context, error);
      return;
    }

    if (!context.mounted) return;
    Future<NotificationSettings>? permissionRequest;
    var marketingOptIn = false;

    final wantsPush = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Stay up to date?'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Allow push notifications for important account and application updates.',
              ),
              const SizedBox(height: 8),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: marketingOptIn,
                onChanged: (value) =>
                    setDialogState(() => marketingOptIn = value ?? false),
                title: const Text(
                  'I also agree to receive promotional campaign notifications.',
                ),
                controlAffinity: ListTileControlAffinity.leading,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Not now'),
            ),
            FilledButton.icon(
              onPressed: () {
                // Start the permission request directly from the user's tap.
                permissionRequest = messaging.requestPermission(
                  alert: true,
                  badge: true,
                  sound: true,
                );
                Navigator.pop(dialogContext, true);
              },
              icon: const Icon(Icons.notifications_active_outlined),
              label: const Text('Enable notifications'),
            ),
          ],
        ),
      ),
    );

    if (wantsPush != true || !context.mounted) {
      debugPrint('[FCM][Bliss Connect] Push enrollment was declined.');
      return;
    }
    try {
      final settings = await permissionRequest!;
      debugPrint(
        '[FCM][Bliss Connect] Permission request result: '
        '${settings.authorizationStatus.name}',
      );
      if (settings.authorizationStatus != AuthorizationStatus.authorized &&
          settings.authorizationStatus != AuthorizationStatus.provisional) {
        throw Exception('Notification permission was not granted.');
      }

      await _registerToken(
        messaging,
        userId: userId.trim(),
        userType: userType,
        marketingOptIn: marketingOptIn,
        authToken: authToken,
      );
      await _watchTokenRefresh(
        messaging,
        userId: userId.trim(),
        userType: userType,
        authToken: authToken,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Push notifications are enabled.')),
        );
      }
    } catch (error) {
      debugPrint('[FCM][Bliss Connect] Push enrollment failed: $error');
      if (context.mounted) _showError(context, error);
    }
  }

  static Future<void> _registerToken(
    FirebaseMessaging messaging, {
    required String userId,
    required String userType,
    String? authToken,
    bool? marketingOptIn,
  }) async {
    final platform = kIsWeb ? 'web' : defaultTargetPlatform.name;
    final token = await _registerMessagingInstance(messaging);
    if (token.isEmpty) {
      throw Exception('Could not create a push token for this device.');
    }
    debugPrint(
      '[FCM][Bliss Connect] Device token available '
      '(platform: $platform, length: ${token.length}); registering with backend.',
    );

    final payload = <String, dynamic>{
      'userId': userId,
      'userType': userType,
      'token': token,
      'platform': kIsWeb ? 'web' : defaultTargetPlatform.name,
      if (marketingOptIn != null) 'marketingOptIn': marketingOptIn,
    };
    final headers = <String, String>{'Content-Type': 'application/json'};
    final accessToken =
        authToken ?? (userType == 'staff' ? await StaffAuth.getToken() : null);
    if (accessToken == null || accessToken.isEmpty) {
      throw StateError('Sign in before enabling notifications.');
    }
    headers['Authorization'] = 'Bearer $accessToken';
    final response = await http.post(
      Uri.parse('${AppConfig.backendUrl}/api/notifications/register-token'),
      headers: headers,
      body: jsonEncode(payload),
    );
    debugPrint(
      '[FCM][Bliss Connect] Token registration HTTP status: '
      '${response.statusCode}.',
    );
    final body = jsonDecode(response.body);
    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        body is! Map ||
        body['success'] != true) {
      throw Exception('Could not register this device for notifications.');
    }
    debugPrint('[FCM][Bliss Connect] Device token registration succeeded.');
  }

  static Future<String> _registerMessagingInstance(
    FirebaseMessaging messaging,
  ) async {
    debugPrint(
      '[FCM][Bliss Connect] Requesting Firebase Messaging registration '
      '(platform: ${kIsWeb ? 'web' : defaultTargetPlatform.name}).',
    );
    // The backend sends through FCM HTTP v1, which requires an FCM token,
    // not the Firebase Installation ID emitted by onRegistered.
    // ignore: deprecated_member_use
    final token = await messaging.getToken(
      vapidKey: kIsWeb ? _vapidKey : null,
      serviceWorkerScriptPath: kIsWeb ? '/firebase-messaging-sw.js' : null,
    );
    if (token == null || token.isEmpty) {
      throw Exception('Could not create a push token for this device.');
    }
    debugPrint(
        '[FCM][Bliss Connect] Firebase Messaging registration succeeded.');
    return token;
  }

  static Future<void> _watchTokenRefresh(
    FirebaseMessaging messaging, {
    required String userId,
    required String userType,
    String? authToken,
  }) async {
    await _registrationSubscription?.cancel();
    // Keep using the FCM-token refresh event on native platforms; the web
    // implementation is a no-op, so watch installation changes there instead.
    final tokenUpdates = kIsWeb
        ? messaging.onRegistered
        // ignore: deprecated_member_use
        : messaging.onTokenRefresh;
    _registrationSubscription = tokenUpdates.listen((_) {
      unawaited(
        _registerToken(
          messaging,
          userId: userId,
          userType: userType,
          authToken: authToken,
        ).catchError((Object error, StackTrace stackTrace) {
          debugPrint(
            '[FCM][Bliss Connect] Could not register refreshed push token: '
            '$error',
          );
          debugPrintStack(stackTrace: stackTrace);
        }),
      );
    });
  }

  static void _showError(BuildContext context, Object error) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Could not enable notifications: $error')),
    );
  }
}
