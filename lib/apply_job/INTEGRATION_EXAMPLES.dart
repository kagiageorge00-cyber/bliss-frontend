// =============================================================================
// INTEGRATION EXAMPLES - Notification Handlers
// =============================================================================
// This file contains copy-paste ready code snippets for integrating the
// notification handlers into your existing screens.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:bliss_mobile/services/registration_notification_handler.dart';
import 'package:bliss_mobile/services/admin_payment_approval_handler.dart';
import 'package:bliss_mobile/services/api_client.dart';

// =============================================================================
// SCENARIO 1: Registration Completion (Candidate Form Submission)
// =============================================================================
// Integrate into: lib/apply_job/candidate_form_screen.dart
// Location: After successful payment verification and form submission
// =============================================================================

class CandidateFormScreenIntegrationExample {
  /// Example: Complete registration after candidate submits all documents
  /// Call this after _submit() succeeds and payment is verified
  Future<void> onRegistrationComplete({
    required BuildContext context,
    required String candidateId,
    required String candidateName,
    required String email,
    required String phoneNumber,
  }) async {
    final handler = RegistrationNotificationHandler();

    // Collect profile data from form
    final profileData = {
      'jobTitle': 'Software Engineer', // From form controller
      'yearsExperience': '3',
      'location': 'Nairobi, Kenya',
      'skills': ['Flutter', 'Dart', 'Firebase'],
    };

    // Call the registration handler
    final result = await handler.completeRegistration(
      candidateId: candidateId,
      candidateName: candidateName,
      email: email,
      phoneNumber: phoneNumber,
      profileData: profileData,
    );

    if (result['success']) {
      // Show success message with portal link
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Registration successful! Check your email for login details.',
          ),
          duration: const Duration(seconds: 5),
        ),
      );

      // Navigate to success screen with credentials
      if (!context.mounted) return;
      Navigator.pushNamed(
        context,
        '/registration-success',
        arguments: {
          'candidateId': result['candidateId'],
          'username': result['username'],
          'portalLink': result['portalLoginLink'],
        },
      );
    } else {
      // Handle error
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Registration error: ${result['error']}'),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  /// Example: Resend credentials if candidate forgot password
  /// Call this from a "Forgot Password" screen
  Future<void> onCredentialsResend({
    required BuildContext context,
    required String candidateId,
    required String candidateName,
    required String email,
    required String phoneNumber,
  }) async {
    final handler = RegistrationNotificationHandler();

    final result = await handler.resendCredentials(
      candidateId: candidateId,
      candidateName: candidateName,
      email: email,
      phoneNumber: phoneNumber,
    );

    if (result['success']) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Credentials sent to your email and WhatsApp'),
          duration: Duration(seconds: 3),
        ),
      );
    } else {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${result['error']}'),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  /// Example: Send onboarding guide to new candidate
  /// Call this after registration is complete
  Future<void> onSendOnboarding({
    required String candidateId,
    required String candidateName,
    required String email,
    required String phoneNumber,
  }) async {
    final handler = RegistrationNotificationHandler();

    await handler.sendOnboardingGuide(
      candidateId: candidateId,
      candidateName: candidateName,
      email: email,
      phoneNumber: phoneNumber,
    );

    debugPrint('Onboarding guide sent to: $candidateName');
  }
}

// =============================================================================
// SCENARIO 2: Payment Approval (Admin Panel)
// =============================================================================
// Integrate into: Admin payment management screen
// Location: When admin clicks "Approve Payment" button
// =============================================================================

class AdminPaymentApprovalScreenIntegrationExample {
  /// Example: Admin approves candidate payment
  /// Call this when admin clicks the approve button in payment list
  Future<void> onApprovePaymentClick({
    required BuildContext context,
    required String candidateId,
    required String candidateName,
    required String email,
    required String phoneNumber,
    required double paymentAmount,
    required String paymentMethod,
    required String adminId, // Current admin user ID
    String? approvalNotes,
  }) async {
    final handler = AdminPaymentApprovalHandler();

    // Trigger the approval workflow
    final result = await handler.approvePayment(
      candidateId: candidateId,
      candidateName: candidateName,
      email: email,
      phoneNumber: phoneNumber,
      amount: paymentAmount,
      paymentMethod: paymentMethod,
      approvedBy: adminId,
      notes: approvalNotes,
    );

    if (result['success']) {
      if (!context.mounted) return;

      // Show success feedback
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Payment approved! Candidate will receive notification with document upload link.',
          ),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 4),
        ),
      );

      // Log the success for admin dashboard
      debugPrint('✅ Payment approved for candidate: $candidateId');
      debugPrint('Document upload link: ${result['uploadDocumentsLink']}');

      // Refresh the payment list
      // Call your payment list refresh method here
      // await _refreshPaymentsList();
    } else {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Approval failed: ${result['error']}'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  /// Example: Admin rejects candidate payment
  /// Call this when admin clicks "Reject Payment" button
  Future<void> onRejectPaymentClick({
    required BuildContext context,
    required String candidateId,
    required String candidateName,
    required String email,
    required String phoneNumber,
    required String rejectionReason,
    required String adminId, // Current admin user ID
  }) async {
    final handler = AdminPaymentApprovalHandler();

    // Trigger the rejection workflow
    final result = await handler.rejectPayment(
      candidateId: candidateId,
      candidateName: candidateName,
      email: email,
      phoneNumber: phoneNumber,
      rejectionReason: rejectionReason,
      rejectedBy: adminId,
    );

    if (result['success']) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Payment rejected. Candidate notified with reason.',
          ),
          backgroundColor: Colors.orange,
          duration: const Duration(seconds: 4),
        ),
      );

      debugPrint('Payment rejected for candidate: $candidateId');
      debugPrint('Reason: $rejectionReason');

      // Refresh the payment list
      // await _refreshPaymentsList();
    } else {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Rejection failed: ${result['error']}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  /// Example: Build admin payment list item with action buttons
  /// Shows approve/reject buttons for each pending payment
  Widget buildPaymentListItem({
    required String candidateId,
    required String candidateName,
    required String email,
    required String phoneNumber,
    required double amount,
    required String paymentMethod,
    required String adminId,
    required VoidCallback onApprove,
    required VoidCallback onReject,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              candidateName,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text('Amount: Ksh ${amount.toStringAsFixed(2)}'),
            Text('Method: $paymentMethod'),
            Text('Status: Pending Approval'),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton.icon(
                  onPressed: onApprove,
                  icon: const Icon(Icons.check_circle),
                  label: const Text('Approve'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: onReject,
                  icon: const Icon(Icons.cancel),
                  label: const Text('Reject'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// SCENARIO 3: Complete Payment Flow with Notifications
// =============================================================================
// This combines both payment submission and registration completion
// =============================================================================

class CompletePaymentFlowExample {
  final ApiClient _api = ApiClient();
  final RegistrationNotificationHandler _registrationHandler =
      RegistrationNotificationHandler();

  /// Example: Complete payment flow from payment screen to registration
  /// This is called after candidate successfully submits payment
  Future<void> handlePaymentSuccess({
    required BuildContext context,
    required String candidateId,
    required String candidateName,
    required String email,
    required String phoneNumber,
    required double amount,
    required String paymentMethod,
  }) async {
    try {
      // Step 1: Verify payment was processed
      final paymentVerified = await _api.verifyIntaSendPayment(
        candidateId: candidateId,
      );

      if (paymentVerified['success'] != true) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Payment verification failed')),
        );
        return;
      }

      // Step 2: After payment is verified, trigger registration
      // This would normally happen after payment success screen
      // or through a backend webhook

      final profileData = {
        'candidateName': candidateName,
        'email': email,
        'phoneNumber': phoneNumber,
        'paymentMethod': paymentMethod,
        'paymentAmount': amount,
      };

      final result = await _registrationHandler.completeRegistration(
        candidateId: candidateId,
        candidateName: candidateName,
        email: email,
        phoneNumber: phoneNumber,
        profileData: profileData,
      );

      if (!context.mounted) return;

      if (result['success']) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Payment verified! Registration complete.'),
            duration: Duration(seconds: 3),
          ),
        );

        // Navigate to success screen
        Navigator.pushNamed(
          context,
          '/registration-success',
          arguments: {
            'candidateId': result['candidateId'],
            'username': result['username'],
            'portalLink': result['portalLoginLink'],
          },
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${result['error']}')),
        );
      }
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    }
  }
}

// =============================================================================
// SCENARIO 4: Dialog Boxes for Admins
// =============================================================================
// Pre-built dialogs for common admin workflows
// =============================================================================

class AdminDialogsExample {
  /// Show dialog to approve payment with optional notes
  static Future<Map<String, dynamic>?> showApprovalDialog(
    BuildContext context,
  ) async {
    final notesController = TextEditingController();

    return showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Approve Payment'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Add approval notes (optional):'),
            const SizedBox(height: 8),
            TextField(
              controller: notesController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'E.g., Payment verified, documents ready',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context, {
                'approved': true,
                'notes': notesController.text,
              });
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('Approve'),
          ),
        ],
      ),
    );
  }

  /// Show dialog to reject payment with reason
  static Future<Map<String, dynamic>?> showRejectionDialog(
    BuildContext context,
  ) async {
    final reasonController = TextEditingController();
    String selectedReason = 'Insufficient documentation';

    return showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Reject Payment'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Select rejection reason:'),
              const SizedBox(height: 8),
              DropdownButton<String>(
                isExpanded: true,
                value: selectedReason,
                items: [
                  'Insufficient documentation',
                  'Invalid payment method',
                  'Duplicate payment',
                  'Amount mismatch',
                  'Other',
                ]
                    .map((reason) => DropdownMenuItem(
                          value: reason,
                          child: Text(reason),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() => selectedReason = value ?? selectedReason);
                },
              ),
              const SizedBox(height: 12),
              if (selectedReason == 'Other')
                TextField(
                  controller: reasonController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    hintText: 'Provide custom reason',
                    border: OutlineInputBorder(),
                  ),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final reason = selectedReason == 'Other'
                    ? reasonController.text
                    : selectedReason;
                Navigator.pop(context, {
                  'rejected': true,
                  'reason': reason,
                });
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Reject'),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// SCENARIO 5: Webhook/Backend Integration
// =============================================================================
// How to trigger notifications from backend webhooks
// =============================================================================

class WebhookIntegrationExample {
  final RegistrationNotificationHandler _registrationHandler =
      RegistrationNotificationHandler();
  final AdminPaymentApprovalHandler _approvalHandler =
      AdminPaymentApprovalHandler();

  /// Example: Process webhook from payment gateway
  /// This would be called from your backend when payment is confirmed
  Future<void> handlePaymentWebhook({
    required String candidateId,
    required String candidateName,
    required String email,
    required String phoneNumber,
    required double amount,
    required String paymentMethod,
  }) async {
    try {
      // Step 1: Verify webhook authenticity
      // (Add your webhook signature verification here)

      // Step 2: Trigger registration notifications
      await _registrationHandler.completeRegistration(
        candidateId: candidateId,
        candidateName: candidateName,
        email: email,
        phoneNumber: phoneNumber,
        profileData: {
          'paymentMethod': paymentMethod,
          'paymentAmount': amount,
        },
      );

      debugPrint('✅ Registration workflow triggered via webhook');
    } catch (e) {
      debugPrint('❌ Webhook processing error: $e');
      // Log to error tracking service
    }
  }

  /// Example: Process admin approval webhook
  /// Called when admin approves payment via backend API
  Future<void> handleAdminApprovalWebhook({
    required String candidateId,
    required String candidateName,
    required String email,
    required String phoneNumber,
    required double amount,
    required String paymentMethod,
    required String adminId,
  }) async {
    try {
      // Trigger approval notifications
      await _approvalHandler.approvePayment(
        candidateId: candidateId,
        candidateName: candidateName,
        email: email,
        phoneNumber: phoneNumber,
        amount: amount,
        paymentMethod: paymentMethod,
        approvedBy: adminId,
      );

      debugPrint('✅ Payment approval notifications sent via webhook');
    } catch (e) {
      debugPrint('❌ Approval webhook error: $e');
    }
  }
}

// =============================================================================
// SCENARIO 6: Error Handling & Logging
// =============================================================================
// Best practices for production deployment
// =============================================================================

class ProductionBestPractices {
  /// Wrap notification calls with comprehensive error handling
  static Future<bool> sendNotificationSafely({
    required Future<Map<String, dynamic>> Function() notificationFuture,
    required String actionDescription,
    required BuildContext? context,
  }) async {
    try {
      debugPrint('📨 Sending: $actionDescription...');

      final result = await notificationFuture();

      if (result['success'] == true) {
        debugPrint('✅ Success: $actionDescription');

        if (context?.mounted ?? false) {
          ScaffoldMessenger.of(context!).showSnackBar(
            SnackBar(content: Text('$actionDescription completed')),
          );
        }
        return true;
      } else {
        debugPrint('❌ Failed: $actionDescription - ${result['error']}');

        if (context?.mounted ?? false) {
          ScaffoldMessenger.of(context!).showSnackBar(
            SnackBar(
              content: Text('Error: ${result['error']}'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return false;
      }
    } catch (e) {
      debugPrint('❌ Exception in $actionDescription: $e');

      if (context?.mounted ?? false) {
        ScaffoldMessenger.of(context!).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }

      // Log to error tracking (Sentry, Crashlytics, etc.)
      // await ErrorTracker.captureException(e);

      return false;
    }
  }

  /// Log notification events for analytics
  static Future<void> logNotificationEvent({
    required String eventType,
    required String candidateId,
    required Map<String, dynamic> metadata,
  }) async {
    try {
      final timestamp = DateTime.now().toIso8601String();
      final logData = {
        'event': eventType,
        'candidateId': candidateId,
        'timestamp': timestamp,
        ...metadata,
      };

      debugPrint('📊 Logging event: $eventType for $candidateId');

      // Send to analytics backend
      // await _api.logEvent(logData);
    } catch (e) {
      debugPrint('Error logging event: $e');
    }
  }
}

// =============================================================================
// END OF INTEGRATION EXAMPLES
// =============================================================================
