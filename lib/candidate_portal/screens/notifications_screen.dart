import 'package:flutter/material.dart';
import 'package:bliss_mobile/candidate_portal/models/candidate_model.dart';
import 'package:bliss_mobile/candidate_portal/services/api_service.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<NotificationItem> _notifications = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final notifications = await ApiService.getNotifications();
    if (!mounted) return;
    setState(() {
      _notifications = notifications;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _notifications.length,
              itemBuilder: (_, i) {
                final notification = _notifications[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: notification.unread
                          ? Colors.orangeAccent
                          : Colors.green,
                      child: const Icon(Icons.notifications_active,
                          color: Colors.white),
                    ),
                    title: Text(notification.title),
                    subtitle:
                        Text('${notification.body}\n${notification.createdAt}'),
                  ),
                );
              },
            ),
    );
  }
}
