import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../config/app_config.dart';

class TravelApiService {
  TravelApiService({String? baseUrl})
      : _baseUrl = baseUrl ?? '${AppConfig.backendUrl}/api';

  final String _baseUrl;

  Future<Map<String, dynamic>> searchFlights({
    required String origin,
    required String destination,
    required String departureDate,
    String travelClass = 'ECONOMY',
    int adults = 1,
    String? returnDate,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/flights/search'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'origin': origin,
        'destination': destination,
        'departureDate': departureDate,
        'travelClass': travelClass,
        'adults': adults,
        'returnDate': returnDate,
      }),
    );

    if (response.statusCode >= 400) {
      throw Exception('Flight search failed: ${response.body}');
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> createFlightBooking({
    required String bookingReference,
    required String airline,
    required String userId,
    required double amount,
    required String currency,
    required String bookingType,
    Map<String, dynamic>? metadata,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/flights/book'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'userId': userId,
        'bookingReference': bookingReference,
        'airline': airline,
        'amount': amount,
        'currency': currency,
        'bookingType': bookingType,
        'metadata': metadata ?? {},
      }),
    );

    if (response.statusCode >= 400) {
      throw Exception('Flight booking failed: ${response.body}');
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> createHolidayBooking({
    required String userId,
    required String packageName,
    required String destination,
    required String travelDate,
    required double amount,
    required String currency,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/holidays/book'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'userId': userId,
        'packageName': packageName,
        'destination': destination,
        'travelDate': travelDate,
        'amount': amount,
        'currency': currency,
      }),
    );

    if (response.statusCode >= 400) {
      throw Exception('Holiday booking failed: ${response.body}');
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> fetchHolidayPackages() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/holidays'),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode >= 400) {
      throw Exception('Holiday packages fetch failed: ${response.body}');
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> applyVisa({
    required String fullName,
    required String passportNumber,
    required String nationality,
    required String countryOfResidence,
    required String phoneNumber,
    required String email,
    required String visaType,
    required String destinationCountry,
    required String travelPurpose,
    required String travelDate,
    required String returnDate,
    required String occupation,
    required String employer,
    required String emergencyContact,
    required String notes,
    required double fee,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/visa/apply'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'fullName': fullName,
        'passportNumber': passportNumber,
        'nationality': nationality,
        'countryOfResidence': countryOfResidence,
        'phoneNumber': phoneNumber,
        'email': email,
        'visaType': visaType,
        'destinationCountry': destinationCountry,
        'travelPurpose': travelPurpose,
        'travelDate': travelDate,
        'returnDate': returnDate,
        'occupation': occupation,
        'employer': employer,
        'emergencyContact': emergencyContact,
        'notes': notes,
        'fee': fee,
      }),
    );

    if (response.statusCode >= 400) {
      throw Exception('Visa application failed: ${response.body}');
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> startPayment({
    required double amount,
    required String currency,
    required String email,
    required String phoneNumber,
    required String bookingId,
    required String bookingType,
    required String title,
    required bool bookingConditionsReviewed,
    Map<String, dynamic>? metadata,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/payments/intasend'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'amount': amount,
        'currency': currency,
        'email': email,
        'phoneNumber': phoneNumber,
        'bookingId': bookingId,
        'bookingType': bookingType,
        'title': title,
        'bookingConditionsReviewed': bookingConditionsReviewed,
        'metadata': metadata ?? {},
      }),
    );

    if (response.statusCode >= 400) {
      throw Exception('Payment initialization failed: ${response.body}');
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }
}
