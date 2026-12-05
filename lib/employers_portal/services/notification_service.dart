import 'package:flutter/foundation.dart';
import '../models/notification_model.dart';
import '../models/timeline_event_model.dart';
import 'api_client.dart';

class NotificationService extends ChangeNotifier {
  final ApiClient _apiClient = ApiClient();

  List<NotificationModel> _notifications = [];
  List<TimelineEventModel> _timelineEvents = [];
  bool _isLoading = false;

  // Getters
  List<NotificationModel> get notifications => _notifications;
  List<NotificationModel> get unreadNotifications =>
      _notifications.where((n) => !n.isRead).toList();
  List<TimelineEventModel> get timelineEvents => _timelineEvents;
  bool get isLoading => _isLoading;
  int get unreadCount => unreadNotifications.length;

  /// Fetch notifications
  Future<void> fetchNotifications({
    required String userId,
    int page = 1,
    int limit = 50,
    bool unreadOnly = false,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final responses = await Future.wait([
        _apiClient.getNotifications(
          userId: userId,
          page: page,
          limit: limit,
          unreadOnly: unreadOnly,
        ),
        _apiClient.getEmployerNotifications(userId),
      ]);
      final portalResponse = responses[0];
      final employerResponse = responses[1];
      if (portalResponse['success'] != true ||
          employerResponse['success'] != true) {
        throw Exception(
          portalResponse['error'] ??
              employerResponse['error'] ??
              'Unable to load notifications',
        );
      }

      final portalData = portalResponse['data'];
      final employerData = employerResponse['data'];
      if (portalData is! List || employerData is! List) {
        throw Exception('Invalid notifications response');
      }

      _notifications = [
        ...portalData.map(
          (item) => NotificationModel.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        ),
        ...employerData.map(
          (item) => NotificationModel.fromJson({
            ...Map<String, dynamic>.from(item as Map),
            'source': 'employer',
          }),
        ),
      ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (e) {
      if (kDebugMode) {
        print('Error fetching notifications: $e');
      }
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Mark notification as read
  Future<bool> markAsRead(String notificationId) async {
    try {
      NotificationModel? notification;
      for (final item in _notifications) {
        if (item.id == notificationId) {
          notification = item;
          break;
        }
      }
      final response = notification?.source == 'employer'
          ? await _apiClient.markEmployerNotificationAsRead(
              employerId: notification!.employerId,
              notificationId: notificationId,
            )
          : await _apiClient.markNotificationAsRead(notificationId);

      if (response['success'] == true) {
        final index = _notifications.indexWhere((n) => n.id == notificationId);
        if (index >= 0) {
          _notifications[index] = _notifications[index].copyWith(isRead: true);
          notifyListeners();
        }
        return true;
      }
      return false;
    } catch (e) {
      if (kDebugMode) {
        print('Error marking notification as read: $e');
      }
      return false;
    }
  }

  /// Mark all notifications as read
  Future<bool> markAllAsRead() async {
    final unread = unreadNotifications;
    var allSucceeded = true;
    for (final notification in unread) {
      final succeeded = await markAsRead(notification.id);
      allSucceeded = allSucceeded && succeeded;
    }
    return allSucceeded;
  }

  /// Fetch recruitment timeline
  Future<void> fetchRecruitmentTimeline(String candidateId) async {
    try {
      final response = await _apiClient.getRecruitmentTimeline(candidateId);

      if (response['success'] == true && response['data'] != null) {
        _timelineEvents = (response['data'] as List)
            .map((t) => TimelineEventModel.fromJson(t as Map<String, dynamic>))
            .toList();
        notifyListeners();
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error fetching timeline: $e');
      }
    }
  }

  /// Clear all notifications
  void clearNotifications() {
    _notifications.clear();
    notifyListeners();
  }

  /// Simulate receiving a new notification (for demo purposes)
  void addLocalNotification(NotificationModel notification) {
    final existingIndex =
        _notifications.indexWhere((item) => item.id == notification.id);
    if (existingIndex >= 0) {
      _notifications[existingIndex] = notification.copyWith(
        isRead: _notifications[existingIndex].isRead,
      );
      notifyListeners();
      return;
    }
    _notifications.insert(0, notification);
    _notifications.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    notifyListeners();
  }
}
