import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:bliss_mobile/config/app_config.dart';
import 'package:bliss_mobile/candidate_portal/models/candidate_model.dart';
import 'package:bliss_mobile/candidate_portal/auth/candidate_auth_service.dart';

class ApiService {
  static final String _baseUrl = AppConfig.backendUrl;
  static String? _token;

  static Map<String, String> _headers([Map<String, String>? extra]) {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
    if (_token != null && _token!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_token';
    }
    if (extra != null) headers.addAll(extra);
    return headers;
  }

  static void setToken(String? token) => _token = token;
  static String? get authToken => _token;

  static Future<Map<String, dynamic>> _parseResponse(
      http.Response response) async {
    final body = response.body.isNotEmpty
        ? jsonDecode(response.body)
        : <String, dynamic>{};
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body is Map<String, dynamic> ? body : {'data': body};
    }
    final message = body is Map<String, dynamic>
        ? (body['message'] ?? body['error'] ?? response.reasonPhrase)
        : response.body;
    throw Exception(
        message ?? 'Request failed with status ${response.statusCode}');
  }

  static Future<void> _ensureLoggedIn() async {
    if (_token == null || _token!.isEmpty) {
      throw Exception('Candidate is not authenticated. Please sign in again.');
    }
  }

  static Future<String> login(String uniqueId, String password) async {
    if (uniqueId.trim().isEmpty || password.trim().isEmpty) {
      throw Exception('Please enter your unique ID and password.');
    }

    final uri = Uri.parse('$_baseUrl/api/candidate_portal/auth/login');
    final response = await http.post(
      uri,
      headers: _headers(),
      body: jsonEncode({'candidateId': uniqueId.trim(), 'password': password}),
    );

    final result = await _parseResponse(response);
    if (result['success'] != true) {
      throw Exception(result['error']?.toString() ?? 'Login failed');
    }

    final token = result['token']?.toString();
    if (token == null || token.isEmpty) {
      throw Exception('Login response did not include authentication token.');
    }
    setToken(token);
    final data = result['data'];
    final responseCode = data is Map<String, dynamic>
        ? data['uniqueCode']?.toString().trim()
        : null;
    final authenticatedId = responseCode != null && responseCode.isNotEmpty
        ? responseCode
        : uniqueId.trim();
    CandidateAuthService.instance
        .signIn(uniqueId: authenticatedId, password: password);
    return token;
  }

  static Future<CandidateProfile> getProfile() async {
    await _ensureLoggedIn();
    final uri = Uri.parse('$_baseUrl/api/candidate_portal/auth/me');
    final response = await http.get(uri, headers: _headers());
    final result = await _parseResponse(response);
    final data = result['data'];
    if (data is! Map<String, dynamic>) {
      throw Exception('Invalid profile response from server.');
    }
    return CandidateProfile.fromJson(data);
  }

  static Future<List<ApplicationRecord>> getApplications(
      {String? candidateCode}) async {
    await _ensureLoggedIn();
    final normalizedCode = candidateCode?.trim() ?? '';

    // Prefer the candidate-specific endpoint when we have a candidate ID
    if (normalizedCode.isNotEmpty) {
      final uri = Uri.parse('$_baseUrl/api/candidates/$normalizedCode');
      final response = await http.get(uri, headers: _headers());
      final result = await _parseResponse(response);

      // The candidate endpoint may return several shapes:
      // - { data: { applications: [...] } }
      // - { data: [...] }
      // - { applications: [...] }
      // - { data: { ...candidate fields... } } (single registration application)

      // Helper to convert a dynamic list to ApplicationRecord list
      List<ApplicationRecord> listFrom(dynamic maybeList) {
        if (maybeList is List) {
          return maybeList
              .whereType<Map<String, dynamic>>()
              .map(ApplicationRecord.fromJson)
              .toList();
        }
        return <ApplicationRecord>[];
      }

      final data = result['data'];
      if (data is Map<String, dynamic>) {
        if (data['applications'] is List) {
          return listFrom(data['applications']);
        }
        // Some APIs return the applications array at top-level
        if (result['applications'] is List) {
          return listFrom(result['applications']);
        }
        // Sometimes the API returns a single candidate object with fields describing a registration application
        // Treat that as a single application record
        final possibleApplication = <String, dynamic>{};
        // If candidate has applied job fields, map them through
        if (data.containsKey('jobTitle') ||
            data.containsKey('appliedJobTitle') ||
            data.containsKey('job')) {
          return [ApplicationRecord.fromJson(data)];
        }
        // If nothing useful found, fall through to fallback below
      } else if (data is List) {
        return listFrom(data);
      } else if (result['applications'] is List) {
        return listFrom(result['applications']);
      }

      // Fallback: if the candidate endpoint didn't return applications, try the legacy candidate_portal endpoint
    }

    // Legacy behavior: query candidate_portal/applications with optional candidateCode query param
    final query = <String, String>{};
    if (normalizedCode.isNotEmpty) query['candidateCode'] = normalizedCode;
    final uri = Uri.parse('$_baseUrl/api/candidate_portal/applications')
        .replace(queryParameters: query.isEmpty ? null : query);
    final response = await http.get(uri, headers: _headers());
    final result = await _parseResponse(response);
    final data = result['data'];
    if (data is! List) {
      throw Exception('Invalid applications response from server.');
    }
    return data
        .whereType<Map<String, dynamic>>()
        .map(ApplicationRecord.fromJson)
        .toList();
  }

  static Future<List<DocumentItem>> getDocuments(
      {String? candidateCode}) async {
    await _ensureLoggedIn();
    final normalizedCode = candidateCode?.trim() ?? '';

    // If we have a candidate ID, try the candidate-specific documents endpoint first
    if (normalizedCode.isNotEmpty) {
      try {
        final candidateUri =
            Uri.parse('$_baseUrl/api/candidates/$normalizedCode/documents');
        final response = await http.get(candidateUri, headers: _headers());
        final result = await _parseResponse(response);

        final data = result['data'];
        if (data is List) {
          return data
              .whereType<Map<String, dynamic>>()
              .map(DocumentItem.fromJson)
              .toList();
        }
        if (data is Map && data['documents'] is List) {
          return (data['documents'] as List)
              .whereType<Map<String, dynamic>>()
              .map(DocumentItem.fromJson)
              .toList();
        }
        // If the candidate endpoint returned a single object with nested document entries
        if (data is Map &&
            data.containsKey('documents') &&
            data['documents'] is Map) {
          final docsMap = Map<String, dynamic>.from(data['documents']);
          return docsMap.values
              .whereType<Map<String, dynamic>>()
              .map(DocumentItem.fromJson)
              .toList();
        }
        // If nothing usable, fall through to legacy behaviour
      } catch (e) {
        // On any error (including 404/not found), fallback to legacy documents endpoint
      }
    }

    // Legacy behavior: query candidate_portal/documents with optional candidateCode query param
    final query = <String, String>{};
    if (normalizedCode.isNotEmpty) query['candidateCode'] = normalizedCode;
    final uri = Uri.parse('$_baseUrl/api/candidate_portal/documents')
        .replace(queryParameters: query.isEmpty ? null : query);
    final response = await http.get(uri, headers: _headers());
    final result = await _parseResponse(response);
    final data = result['data'];
    if (data is! List) {
      throw Exception('Invalid documents response from server.');
    }
    return data
        .whereType<Map<String, dynamic>>()
        .map(DocumentItem.fromJson)
        .toList();
  }

  /// Directly request documents from the candidate-specific endpoint
  /// Returns empty list on non-200 or unexpected shapes.
  static Future<List<DocumentItem>> getDocumentsFromCandidateEndpoint(
      String candidateCode) async {
    final normalizedCode = candidateCode.trim();
    if (normalizedCode.isEmpty) return <DocumentItem>[];
    try {
      final candidateUri =
          Uri.parse('$_baseUrl/api/candidates/$normalizedCode/documents');
      final response = await http.get(candidateUri, headers: _headers());
      final result = await _parseResponse(response);
      final data = result['data'];
      if (data is List) {
        return data
            .whereType<Map<String, dynamic>>()
            .map(DocumentItem.fromJson)
            .toList();
      }
      if (data is Map && data['documents'] is List) {
        return (data['documents'] as List)
            .whereType<Map<String, dynamic>>()
            .map(DocumentItem.fromJson)
            .toList();
      }
      if (data is Map &&
          data.containsKey('documents') &&
          data['documents'] is Map) {
        final docsMap = Map<String, dynamic>.from(data['documents']);
        return docsMap.values
            .whereType<Map<String, dynamic>>()
            .map(DocumentItem.fromJson)
            .toList();
      }
    } catch (_) {
      // ignore and let caller fallback
    }
    return <DocumentItem>[];
  }

  static Future<List<InterviewSession>> getInterviews() async {
    await _ensureLoggedIn();
    final candidateId = CandidateAuthService.instance.currentCandidateId;
    if (candidateId == null || candidateId.isEmpty) {
      throw Exception(
          'Candidate identity is unavailable. Please sign in again.');
    }
    final uri = Uri.parse('$_baseUrl/api/interviews/candidate/$candidateId');
    final response = await http.get(uri, headers: _headers());
    final result = await _parseResponse(response);
    final data = result['data'];
    if (data is! List) {
      throw Exception('Invalid interviews response from server.');
    }
    return data
        .whereType<Map<String, dynamic>>()
        .map(InterviewSession.fromJson)
        .toList();
  }

  static Future<void> respondToInterview({
    required String interviewId,
    required String response,
  }) async {
    await _ensureLoggedIn();
    final candidateId = CandidateAuthService.instance.currentCandidateId;
    if (candidateId == null || candidateId.isEmpty) {
      throw Exception(
          'Candidate identity is unavailable. Please sign in again.');
    }
    final uri = Uri.parse('$_baseUrl/api/interviews/$interviewId/respond');
    final httpResponse = await http.post(
      uri,
      headers: _headers(),
      body: jsonEncode({
        'candidateId': candidateId,
        'response': response,
      }),
    );
    final result = await _parseResponse(httpResponse);
    if (result['success'] != true) {
      throw Exception(result['error'] ?? 'Unable to update interview response');
    }
  }

  static Future<List<NotificationItem>> getNotifications() async {
    await _ensureLoggedIn();
    final uri = Uri.parse('$_baseUrl/api/candidate_portal/notifications');
    final response = await http.get(uri, headers: _headers());
    final result = await _parseResponse(response);
    final data = result['data'];
    if (data is! List) {
      throw Exception('Invalid notifications response from server.');
    }
    return data
        .whereType<Map<String, dynamic>>()
        .map(NotificationItem.fromJson)
        .toList();
  }

  static Future<List<MessageThread>> getMessages() async {
    await _ensureLoggedIn();
    final uri = Uri.parse('$_baseUrl/api/candidate_portal/conversations');
    final response = await http.get(uri, headers: _headers());
    final result = await _parseResponse(response);
    final data = result['data'];
    if (data is! List) {
      throw Exception('Invalid conversations response from server.');
    }
    return data
        .whereType<Map<String, dynamic>>()
        .map(MessageThread.fromJson)
        .toList();
  }

  static Future<MessageThread> createSupportConversation() async {
    await _ensureLoggedIn();
    final response = await http.post(
      Uri.parse('$_baseUrl/api/candidate_portal/conversations'),
      headers: _headers(),
      body: jsonEncode({
        'participants': ['support']
      }),
    );
    final result = await _parseResponse(response);
    final data = result['data'];
    if (data is! Map<String, dynamic>) {
      throw Exception('Invalid support conversation response.');
    }
    return MessageThread.fromJson(data);
  }

  static Future<List<Map<String, dynamic>>> getConversationMessages(
    String conversationId,
  ) async {
    await _ensureLoggedIn();
    final response = await http.get(
      Uri.parse(
          '$_baseUrl/api/candidate_portal/conversations/$conversationId/messages'),
      headers: _headers(),
    );
    final result = await _parseResponse(response);
    final data = result['data'];
    if (data is! List) {
      throw Exception('Invalid conversation messages response.');
    }
    return data.whereType<Map<String, dynamic>>().toList();
  }

  static Future<Map<String, dynamic>> uploadConversationAttachment({
    required String conversationId,
    required File file,
  }) async {
    await _ensureLoggedIn();
    final request = http.MultipartRequest(
      'POST',
      Uri.parse(
          '$_baseUrl/api/candidate_portal/conversations/$conversationId/attachments'),
    );
    request.headers.addAll(_headers());
    request.files.add(await http.MultipartFile.fromPath('file', file.path));
    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    final result = await _parseResponse(response);
    final data = result['data'];
    if (data is! Map<String, dynamic>) {
      throw Exception('Invalid attachment upload response.');
    }
    return data;
  }

  static Future<Map<String, dynamic>> sendConversationMessage({
    required String conversationId,
    required String clientMessageId,
    String text = '',
    Map<String, dynamic>? attachment,
  }) async {
    await _ensureLoggedIn();
    final response = await http.post(
      Uri.parse(
          '$_baseUrl/api/candidate_portal/conversations/$conversationId/messages'),
      headers: _headers(),
      body: jsonEncode({
        'text': text,
        'clientMessageId': clientMessageId,
        if (attachment != null) ...{
          'attachmentUrl': attachment['url'],
          'attachmentName': attachment['name'],
          'attachmentMimeType': attachment['mimeType'],
        },
      }),
    );
    final result = await _parseResponse(response);
    final data = result['data'];
    if (data is! Map<String, dynamic>) {
      throw Exception('Invalid sent message response.');
    }
    return data;
  }

  static Future<Map<String, dynamic>> startSupportVoiceCall(
    String conversationId,
  ) async {
    await _ensureLoggedIn();
    final response = await http.post(
      Uri.parse(
          '$_baseUrl/api/candidate_portal/conversations/$conversationId/call'),
      headers: _headers(),
    );
    final result = await _parseResponse(response);
    final data = result['data'];
    if (data is! Map<String, dynamic>) {
      throw Exception('Invalid voice call response.');
    }
    return data;
  }

  static Future<void> updateSupportCallStatus({
    required String conversationId,
    required String callId,
    required String status,
  }) async {
    await _ensureLoggedIn();
    final response = await http.put(
      Uri.parse(
          '$_baseUrl/api/candidate_portal/conversations/$conversationId/call-status'),
      headers: _headers(),
      body: jsonEncode({'callId': callId, 'status': status}),
    );
    final result = await _parseResponse(response);
    if (result['success'] != true) {
      throw Exception(
          result['error']?.toString() ?? 'Could not update call status.');
    }
  }

  static Future<int> getProgress() async {
    await _ensureLoggedIn();
    final uri = Uri.parse('$_baseUrl/api/candidate_portal/progress');
    final response = await http.get(uri, headers: _headers());
    final result = await _parseResponse(response);
    final progressValue = result['data'] is Map<String, dynamic>
        ? result['data']['progress']
        : null;
    if (progressValue == null) {
      throw Exception('Invalid progress response from server.');
    }
    return int.tryParse(progressValue.toString()) ?? 0;
  }

  static Future<DocumentItem> uploadDocument(File file) async {
    if (file.path.trim().isEmpty) {
      throw Exception('Please select a document to upload.');
    }

    final uri = Uri.parse('$_baseUrl/api/candidate_portal/documents/upload');
    final request = http.MultipartRequest('POST', uri);
    final headers = <String, String>{
      'Accept': 'application/json',
    };
    if (_token != null && _token!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_token';
    }
    request.headers.addAll(headers);
    request.files.add(await http.MultipartFile.fromPath('file', file.path));
    request.fields['documentType'] = 'document';

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    final result = await _parseResponse(response);
    final data = result['data'];
    if (data is! Map<String, dynamic>) {
      throw Exception('Invalid upload response from server.');
    }
    return DocumentItem.fromJson(data);
  }

  static Future<void> uploadProfilePhoto(File imageFile) async {
    if (imageFile.path.trim().isEmpty) {
      throw Exception('Please select a profile photo.');
    }

    final uri = Uri.parse('$_baseUrl/api/candidate_portal/profile/photo');
    final request = http.MultipartRequest('POST', uri);
    final headers = <String, String>{
      'Accept': 'application/json',
    };
    if (_token != null && _token!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_token';
    }
    request.headers.addAll(headers);
    request.files
        .add(await http.MultipartFile.fromPath('file', imageFile.path));

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    final result = await _parseResponse(response);
    if (result['success'] != true) {
      throw Exception(
          result['error']?.toString() ?? 'Profile photo upload failed.');
    }
  }

  static Future<void> updatePassword(
      String currentPassword, String newPassword) async {
    if (currentPassword.trim().isEmpty || newPassword.trim().isEmpty) {
      throw Exception('Please provide your current and new passwords.');
    }
    if (newPassword.trim().length < 6) {
      throw Exception('Password must be at least 6 characters long.');
    }

    await _ensureLoggedIn();
    final uri =
        Uri.parse('$_baseUrl/api/candidate_portal/auth/change-password');
    final response = await http.post(
      uri,
      headers: _headers(),
      body: jsonEncode({
        'oldPassword': currentPassword,
        'newPassword': newPassword,
      }),
    );
    final result = await _parseResponse(response);
    if (result['success'] != true) {
      throw Exception(result['error']?.toString() ?? 'Password change failed.');
    }
  }
}
