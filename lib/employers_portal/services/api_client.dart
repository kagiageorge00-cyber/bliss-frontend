import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../config/app_config.dart';

class ApiClient {
  static final String baseUrl = AppConfig.backendUrl;

  static const String _tokenKey = 'bliss_auth_token';
  static const String _refreshTokenKey = 'bliss_refresh_token';

  String? _authToken;
  late http.Client _httpClient;
  final _secureStorage = const FlutterSecureStorage();
  late final Future<void> _tokenInitialization;

  ApiClient() {
    _httpClient = http.Client();
    _tokenInitialization = _initializeToken();
  }

  /// Initialize token from secure storage
  Future<void> _initializeToken() async {
    try {
      _authToken = await _secureStorage.read(key: _tokenKey);
    } catch (_) {
      _authToken = null;
    }
  }

  /// Set JWT authentication token
  Future<void> setAuthToken(String token) async {
    await _tokenInitialization;
    _authToken = token;
    await _secureStorage.write(key: _tokenKey, value: token);
  }

  /// Set refresh token
  Future<void> setRefreshToken(String token) async {
    await _secureStorage.write(key: _refreshTokenKey, value: token);
  }

  /// Get stored token
  String? getAuthToken() => _authToken;

  /// Read the persisted token after the async storage initialization completes.
  Future<String?> readStoredAuthToken() => _secureStorage.read(key: _tokenKey);

  /// Clear authentication
  Future<void> clearAuth() async {
    _authToken = null;
    await _secureStorage.delete(key: _tokenKey);
    await _secureStorage.delete(key: _refreshTokenKey);
  }

  /// Create headers with authentication
  Map<String, String> _getHeaders({bool requiresAuth = true}) {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (requiresAuth && _authToken != null) {
      headers['Authorization'] = 'Bearer $_authToken';
    }

    return headers;
  }

  /// GET request
  Future<Map<String, dynamic>> get(
    String endpoint, {
    bool requiresAuth = true,
  }) async {
    try {
      await _tokenInitialization;
      final response = await _httpClient
          .get(
            Uri.parse('$baseUrl$endpoint'),
            headers: _getHeaders(requiresAuth: requiresAuth),
          )
          .timeout(const Duration(seconds: 30));

      return _handleResponse(response,
          sessionExpiredOnUnauthorized: requiresAuth);
    } on TimeoutException {
      return {
        'success': false,
        'error': 'Request timeout. Please try again.',
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Network error: $e',
      };
    }
  }

  /// POST request
  Future<Map<String, dynamic>> post(
    String endpoint, {
    Map<String, dynamic>? body,
    bool requiresAuth = true,
  }) async {
    try {
      await _tokenInitialization;
      final response = await _httpClient
          .post(
            Uri.parse('$baseUrl$endpoint'),
            headers: _getHeaders(requiresAuth: requiresAuth),
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(const Duration(seconds: 30));

      return _handleResponse(response,
          sessionExpiredOnUnauthorized: requiresAuth);
    } on TimeoutException {
      return {
        'success': false,
        'error': 'Request timeout. Please try again.',
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Network error: $e',
      };
    }
  }

  /// PUT request
  Future<Map<String, dynamic>> put(
    String endpoint, {
    Map<String, dynamic>? body,
    bool requiresAuth = true,
  }) async {
    try {
      await _tokenInitialization;
      final response = await _httpClient
          .put(
            Uri.parse('$baseUrl$endpoint'),
            headers: _getHeaders(requiresAuth: requiresAuth),
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(const Duration(seconds: 30));

      return _handleResponse(response,
          sessionExpiredOnUnauthorized: requiresAuth);
    } on TimeoutException {
      return {
        'success': false,
        'error': 'Request timeout. Please try again.',
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Network error: $e',
      };
    }
  }

  /// DELETE request
  Future<Map<String, dynamic>> delete(
    String endpoint, {
    bool requiresAuth = true,
  }) async {
    try {
      await _tokenInitialization;
      final response = await _httpClient
          .delete(
            Uri.parse('$baseUrl$endpoint'),
            headers: _getHeaders(requiresAuth: requiresAuth),
          )
          .timeout(const Duration(seconds: 30));

      return _handleResponse(response,
          sessionExpiredOnUnauthorized: requiresAuth);
    } on TimeoutException {
      return {
        'success': false,
        'error': 'Request timeout. Please try again.',
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Network error: $e',
      };
    }
  }

  /// PATCH request
  Future<Map<String, dynamic>> patch(
    String endpoint, {
    Map<String, dynamic>? body,
    bool requiresAuth = true,
  }) async {
    try {
      await _tokenInitialization;
      final response = await _httpClient
          .patch(
            Uri.parse('$baseUrl$endpoint'),
            headers: _getHeaders(requiresAuth: requiresAuth),
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(const Duration(seconds: 30));

      return _handleResponse(response,
          sessionExpiredOnUnauthorized: requiresAuth);
    } on TimeoutException {
      return {
        'success': false,
        'error': 'Request timeout. Please try again.',
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Network error: $e',
      };
    }
  }

  /// Handle HTTP response
  Map<String, dynamic> _handleResponse(
    http.Response response, {
    bool sessionExpiredOnUnauthorized = true,
  }) {
    try {
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;

      // Only authenticated requests indicate that a stored token expired.
      if (response.statusCode == 401 && sessionExpiredOnUnauthorized) {
        clearAuth();
        return {
          'success': false,
          'error': 'Session expired. Please login again.',
          'statusCode': 401,
        };
      }

      // Handle other error status codes
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return {
          'success': false,
          'error': decoded['error'] ?? 'Server error',
          'statusCode': response.statusCode,
        };
      }

      // Preserve both the common `data` envelope and resource-specific fields
      // returned by deployment endpoints (for example `interview` or `payment`).
      return {
        ...decoded,
        'success': decoded['success'] ?? true,
        'statusCode': response.statusCode,
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Failed to parse response: $e',
        'statusCode': response.statusCode,
      };
    }
  }

  // ========== EMPLOYER ENDPOINTS ==========

  /// Register new employer (Company)
  Future<Map<String, dynamic>> registerEmployerCompany({
    required String companyName,
    required String businessType,
    required String contactPerson,
    required String position,
    required String email,
    required String phone,
    required String country,
    required String city,
    required String address,
    String? companyRegistrationNumber,
    String? website,
    String? companyLogo,
    required String password,
    required bool termsAccepted,
  }) =>
      post(
        '/api/employers/register',
        body: {
          'employerType': 'company',
          'companyName': companyName,
          'industry': businessType,
          'contactPerson': contactPerson,
          'contactPersonPosition': position,
          'email': email,
          'phone': phone,
          'country': country,
          'city': city,
          'companyAddress': address,
          'companyRegistrationNumber': companyRegistrationNumber,
          'website': website,
          'companyLogo': companyLogo,
          'password': password,
          'termsAccepted': termsAccepted,
        },
        requiresAuth: false,
      );

  /// Register new employer (Individual)
  Future<Map<String, dynamic>> registerEmployerIndividual({
    required String fullName,
    required String nationality,
    required String country,
    required String city,
    required String nationalIdPassport,
    required String phone,
    required String email,
    required String occupation,
    required String password,
    required bool termsAccepted,
  }) =>
      post(
        '/api/employers/register',
        body: {
          'employerType': 'individual',
          'fullName': fullName,
          'nationality': nationality,
          'country': country,
          'city': city,
          'nationalIdPassport': nationalIdPassport,
          'phone': phone,
          'email': email,
          'occupation': occupation,
          'password': password,
          'termsAccepted': termsAccepted,
        },
        requiresAuth: false,
      );

  /// Login employer
  Future<Map<String, dynamic>> loginEmployer({
    required String employerId,
    required String password,
  }) =>
      post(
        '/api/employers/login',
        body: {
          'employerId': employerId, // Can be employer code or email
          'password': password,
        },
        requiresAuth: false,
      );

  /// Get employer profile
  Future<Map<String, dynamic>> getEmployerProfile() =>
      get('/api/employers/profile');

  /// Update employer profile
  Future<Map<String, dynamic>> updateEmployerProfile(
    Map<String, dynamic> data,
  ) =>
      put('/api/employers/profile', body: data);

  /// Upload one employer KYC document to the backend storage service.
  Future<Map<String, dynamic>> uploadEmployerKycDocument({
    String? filePath,
    Uint8List? fileBytes,
    required String fileName,
    required String documentType,
  }) =>
      _uploadDocument(
        filePath: filePath,
        fileBytes: fileBytes,
        fileName: fileName,
        documentType: documentType,
        folder: 'employer_kyc',
      );

  Future<Map<String, dynamic>> uploadDeploymentReceipt({
    String? filePath,
    Uint8List? fileBytes,
    required String fileName,
  }) =>
      _uploadDocument(
        filePath: filePath,
        fileBytes: fileBytes,
        fileName: fileName,
        documentType: 'deployment_receipt',
        folder: 'deployment_receipts',
      );

  Future<Map<String, dynamic>> _uploadDocument({
    String? filePath,
    Uint8List? fileBytes,
    required String fileName,
    required String documentType,
    required String folder,
  }) async {
    try {
      await _tokenInitialization;
      if (fileBytes == null && (filePath == null || filePath.isEmpty)) {
        return {
          'success': false,
          'error': 'No readable document was provided.',
        };
      }

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/api/upload'),
      );

      request.headers.addAll({
        'Accept': 'application/json',
        if (_authToken != null) 'Authorization': 'Bearer $_authToken',
      });
      request.fields['type'] = documentType;
      request.fields['documentType'] = documentType;
      request.fields['field'] = documentType;
      request.fields['folder'] = folder;
      request.files.add(fileBytes != null
          ? http.MultipartFile.fromBytes(
              'file',
              fileBytes,
              filename: fileName,
            )
          : await http.MultipartFile.fromPath(
              'file',
              filePath!,
              filename: fileName,
            ));

      final streamedResponse = await request.send().timeout(
            const Duration(seconds: 45),
          );
      final responseBody =
          await streamedResponse.stream.transform(utf8.decoder).join();
      final decoded = responseBody.isEmpty
          ? <String, dynamic>{}
          : jsonDecode(responseBody) as Map<String, dynamic>;

      if (streamedResponse.statusCode < 200 ||
          streamedResponse.statusCode >= 300) {
        return {
          'success': false,
          'error': decoded['error'] ?? 'Document upload failed',
          'statusCode': streamedResponse.statusCode,
        };
      }

      return {
        ...decoded,
        'success': decoded['success'] ?? true,
        'statusCode': streamedResponse.statusCode,
      };
    } on TimeoutException {
      return {
        'success': false,
        'error': 'Document upload timed out. Please try again.',
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Document upload error: $e',
      };
    }
  }

  /// Submit employer KYC / verification details and supporting docs
  Future<Map<String, dynamic>> submitEmployerKyc(
          Map<String, dynamic> payload) =>
      post('/api/employers/kyc', body: payload);

  /// Submit a job to staff for review and marketplace publishing.
  Future<Map<String, dynamic>> submitJobForReview(
          Map<String, dynamic> payload) =>
      post('/api/jobs/submit-for-review', body: payload);

  /// Request password reset
  Future<Map<String, dynamic>> requestPasswordReset(String email) => post(
        '/api/employers/forgot-password',
        body: {'email': email},
        requiresAuth: false,
      );

  /// Reset password with token
  Future<Map<String, dynamic>> resetPassword({
    required String token,
    required String newPassword,
  }) =>
      post(
        '/api/employers/reset-password',
        body: {
          'token': token,
          'newPassword': newPassword,
        },
        requiresAuth: false,
      );

  // ========== CANDIDATE ENDPOINTS ==========

  /// Get all marketplace candidates with pagination
  Future<List<dynamic>> getMarketplaceCandidates({
    int page = 1,
    int limit = 20,
    String? searchQuery,
    String? country,
    String? position,
    String? status,
  }) async {
    final params = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
    };
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      params['search'] = searchQuery.trim();
    }
    if (country != null && country.trim().isNotEmpty) {
      params['country'] = country.trim();
    }
    if (position != null && position.trim().isNotEmpty) {
      params['jobPosition'] = position.trim();
    }
    if (status != null && status.trim().isNotEmpty) {
      params['availability'] = status.trim();
    }

    final queryString = params.entries
        .map((e) =>
            '${Uri.encodeQueryComponent(e.key)}=${Uri.encodeQueryComponent(e.value)}')
        .join('&');

    final response = await get('/api/marketplace/candidates?$queryString');
    if (response['success'] == true && response['data'] is List) {
      return response['data'] as List<dynamic>;
    }
    throw StateError(
      response['error']?.toString() ?? 'Failed to fetch marketplace candidates',
    );
  }

  /// Get all candidates with pagination
  Future<Map<String, dynamic>> getCandidates({
    int page = 1,
    int limit = 20,
    String? searchQuery,
    String? country,
    String? position,
    String? status,
  }) =>
      get('/api/marketplace/candidates?'
          '${_buildQueryString(page: page, limit: limit, searchQuery: searchQuery, country: country, position: position, status: status)}');

  /// Get single candidate profile from the marketplace endpoint
  Future<Map<String, dynamic>> getMarketplaceCandidateProfile(
          String candidateId) =>
      get('/api/marketplace/candidates/$candidateId');

  /// Get single candidate profile
  Future<Map<String, dynamic>> getCandidateProfile(String candidateId) =>
      getMarketplaceCandidateProfile(candidateId);

  String _buildQueryString({
    required int page,
    required int limit,
    String? searchQuery,
    String? country,
    String? position,
    String? status,
  }) {
    final params = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
    };
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      params['search'] = searchQuery.trim();
    }
    if (country != null && country.trim().isNotEmpty) {
      params['country'] = country.trim();
    }
    if (position != null && position.trim().isNotEmpty) {
      params['jobPosition'] = position.trim();
    }
    if (status != null && status.trim().isNotEmpty) {
      params['availability'] = status.trim();
    }
    return params.entries.map((e) => '${e.key}=${e.value}').join('&');
  }

  /// Save candidate to favorites
  Future<Map<String, dynamic>> saveCandidateAsFavorite(String candidateId) =>
      post(
        '/api/employers/favorites',
        body: {'candidateId': candidateId},
      );

  /// Remove candidate from favorites
  Future<Map<String, dynamic>> removeCandidateFromFavorites(
    String candidateId,
  ) =>
      delete('/api/employers/favorites/$candidateId');

  // ========== INTERVIEW ENDPOINTS ==========

  /// Request interview
  Future<Map<String, dynamic>> requestInterview({
    required String candidateId,
    String? deploymentId,
    required String interviewType,
    required String interviewDate,
    required String interviewTime,
    required String message,
    String? location,
  }) =>
      post(
        '/api/deployments/request',
        body: {
          'candidateId': candidateId,
          if (deploymentId != null && deploymentId.isNotEmpty)
            'deploymentId': deploymentId,
          'interviewType': interviewType == 'video_call'
              ? 'video'
              : interviewType == 'voice_call'
                  ? 'voice'
                  : 'text',
          'interviewDate': interviewDate,
          'interviewTime': interviewTime,
          'message': message,
          'notes': message,
          'location': location,
        },
      );

  /// Get employer interviews
  Future<Map<String, dynamic>> getInterviews({
    int page = 1,
    int limit = 20,
    String? status,
  }) {
    final params = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
    };
    if (status != null) params['status'] = status;

    final queryString =
        params.entries.map((e) => '${e.key}=${e.value}').join('&');

    return get('/api/interviews?$queryString');
  }

  /// Get single interview details
  Future<Map<String, dynamic>> getInterviewDetails(String interviewId) =>
      get('/api/interviews/$interviewId');

  /// Record interview result
  Future<Map<String, dynamic>> recordInterviewResult({
    required String interviewId,
    required String result, // 'pass' or 'fail'
    String? remarks,
  }) =>
      post(
        '/api/interviews/$interviewId/decision',
        body: {
          'decision': result == 'pass' ? 'passed' : 'failed',
          'reason': remarks,
        },
      );

  Future<Map<String, dynamic>> startInterview(String interviewId) => post(
        '/api/interviews/$interviewId/start',
        body: {},
      );

  Future<Map<String, dynamic>> createDeployment({
    required String candidateId,
    String? candidateName,
    String? candidateCountry,
    String? jobPosition,
    bool isInternational = false,
  }) =>
      post(
        '/api/deployments/create',
        body: {
          'candidateId': candidateId,
          'candidateName': candidateName,
          'candidateCountry': candidateCountry,
          'jobPosition': jobPosition,
          'isInternational': isInternational,
        },
      );

  Future<Map<String, dynamic>> getDeploymentDetails(String deploymentId) =>
      get('/api/deployments/${Uri.encodeComponent(deploymentId)}');

  // ========== CONTRACT ENDPOINTS ==========

  Future<Map<String, dynamic>> startCandidateConversation(String candidateId) =>
      post('/api/messages/conversations', body: {'candidateId': candidateId});

  Future<Map<String, dynamic>> getEmployerConversations() =>
      get('/api/messages/employer/conversations');

  Future<Map<String, dynamic>> getConversationMessages(String conversationId) =>
      get('/api/messages/${Uri.encodeComponent(conversationId)}');

  Future<Map<String, dynamic>> sendCandidateMessage({
    required String conversationId,
    required String senderId,
    required String candidateId,
    required String message,
  }) =>
      post(
        '/api/messages/send',
        body: {
          'conversationId': conversationId,
          'senderId': senderId,
          'receiverId': candidateId,
          'message': message,
        },
      );

  Future<Map<String, dynamic>> getEmployerSupportTickets() =>
      get('/api/employers/support/tickets');

  Future<Map<String, dynamic>> createEmployerSupportTicket({
    required String subject,
    required String description,
  }) =>
      post(
        '/api/employers/support/tickets',
        body: {'subject': subject, 'description': description},
      );

  /// Generate contract
  Future<Map<String, dynamic>> generateContract({
    required String deploymentId,
    required String companyName,
    required String jobDescription,
    required String candidateId,
    required String jobPosition,
    required String country,
    required double salary,
    required String currency,
    required String workingHours,
    required String contractDuration,
    required bool accommodation,
    required bool food,
    required bool medicalCover,
    required bool transportation,
    required String airTicketResponsibility,
    required String overtimePolicy,
    required int leaveDays,
    required String probationPeriod,
    required String contractStartDate,
    String? specialTerms,
  }) =>
      post(
        '/api/contracts/generate',
        body: {
          'deploymentId': deploymentId,
          'companyName': companyName,
          'jobDescription': jobDescription,
          'candidateId': candidateId,
          'jobPosition': jobPosition,
          'country': country,
          'salary': salary,
          'currency': currency,
          'workingHours': workingHours,
          'contractDuration': contractDuration,
          'accommodation': accommodation,
          'food': food,
          'medicalCover': medicalCover,
          'transportation': transportation,
          'airTicketResponsibility': airTicketResponsibility,
          'overtimePolicy': overtimePolicy,
          'leaveDays': leaveDays,
          'probationPeriod': probationPeriod,
          'contractStartDate': contractStartDate,
          'specialTerms': specialTerms,
        },
      );

  /// Get employer contracts
  Future<Map<String, dynamic>> getContracts({
    int page = 1,
    int limit = 20,
    String? status,
  }) {
    final params = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
    };
    if (status != null) params['status'] = status;

    final queryString =
        params.entries.map((e) => '${e.key}=${e.value}').join('&');

    return get('/api/contracts?$queryString');
  }

  /// Get contract details
  Future<Map<String, dynamic>> getContractDetails(String contractId) =>
      get('/api/contracts/$contractId');

  /// Send contract to candidate
  Future<Map<String, dynamic>> sendContractToCandidate(String contractId) =>
      post(
        '/api/contracts/$contractId/send',
        body: {},
      );

  /// Get contract PDF
  Future<Map<String, dynamic>> getContractPdf(String contractId) =>
      get('/api/contracts/$contractId/pdf');

  // ========== PAYMENT ENDPOINTS ==========

  Future<Map<String, dynamic>> processDeploymentPayment({
    required String deploymentId,
    required double amount,
    required String paymentMethod,
    required double grossSalary,
    required String candidateName,
    required String referenceNumber,
    required String? receiptUrl,
    required bool isInternational,
  }) =>
      post(
        '/api/deployments/$deploymentId/pay',
        body: {
          'amount': amount,
          'paymentMethod': paymentMethod,
          'grossSalary': grossSalary,
          'candidateName': candidateName,
          'referenceNumber': referenceNumber,
          if (receiptUrl != null) 'receiptUrl': receiptUrl,
          'isInternational': isInternational,
        },
      );

  Future<Map<String, dynamic>> uploadDeploymentTicket({
    required String deploymentId,
    required Map<String, dynamic> ticket,
  }) =>
      post('/api/deployments/$deploymentId/ticket', body: ticket);

  Future<Map<String, dynamic>> completeDeployment(String deploymentId) =>
      post('/api/deployments/$deploymentId/complete', body: {});

  Future<Map<String, dynamic>> getReleasedCandidateDocuments(
          String deploymentId) =>
      get('/api/deployments/$deploymentId/candidate-documents');

  /// Register employer (already done in separate field but API call below)
  Future<Map<String, dynamic>> registerEmployer(
    Map<String, dynamic> body,
  ) =>
      post(
        '/api/employers/register',
        body: body,
        requiresAuth: false,
      );

  Future<Map<String, dynamic>> uploadDeploymentVisa({
    required String deploymentId,
    required String visaNumber,
    required String filePath,
    required String visaIssueDate,
    required String visaExpiryDate,
    String? remarks,
  }) async {
    try {
      await _tokenInitialization;
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/api/deployments/$deploymentId/visa'),
      );
      request.headers.addAll({
        'Accept': 'application/json',
        if (_authToken != null) 'Authorization': 'Bearer $_authToken',
      });
      request.fields['visaNumber'] = visaNumber;
      request.fields['visaIssueDate'] = visaIssueDate;
      request.fields['visaExpiryDate'] = visaExpiryDate;
      if (remarks != null && remarks.trim().isNotEmpty) {
        request.fields['remarks'] = remarks.trim();
      }
      request.files.add(await http.MultipartFile.fromPath(
        'visaFile',
        filePath,
        filename: filePath.split(Platform.pathSeparator).last,
      ));

      final streamedResponse = await request.send().timeout(
            const Duration(seconds: 45),
          );
      final responseBody =
          await streamedResponse.stream.transform(utf8.decoder).join();
      final decoded = responseBody.isEmpty
          ? <String, dynamic>{}
          : jsonDecode(responseBody) as Map<String, dynamic>;
      if (streamedResponse.statusCode < 200 ||
          streamedResponse.statusCode >= 300) {
        return {
          'success': false,
          'error': decoded['error'] ?? 'Visa upload failed',
          'statusCode': streamedResponse.statusCode,
        };
      }
      return decoded;
    } on TimeoutException {
      return {'success': false, 'error': 'Visa upload timed out'};
    } catch (e) {
      return {'success': false, 'error': 'Visa upload failed: $e'};
    }
  }

  Future<Map<String, dynamic>> uploadDeploymentDocument({
    required String deploymentId,
    required String documentType,
    required String filePath,
  }) async {
    try {
      await _tokenInitialization;
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/api/deployments/$deploymentId/documents'),
      );
      request.headers.addAll({
        'Accept': 'application/json',
        if (_authToken != null) 'Authorization': 'Bearer $_authToken',
      });
      request.fields['documentType'] = documentType;
      request.files
          .add(await http.MultipartFile.fromPath('document', filePath));
      final response =
          await request.send().timeout(const Duration(seconds: 45));
      final body = await response.stream.transform(utf8.decoder).join();
      final decoded = body.isEmpty
          ? <String, dynamic>{}
          : jsonDecode(body) as Map<String, dynamic>;
      return {
        ...decoded,
        'success': decoded['success'] ??
            (response.statusCode >= 200 && response.statusCode < 300),
      };
    } catch (e) {
      return {'success': false, 'error': 'Document upload error: $e'};
    }
  }

  // ========== VISA ENDPOINTS ==========

  /// Upload visa
  Future<Map<String, dynamic>> uploadVisa({
    required String candidateId,
    required String visaNumber,
    required String visaPdfUrl,
    required String visaIssueDate,
    required String visaExpiryDate,
    String? remarks,
  }) =>
      post(
        '/api/visa/upload',
        body: {
          'candidateId': candidateId,
          'visaNumber': visaNumber,
          'visaPdfUrl': visaPdfUrl,
          'visaIssueDate': visaIssueDate,
          'visaExpiryDate': visaExpiryDate,
          'remarks': remarks,
        },
      );

  /// Get visa records
  Future<Map<String, dynamic>> getVisaRecords({
    int page = 1,
    int limit = 20,
  }) {
    final params = {
      'page': page.toString(),
      'limit': limit.toString(),
    };
    final queryString =
        params.entries.map((e) => '${e.key}=${e.value}').join('&');

    return get('/api/visa?$queryString');
  }

  // ========== TICKET ENDPOINTS ==========

  /// Upload ticket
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
  }) =>
      post(
        '/api/tickets/upload',
        body: {
          'candidateId': candidateId,
          'airline': airline,
          'flightNumber': flightNumber,
          'departureAirport': departureAirport,
          'arrivalAirport': arrivalAirport,
          'departureDate': departureDate,
          'departureTime': departureTime,
          'ticketPdfUrl': ticketPdfUrl,
          'boardingPassUrl': boardingPassUrl,
        },
      );

  /// Get ticket records
  Future<Map<String, dynamic>> getTicketRecords({
    int page = 1,
    int limit = 20,
  }) {
    final params = {
      'page': page.toString(),
      'limit': limit.toString(),
    };
    final queryString =
        params.entries.map((e) => '${e.key}=${e.value}').join('&');

    return get('/api/tickets?$queryString');
  }

  // ========== DASHBOARD ENDPOINTS ==========

  /// Get dashboard statistics
  Future<Map<String, dynamic>> getDashboardStats() =>
      get('/api/employers/dashboard-stats');

  /// Get recruitment timeline
  Future<Map<String, dynamic>> getRecruitmentTimeline(String candidateId) =>
      get('/api/timeline/$candidateId');

  // ========== NOTIFICATION ENDPOINTS ==========

  /// Get notifications
  Future<Map<String, dynamic>> getNotifications({
    required String userId,
    int page = 1,
    int limit = 50,
    bool? unreadOnly,
  }) {
    final params = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
    };
    if (unreadOnly == true) params['unreadOnly'] = 'true';

    final queryString =
        params.entries.map((e) => '${e.key}=${e.value}').join('&');

    return get(
      '/api/notifications/${Uri.encodeComponent(userId)}?$queryString',
    );
  }

  Future<Map<String, dynamic>> getEmployerNotifications(String employerId) =>
      get('/api/employers/${Uri.encodeComponent(employerId)}/notifications');

  /// Mark notification as read
  Future<Map<String, dynamic>> markNotificationAsRead(String notificationId) =>
      patch(
        '/api/notifications/${Uri.encodeComponent(notificationId)}/read',
      );

  Future<Map<String, dynamic>> markEmployerNotificationAsRead({
    required String employerId,
    required String notificationId,
  }) =>
      patch(
        '/api/employers/${Uri.encodeComponent(employerId)}/notifications/'
        '${Uri.encodeComponent(notificationId)}/read',
      );

  /// Mark all notifications as read
  Future<Map<String, dynamic>> markAllNotificationsAsRead() => post(
        '/api/notifications/read-all',
        body: {},
      );

  /// Dispose HTTP client
  void dispose() {
    _httpClient.close();
  }
}
