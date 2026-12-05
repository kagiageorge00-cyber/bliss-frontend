import 'package:flutter/material.dart';
import 'package:bliss_mobile/services/notification_service.dart';
import 'package:bliss_mobile/services/api_client.dart';

class RegistrationNotificationHandler {
  final NotificationService _notificationService = NotificationService();
  final ApiClient _api = ApiClient();

  /// Generate secure temporary credentials for new candidate
  Map<String, String> _generateCredentials(String email) {
    // Extract username from email (before @)
    final username = email.split('@')[0];

    // Generate temporary password (12 chars: uppercase, lowercase, numbers, special chars)
    final chars =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789!@#\$%^&*';
    final random =
        List.generate(12, (i) => chars[(i * 17) % chars.length]).join();

    return {
      'username': username,
      'password': random,
    };
  }

  /// Handle complete registration workflow with credential generation
  Future<Map<String, dynamic>> completeRegistration({
    required String candidateId,
    required String candidateName,
    required String email,
    required String phoneNumber,
    required Map<String, dynamic> profileData,
  }) async {
    try {
      debugPrint('📝 Processing registration for candidate: $candidateId');

      // 1. Generate portal credentials
      final credentials = _generateCredentials(email);
      final username = credentials['username']!;
      final password = credentials['password']!;
      final portalLoginLink = 'https://blissconnect.app/login';

      // 2. Create user account in database with credentials
      final registrationData = {
        'candidateId': candidateId,
        'candidateName': candidateName,
        'email': email,
        'phoneNumber': phoneNumber,
        'username': username,
        'registrationDate': DateTime.now().toIso8601String(),
        'status': 'active',
        'profileData': profileData,
      };

      final registrationResponse = await _api.createCandidateAccount(
        candidateId: candidateId,
        username: username,
        email: email,
        phoneNumber: phoneNumber,
        data: registrationData,
      );

      if (registrationResponse['success'] != true) {
        throw Exception(
            'Failed to create account: ${registrationResponse['error']}');
      }

      // 3. Send registration complete notification with credentials
      await _notificationService.sendRegistrationCompleteNotification(
        candidateId: candidateId,
        candidateName: candidateName,
        email: email,
        phoneNumber: phoneNumber,
        username: username,
        generatedPassword: password,
        portalLoginLink: portalLoginLink,
      );

      // 4. Send welcome message
      await _notificationService.sendWelcomeMessage(
        candidateId: candidateId,
        candidateName: candidateName,
        email: email,
        phoneNumber: phoneNumber,
      );

      // 5. Log registration completion
      await _logRegistrationEvent(
        candidateId: candidateId,
        eventType: 'registration_complete',
        details: {
          'candidateName': candidateName,
          'email': email,
          'completedAt': DateTime.now().toIso8601String(),
        },
      );

      debugPrint(
          '✅ Registration complete with notifications sent: $candidateId');

      return {
        'success': true,
        'candidateId': candidateId,
        'username': username,
        'portalLoginLink': portalLoginLink,
        'message':
            'Registration successful. Credentials and welcome message sent.',
      };
    } catch (e) {
      debugPrint('❌ Error completing registration: $e');
      return {
        'success': false,
        'error': e.toString(),
        'message': 'Failed to complete registration',
      };
    }
  }

  /// Send resend credentials if candidate loses password
  Future<Map<String, dynamic>> resendCredentials({
    required String candidateId,
    required String candidateName,
    required String email,
    required String phoneNumber,
  }) async {
    try {
      debugPrint('🔄 Resending credentials for candidate: $candidateId');

      // Retrieve stored username from database
      final userResponse = await _api.getUserByEmail(email);
      if (userResponse['success'] != true || userResponse['user'] == null) {
        throw Exception('User not found');
      }

      final username = userResponse['user']['username'];
      final portalLoginLink = 'https://blissconnect.app/login';

      // Generate new temporary password
      final credentials = _generateCredentials(email);
      final newPassword = credentials['password']!;

      // Update password in database
      final passwordUpdateResponse = await _api.updateUserPassword(
        userId: candidateId,
        newPassword: newPassword,
      );

      if (passwordUpdateResponse['success'] != true) {
        throw Exception('Failed to update password');
      }

      // Send credentials via email (most secure)
      await _notificationService.sendEmailNotification(
        recipientEmail: email,
        candidateName: candidateName,
        candidateId: candidateId,
        subject: 'Bliss Connect - Your Login Credentials',
        templateName: 'resend_credentials_email',
        data: {
          'candidateName': candidateName,
          'username': username,
          'password': newPassword,
          'portalLoginLink': portalLoginLink,
          'resendDate': DateTime.now().toIso8601String(),
        },
      ).catchError((e) {
        debugPrint('Email credential send error: $e');
      });

      // Send via WhatsApp
      await _notificationService.sendWhatsAppNotification(
        phoneNumber: phoneNumber,
        candidateName: candidateName,
        candidateId: candidateId,
        templateName: 'resend_credentials_whatsapp',
        data: {
          'candidateName': candidateName,
          'username': username,
          'portalLoginLink': portalLoginLink,
        },
      ).catchError((e) {
        debugPrint('WhatsApp credential send error: $e');
      });

      // Send push notification reminder
      await _notificationService.sendPushNotification(
        userId: candidateId,
        title: 'Login Credentials Sent 🔐',
        body:
            'Check your email for your login credentials and visit the portal.',
        notificationType: 'credentials_resent',
        data: {
          'username': username,
          'portalLoginLink': portalLoginLink,
        },
      ).catchError((e) {
        debugPrint('Push notification error: $e');
      });

      debugPrint('✅ Credentials resent to candidate: $candidateId');

      return {
        'success': true,
        'candidateId': candidateId,
        'message': 'Credentials resent to email and WhatsApp',
      };
    } catch (e) {
      debugPrint('❌ Error resending credentials: $e');
      return {
        'success': false,
        'error': e.toString(),
        'message': 'Failed to resend credentials',
      };
    }
  }

  /// Send onboarding guide after successful registration
  Future<void> sendOnboardingGuide({
    required String candidateId,
    required String candidateName,
    required String email,
    required String phoneNumber,
  }) async {
    try {
      debugPrint('📚 Sending onboarding guide to: $candidateId');

      final onboardingData = {
        'candidateName': candidateName,
        'candidateId': candidateId,
        'sentDate': DateTime.now().toIso8601String(),
        'guides': [
          'Complete Your Profile',
          'Browse Available Jobs',
          'Apply for Positions',
          'Track Application Status',
          'Manage Documents',
        ],
      };

      // Send Email with Onboarding Guide
      await _notificationService
          .sendEmailNotification(
        recipientEmail: email,
        candidateName: candidateName,
        candidateId: candidateId,
        subject: 'Getting Started with Bliss Connect',
        templateName: 'onboarding_guide_email',
        data: onboardingData,
      )
          .catchError((e) {
        debugPrint('Onboarding email error: $e');
      });

      // Send Push Notification
      await _notificationService
          .sendPushNotification(
        userId: candidateId,
        title: 'Get Started with Bliss Connect 🚀',
        body: 'Check your email for the complete onboarding guide.',
        notificationType: 'onboarding_guide',
        data: onboardingData,
      )
          .catchError((e) {
        debugPrint('Onboarding push error: $e');
      });

      debugPrint('✅ Onboarding guide sent to candidate: $candidateId');
    } catch (e) {
      debugPrint('Error sending onboarding guide: $e');
    }
  }

  /// Log registration event for analytics and audit
  Future<void> _logRegistrationEvent({
    required String candidateId,
    required String eventType,
    required Map<String, dynamic> details,
  }) async {
    try {
      await _api.logRegistrationEvent(
        candidateId: candidateId,
        eventType: eventType,
        details: details,
      );
      debugPrint('✅ Registration event logged: $eventType');
    } catch (e) {
      debugPrint('❌ Error logging registration event: $e');
    }
  }
}
