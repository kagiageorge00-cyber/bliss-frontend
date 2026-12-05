import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../services/firebase_bootstrap_service.dart';
import '../services/fcm_notification_service.dart';

class AndroidNotificationPermissionGate extends StatefulWidget {
  const AndroidNotificationPermissionGate({super.key, required this.child});

  final Widget child;

  @override
  State<AndroidNotificationPermissionGate> createState() =>
      _AndroidNotificationPermissionGateState();
}

class _AndroidNotificationPermissionGateState
    extends State<AndroidNotificationPermissionGate>
    with WidgetsBindingObserver {
  bool _checking = true;
  bool _allowed = false;
  String? _error;

  bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (_isAndroid) {
      _refreshPermission();
    } else {
      _checking = false;
      _allowed = true;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _isAndroid) {
      _refreshPermission();
    }
  }

  Future<void> _refreshPermission() async {
    if (mounted) {
      setState(() {
        _checking = true;
        _error = null;
      });
    }

    try {
      await FirebaseBootstrapService.ensureInitialized();
      await FcmNotificationService.instance.initialize();
      final settings =
          await FirebaseMessaging.instance.getNotificationSettings();
      final platformPermission = await Permission.notification.status;
      final allowed =
          settings.authorizationStatus == AuthorizationStatus.authorized &&
              platformPermission.isGranted;
      if (mounted) {
        setState(() {
          _allowed = allowed;
          _checking = false;
        });
      }
    } catch (error, stackTrace) {
      debugPrint('[FCM][Bliss Connect] Permission check failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (mounted) {
        setState(() {
          _allowed = false;
          _checking = false;
          _error = error.toString();
        });
      }
    }
  }

  Future<void> _requestPermission() async {
    setState(() {
      _checking = true;
      _error = null;
    });

    try {
      await FirebaseBootstrapService.ensureInitialized();
      await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      await _refreshPermission();
    } catch (error, stackTrace) {
      debugPrint('[FCM][Bliss Connect] Permission request failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (mounted) {
        setState(() {
          _checking = false;
          _allowed = false;
          _error = error.toString();
        });
      }
    }
  }

  Future<void> _openSettings() async {
    try {
      final opened = await openAppSettings();
      if (!opened && mounted) {
        setState(() => _error = 'Could not open Android app settings.');
      }
    } catch (error, stackTrace) {
      debugPrint('[FCM][Bliss Connect] Could not open app settings: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (mounted) setState(() => _error = error.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isAndroid || _allowed) return widget.child;
    if (_checking) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/images/logo.png',
                    height: 72,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => Icon(
                      Icons.notifications_active_outlined,
                      size: 64,
                      color: colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'Enable notifications to continue',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Bliss Connect uses notifications for important account, '
                    'application, and service updates. Allow notifications to '
                    'use the app.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      'Notification setup failed: $_error',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: colorScheme.error),
                    ),
                  ],
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _requestPermission,
                      icon: const Icon(Icons.notifications_active_outlined),
                      label: const Text('Allow notifications'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: _openSettings,
                    child: const Text('Open notification settings'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
