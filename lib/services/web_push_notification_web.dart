import 'package:web/web.dart' as web;

Future<void> showWebNotification({
  required String title,
  required String body,
}) async {
  if (web.Notification.permission != 'granted') {
    throw StateError('Browser notification permission is not granted.');
  }

  web.Notification(
    title,
    web.NotificationOptions(
      body: body,
      icon: '/icons/bliss-connect-192.png',
    ),
  );
}
