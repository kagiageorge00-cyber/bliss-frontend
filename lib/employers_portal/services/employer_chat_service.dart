import 'api_client.dart';

class EmployerChatService {
  EmployerChatService({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  Future<List<Map<String, dynamic>>> getConversations() async {
    final response = await _apiClient.getEmployerConversations();
    if (response['success'] != true || response['data'] is! List) {
      throw Exception(response['error'] ?? 'Unable to load conversations');
    }
    return (response['data'] as List)
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  Future<Map<String, dynamic>> startConversation(String candidateId) async {
    final response = await _apiClient.startCandidateConversation(candidateId);
    if (response['success'] != true || response['data'] is! Map) {
      throw Exception(response['error'] ?? 'Unable to start chat');
    }
    return {
      'conversation': Map<String, dynamic>.from(response['data'] as Map),
      'candidate': response['candidate'] is Map
          ? Map<String, dynamic>.from(response['candidate'] as Map)
          : <String, dynamic>{},
    };
  }

  Future<List<Map<String, dynamic>>> getMessages(String conversationId) async {
    final response = await _apiClient.getConversationMessages(conversationId);
    if (response['success'] != true || response['data'] is! List) {
      throw Exception(response['error'] ?? 'Unable to load messages');
    }
    return (response['data'] as List)
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  Future<Map<String, dynamic>> sendMessage({
    required String conversationId,
    required String employerId,
    required String candidateId,
    required String message,
  }) async {
    final response = await _apiClient.sendCandidateMessage(
      conversationId: conversationId,
      senderId: employerId,
      candidateId: candidateId,
      message: message,
    );
    if (response['success'] != true || response['data'] is! Map) {
      throw Exception(response['error'] ?? 'Unable to send message');
    }
    return Map<String, dynamic>.from(response['data'] as Map);
  }
}
