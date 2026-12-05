import 'package:bliss_mobile/services/api_client.dart';
import 'package:flutter/material.dart';

class PaymentService {
  final ApiClient _api;

  PaymentService({ApiClient? api}) : _api = api ?? ApiClient();

  Future<String> createPaymentIntent({
    required String candidateId,
    required double amount,
    required String paymentMethod,
    required String title,
  }) async {
    final response = await createCheckoutSession(
      candidateId: candidateId,
      amount: amount,
      paymentMethod: paymentMethod,
      title: title,
      email: '',
      fullName: '',
      phoneNumber: '',
    );

    if (response['success'] == true && response['paymentId'] != null) {
      return response['paymentId'].toString();
    }

    throw Exception(response['error'] ?? 'Unable to create payment intent');
  }

  Future<bool> submitPayment({
    required BuildContext context,
    required String intentId,
    required String candidateId,
    required double amount,
    required String paymentMethod,
    required String title,
    required String phoneNumber,
    required String email,
    required String fullName,
    required String flutterwavePublicKey,
    required String flutterwaveSecretKey,
  }) async {
    final response = await createCheckoutSession(
      candidateId: candidateId,
      amount: amount,
      paymentMethod: paymentMethod,
      title: title,
      email: email,
      fullName: fullName,
      phoneNumber: phoneNumber,
    );

    return response['success'] == true;
  }

  Future<Map<String, dynamic>> submitApplicationPayment({
    required String candidateId,
    required double amount,
    required String paymentMethod,
    required String title,
    required String fullName,
    required String phoneNumber,
    required String transactionReference,
    String? email,
    String? description,
  }) async {
    final response = await _api.submitApplicationPayment(
      candidateId: candidateId,
      amount: amount,
      paymentMethod: paymentMethod,
      title: title,
      fullName: fullName,
      phoneNumber: phoneNumber,
      transactionReference: transactionReference,
      email: email,
      description: description,
    );
    return response;
  }

  Future<Map<String, dynamic>> createCheckoutSession({
    required String candidateId,
    required double amount,
    required String paymentMethod,
    required String title,
    required String email,
    required String fullName,
    required String phoneNumber,
  }) async {
    final response = await _api.createIntaSendPayment(
      candidateId: candidateId,
      amount: amount,
      paymentMethod: paymentMethod,
      title: title,
      email: email,
      fullName: fullName,
      phoneNumber: phoneNumber,
    );

    if (response['success'] == true) {
      return response;
    }

    return {
      'success': false,
      'error': response['error'] ?? 'Unable to start payment.'
    };
  }

  Future<Map<String, dynamic>> verifyPaymentStatus(
      {required String candidateId}) async {
    final response = await _api.verifyIntaSendPayment(candidateId: candidateId);
    if (response['success'] == true && response['payment'] != null) {
      return {
        'success': true,
        'payment': response['payment'],
        'candidateId': response['payment']['candidateId'] ?? candidateId,
      };
    }
    return {'success': false};
  }

  Future<Map<String, dynamic>> getPaymentStatus(
      {required String candidateId}) async {
    final response = await _api.getPaymentStatus(candidateId);
    return response;
  }
}
