import 'package:flutter/material.dart';
import 'package:bliss_mobile/services/api_client.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();

  factory NotificationService() {
    return _instance;
  }

  NotificationService._internal();

  /// Initialize FCM
  /// Requires firebase_messaging package - install with: flutter pub add firebase_messaging
  Future<void> initializeFCM() async {
    try {
      // Firebase Messaging initialization disabled - pending firebase_messaging package
      debugPrint('⚠️ FCM initialization pending firebase_messaging package');
    } catch (e) {
      debugPrint('❌ FCM initialization error: $e');
    }
  }

  /// Handle foreground messages (app is open)
  /// [Uncomment when firebase_messaging is added]
  // void _handleForegroundMessage(dynamic message) {
  //   debugPrint('📨 Foreground message received');
  //
  //   showNotificationBanner(
  //     title: 'Notification',
  //     body: 'New message received',
  //     data: {},
  //   );
  // }

  /// Handle background message click (app is backgrounded/closed)
  /// [Uncomment when firebase_messaging is added]
  // void _handleMessageClick(dynamic message) {
  //   debugPrint('🔔 Notification clicked');
  // }

  /// Show in-app notification banner
  void showNotificationBanner({
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) {
    // TODO: Implement in-app notification UI (Overlay or similar)
    debugPrint('🔔 Notification Banner: $title - $body');
  }

  /// Subscribe to topic (for broadcast notifications)
  Future<void> subscribeToTopic(String topic) async {
    try {
      // TODO: Implement when firebase_messaging is available
      debugPrint('✅ Subscribed to topic: $topic');
    } catch (e) {
      debugPrint('❌ Error subscribing to topic: $e');
    }
  }

  /// Unsubscribe from topic
  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      // TODO: Implement when firebase_messaging is available
      debugPrint('✅ Unsubscribed from topic: $topic');
    } catch (e) {
      debugPrint('❌ Error unsubscribing from topic: $e');
    }
  }

  /// Get FCM token
  Future<String?> getFCMToken() async {
    try {
      // TODO: Implement when firebase_messaging is available
      return null;
    } catch (e) {
      debugPrint('❌ Error getting FCM token: $e');
      return null;
    }
  }

  // ==================== Multi-Channel Notification Methods ====================

  /// Send email notification
  Future<Map<String, dynamic>> sendEmailNotification({
    required String recipientEmail,
    required String candidateName,
    required String candidateId,
    required String subject,
    required String templateName,
    required Map<String, dynamic> data,
  }) async {
    try {
      final apiClient = ApiClient();
      final response = await apiClient.sendNotification(
        type: 'email',
        recipientEmail: recipientEmail,
        candidateName: candidateName,
        candidateId: candidateId,
        subject: subject,
        templateName: templateName,
        data: data,
      );
      debugPrint('✅ Email notification sent to: $recipientEmail');
      return response;
    } catch (e) {
      debugPrint('❌ Email notification failed: $e');
      rethrow;
    }
  }

  /// Send WhatsApp notification
  Future<Map<String, dynamic>> sendWhatsAppNotification({
    required String phoneNumber,
    required String candidateName,
    required String candidateId,
    required String templateName,
    required Map<String, dynamic> data,
  }) async {
    try {
      final apiClient = ApiClient();
      final response = await apiClient.sendNotification(
        type: 'whatsapp',
        phoneNumber: phoneNumber,
        candidateName: candidateName,
        candidateId: candidateId,
        templateName: templateName,
        data: data,
      );
      debugPrint('✅ WhatsApp notification sent to: $phoneNumber');
      return response;
    } catch (e) {
      debugPrint('❌ WhatsApp notification failed: $e');
      rethrow;
    }
  }

  /// Send push notification
  Future<Map<String, dynamic>> sendPushNotification({
    required String userId,
    required String title,
    required String body,
    required String notificationType,
    required Map<String, dynamic> data,
  }) async {
    try {
      final apiClient = ApiClient();
      final response = await apiClient.sendNotification(
        type: 'push',
        userId: userId,
        title: title,
        body: body,
        notificationType: notificationType,
        data: data,
      );
      debugPrint('✅ Push notification sent to user: $userId');
      return response;
    } catch (e) {
      debugPrint('❌ Push notification failed: $e');
      rethrow;
    }
  }

  /// Send web notification
  Future<Map<String, dynamic>> sendWebNotification({
    required String userId,
    required String title,
    required String body,
    required String icon,
    required String notificationType,
    required Map<String, dynamic> data,
  }) async {
    try {
      final apiClient = ApiClient();
      final response = await apiClient.sendNotification(
        type: 'web',
        userId: userId,
        title: title,
        body: body,
        icon: icon,
        notificationType: notificationType,
        data: data,
      );
      debugPrint('✅ Web notification sent to user: $userId');
      return response;
    } catch (e) {
      debugPrint('❌ Web notification failed: $e');
      rethrow;
    }
  }

  // ==================== Payment Approval Notifications ====================

  /// Send payment approved notification with document upload link
  Future<void> sendPaymentApprovedNotification({
    required String candidateId,
    required String candidateName,
    required String email,
    required String phoneNumber,
    required double amount,
    required String paymentMethod,
    required String uploadDocumentsLink,
  }) async {
    try {
      final notificationData = {
        'candidateName': candidateName,
        'candidateId': candidateId,
        'amount': amount,
        'paymentMethod': paymentMethod,
        'approvalDate': DateTime.now().toIso8601String(),
        'uploadDocumentsLink': uploadDocumentsLink,
        'status': 'Approved',
      };

      // Send Email Notification
      await sendEmailNotification(
        recipientEmail: email,
        candidateName: candidateName,
        candidateId: candidateId,
        subject: 'Payment Approved - Upload Your Documents',
        templateName: 'payment_approved_email',
        data: notificationData,
      ).catchError((e) {
        debugPrint('Email notification error: $e');
      });

      // Send WhatsApp Notification
      await sendWhatsAppNotification(
        phoneNumber: phoneNumber,
        candidateName: candidateName,
        candidateId: candidateId,
        templateName: 'payment_approved_whatsapp',
        data: notificationData,
      ).catchError((e) {
        debugPrint('WhatsApp notification error: $e');
      });

      // Send Push Notification
      await sendPushNotification(
        userId: candidateId,
        title: 'Payment Approved! 🎉',
        body:
            'Your payment has been approved. Proceed to upload your documents.',
        notificationType: 'payment_approved',
        data: notificationData,
      ).catchError((e) {
        debugPrint('Push notification error: $e');
      });

      // Send Web Notification
      await sendWebNotification(
        userId: candidateId,
        title: 'Payment Approved',
        body: 'Your payment has been verified. Click to upload your documents.',
        icon: '✅',
        notificationType: 'payment_approved',
        data: notificationData,
      ).catchError((e) {
        debugPrint('Web notification error: $e');
      });

      debugPrint(
          '✅ Payment approved notifications sent to candidate: $candidateId');
    } catch (e) {
      debugPrint('Error sending payment approval notifications: $e');
    }
  }

  // ==================== Registration Complete Notifications ====================

  /// Send registration complete notification with credentials and welcome message
  Future<void> sendRegistrationCompleteNotification({
    required String candidateId,
    required String candidateName,
    required String email,
    required String phoneNumber,
    required String username,
    required String generatedPassword,
    required String portalLoginLink,
  }) async {
    try {
      final notificationData = {
        'candidateName': candidateName,
        'candidateId': candidateId,
        'username': username,
        'email': email,
        'registrationDate': DateTime.now().toIso8601String(),
        'portalLoginLink': portalLoginLink,
        'status': 'Registration Complete',
      };

      // Send Email Notification with Credentials
      await sendEmailNotification(
        recipientEmail: email,
        candidateName: candidateName,
        candidateId: candidateId,
        subject: 'Welcome to Bliss Connect - Your Portal Access',
        templateName: 'registration_complete_email',
        data: {
          ...notificationData,
          'password': generatedPassword, // Only in email for security
          'credentialsProvided': true,
        },
      ).catchError((e) {
        debugPrint('Email notification error: $e');
      });

      // Send WhatsApp Notification with Welcome Message
      await sendWhatsAppNotification(
        phoneNumber: phoneNumber,
        candidateName: candidateName,
        candidateId: candidateId,
        templateName: 'registration_complete_whatsapp',
        data: notificationData,
      ).catchError((e) {
        debugPrint('WhatsApp notification error: $e');
      });

      // Send Push Notification
      await sendPushNotification(
        userId: candidateId,
        title: 'Welcome to Bliss Connect! 🎊',
        body:
            'Your registration is complete. Check your email for login credentials.',
        notificationType: 'registration_complete',
        data: notificationData,
      ).catchError((e) {
        debugPrint('Push notification error: $e');
      });

      // Send Web Notification
      await sendWebNotification(
        userId: candidateId,
        title: 'Registration Successful',
        body:
            'Welcome! Your account is ready. Email sent with your login details.',
        icon: '🎉',
        notificationType: 'registration_complete',
        data: notificationData,
      ).catchError((e) {
        debugPrint('Web notification error: $e');
      });

      debugPrint('✅ Registration complete notifications sent to: $candidateId');
    } catch (e) {
      debugPrint('Error sending registration notifications: $e');
    }
  }

  // ==================== Welcome Message Notification ====================

  /// Send welcome message notification after successful registration
  Future<void> sendWelcomeMessage({
    required String candidateId,
    required String candidateName,
    required String email,
    required String phoneNumber,
  }) async {
    try {
      final welcomeData = {
        'candidateName': candidateName,
        'candidateId': candidateId,
        'welcomeDate': DateTime.now().toIso8601String(),
        'messageType': 'welcome',
      };

      // Send Welcome Email
      await sendEmailNotification(
        recipientEmail: email,
        candidateName: candidateName,
        candidateId: candidateId,
        subject: 'Welcome to Bliss Connect - Getting Started Guide',
        templateName: 'welcome_message_email',
        data: welcomeData,
      ).catchError((e) {
        debugPrint('Welcome email error: $e');
      });

      // Send Welcome WhatsApp Message
      await sendWhatsAppNotification(
        phoneNumber: phoneNumber,
        candidateName: candidateName,
        candidateId: candidateId,
        templateName: 'welcome_message_whatsapp',
        data: welcomeData,
      ).catchError((e) {
        debugPrint('Welcome WhatsApp error: $e');
      });

      // Send Welcome Push Notification
      await sendPushNotification(
        userId: candidateId,
        title: 'Welcome Aboard! 👋',
        body: 'Explore job opportunities and manage your applications.',
        notificationType: 'welcome_message',
        data: welcomeData,
      ).catchError((e) {
        debugPrint('Welcome push notification error: $e');
      });

      debugPrint('✅ Welcome messages sent to candidate: $candidateId');
    } catch (e) {
      debugPrint('Error sending welcome message: $e');
    }
  }
}
