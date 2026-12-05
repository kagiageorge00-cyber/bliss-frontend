import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class StripeService {
  static const String publishableKey = 'pk_test_YOUR_TEST_PUBLISHABLE_KEY'; // Replace with actual key
  static const String secretKey = 'sk_test_YOUR_TEST_SECRET_KEY'; // Replace with actual key

  static void init() {
    Stripe.publishableKey = publishableKey;
  }

  static Future<Map<String, dynamic>> createPaymentIntent(int amount, String currency) async {
    try {
      final response = await http.post(
        Uri.parse('https://api.stripe.com/v1/payment_intents'),
        headers: {
          'Authorization': 'Bearer $secretKey',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {
          'amount': amount.toString(),
          'currency': currency,
          'payment_method_types[]': 'card',
        },
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to create payment intent');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  static Future<bool> processPayment({
    required int amount,
    required String currency,
    required String customerEmail,
  }) async {
    try {
      final paymentIntent = await createPaymentIntent(amount, currency);
      final clientSecret = paymentIntent['client_secret'];
      await presentPaymentSheet(clientSecret);
      return true;
    } catch (e) {
      return false;
    }
  }

  static Future<void> presentPaymentSheet(String clientSecret) async {
    try {
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,
          merchantDisplayName: 'Bliss Software',
        ),
      );
      await Stripe.instance.presentPaymentSheet();
    } catch (e) {
      throw Exception('Payment failed: $e');
    }
  }
}