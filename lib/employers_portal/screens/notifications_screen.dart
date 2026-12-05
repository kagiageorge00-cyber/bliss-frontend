import 'package:flutter/material.dart';
import '../models/notification_model.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';
import '../../services/socket_service.dart';
import 'unified_deployment_screen.dart';

class NotificationsScreen extends StatefulWidget {
  final String employerId;

  const NotificationsScreen({super.key, this.employerId = ''});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final NotificationService _notificationService = NotificationService();
  final AuthService _authService = AuthService();
  final SocketService _socketService = SocketService();
  bool _loading = false;
  String? _error;
  String? _activeEmployerId;

  @override
  void initState() {
    super.initState();
    _initializeAndLoad();
  }

  Future<void> _initializeAndLoad() async {
    var employerId = widget.employerId.trim();
    if (employerId.isEmpty) {
      await _authService.initializeAuth();
      employerId = _authService.currentEmployer?.employerCode.trim() ?? '';
    }
    if (employerId.isEmpty) {
      if (mounted) {
        setState(() => _error = 'Unable to identify the signed-in employer.');
      }
      return;
    }
    _activeEmployerId = employerId;
    _socketService.onNotification = _handleSocketNotification;
    _socketService.connect(token: _authService.authToken);
    await _loadNotifications(employerId: employerId);
  }

  void _handleSocketNotification(Map<String, dynamic> data) {
    final notification = NotificationModel.fromJson(data);
    if (notification.id.isEmpty) {
      final employerId = _activeEmployerId;
      if (employerId != null) {
        _loadNotifications(employerId: employerId);
      }
      return;
    }

    _notificationService.addLocalNotification(notification);
    if (mounted) {
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(notification.title)),
      );
    }
  }

  Future<void> _loadNotifications({String? employerId}) async {
    final id = employerId ??
        (widget.employerId.trim().isNotEmpty
            ? widget.employerId.trim()
            : _authService.currentEmployer?.employerCode);
    if (id == null || id.trim().isEmpty) return;
    if (mounted) setState(() => _loading = true);
    try {
      await _notificationService.fetchNotifications(userId: id);
      if (!mounted) return;
      setState(() => _error = null);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Unable to load notifications right now.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _markAsRead(NotificationModel notification) async {
    if (notification.isRead || notification.id.isEmpty) return;
    final succeeded = await _notificationService.markAsRead(notification.id);
    if (!succeeded && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not mark this notification as read.'),
        ),
      );
    }
    if (mounted) setState(() {});
  }

  Future<void> _markAllAsRead() async {
    if (_notificationService.unreadCount == 0) return;
    final succeeded = await _notificationService.markAllAsRead();
    if (!succeeded && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Some notifications could not be updated.')),
      );
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _socketService.onNotification = null;
    _notificationService.dispose();
    _authService.dispose();
    super.dispose();
  }

  Future<void> _openNotification(NotificationModel notification) async {
    await _markAsRead(notification);
    final actionUrl = notification.actionUrl ?? '';
    final deploymentMatch =
        RegExp(r'/deployments/([^/]+)').firstMatch(actionUrl);
    if (!mounted || deploymentMatch == null) return;

    final deploymentId = deploymentMatch.group(1)!;
    var initialStep = 2;
    if (actionUrl.contains('generate-contract')) initialStep = 4;
    if (actionUrl.contains('visa') || actionUrl.contains('documents')) {
      initialStep = 5;
    }
    if (actionUrl.contains('ticket')) initialStep = 6;
    if (actionUrl.contains('complete')) initialStep = 7;

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => UnifiedDeploymentScreen(
          employerId: _authService.currentEmployer?.employerCode ?? '',
          candidateId: '',
          candidateName: 'Candidate',
          jobPosition: 'Position pending',
          jobLocation: 'Location pending',
          salary: 0,
          country: 'Country pending',
          initialDeploymentId: deploymentId,
          initialStep: initialStep,
        ),
      ),
    );
  }

  IconData _iconForType(String type) {
    final normalizedType = type.toLowerCase();
    if (normalizedType.contains('interview')) {
      return Icons.calendar_today_outlined;
    }
    if (normalizedType.contains('payment')) return Icons.payments_outlined;
    if (normalizedType.contains('contract')) {
      return Icons.description_outlined;
    }
    if (normalizedType.contains('visa') ||
        normalizedType.contains('document')) {
      return Icons.badge_outlined;
    }
    if (normalizedType.contains('ticket') ||
        normalizedType.contains('travel') ||
        normalizedType.contains('deployment')) {
      return Icons.flight_takeoff_outlined;
    }
    return Icons.notifications_none_rounded;
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();
    final now = DateTime.now();
    final difference = now.difference(local);
    if (difference.inMinutes < 1) return 'Just now';
    if (difference.inHours < 1) return '${difference.inMinutes}m ago';
    if (difference.inDays < 1) return '${difference.inHours}h ago';
    if (difference.inDays < 7) return '${difference.inDays}d ago';
    return '${local.day.toString().padLeft(2, '0')}/${local.month.toString().padLeft(2, '0')}/${local.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          IconButton(
            tooltip: 'Mark all as read',
            onPressed: _markAllAsRead,
            icon: const Icon(Icons.done_all_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadNotifications,
          child: _loading && _notificationService.notifications.isEmpty
              ? ListView(
                  children: const [
                    SizedBox(height: 240),
                    Center(child: CircularProgressIndicator()),
                  ],
                )
              : _error != null && _notificationService.notifications.isEmpty
                  ? ListView(
                      padding: const EdgeInsets.all(24),
                      children: [
                        const SizedBox(height: 120),
                        Icon(Icons.cloud_off_outlined,
                            size: 48,
                            color: Theme.of(context).colorScheme.error),
                        const SizedBox(height: 12),
                        Center(child: Text(_error!)),
                        const SizedBox(height: 16),
                        Center(
                          child: OutlinedButton.icon(
                            onPressed: _loadNotifications,
                            icon: const Icon(Icons.refresh_rounded),
                            label: const Text('Try again'),
                          ),
                        ),
                      ],
                    )
                  : _notificationService.notifications.isEmpty
                      ? ListView(
                          padding: const EdgeInsets.all(24),
                          children: const [
                            SizedBox(height: 120),
                            Icon(Icons.notifications_none_rounded, size: 48),
                            SizedBox(height: 12),
                            Center(child: Text('No employer activity yet.')),
                          ],
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: _notificationService.notifications.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final notification =
                                _notificationService.notifications[index];
                            return Card(
                              color: notification.isRead
                                  ? null
                                  : Theme.of(context)
                                      .colorScheme
                                      .primary
                                      .withOpacity(0.06),
                              child: ListTile(
                                onTap: () => _openNotification(notification),
                                leading: CircleAvatar(
                                  backgroundColor: Theme.of(context)
                                      .colorScheme
                                      .primary
                                      .withOpacity(0.1),
                                  child: Icon(
                                    _iconForType(
                                      '${notification.type} ${notification.category ?? ''}',
                                    ),
                                    color:
                                        Theme.of(context).colorScheme.primary,
                                  ),
                                ),
                                title: Text(
                                  notification.title,
                                  style: TextStyle(
                                    fontWeight: notification.isRead
                                        ? FontWeight.normal
                                        : FontWeight.bold,
                                  ),
                                ),
                                subtitle: Text(
                                  '${notification.message}\n${_formatDate(notification.createdAt)}',
                                ),
                                isThreeLine: true,
                                trailing: notification.isRead
                                    ? null
                                    : Icon(Icons.circle,
                                        size: 10,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primary),
                              ),
                            );
                          },
                        ),
        ),
      ),
    );
  }
}
