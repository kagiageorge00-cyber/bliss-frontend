import 'package:flutter/material.dart';
import 'package:bliss_mobile/services/notification_service.dart';
import 'package:bliss_mobile/services/api_client.dart';

class AdminPaymentApprovalHandler {
  final NotificationService _notificationService = NotificationService();
  final ApiClient _api = ApiClient();

  /// Handle payment approval by admin/staff
  /// This is called when admin approves a candidate's payment
  Future<Map<String, dynamic>> approvePayment({
    required String candidateId,
    required String candidateName,
    required String email,
    required String phoneNumber,
    required double amount,
    required String paymentMethod,
    required String approvedBy, // Admin/Staff ID
    String? notes,
  }) async {
    try {
      debugPrint('📋 Processing payment approval for candidate: $candidateId');

      // Generate upload documents link
      final uploadDocumentsLink =
          'https://blissconnect.app/candidate/$candidateId/upload-documents';

      // 1. Update payment status to approved in database
      final approvalData = {
        'candidateId': candidateId,
        'status': 'approved',
        'approvedBy': approvedBy,
        'approvalDate': DateTime.now().toIso8601String(),
        'notes': notes,
      };

      final updateResponse = await _api.updatePaymentStatus(
        candidateId: candidateId,
        status: 'approved',
        data: approvalData,
      );

      if (updateResponse['success'] != true) {
        throw Exception(
            'Failed to update payment status: ${updateResponse['error']}');
      }

      // 2. Send multi-channel notification to candidate
      await _notificationService.sendPaymentApprovedNotification(
        candidateId: candidateId,
        candidateName: candidateName,
        email: email,
        phoneNumber: phoneNumber,
        amount: amount,
        paymentMethod: paymentMethod,
        uploadDocumentsLink: uploadDocumentsLink,
      );

      // 3. Log the approval action
      await _logAdminAction(
        adminId: approvedBy,
        action: 'payment_approved',
        candidateId: candidateId,
        details: approvalData,
      );

      debugPrint(
          '✅ Payment approved and notifications sent for candidate: $candidateId');

      return {
        'success': true,
        'candidateId': candidateId,
        'uploadDocumentsLink': uploadDocumentsLink,
        'message': 'Payment approved and notifications sent to candidate',
      };
    } catch (e) {
      debugPrint('❌ Error approving payment: $e');
      return {
        'success': false,
        'error': e.toString(),
        'message': 'Failed to approve payment',
      };
    }
  }

  /// Handle payment rejection by admin/staff
  Future<Map<String, dynamic>> rejectPayment({
    required String candidateId,
    required String candidateName,
    required String email,
    required String phoneNumber,
    required String rejectionReason,
    required String rejectedBy, // Admin/Staff ID
  }) async {
    try {
      debugPrint('📋 Processing payment rejection for candidate: $candidateId');

      // 1. Update payment status to rejected
      final rejectionData = {
        'candidateId': candidateId,
        'status': 'rejected',
        'rejectedBy': rejectedBy,
        'rejectionReason': rejectionReason,
        'rejectionDate': DateTime.now().toIso8601String(),
      };

      final updateResponse = await _api.updatePaymentStatus(
        candidateId: candidateId,
        status: 'rejected',
        data: rejectionData,
      );

      if (updateResponse['success'] != true) {
        throw Exception(
            'Failed to update payment status: ${updateResponse['error']}');
      }

      // 2. Send rejection notification
      await _sendPaymentRejectionNotification(
        candidateId: candidateId,
        candidateName: candidateName,
        email: email,
        phoneNumber: phoneNumber,
        rejectionReason: rejectionReason,
      );

      // 3. Log the rejection action
      await _logAdminAction(
        adminId: rejectedBy,
        action: 'payment_rejected',
        candidateId: candidateId,
        details: rejectionData,
      );

      debugPrint(
          '✅ Payment rejected and notifications sent for candidate: $candidateId');

      return {
        'success': true,
        'candidateId': candidateId,
        'message': 'Payment rejected and candidate notified',
      };
    } catch (e) {
      debugPrint('❌ Error rejecting payment: $e');
      return {
        'success': false,
        'error': e.toString(),
        'message': 'Failed to reject payment',
      };
    }
  }

  /// Send payment rejection notification
  Future<void> _sendPaymentRejectionNotification({
    required String candidateId,
    required String candidateName,
    required String email,
    required String phoneNumber,
    required String rejectionReason,
  }) async {
    try {
      final rejectionData = {
        'candidateName': candidateName,
        'candidateId': candidateId,
        'rejectionReason': rejectionReason,
        'rejectionDate': DateTime.now().toIso8601String(),
        'status': 'Rejected',
      };

      // Send Email
      await _notificationService
          .sendEmailNotification(
        recipientEmail: email,
        candidateName: candidateName,
        candidateId: candidateId,
        subject: 'Payment Review - Action Required',
        templateName: 'payment_rejected_email',
        data: rejectionData,
      )
          .catchError((e) {
        debugPrint('Email notification error: $e');
      });

      // Send WhatsApp
      await _notificationService
          .sendWhatsAppNotification(
        phoneNumber: phoneNumber,
        candidateName: candidateName,
        candidateId: candidateId,
        templateName: 'payment_rejected_whatsapp',
        data: rejectionData,
      )
          .catchError((e) {
        debugPrint('WhatsApp notification error: $e');
      });

      // Send Push Notification
      await _notificationService
          .sendPushNotification(
        userId: candidateId,
        title: 'Payment Review Required',
        body:
            'Your payment requires additional verification. Please contact support.',
        notificationType: 'payment_rejected',
        data: rejectionData,
      )
          .catchError((e) {
        debugPrint('Push notification error: $e');
      });

      debugPrint('✅ Payment rejection notifications sent');
    } catch (e) {
      debugPrint('Error sending rejection notifications: $e');
    }
  }

  /// Log admin action for audit trail
  Future<void> _logAdminAction({
    required String adminId,
    required String action,
    required String candidateId,
    required Map<String, dynamic> details,
  }) async {
    try {
      await _api.logAdminAction(
        adminId: adminId,
        action: action,
        candidateId: candidateId,
        details: details,
      );
      debugPrint('✅ Admin action logged: $action');
    } catch (e) {
      debugPrint('❌ Error logging admin action: $e');
    }
  }
}
