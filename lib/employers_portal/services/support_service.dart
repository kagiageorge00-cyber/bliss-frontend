import 'api_client.dart';

class SupportService {
  SupportService({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  Future<List<Map<String, dynamic>>> fetchTickets() async {
    final response = await _apiClient.getEmployerSupportTickets();
    if (response['success'] != true || response['data'] is! List) {
      throw Exception(response['error'] ?? 'Unable to load support tickets');
    }
    return (response['data'] as List)
        .whereType<Map>()
        .map((ticket) => Map<String, dynamic>.from(ticket))
        .toList();
  }

  Future<Map<String, dynamic>> submitTicket({
    required String subject,
    required String description,
  }) async {
    final response = await _apiClient.createEmployerSupportTicket(
      subject: subject,
      description: description,
    );
    if (response['success'] != true || response['data'] is! Map) {
      throw Exception(response['error'] ?? 'Unable to submit support ticket');
    }
    return Map<String, dynamic>.from(response['data'] as Map);
  }
}
