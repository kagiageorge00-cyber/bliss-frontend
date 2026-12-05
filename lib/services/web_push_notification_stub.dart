Future<void> showWebNotification({
  required String title,
  required String body,
}) async {
  throw UnsupportedError('Web notifications are only available in a browser.');
}
