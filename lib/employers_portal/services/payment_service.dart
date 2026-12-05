import 'dart:typed_data';

import '../models/payment_model.dart';
import 'api_client.dart';

class PaymentService {
  PaymentService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  Future<bool> isDeploymentPaymentApproved(String deploymentId) async {
    final result = await _apiClient.getDeploymentDetails(deploymentId);
    final deployment = result['data'];
    final status = deployment is Map
        ? deployment['paymentStatus']?.toString().trim().toLowerCase()
        : null;

    return result['success'] == true &&
        const {'approved', 'verified', 'completed', 'paid'}.contains(status);
  }

  Future<Map<String, dynamic>> uploadDeploymentReceipt({
    String? filePath,
    Uint8List? fileBytes,
    required String fileName,
  }) =>
      _apiClient.uploadDeploymentReceipt(
        filePath: filePath,
        fileBytes: fileBytes,
        fileName: fileName,
      );

  Future<Map<String, dynamic>> processDeploymentPayment({
    required String deploymentId,
    required double amount,
    required String paymentMethod,
    required double grossSalary,
    required String candidateName,
    required String referenceNumber,
    required String? receiptUrl,
    required bool isInternational,
  }) async {
    final response = await _apiClient.processDeploymentPayment(
      deploymentId: deploymentId,
      amount: amount,
      paymentMethod: paymentMethod,
      grossSalary: grossSalary,
      candidateName: candidateName,
      referenceNumber: referenceNumber,
      receiptUrl: receiptUrl,
      isInternational: isInternational,
    );
    if (response['success'] == true) {
      return {
        ...response,
        'paymentId': response['payment']?['paymentId'] ?? '',
      };
    }
    return response;
  }

  Future<Map<String, dynamic>> getReleasedCandidateDocuments(
          String deploymentId) =>
      _apiClient.getReleasedCandidateDocuments(deploymentId);

  /// Process a payment
  Future<Map<String, dynamic>> processPayment(PaymentModel payment) async {
    try {
      final response = await _apiClient.post(
        '/api/deployment/payment',
        body: payment.toJson(),
      );

      if (response['success'] == true) {
        return {
          'success': true,
          'paymentId':
              response['data']?['id'] ?? response['data']?['_id'] ?? '',
          'status': response['data']?['status'] ?? 'completed',
          'receipt': response['data']?['receipt'] ?? '',
        };
      } else {
        return {
          'success': false,
          'error': response['error'] ?? 'Payment processing failed',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Payment error: $e',
      };
    }
  }

  /// Get payment by ID
  Future<Map<String, dynamic>> getPayment(String paymentId) async {
    try {
      final response = await _apiClient.get('/api/payments/$paymentId');

      if (response['success'] == true && response['data'] != null) {
        return {
          'success': true,
          'payment': PaymentModel.fromJson(response['data']),
        };
      } else {
        return {
          'success': false,
          'error': response['error'] ?? 'Failed to fetch payment',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Error: $e',
      };
    }
  }

  /// Get all payments for an employer
  Future<Map<String, dynamic>> getEmployerPayments(String employerId) async {
    try {
      final response =
          await _apiClient.get('/api/employers/$employerId/payments');

      if (response['success'] == true && response['data'] != null) {
        final payments = (response['data'] as List)
            .map((p) => PaymentModel.fromJson(p as Map<String, dynamic>))
            .toList();
        return {
          'success': true,
          'payments': payments,
          'total': response['total'] ?? payments.length,
        };
      } else {
        return {
          'success': false,
          'error': response['error'] ?? 'Failed to fetch payments',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Error: $e',
      };
    }
  }

  /// Verify payment status
  Future<Map<String, dynamic>> verifyPayment(String paymentId) async {
    try {
      final response = await _apiClient.post(
        '/api/payments/$paymentId/verify',
        body: {},
      );

      if (response['success'] == true) {
        return {
          'success': true,
          'status': response['data']?['status'] ?? 'completed',
          'verified': response['data']?['verified'] ?? false,
        };
      } else {
        return {
          'success': false,
          'error': response['error'] ?? 'Payment verification failed',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Verification error: $e',
      };
    }
  }

  /// Get payment receipt
  Future<Map<String, dynamic>> getPaymentReceipt(String paymentId) async {
    try {
      final response = await _apiClient.get('/api/payments/$paymentId/receipt');

      if (response['success'] == true && response['data'] != null) {
        return {
          'success': true,
          'receipt': response['data'],
        };
      } else {
        return {
          'success': false,
          'error': response['error'] ?? 'Failed to fetch receipt',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Error: $e',
      };
    }
  }

  /// Refund a payment
  Future<Map<String, dynamic>> refundPayment(
    String paymentId,
    String reason,
  ) async {
    try {
      final response = await _apiClient.post(
        '/api/payments/$paymentId/refund',
        body: {'reason': reason},
      );

      if (response['success'] == true) {
        return {
          'success': true,
          'refundId': response['data']?['refundId'] ?? '',
          'status': response['data']?['status'] ?? 'refunded',
        };
      } else {
        return {
          'success': false,
          'error': response['error'] ?? 'Refund failed',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Refund error: $e',
      };
    }
  }
}
