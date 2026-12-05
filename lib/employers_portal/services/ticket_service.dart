import '../models/ticket_model.dart';
import 'api_client.dart';

class TicketService {
  final ApiClient _apiClient = ApiClient();

  Future<Map<String, dynamic>> uploadDeploymentTicket({
    required String deploymentId,
    required Map<String, dynamic> ticket,
  }) =>
      _apiClient.uploadDeploymentTicket(
          deploymentId: deploymentId, ticket: ticket);

  Future<Map<String, dynamic>> completeDeployment(String deploymentId) =>
      _apiClient.completeDeployment(deploymentId);

  Future<Map<String, dynamic>> uploadDeploymentDocument({
    required String deploymentId,
    required String documentType,
    required String filePath,
  }) =>
      _apiClient.uploadDeploymentDocument(
        deploymentId: deploymentId,
        documentType: documentType,
        filePath: filePath,
      );

  /// Upload flight ticket
  Future<Map<String, dynamic>> uploadTicket({
    required String candidateId,
    required String airline,
    required String flightNumber,
    required String departureAirport,
    required String arrivalAirport,
    required String departureDate,
    required String departureTime,
    required String ticketPdfUrl,
    required String boardingPassUrl,
  }) async {
    try {
      final response = await _apiClient.uploadTicket(
        candidateId: candidateId,
        airline: airline,
        flightNumber: flightNumber,
        departureAirport: departureAirport,
        arrivalAirport: arrivalAirport,
        departureDate: departureDate,
        departureTime: departureTime,
        ticketPdfUrl: ticketPdfUrl,
        boardingPassUrl: boardingPassUrl,
      );

      if (response['success'] == true && response['data'] != null) {
        return {
          'success': true,
          'ticketId': response['data']['id'] ?? response['data']['_id'],
          'ticket': TicketModel.fromJson(response['data']),
        };
      } else {
        return {
          'success': false,
          'error': response['error'] ?? 'Failed to upload ticket',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Error: $e',
      };
    }
  }

  /// Get ticket records
  Future<Map<String, dynamic>> getTicketRecords({
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final response = await _apiClient.getTicketRecords(
        page: page,
        limit: limit,
      );

      if (response['success'] == true && response['data'] != null) {
        final tickets = (response['data'] as List)
            .map((t) => TicketModel.fromJson(t as Map<String, dynamic>))
            .toList();
        return {
          'success': true,
          'tickets': tickets,
          'total': response['total'] ?? tickets.length,
        };
      } else {
        return {
          'success': false,
          'error': response['error'] ?? 'Failed to fetch tickets',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Error: $e',
      };
    }
  }
}
