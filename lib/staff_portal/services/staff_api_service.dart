import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:bliss_mobile/config/app_config.dart';
import 'package:bliss_mobile/staff_portal/auth/staff_auth.dart';
import 'package:bliss_mobile/staff_portal/models/staff_models.dart';

class StaffApiService {
  static String get _baseUrl {
    if (AppConfig.backendUrl.isEmpty) {
      throw Exception(
          'BACKEND_URL not configured. Provide --dart-define=BACKEND_URL=https://api.yourdomain.com');
    }
    return '${AppConfig.backendUrl}/api/staff';
  }

  static Future<Map<String, String>> _headers(
      [Map<String, String>? extra]) async {
    final token = await StaffAuth.getToken();
    final headers = <String, String>{
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
    if (extra != null) {
      headers.addAll(extra);
    }
    return headers;
  }

  static Future<StaffLoginResponse> login(
      {required String email, required String password}) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    final decoded = jsonDecode(response.body);
    if (response.statusCode == 200 && decoded['success'] == true) {
      final token = decoded['token']?.toString();
      if (token != null && token.isNotEmpty) {
        await StaffAuth.saveToken(token);
      }
      final staffData = decoded['staff'];
      if (staffData is Map) {
        await StaffAuth.saveStaff(Map<String, dynamic>.from(staffData));
      }
      return StaffLoginResponse(
          success: true,
          message: 'Login successful',
          token: token,
          staff: StaffUser.fromJson(decoded['staff']));
    }
    return StaffLoginResponse(
        success: false, message: decoded['error'] ?? 'Login failed');
  }

  static Future<StaffDashboardResponse> fetchDashboard() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/dashboard'),
      headers: await _headers(),
    );
    final decoded = jsonDecode(response.body);
    if (response.statusCode == 200 && decoded['success'] == true) {
      return StaffDashboardResponse.fromJson(decoded['data']);
    }
    throw Exception(decoded['error'] ?? 'Failed to load dashboard');
  }

  static Future<List<StaffConversationModel>> fetchChats() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/chats'),
      headers: await _headers(),
    );
    final decoded = jsonDecode(response.body);
    if (response.statusCode == 200 && decoded['success'] == true) {
      final list = decoded['data'] as List<dynamic>;
      return list
          .map((item) =>
              StaffConversationModel.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    throw Exception(decoded['error'] ?? 'Failed to load chats');
  }

  static Future<List<StaffAccountModel>> fetchStaffAccounts(
      {String? department, String? conversationId}) async {
    final queryParameters = <String, String>{
      if (department != null && department.isNotEmpty) 'department': department,
      if (conversationId != null && conversationId.isNotEmpty)
        'conversationId': conversationId,
    };
    final uri = Uri.parse('$_baseUrl/accounts').replace(
      queryParameters: queryParameters.isEmpty ? null : queryParameters,
    );
    final response = await http.get(
      uri,
      headers: await _headers(),
    );
    final decoded = jsonDecode(response.body);
    if (response.statusCode == 200 && decoded['success'] == true) {
      final list = decoded['data'] as List<dynamic>;
      return list
          .map((item) =>
              StaffAccountModel.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    throw Exception(decoded['error'] ?? 'Failed to load staff accounts');
  }

  static Future<String> uploadMarketplaceImage(File imageFile) async {
    final uri =
        Uri.parse('${AppConfig.backendUrl}/api/upload?type=marketplace_job');
    final token = await StaffAuth.getToken();
    final request = http.MultipartRequest('POST', uri);
    if (token != null && token.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $token';
    }

    final multipartFile =
        await http.MultipartFile.fromPath('file', imageFile.path);
    request.files.add(multipartFile);

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    final decoded = jsonDecode(response.body);
    if (response.statusCode == 200 && decoded['success'] == true) {
      final url = decoded['url']?.toString();
      if (url != null && url.isNotEmpty) {
        return url;
      }
      throw Exception('Upload succeeded but response did not contain a URL');
    }
    throw Exception(decoded['error'] ?? 'Image upload failed');
  }

  static Future<String> uploadMarketplaceImageFromBytes(
      Uint8List imageBytes, String filename) async {
    final uri =
        Uri.parse('${AppConfig.backendUrl}/api/upload?type=marketplace_job');
    final token = await StaffAuth.getToken();
    final request = http.MultipartRequest('POST', uri);
    if (token != null && token.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $token';
    }

    final multipartFile = http.MultipartFile.fromBytes(
      'file',
      imageBytes,
      filename: filename,
    );
    request.files.add(multipartFile);

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    final decoded = jsonDecode(response.body);
    if (response.statusCode == 200 && decoded['success'] == true) {
      final url = decoded['url']?.toString();
      if (url != null && url.isNotEmpty) {
        return url;
      }
      throw Exception('Upload succeeded but response did not contain a URL');
    }
    throw Exception(decoded['error'] ?? 'Image upload failed');
  }

  static Future<String> uploadMarketplaceCandidateDocument(
    File file, {
    required String field,
    required String candidateId,
  }) async {
    return uploadMarketplaceCandidateDocumentFromBytes(
      await file.readAsBytes(),
      file.uri.pathSegments.isEmpty ? 'upload' : file.uri.pathSegments.last,
      field: field,
      candidateId: candidateId,
    );
  }

  static Future<String> uploadMarketplaceCandidateDocumentFromBytes(
    Uint8List bytes,
    String filename, {
    required String field,
    required String candidateId,
  }) async {
    final uri = Uri.parse('${AppConfig.backendUrl}/api/upload');
    final token = await StaffAuth.getToken();
    final request = http.MultipartRequest('POST', uri);
    if (token != null && token.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    request.fields.addAll({
      'field': field,
      'documentType': field,
      'type': field,
      'candidateId': candidateId,
    });
    request.files.add(http.MultipartFile.fromBytes(
      'file',
      bytes,
      filename: filename,
    ));

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    final decoded = jsonDecode(response.body);
    if (response.statusCode >= 200 &&
        response.statusCode < 300 &&
        decoded is Map &&
        decoded['success'] == true) {
      final data = decoded['data'];
      final url = decoded['url']?.toString() ??
          (data is Map ? data['url']?.toString() : null) ??
          (data is Map ? data['secure_url']?.toString() : null) ??
          decoded['secure_url']?.toString();
      if (url != null && url.isNotEmpty) return url;
      throw Exception('Upload succeeded but response did not contain a URL');
    }
    throw Exception(decoded is Map
        ? decoded['error'] ?? 'Candidate document upload failed'
        : 'Candidate document upload failed');
  }

  static Future<Map<String, dynamic>> replyToConversation({
    required String conversationId,
    required String text,
    String channel = 'bliss_app',
    String? jobId,
  }) async {
    final staff = await StaffAuth.getStaff();
    final senderId =
        (staff?['email'] ?? staff?['_id'] ?? staff?['id'])?.toString().trim();
    if (senderId == null || senderId.isEmpty) {
      throw Exception(
          'Signed-in staff identity is unavailable. Please sign in again.');
    }
    final senderName =
        (staff?['fullName'] ?? staff?['name'])?.toString().trim();
    final response = await http.post(
      Uri.parse('$_baseUrl/chats/send'),
      headers: await _headers({'Content-Type': 'application/json'}),
      body: jsonEncode({
        'conversationId': conversationId,
        'sender': 'staff',
        'channel': channel,
        if (senderName != null && senderName.isNotEmpty)
          'senderName': senderName,
        'text': text,
        if (jobId != null) 'jobId': jobId,
      }),
    );

    final decoded = jsonDecode(response.body);
    if (response.statusCode == 201 && decoded['success'] == true) {
      return {
        ...Map<String, dynamic>.from(decoded['data'] as Map),
        'channels': decoded['channels'] ?? const <String, dynamic>{},
      };
    }
    throw Exception(decoded['error'] ?? 'Reply failed');
  }

  static Future<List<Map<String, dynamic>>> fetchChatShareableJobs() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/chats/marketplace-jobs'),
      headers: await _headers(),
    );
    final decoded = jsonDecode(response.body);
    if (response.statusCode == 200 && decoded['success'] == true) {
      return List<Map<String, dynamic>>.from(
        (decoded['data'] as List<dynamic>).map(
          (job) => Map<String, dynamic>.from(job as Map),
        ),
      );
    }
    throw Exception(
        decoded['error'] ?? 'Failed to load active marketplace jobs');
  }

  static Future<Map<String, dynamic>> uploadChatAttachment({
    required String conversationId,
    required Uint8List bytes,
    required String filename,
    required String channel,
    String caption = '',
  }) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$_baseUrl/chats/upload'),
    );
    final token = await StaffAuth.getToken();
    if (token != null && token.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    request.fields.addAll({
      'conversationId': conversationId,
      'channel': channel,
      'caption': caption,
    });
    request.files.add(http.MultipartFile.fromBytes(
      'file',
      bytes,
      filename: filename,
    ));

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    final decoded = jsonDecode(response.body);
    if (response.statusCode == 201 &&
        decoded is Map &&
        decoded['success'] == true) {
      return Map<String, dynamic>.from(decoded);
    }
    throw Exception(decoded is Map
        ? decoded['error'] ?? 'Attachment could not be uploaded'
        : 'Attachment could not be uploaded');
  }

  static Future<Map<String, dynamic>> sendMultichannelMessage({
    required String conversationId,
    required String text,
    required String subject,
    required bool whatsapp,
    required bool app,
    required bool email,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/chats/send-multichannel'),
      headers: await _headers({'Content-Type': 'application/json'}),
      body: jsonEncode({
        'conversationId': conversationId,
        'text': text,
        'subject': subject,
        'channels': {'whatsapp': whatsapp, 'app': app, 'email': email},
      }),
    );
    final decoded = jsonDecode(response.body);
    if (response.statusCode == 201 && decoded['success'] == true) {
      return Map<String, dynamic>.from(decoded['channels'] as Map? ?? const {});
    }
    throw Exception(decoded['error'] ?? 'Message could not be sent');
  }

  static Future<List<StaffMessageModel>> fetchChatMessages(
      String conversationId) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/chats/$conversationId'),
      headers: await _headers(),
    );
    final decoded = jsonDecode(response.body);
    if (response.statusCode == 200 && decoded['success'] == true) {
      final messages = decoded['data']?['messages'] as List<dynamic>?;
      if (messages == null) return [];
      return messages
          .map((item) =>
              StaffMessageModel.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    throw Exception(decoded['error'] ?? 'Failed to load chat messages');
  }

  static Future<Map<String, dynamic>> updateSupportCallStatus({
    required String conversationId,
    required String callId,
    required String status,
  }) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/chats/call-status'),
      headers: await _headers(),
      body: jsonEncode({
        'conversationId': conversationId,
        'callId': callId,
        'status': status,
      }),
    );
    final decoded = jsonDecode(response.body);
    if (response.statusCode == 200 && decoded['success'] == true) {
      return Map<String, dynamic>.from(decoded['data'] as Map);
    }
    throw Exception(decoded['error'] ?? 'Could not update call status');
  }

  static Future<Map<String, dynamic>> assignConversation({
    required String conversationId,
    required String assignedTo,
    required String department,
    required String queueType,
  }) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/chats/assign'),
      headers: await _headers({'Content-Type': 'application/json'}),
      body: jsonEncode({
        'conversationId': conversationId,
        'assignedTo': assignedTo,
        'department': department,
        'queueType': queueType,
      }),
    );

    final decoded = jsonDecode(response.body);
    if (response.statusCode == 200 && decoded['success'] == true) {
      return decoded['data'];
    }
    throw Exception(decoded['error'] ?? 'Assignment failed');
  }

  static Future<Map<String, dynamic>> updateChatStatus({
    required String conversationId,
    required String status,
  }) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/chats/status'),
      headers: await _headers(),
      body: jsonEncode({'conversationId': conversationId, 'status': status}),
    );
    final decoded = jsonDecode(response.body);
    if (response.statusCode == 200 && decoded['success'] == true) {
      return Map<String, dynamic>.from(decoded['data'] as Map);
    }
    throw Exception(decoded['error'] ?? 'Status update failed');
  }

  static Future<Map<String, dynamic>> scheduleChatFollowUp({
    required String conversationId,
    required DateTime nextFollowUpAt,
    String followUpNote = '',
  }) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/chats/follow-up'),
      headers: await _headers(),
      body: jsonEncode({
        'conversationId': conversationId,
        'nextFollowUpAt': nextFollowUpAt.toIso8601String(),
        'followUpNote': followUpNote,
      }),
    );
    final decoded = jsonDecode(response.body);
    if (response.statusCode == 200 && decoded['success'] == true) {
      return Map<String, dynamic>.from(decoded['data'] as Map);
    }
    throw Exception(decoded['error'] ?? 'Could not schedule follow-up');
  }

  static Future<List<Map<String, dynamic>>> fetchFollowUps(
      {bool dueOnly = false}) async {
    final uri = Uri.parse('$_baseUrl/follow-ups').replace(
      queryParameters: {'due': dueOnly.toString()},
    );
    final response = await http.get(uri, headers: await _headers());
    final decoded = jsonDecode(response.body);
    if (response.statusCode == 200 && decoded['success'] == true) {
      return List<Map<String, dynamic>>.from(decoded['data'] as List);
    }
    throw Exception(decoded['error'] ?? 'Could not load follow-ups');
  }

  static Future<List<Map<String, dynamic>>> fetchNotifications() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/notifications'),
      headers: await _headers(),
    );
    final decoded = jsonDecode(response.body);
    if (response.statusCode == 200 && decoded['success'] == true) {
      return List<Map<String, dynamic>>.from(decoded['data'] as List<dynamic>);
    }
    throw Exception(decoded['error'] ?? 'Failed to load notifications');
  }

  static Future<Map<String, dynamic>> sendBroadcast({
    required String subject,
    required String message,
    required String templateName,
    required List<String> templateParameters,
    String? targetGroup,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/broadcast'),
      headers: await _headers({'Content-Type': 'application/json'}),
      body: jsonEncode({
        'subject': subject,
        'message': message,
        'templateName': templateName,
        'templateParameters': templateParameters,
        'targetGroup': targetGroup,
      }),
    );

    final decoded = jsonDecode(response.body);
    if (response.statusCode == 200 && decoded['success'] == true) {
      return decoded['data'];
    }
    throw Exception(decoded['error'] ?? 'Broadcast failed');
  }

  static Future<Map<String, dynamic>> sendCampaign({
    required String subject,
    required String message,
    required String targetGroup,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/campaigns/send'),
      headers: await _headers({'Content-Type': 'application/json'}),
      body: jsonEncode({
        'subject': subject,
        'message': message,
        'targetGroup': targetGroup,
      }),
    );

    final decoded = jsonDecode(response.body);
    if (response.statusCode == 200 && decoded['success'] == true) {
      return decoded['data'];
    }
    throw Exception(decoded['error'] ?? 'Campaign failed');
  }

  static Future<Map<String, dynamic>> fetchPerformance() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/performance'),
      headers: await _headers(),
    );
    final decoded = jsonDecode(response.body);
    if (response.statusCode == 200 && decoded['success'] == true) {
      return Map<String, dynamic>.from(decoded['data'] as Map<String, dynamic>);
    }
    throw Exception(decoded['error'] ?? 'Failed to load performance');
  }

  static Future<List<Map<String, dynamic>>> fetchApplications() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/applications'),
      headers: await _headers(),
    );
    final decoded = jsonDecode(response.body);
    if (response.statusCode == 200 && decoded['success'] == true) {
      return List<Map<String, dynamic>>.from(decoded['data'] as List<dynamic>);
    }
    throw Exception(decoded['error'] ?? 'Failed to load applications');
  }

  static Future<Map<String, dynamic>> updateApplication({
    required String applicationId,
    required Map<String, dynamic> updates,
  }) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/applications/$applicationId'),
      headers: await _headers({'Content-Type': 'application/json'}),
      body: jsonEncode(updates),
    );
    final decoded = jsonDecode(response.body);
    if (response.statusCode == 200 && decoded['success'] == true) {
      return Map<String, dynamic>.from(decoded['data'] as Map<String, dynamic>);
    }
    throw Exception(decoded['error'] ?? 'Failed to update application');
  }

  static Future<List<Map<String, dynamic>>> fetchPendingCandidates() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/candidates/pending'),
      headers: await _headers(),
    );
    final decoded = jsonDecode(response.body);
    if (response.statusCode == 200 && decoded['success'] == true) {
      return List<Map<String, dynamic>>.from(decoded['data'] as List<dynamic>);
    }
    throw Exception(decoded['error'] ?? 'Failed to load pending candidates');
  }

  static Future<Map<String, dynamic>> completeCandidate({
    required String candidateId,
    Map<String, dynamic>? updates,
  }) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/candidates/$candidateId/complete'),
      headers: await _headers({'Content-Type': 'application/json'}),
      body: jsonEncode(updates ?? {}),
    );
    final decoded = jsonDecode(response.body);
    if (response.statusCode == 200 && decoded['success'] == true) {
      return Map<String, dynamic>.from(decoded['data'] as Map<String, dynamic>);
    }
    throw Exception(decoded['error'] ?? 'Failed to complete candidate');
  }

  static Future<List<Map<String, dynamic>>> fetchEmployers() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/employers'),
      headers: await _headers(),
    );
    final decoded = jsonDecode(response.body);
    if (response.statusCode == 200 && decoded['success'] == true) {
      return List<Map<String, dynamic>>.from(decoded['data'] as List<dynamic>);
    }
    throw Exception(decoded['error'] ?? 'Failed to load employers');
  }

  static Future<Map<String, dynamic>> registerEmployer({
    required Map<String, dynamic> employerData,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/employers/register'),
      headers: await _headers({'Content-Type': 'application/json'}),
      body: jsonEncode(employerData),
    );
    final decoded = jsonDecode(response.body);
    if (response.statusCode == 201 && decoded['success'] == true) {
      return Map<String, dynamic>.from(decoded['data'] as Map<String, dynamic>);
    }
    throw Exception(decoded['error'] ?? 'Employer registration failed');
  }

  static Future<List<Map<String, dynamic>>> fetchAgents() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/agents'),
      headers: await _headers(),
    );
    final decoded = jsonDecode(response.body);
    if (response.statusCode == 200 && decoded['success'] == true) {
      return List<Map<String, dynamic>>.from(decoded['data'] as List<dynamic>);
    }
    throw Exception(decoded['error'] ?? 'Failed to load agents');
  }

  static Future<Map<String, dynamic>> registerAgent({
    required Map<String, dynamic> agentData,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/agents/register'),
      headers: await _headers({'Content-Type': 'application/json'}),
      body: jsonEncode(agentData),
    );
    final decoded = jsonDecode(response.body);
    if (response.statusCode == 201 && decoded['success'] == true) {
      return Map<String, dynamic>.from(decoded['data'] as Map<String, dynamic>);
    }
    throw Exception(decoded['error'] ?? 'Agent registration failed');
  }

  static Future<List<Map<String, dynamic>>> fetchBookings() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/bookings'),
      headers: await _headers(),
    );
    final decoded = jsonDecode(response.body);
    if (response.statusCode == 200 && decoded['success'] == true) {
      return List<Map<String, dynamic>>.from(decoded['data'] as List<dynamic>);
    }
    throw Exception(decoded['error'] ?? 'Failed to load bookings');
  }

  static Future<List<Map<String, dynamic>>>
      fetchPendingMedicalBookings() async {
    final response = await http.get(
      Uri.parse('${AppConfig.backendUrl}/api/medical/admin/pending'),
      headers: await _headers(),
    );
    final decoded = jsonDecode(response.body);
    if (response.statusCode == 200 && decoded['success'] == true) {
      final data = decoded['data'] as List<dynamic>? ?? const [];
      return data
          .map(
              (item) => Map<String, dynamic>.from(item as Map<String, dynamic>))
          .toList();
    }
    throw Exception(decoded['error'] ?? 'Failed to load medical bookings');
  }

  static Future<Map<String, dynamic>> approveMedicalBooking({
    required String bookingId,
    required String approvedBy,
    String? notes,
  }) async {
    final response = await http.put(
      Uri.parse(
          '${AppConfig.backendUrl}/api/medical/admin/booking/$bookingId/approve'),
      headers: await _headers({'Content-Type': 'application/json'}),
      body: jsonEncode({
        'approvedBy': approvedBy,
        if (notes != null && notes.isNotEmpty) 'notes': notes,
      }),
    );
    final decoded = jsonDecode(response.body);
    if (response.statusCode == 200 && decoded['success'] == true) {
      return Map<String, dynamic>.from(decoded['data'] as Map<String, dynamic>);
    }
    throw Exception(decoded['error'] ?? 'Failed to approve medical booking');
  }

  static Future<Map<String, dynamic>> updateBookingStatus({
    required String bookingId,
    required String status,
  }) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/bookings/$bookingId/status'),
      headers: await _headers({'Content-Type': 'application/json'}),
      body: jsonEncode({'status': status}),
    );
    final decoded = jsonDecode(response.body);
    if (response.statusCode == 200 && decoded['success'] == true) {
      return Map<String, dynamic>.from(decoded['data'] as Map<String, dynamic>);
    }
    throw Exception(decoded['error'] ?? 'Failed to update booking');
  }

  static Future<List<Map<String, dynamic>>> fetchSupportTickets() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/support/tickets'),
      headers: await _headers(),
    );
    final decoded = jsonDecode(response.body);
    if (response.statusCode == 200 && decoded['success'] == true) {
      return List<Map<String, dynamic>>.from(decoded['data'] as List<dynamic>);
    }
    throw Exception(decoded['error'] ?? 'Failed to load support tickets');
  }

  static Future<Map<String, dynamic>> respondSupportTicket({
    required String ticketId,
    required String responseMessage,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/support/tickets/$ticketId/respond'),
      headers: await _headers({'Content-Type': 'application/json'}),
      body: jsonEncode({'response': responseMessage}),
    );
    final decoded = jsonDecode(response.body);
    if (response.statusCode == 200 && decoded['success'] == true) {
      return Map<String, dynamic>.from(decoded['data'] as Map<String, dynamic>);
    }
    throw Exception(decoded['error'] ?? 'Failed to respond to support ticket');
  }

  static Future<List<Map<String, dynamic>>> fetchAssignments() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/assignments'),
      headers: await _headers(),
    );
    final decoded = jsonDecode(response.body);
    if (response.statusCode == 200 && decoded['success'] == true) {
      return List<Map<String, dynamic>>.from(decoded['data'] as List<dynamic>);
    }
    throw Exception(decoded['error'] ?? 'Failed to load assignments');
  }

  static Future<Map<String, dynamic>> postMarketplaceJob({
    required Map<String, dynamic> jobData,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/marketplace/jobs'),
      headers: await _headers(),
      body: jsonEncode(jobData),
    );
    final decoded = jsonDecode(response.body);
    if (response.statusCode == 201 && decoded['success'] == true) {
      return Map<String, dynamic>.from(decoded['data'] as Map<String, dynamic>);
    }
    throw Exception(decoded['error'] ?? 'Failed to post job');
  }

  static Future<List<Map<String, dynamic>>> fetchMarketplaceJobs({
    String? status,
  }) async {
    final uri = Uri.parse('$_baseUrl/marketplace/jobs').replace(
      queryParameters: status == null ? null : {'status': status},
    );
    final response = await http.get(uri, headers: await _headers());
    final decoded = jsonDecode(response.body);
    if (response.statusCode == 200 && decoded['success'] == true) {
      return List<Map<String, dynamic>>.from(decoded['data'] as List<dynamic>);
    }
    throw Exception(decoded['error'] ?? 'Failed to load marketplace jobs');
  }

  static Future<Map<String, dynamic>> updateMarketplaceJob({
    required String jobId,
    required Map<String, dynamic> updates,
  }) async {
    final response = await http.patch(
      Uri.parse('$_baseUrl/marketplace/jobs/$jobId'),
      headers: await _headers({'Content-Type': 'application/json'}),
      body: jsonEncode(updates),
    );
    final decoded = jsonDecode(response.body);
    if (response.statusCode == 200 && decoded['success'] == true) {
      return Map<String, dynamic>.from(decoded['data'] as Map<String, dynamic>);
    }
    throw Exception(decoded['error'] ?? 'Failed to update marketplace job');
  }

  static Future<void> deleteMarketplaceJob({
    required String jobId,
  }) async {
    final response = await http.delete(
      Uri.parse('${AppConfig.backendUrl}/api/jobs/$jobId'),
      headers: await _headers(),
    );
    final decoded = jsonDecode(response.body);
    if (response.statusCode == 200 && decoded['success'] == true) {
      return;
    }
    throw Exception(decoded['error'] ?? 'Failed to delete marketplace job');
  }

  static Future<List<Map<String, dynamic>>> fetchMarketplaceCandidates({
    String search = '',
    String country = '',
    String jobPosition = '',
    String availability = '',
    int page = 1,
    int limit = 50,
  }) async {
    final uri =
        Uri.parse('${AppConfig.backendUrl}/api/marketplace/candidates').replace(
      queryParameters: {
        if (search.isNotEmpty) 'search': search,
        if (country.isNotEmpty) 'country': country,
        if (jobPosition.isNotEmpty) 'jobPosition': jobPosition,
        if (availability.isNotEmpty) 'availability': availability,
        'page': page.toString(),
        'limit': limit.toString(),
      },
    );
    final response = await http.get(uri, headers: await _headers());
    final decoded = jsonDecode(response.body);
    if (response.statusCode == 200 && decoded['success'] == true) {
      final data = decoded['data'];
      if (data is List) {
        return data.whereType<Map<String, dynamic>>().toList();
      }
    }
    throw Exception(
        decoded['error'] ?? 'Failed to load marketplace candidates');
  }

  static Future<List<Map<String, dynamic>>> searchMarketplaceCandidates({
    required String query,
    String candidateCode = '',
    String status = '',
  }) async {
    if (candidateCode.trim().isNotEmpty) {
      final candidateUri = Uri.parse(
        '${AppConfig.backendUrl}/api/marketplace/candidates/${Uri.encodeComponent(candidateCode.trim())}',
      );
      final response = await http.get(candidateUri, headers: await _headers());
      final decoded = jsonDecode(response.body);
      if (response.statusCode == 200 && decoded['success'] == true) {
        final data = decoded['data'];
        if (data is Map<String, dynamic>) {
          return [data];
        }
      }
      if (response.statusCode == 404) return [];
      throw Exception(
          decoded['error'] ?? 'Failed to find marketplace candidate');
    }

    if (query.trim().isEmpty && candidateCode.trim().isEmpty) {
      return fetchMarketplaceCandidates(
        search: query,
        availability: status,
        page: 1,
        limit: 50,
      );
    }

    final uri =
        Uri.parse('${AppConfig.backendUrl}/api/marketplace/candidates').replace(
      queryParameters: {
        if (query.isNotEmpty) 'search': query,
        if (status.isNotEmpty) 'availability': status,
        'page': '1',
        'limit': '50',
      },
    );
    final response = await http.get(uri, headers: await _headers());
    final decoded = jsonDecode(response.body);
    if (response.statusCode == 200 && decoded['success'] == true) {
      final data = decoded['data'];
      if (data is List) {
        return data.whereType<Map<String, dynamic>>().toList();
      }
    }
    throw Exception(
        decoded['error'] ?? 'Failed to search marketplace candidates');
  }

  static Future<Map<String, dynamic>> updateMarketplaceCandidate({
    required String candidateId,
    required Map<String, dynamic> updates,
  }) async {
    final response = await http.patch(
      Uri.parse('$_baseUrl/marketplace/candidates/$candidateId'),
      headers: await _headers(),
      body: jsonEncode(updates),
    );
    final decoded = jsonDecode(response.body);
    if (response.statusCode == 200 && decoded['success'] == true) {
      return Map<String, dynamic>.from(decoded['data'] as Map<String, dynamic>);
    }
    throw Exception(
        decoded['error'] ?? 'Failed to update marketplace candidate');
  }
}

class StaffLoginResponse {
  final bool success;
  final String message;
  final String? token;
  final StaffUser? staff;

  StaffLoginResponse(
      {required this.success, required this.message, this.token, this.staff});
}

class StaffDashboardResponse {
  final StaffDashboardData data;

  StaffDashboardResponse({required this.data});

  factory StaffDashboardResponse.fromJson(Map<String, dynamic> json) {
    return StaffDashboardResponse(data: StaffDashboardData.fromJson(json));
  }
}

class StaffDashboardData {
  final int? totalOnlineUsers;
  final int? activeChats;
  final int? unreadMessages;
  final int? pendingInterviews;
  final int? pendingVisaApplications;
  final int? pendingDeployments;
  final int? pendingContracts;
  final int? pendingEmployerApprovals;
  final int? pendingAgentApprovals;
  final int? pendingPayments;
  final int? todaysRegistrations;
  final int? todaysDeployments;
  final double? revenueSummary;
  final List<String> announcements;

  StaffDashboardData({
    required this.totalOnlineUsers,
    required this.activeChats,
    required this.unreadMessages,
    required this.pendingInterviews,
    required this.pendingVisaApplications,
    required this.pendingDeployments,
    required this.pendingContracts,
    required this.pendingEmployerApprovals,
    required this.pendingAgentApprovals,
    required this.pendingPayments,
    required this.todaysRegistrations,
    required this.todaysDeployments,
    required this.revenueSummary,
    required this.announcements,
  });

  factory StaffDashboardData.fromJson(Map<String, dynamic> json) {
    return StaffDashboardData(
      totalOnlineUsers: _parseOptionalInt(json['totalOnlineUsers']),
      activeChats: _parseOptionalInt(json['activeChats']),
      unreadMessages: _parseOptionalInt(json['unreadMessages']),
      pendingInterviews: _parseOptionalInt(json['pendingInterviews']),
      pendingVisaApplications:
          _parseOptionalInt(json['pendingVisaApplications']),
      pendingDeployments: _parseOptionalInt(json['pendingDeployments']),
      pendingContracts: _parseOptionalInt(json['pendingContracts']),
      pendingEmployerApprovals:
          _parseOptionalInt(json['pendingEmployerApprovals']),
      pendingAgentApprovals: _parseOptionalInt(json['pendingAgentApprovals']),
      pendingPayments: _parseOptionalInt(json['pendingPayments']),
      todaysRegistrations: _parseOptionalInt(json['todaysRegistrations']),
      todaysDeployments: _parseOptionalInt(json['todaysDeployments']),
      revenueSummary: json['revenueSummary'] == null
          ? null
          : double.tryParse(json['revenueSummary'].toString()),
      announcements: List<String>.from(json['announcements'] ?? []),
    );
  }
}

int? _parseOptionalInt(dynamic value) =>
    value == null ? null : int.tryParse(value.toString());

class StaffUser {
  final String id;
  final String fullName;
  final String email;
  final String role;
  final String department;
  final String blissId;
  final String country;

  StaffUser(
      {required this.id,
      required this.fullName,
      required this.email,
      required this.role,
      required this.department,
      required this.blissId,
      required this.country});

  factory StaffUser.fromJson(Map<String, dynamic> json) {
    return StaffUser(
      id: json['_id']?.toString() ?? '',
      fullName: json['fullName']?.toString() ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? '',
      department: json['department'] ?? '',
      blissId: json['blissId'] ?? '',
      country: json['country'] ?? '',
    );
  }
}
