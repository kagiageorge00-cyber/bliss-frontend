import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:bliss_mobile/config/app_config.dart';

class ApiClient {
  ApiClient({String? baseUrl}) : _baseUrl = baseUrl ?? AppConfig.backendUrl {
    if (_baseUrl.isEmpty) {
      throw Exception(
          'BACKEND_URL not configured. Provide --dart-define=BACKEND_URL=https://api.yourdomain.com');
    }
  }

  final String _baseUrl;
  String? _token;

  void setAuthToken(String? token) => _token = token;

  Map<String, String> _headers([Map<String, String>? extra]) {
    final h = <String, String>{
      'Accept': 'application/json',
    };
    if (_token != null && _token!.isNotEmpty) {
      h['Authorization'] = 'Bearer $_token';
    }
    if (extra != null) h.addAll(extra);
    return h;
  }

  Future<Map<String, dynamic>> applyCandidate(Map<String, dynamic> body) async {
    final uri = Uri.parse('$_baseUrl/api/apply');
    final res = await http.post(uri,
        headers: _headers({'Content-Type': 'application/json'}),
        body: jsonEncode(body));
    return _parse(res);
  }

  Future<Map<String, dynamic>> registerCandidate(
      Map<String, dynamic> body) async {
    final uri = Uri.parse('$_baseUrl/api/register');
    final res = await http.post(uri,
        headers: _headers({'Content-Type': 'application/json'}),
        body: jsonEncode(body));
    return _parse(res);
  }

  Future<Map<String, dynamic>> applyToJob(
      String jobId, Map<String, dynamic> body) async {
    final uri = Uri.parse('$_baseUrl/api/jobs/$jobId/apply');
    final res = await http.post(uri,
        headers: _headers({'Content-Type': 'application/json'}),
        body: jsonEncode(body));
    return _parse(res);
  }

  Future<Map<String, dynamic>> registerTravelUser(
      Map<String, dynamic> body) async {
    final uri = Uri.parse('$_baseUrl/api/travel/register');
    final res = await http.post(uri,
        headers: _headers({'Content-Type': 'application/json'}),
        body: jsonEncode(body));
    final parsed = _parse(res);
    if (parsed['success'] == true && parsed['token'] != null) {
      setAuthToken(parsed['token'] as String);
    }
    return parsed;
  }

  Future<Map<String, dynamic>> loginTravelUser(
      {required String email, required String password}) async {
    final uri = Uri.parse('$_baseUrl/api/travel/login');
    final res = await http.post(uri,
        headers: _headers({'Content-Type': 'application/json'}),
        body: jsonEncode({'email': email, 'password': password}));
    final parsed = _parse(res);
    if (parsed['success'] == true && parsed['token'] != null) {
      setAuthToken(parsed['token'] as String);
    }
    return parsed;
  }

  Future<Map<String, dynamic>> submitTravelVisaApplication(
      Map<String, dynamic> body) async {
    final uri = Uri.parse('$_baseUrl/api/visa/apply');
    final res = await http.post(uri,
        headers: _headers({'Content-Type': 'application/json'}),
        body: jsonEncode(body));
    return _parse(res);
  }

  Future<List<dynamic>> searchTravelFlights(
      {required String origin,
      required String destination,
      required String departureDate}) async {
    final uri = Uri.parse('$_baseUrl/api/flights/search');
    final res = await http.post(uri,
        headers: _headers({'Content-Type': 'application/json'}),
        body: jsonEncode({
          'origin': origin,
          'destination': destination,
          'departureDate': departureDate,
        }));
    final parsed = _parse(res);
    if (parsed['success'] == true && parsed['flights'] is List) {
      return parsed['flights'] as List<dynamic>;
    }
    return [];
  }

  Future<Map<String, dynamic>> bookTravelFlight(
      Map<String, dynamic> body) async {
    final uri = Uri.parse('$_baseUrl/api/flights/book');
    final res = await http.post(uri,
        headers: _headers({'Content-Type': 'application/json'}),
        body: jsonEncode(body));
    return _parse(res);
  }

  Future<List<dynamic>> getTravelHolidayPackages() async {
    final uri = Uri.parse('$_baseUrl/api/holidays');
    final res = await http.get(uri, headers: _headers());
    final parsed = _parse(res);
    if (parsed['success'] == true && parsed['holidays'] is List) {
      return parsed['holidays'] as List<dynamic>;
    }
    return [];
  }

  Future<Map<String, dynamic>> bookTravelHoliday(
      Map<String, dynamic> body) async {
    final uri = Uri.parse('$_baseUrl/api/holidays/book');
    final res = await http.post(uri,
        headers: _headers({'Content-Type': 'application/json'}),
        body: jsonEncode(body));
    return _parse(res);
  }

  Future<Map<String, dynamic>> createTravelPayment({
    required double amount,
    required String paymentMethod,
    required String title,
    String? email,
    String? phoneNumber,
    Map<String, dynamic>? metadata,
    Map<String, dynamic>? candidate,
  }) async {
    final uri = Uri.parse('$_baseUrl/api/payments/intasend');
    final res = await http.post(uri,
        headers: _headers({'Content-Type': 'application/json'}),
        body: jsonEncode({
          'amount': amount,
          'paymentMethod': paymentMethod,
          'title': title,
          'email': email,
          'phoneNumber': phoneNumber,
          'metadata': metadata ?? {},
          'candidate': candidate ?? {},
        }));
    return _parse(res);
  }

  Future<Map<String, dynamic>> createPayment({
    required String userId,
    required double amount,
    required String paymentMethod,
    String? email,
    String? name,
    String? title,
  }) async {
    final uri = Uri.parse('$_baseUrl/api/payments/payment');
    final body = {
      'userId': userId,
      'amount': amount,
      'paymentMethod': paymentMethod,
      'email': email,
      'name': name,
      'title': title,
    };
    final res = await http.post(uri,
        headers: _headers({'Content-Type': 'application/json'}),
        body: jsonEncode(body));
    return _parse(res);
  }

  Future<Map<String, dynamic>> verifyPayment({required String userId}) async {
    final uri = Uri.parse('$_baseUrl/api/payments/verify');
    final res = await http.post(uri,
        headers: _headers({'Content-Type': 'application/json'}),
        body: jsonEncode({'userId': userId}));
    return _parse(res);
  }

  Future<Map<String, dynamic>> getCandidateFormData(
      {String? candidateId, String? phone}) async {
    final q = <String, String>{};
    if (candidateId != null) q['candidateId'] = candidateId;
    if (phone != null) q['phone'] = phone;
    final uri = Uri.parse('$_baseUrl/api/candidate-form/data')
        .replace(queryParameters: q);
    final res = await http.get(uri, headers: _headers());
    return _parse(res);
  }

  /// Get booking payment status (flight or holiday)
  Future<Map<String, dynamic>> getBookingPaymentStatus(String bookingId) async {
    final uri = Uri.parse('$_baseUrl/api/payments/status/$bookingId');
    final res = await http.get(uri, headers: _headers());
    return _parse(res);
  }

  /// Download invoice PDF bytes for a booking
  Future<Uint8List?> downloadInvoice(String bookingId) async {
    final uri = Uri.parse('$_baseUrl/api/payments/invoice/$bookingId');
    final res = await http.get(uri, headers: _headers());
    if (res.statusCode == 200) return res.bodyBytes;
    return null;
  }

  Future<Map<String, dynamic>> loginCandidate(
      {required String candidateId, required String password}) async {
    final uri = Uri.parse('$_baseUrl/api/candidate/login');
    final res = await http.post(uri,
        headers: _headers({'Content-Type': 'application/json'}),
        body: jsonEncode({'candidateId': candidateId, 'password': password}));
    return _parse(res);
  }

  Future<Map<String, dynamic>> uploadFile(String filePath,
      {String field = 'image', String? candidateId}) async {
    final file = File(filePath);
    final uri = Uri.parse('$_baseUrl/api/upload');
    final req = http.MultipartRequest('POST', uri);
    final uploadType = field == 'introVideo' ? 'candidate_video' : field;
    req.headers.addAll(_headers());
    req.fields['field'] = field;
    req.fields['documentType'] = field;
    req.fields['type'] = uploadType;
    if (candidateId != null && candidateId.isNotEmpty) {
      req.fields['candidateId'] = candidateId;
    }
    req.files.add(await http.MultipartFile.fromPath('file', file.path));
    final streamed = await req.send();
    final res = await http.Response.fromStream(streamed);
    return _parse(res);
  }

  Future<Map<String, dynamic>> uploadFileBytes(Uint8List bytes, String fileName,
      {String field = 'image', String? candidateId}) async {
    final uri = Uri.parse('$_baseUrl/api/upload');
    final req = http.MultipartRequest('POST', uri);
    final uploadType = field == 'introVideo' ? 'candidate_video' : field;
    req.headers.addAll(_headers());
    req.fields['field'] = field;
    req.fields['documentType'] = field;
    req.fields['type'] = uploadType;
    if (candidateId != null && candidateId.isNotEmpty) {
      req.fields['candidateId'] = candidateId;
    }
    req.files.add(http.MultipartFile.fromBytes(
      'file',
      bytes,
      filename: fileName,
    ));
    final streamed = await req.send();
    final res = await http.Response.fromStream(streamed);
    return _parse(res);
  }

  Future<Map<String, dynamic>> registerAgent(Map<String, dynamic> body) async {
    final uri = Uri.parse('$_baseUrl/api/agent-portal/register');
    final res = await http.post(uri,
        headers: _headers({'Content-Type': 'application/json'}),
        body: jsonEncode(body));
    final parsed = _parse(res);
    if (parsed['success'] == true && parsed['token'] != null) {
      setAuthToken(parsed['token'] as String);
    }
    return parsed;
  }

  Future<Map<String, dynamic>> registerAgentLead(
      Map<String, dynamic> body) async {
    final uri = Uri.parse('$_baseUrl/api/agent-portal/referrals');
    final res = await http.post(uri,
        headers: _headers({'Content-Type': 'application/json'}),
        body: jsonEncode(body));
    return _parse(res);
  }

  Future<Map<String, dynamic>> loginStaff(
      {required String email, required String password}) async {
    final uri = Uri.parse('$_baseUrl/api/staff/login');
    final res = await http.post(
      uri,
      headers: _headers({'Content-Type': 'application/json'}),
      body: jsonEncode({'email': email, 'password': password}),
    );
    final parsed = _parse(res);
    if (parsed['success'] == true && parsed['token'] != null) {
      setAuthToken(parsed['token'] as String);
    }
    return parsed;
  }

  Future<Map<String, dynamic>> adminLogin({
    required String username,
    required String password,
    String? role,
  }) async {
    final uri = Uri.parse('$_baseUrl/api/admin/login');
    final res = await http.post(uri,
        headers: _headers({'Content-Type': 'application/json'}),
        body: jsonEncode({
          'username': username,
          'password': password,
          if (role != null) 'role': role,
        }));
    return _parse(res);
  }

  Future<Map<String, dynamic>> getAdminDashboardSummary() async {
    final uri = Uri.parse('$_baseUrl/api/admin/dashboard/summary');
    final res = await http.get(uri, headers: _headers());
    return _parse(res);
  }

  Future<List<dynamic>> getAdminCandidates() async {
    final uri = Uri.parse('$_baseUrl/api/admin/candidates');
    final res = await http.get(uri, headers: _headers());
    final parsed = _parse(res);
    if (parsed['success'] == true && parsed['data'] is List) {
      return parsed['data'] as List<dynamic>;
    }
    return [];
  }

  Future<List<dynamic>> getAdminEmployers() async {
    final uri = Uri.parse('$_baseUrl/api/admin/employers');
    final res = await http.get(uri, headers: _headers());
    final parsed = _parse(res);
    if (parsed['success'] == true && parsed['data'] is List) {
      return parsed['data'] as List<dynamic>;
    }
    if (parsed['success'] == true && parsed['employers'] is List) {
      return parsed['employers'] as List<dynamic>;
    }
    return [];
  }

  Future<List<dynamic>> getAdminNotifications() async {
    final uri = Uri.parse('$_baseUrl/api/admin/notifications');
    final res = await http.get(uri, headers: _headers());
    final parsed = _parse(res);
    if (parsed['success'] == true && parsed['data'] is List) {
      return parsed['data'] as List<dynamic>;
    }
    if (parsed['success'] == true && parsed['notifications'] is List) {
      return parsed['notifications'] as List<dynamic>;
    }
    return [];
  }

  Future<List<dynamic>> getAdminSocialSharePosts() async {
    final uri = Uri.parse('$_baseUrl/api/admin/social-share-posts');
    final res = await http.get(uri, headers: _headers());
    final parsed = _parse(res);
    if (parsed['success'] == true && parsed['data'] is List) {
      return parsed['data'] as List<dynamic>;
    }
    return [];
  }

  Future<Map<String, dynamic>> createAdminSocialSharePost({
    required String caption,
    required String imageUrl,
    required String jobId,
  }) async {
    final uri = Uri.parse('$_baseUrl/api/admin/social-share-posts');
    final res = await http.post(
      uri,
      headers: _headers({'Content-Type': 'application/json'}),
      body: jsonEncode(
          {'caption': caption, 'imageUrl': imageUrl, 'jobId': jobId}),
    );
    return _parse(res);
  }

  Future<List<Map<String, dynamic>>> getMarketingVideos(
    String audience, {
    bool admin = false,
  }) async {
    final audiencePath = Uri.encodeComponent(audience);
    final path = admin
        ? '/api/marketing/admin/$audiencePath/videos'
        : '/api/marketing/$audiencePath/videos';
    final res =
        await http.get(Uri.parse('$_baseUrl$path'), headers: _headers());
    final parsed = _parse(res);
    if (parsed['success'] != true || parsed['data'] is! List) {
      throw Exception(parsed['error']?.toString() ?? 'Could not load videos.');
    }
    return (parsed['data'] as List)
        .map((video) => Map<String, dynamic>.from(video as Map))
        .toList(growable: false);
  }

  Future<Map<String, dynamic>> uploadMarketingVideo({
    required Uint8List bytes,
    required String fileName,
    required String title,
    required String audience,
  }) async {
    final uri = Uri.parse('$_baseUrl/api/marketing/admin/videos');
    final request = http.MultipartRequest('POST', uri)
      ..headers.addAll(_headers())
      ..fields['title'] = title
      ..fields['audience'] = audience
      ..files.add(http.MultipartFile.fromBytes(
        'video',
        bytes,
        filename: fileName,
      ));
    final streamed = await request.send();
    return _parse(await http.Response.fromStream(streamed));
  }

  Future<Map<String, dynamic>> updateMarketingVideo(
    String videoId, {
    String? title,
    bool? isActive,
  }) async {
    final uri = Uri.parse(
      '$_baseUrl/api/marketing/admin/videos/${Uri.encodeComponent(videoId)}',
    );
    final res = await http.patch(
      uri,
      headers: _headers({'Content-Type': 'application/json'}),
      body: jsonEncode({
        if (title != null) 'title': title,
        if (isActive != null) 'isActive': isActive,
      }),
    );
    return _parse(res);
  }

  Future<Map<String, dynamic>> reorderMarketingVideos(
    String audience,
    List<String> videoIds,
  ) async {
    final uri = Uri.parse(
      '$_baseUrl/api/marketing/admin/${Uri.encodeComponent(audience)}/order',
    );
    final res = await http.put(
      uri,
      headers: _headers({'Content-Type': 'application/json'}),
      body: jsonEncode({'videoIds': videoIds}),
    );
    return _parse(res);
  }

  Future<Map<String, dynamic>> deleteMarketingVideo(String videoId) async {
    final uri = Uri.parse(
      '$_baseUrl/api/marketing/admin/videos/${Uri.encodeComponent(videoId)}',
    );
    final res = await http.delete(uri, headers: _headers());
    return _parse(res);
  }

  Future<List<Map<String, dynamic>>> getMarketingAssets({
    String? kind,
    String? audience,
  }) async {
    final uri = Uri.parse('$_baseUrl/api/marketing/admin/assets').replace(
      queryParameters: {
        if (kind != null) 'kind': kind,
        if (audience != null) 'audience': audience,
      },
    );
    final res = await http.get(uri, headers: _headers());
    final parsed = _parse(res);
    if (parsed['success'] != true || parsed['data'] is! List) {
      throw Exception(
          parsed['error']?.toString() ?? 'Could not load media assets.');
    }
    return (parsed['data'] as List)
        .map((asset) => Map<String, dynamic>.from(asset as Map))
        .toList(growable: false);
  }

  Future<List<Map<String, dynamic>>> searchPixabay(String query) async {
    final uri = Uri.parse('$_baseUrl/api/marketing/admin/assets/pixabay/search')
        .replace(queryParameters: {'q': query});
    final res = await http.get(uri, headers: _headers());
    final parsed = _parse(res);
    if (parsed['success'] != true || parsed['data'] is! List) {
      throw Exception(parsed['error']?.toString() ?? 'Pixabay search failed.');
    }
    return (parsed['data'] as List)
        .map((asset) => Map<String, dynamic>.from(asset as Map))
        .toList(growable: false);
  }

  Future<Map<String, dynamic>> importPixabayAsset({
    required String title,
    required String audience,
    required String sourcePageUrl,
    required String previewUrl,
    required String attribution,
  }) async {
    final uri =
        Uri.parse('$_baseUrl/api/marketing/admin/assets/pixabay/import');
    final res = await http.post(
      uri,
      headers: _headers({'Content-Type': 'application/json'}),
      body: jsonEncode({
        'title': title,
        'audience': audience,
        'sourcePageUrl': sourcePageUrl,
        'previewUrl': previewUrl,
        'attribution': attribution,
      }),
    );
    return _parse(res);
  }

  Future<Map<String, dynamic>> createMarketingSlideshow({
    required String title,
    required String audience,
    required List<String> imageAssetIds,
    required String template,
    required String format,
    required String headline,
    required String subheadline,
    required String callToAction,
    required String brandColor,
    String? musicAssetId,
    String? voiceoverAssetId,
    String? brandLogoAssetId,
  }) async {
    final uri = Uri.parse(
      '$_baseUrl/api/marketing/admin/videos/create-from-images',
    );
    final res = await http.post(
      uri,
      headers: _headers({'Content-Type': 'application/json'}),
      body: jsonEncode({
        'title': title,
        'audience': audience,
        'imageAssetIds': imageAssetIds,
        'template': template,
        'format': format,
        'headline': headline,
        'subheadline': subheadline,
        'callToAction': callToAction,
        'brandColor': brandColor,
        if (musicAssetId != null) 'musicAssetId': musicAssetId,
        if (voiceoverAssetId != null) 'voiceoverAssetId': voiceoverAssetId,
        if (brandLogoAssetId != null) 'brandLogoAssetId': brandLogoAssetId,
      }),
    );
    return _parse(res);
  }

  Future<Map<String, dynamic>> uploadMarketingAsset({
    required Uint8List bytes,
    required String fileName,
    required String kind,
    required String audience,
    required String title,
    String licenseName = '',
    String licenseUrl = '',
    String attribution = '',
    List<String> allowedPlatforms = const [],
    bool rightsConfirmed = false,
  }) async {
    final uri = Uri.parse('$_baseUrl/api/marketing/admin/assets/upload');
    final request = http.MultipartRequest('POST', uri)
      ..headers.addAll(_headers())
      ..fields['kind'] = kind
      ..fields['audience'] = audience
      ..fields['title'] = title
      ..fields['licenseName'] = licenseName
      ..fields['licenseUrl'] = licenseUrl
      ..fields['attribution'] = attribution
      ..fields['allowedPlatforms'] = jsonEncode(allowedPlatforms)
      ..fields['rightsConfirmed'] = rightsConfirmed.toString()
      ..files.add(http.MultipartFile.fromBytes(
        'asset',
        bytes,
        filename: fileName,
      ));
    final streamed = await request.send();
    return _parse(await http.Response.fromStream(streamed));
  }

  Future<Map<String, dynamic>> deleteMarketingAsset(String assetId) async {
    final uri = Uri.parse(
      '$_baseUrl/api/marketing/admin/assets/${Uri.encodeComponent(assetId)}',
    );
    final res = await http.delete(uri, headers: _headers());
    return _parse(res);
  }

  Future<Map<String, dynamic>> getAdminRoles() async {
    final uri = Uri.parse('$_baseUrl/api/admin/roles');
    final res = await http.get(uri, headers: _headers());
    return _parse(res);
  }

  Future<List<dynamic>> getAdminPendingPayments() async {
    final uri = Uri.parse('$_baseUrl/api/admin/payments/pending');
    final res = await http.get(uri, headers: _headers());
    final parsed = _parse(res);
    if (res.statusCode < 200 ||
        res.statusCode >= 300 ||
        parsed['success'] != true) {
      throw Exception(parsed['error']?.toString() ??
          'Unable to load pending payments (HTTP ${res.statusCode})');
    }
    if (parsed['success'] == true && parsed['data'] is List) {
      return parsed['data'] as List<dynamic>;
    }
    throw Exception('Pending payments response did not contain a data list');
  }

  Future<List<dynamic>> getAdminPendingDeploymentPayments() async {
    final uri = Uri.parse('$_baseUrl/api/admin/deployments/payments/pending');
    final res = await http.get(uri, headers: _headers());
    final parsed = _parse(res);
    if (res.statusCode < 200 ||
        res.statusCode >= 300 ||
        parsed['success'] != true) {
      throw Exception(parsed['error']?.toString() ??
          'Unable to load pending deployment payments (HTTP ${res.statusCode})');
    }
    if (parsed['data'] is List) return parsed['data'] as List<dynamic>;
    throw Exception('Deployment payments response did not contain a data list');
  }

  Future<Map<String, dynamic>> approveAdminDeploymentPayment(
      String paymentId) async {
    final uri = Uri.parse(
        '$_baseUrl/api/admin/deployments/payments/$paymentId/approve');
    final res = await http.post(uri, headers: _headers());
    return _parse(res);
  }

  Future<List<dynamic>> searchAdminMarketplaceCandidates({
    String query = '',
    String status = '',
  }) async {
    final uri = Uri.parse('$_baseUrl/api/admin/marketplace/search').replace(
      queryParameters: {
        if (query.isNotEmpty) 'query': query,
        if (status.isNotEmpty) 'status': status,
      },
    );
    final res = await http.get(uri, headers: _headers());
    final parsed = _parse(res);
    if (parsed['success'] == true && parsed['data'] is List) {
      return parsed['data'] as List<dynamic>;
    }
    return [];
  }

  Future<Map<String, dynamic>> updateAdminMarketplaceCandidate(
    String candidateId,
    Map<String, dynamic> body,
  ) async {
    final uri =
        Uri.parse('$_baseUrl/api/admin/marketplace/candidates/$candidateId');
    final res = await http.patch(
      uri,
      headers: _headers({'Content-Type': 'application/json'}),
      body: jsonEncode(body),
    );
    return _parse(res);
  }

  Future<Map<String, dynamic>> approveAdminPayment(String paymentId) async {
    final uri = Uri.parse('$_baseUrl/api/admin/payments/$paymentId/approve');
    final res = await http.post(uri, headers: _headers());
    return _parse(res);
  }

  Future<List<dynamic>> getAdminAgents() async {
    final uri = Uri.parse('$_baseUrl/api/admin/agents');
    final res = await http.get(uri, headers: _headers());
    final parsed = _parse(res);
    if (parsed['success'] == true && parsed['data'] is List) {
      return parsed['data'] as List<dynamic>;
    }
    return [];
  }

  Future<List<dynamic>> getAdminStaffAccounts() async {
    final uri = Uri.parse('$_baseUrl/api/admin/staff');
    final res = await http.get(uri, headers: _headers());
    final parsed = _parse(res);
    if (parsed['success'] == true && parsed['data'] is List) {
      return parsed['data'] as List<dynamic>;
    }
    return [];
  }

  Future<Map<String, dynamic>> createAdminStaffAccount(
      Map<String, dynamic> body) async {
    final uri = Uri.parse('$_baseUrl/api/admin/staff');
    final res = await http.post(uri,
        headers: _headers({'Content-Type': 'application/json'}),
        body: jsonEncode(body));
    return _parse(res);
  }

  Future<Map<String, dynamic>> getStaffDashboard() async {
    final uri = Uri.parse('$_baseUrl/api/staff/dashboard');
    final res = await http.get(uri, headers: _headers());
    return _parse(res);
  }

  Future<Map<String, dynamic>> loginAgent(
      {required String identifier, required String password}) async {
    final uri = Uri.parse('$_baseUrl/api/agent-portal/login');
    final res = await http.post(uri,
        headers: _headers({'Content-Type': 'application/json'}),
        body: jsonEncode({'identifier': identifier, 'password': password}));
    final parsed = _parse(res);
    if (parsed['success'] == true && parsed['token'] != null) {
      setAuthToken(parsed['token'] as String);
    }
    return parsed;
  }

  Future<Map<String, dynamic>> getAgentDashboard() async {
    final uri = Uri.parse('$_baseUrl/api/agent-portal/dashboard');
    final res = await http.get(uri, headers: _headers());
    return _parse(res);
  }

  Future<Map<String, dynamic>> getAgentReferrals() async {
    final uri = Uri.parse('$_baseUrl/api/agent-portal/referrals');
    final res = await http.get(uri, headers: _headers());
    return _parse(res);
  }

  Future<Map<String, dynamic>> getAgentCommissions() async {
    final uri = Uri.parse('$_baseUrl/api/agent-portal/commissions');
    final res = await http.get(uri, headers: _headers());
    return _parse(res);
  }

  Future<Map<String, dynamic>> updateAgentProfile(
      Map<String, dynamic> body) async {
    final uri = Uri.parse('$_baseUrl/api/agent-portal/profile');
    final res = await http.put(
      uri,
      headers: _headers({'Content-Type': 'application/json'}),
      body: jsonEncode(body),
    );
    return _parse(res);
  }

  Future<Map<String, dynamic>> getAgentProfile() async {
    final uri = Uri.parse('$_baseUrl/api/agent-portal/profile');
    final res = await http.get(uri, headers: _headers());
    return _parse(res);
  }

  Future<Map<String, dynamic>> getAgentNotifications() async {
    final uri = Uri.parse('$_baseUrl/api/agent-portal/notifications');
    final res = await http.get(uri, headers: _headers());
    return _parse(res);
  }

  Future<Map<String, dynamic>> createAgentNotification(
      Map<String, dynamic> body) async {
    final uri = Uri.parse('$_baseUrl/api/agent-portal/notifications');
    final res = await http.post(
      uri,
      headers: _headers({'Content-Type': 'application/json'}),
      body: jsonEncode(body),
    );
    return _parse(res);
  }

  /// Get marketplace candidates (backend returns { success: true, data: [...] })
  Future<List<dynamic>> getMarketplaceCandidates({
    int page = 1,
    int limit = 50,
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

    final uri = Uri.parse('$_baseUrl/api/marketplace/candidates')
        .replace(queryParameters: params);
    final res = await http.get(uri, headers: _headers());
    final parsed = _parse(res);
    if (parsed['success'] == true && parsed['data'] is List) {
      return parsed['data'] as List<dynamic>;
    }
    return [];
  }

  /// Get jobs for marketplace
  Future<List<dynamic>> getMarketplaceJobs(
      {int page = 1, int limit = 50}) async {
    final uri = Uri.parse('$_baseUrl/api/jobs/marketplace').replace(
        queryParameters: {'page': page.toString(), 'limit': limit.toString()});
    final res = await http.get(uri, headers: _headers());
    final parsed = _parse(res);
    if (parsed['success'] == true && parsed['jobs'] is List) {
      return parsed['jobs'] as List<dynamic>;
    }
    // some responses may return data or jobs
    if (parsed['data'] is List) return parsed['data'] as List<dynamic>;
    if (parsed['jobs'] is List) return parsed['jobs'] as List<dynamic>;
    return [];
  }

  // Employer APIs
  Future<Map<String, dynamic>> registerEmployer(
      Map<String, dynamic> body) async {
    final uri = Uri.parse('$_baseUrl/api/employers/register');
    final res = await http.post(uri,
        headers: _headers({'Content-Type': 'application/json'}),
        body: jsonEncode(body));
    return _parse(res);
  }

  Future<List<dynamic>> getCandidatePortalInterviews() async {
    final uri = Uri.parse('$_baseUrl/api/candidate_portal/interviews');
    final res = await http.get(uri, headers: _headers());
    final parsed = _parse(res);
    if (parsed['success'] == true && parsed['data'] is List) {
      return parsed['data'] as List<dynamic>;
    }
    return [];
  }

  Future<List<dynamic>> getCandidatePortalConversations() async {
    final uri = Uri.parse('$_baseUrl/api/candidate_portal/conversations');
    final res = await http.get(uri, headers: _headers());
    final parsed = _parse(res);
    if (parsed['success'] == true && parsed['data'] is List) {
      return parsed['data'] as List<dynamic>;
    }
    return [];
  }

  Future<List<dynamic>> getCandidatePortalMessages(
      String conversationId) async {
    final uri = Uri.parse(
        '$_baseUrl/api/candidate_portal/conversations/$conversationId/messages');
    final res = await http.get(uri, headers: _headers());
    final parsed = _parse(res);
    if (parsed['success'] == true && parsed['data'] is List) {
      return parsed['data'] as List<dynamic>;
    }
    return [];
  }

  Future<Map<String, dynamic>> sendCandidatePortalMessage(
      String conversationId, String message) async {
    final uri = Uri.parse(
        '$_baseUrl/api/candidate_portal/conversations/$conversationId/messages');
    final res = await http.post(
      uri,
      headers: _headers({'Content-Type': 'application/json'}),
      body: jsonEncode({'message': message}),
    );
    return _parse(res);
  }

  Future<Map<String, dynamic>> createIntaSendPayment({
    required String candidateId,
    required double amount,
    required String paymentMethod,
    required String title,
    required String email,
    required String fullName,
    required String phoneNumber,
  }) async {
    final uri = Uri.parse('$_baseUrl/api/payments/intasend');
    final res = await http.post(
      uri,
      headers: _headers({'Content-Type': 'application/json'}),
      body: jsonEncode({
        'candidateId': candidateId,
        'amount': amount,
        'paymentMethod': paymentMethod,
        'title': title,
        'email': email,
        'fullName': fullName,
        'phoneNumber': phoneNumber,
      }),
    );
    return _parse(res);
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
    final uri = Uri.parse('$_baseUrl/api/submitPayment');
    final res = await http.post(
      uri,
      headers: _headers({'Content-Type': 'application/json'}),
      body: jsonEncode({
        'candidateId': candidateId,
        'amount': amount,
        'paymentMethod': paymentMethod,
        'title': title,
        'name': fullName,
        'phone': phoneNumber,
        'transactionCode': transactionReference,
        if (email != null) 'email': email,
        if (description != null) 'description': description,
      }),
    );
    return _parse(res);
  }

  /// Upload a visa document file to the backend for a given application
  Future<Map<String, dynamic>> uploadVisaDocument(
      String applicationId, String filePath) async {
    final uri = Uri.parse('$_baseUrl/api/visa/$applicationId/upload');
    final req = http.MultipartRequest('POST', uri);
    req.headers.addAll(_headers());
    final file = await http.MultipartFile.fromPath('file', filePath);
    req.files.add(file);
    final streamed = await req.send();
    final res = await http.Response.fromStream(streamed);
    return _parse(res);
  }

  Future<Map<String, dynamic>> verifyIntaSendPayment(
      {required String candidateId}) async {
    final uri = Uri.parse('$_baseUrl/api/payments/intasend/verify');
    final res = await http.post(
      uri,
      headers: _headers({'Content-Type': 'application/json'}),
      body: jsonEncode({'candidateId': candidateId}),
    );
    return _parse(res);
  }

  Future<Map<String, dynamic>> getPaymentStatus(String candidateId) async {
    final uri =
        Uri.parse('$_baseUrl/api/payments/intasend/status/$candidateId');
    final res = await http.get(uri, headers: _headers());
    return _parse(res);
  }

  Future<Map<String, dynamic>> loginEmployer(
      {String? employerId, String? email, required String password}) async {
    final uri = Uri.parse('$_baseUrl/api/employers/login');
    final body = <String, dynamic>{'password': password};
    if (employerId != null) body['employerId'] = employerId;
    if (email != null) body['email'] = email;
    final res = await http.post(uri,
        headers: _headers({'Content-Type': 'application/json'}),
        body: jsonEncode(body));
    final parsed = _parse(res);
    if (parsed['success'] == true && parsed['token'] != null) {
      setAuthToken(parsed['token'] as String);
    }
    return parsed;
  }

  Future<Map<String, dynamic>> getEmployerProfile(String employerId) async {
    final uri = Uri.parse('$_baseUrl/api/employers/$employerId/profile');
    final res = await http.get(uri, headers: _headers());
    return _parse(res);
  }

  Future<Map<String, dynamic>> updateEmployerProfile(
      String employerId, Map<String, dynamic> body) async {
    final uri = Uri.parse('$_baseUrl/api/employers/$employerId');
    final res = await http.put(uri,
        headers: _headers({'Content-Type': 'application/json'}),
        body: jsonEncode(body));
    return _parse(res);
  }

  Future<Map<String, dynamic>> requestInterview(
      Map<String, dynamic> body) async {
    final uri = Uri.parse('$_baseUrl/api/interviews/request');
    final res = await http.post(uri,
        headers: _headers({'Content-Type': 'application/json'}),
        body: jsonEncode(body));
    return _parse(res);
  }

  Future<Map<String, dynamic>> generateContract(
      Map<String, dynamic> body) async {
    final uri = Uri.parse('$_baseUrl/api/contracts/generate');
    final res = await http.post(uri,
        headers: _headers({'Content-Type': 'application/json'}),
        body: jsonEncode(body));
    return _parse(res);
  }

  Future<Map<String, dynamic>> signContractFile(
      String contractId, String filePath,
      {String signatureType = 'employer'}) async {
    final uri = Uri.parse('$_baseUrl/api/contracts/$contractId/sign');
    final req = http.MultipartRequest('POST', uri);
    req.headers.addAll(_headers());
    req.fields['signatureType'] = signatureType;
    final file = File(filePath);
    final part = await http.MultipartFile.fromPath('signatureFile', file.path);
    req.files.add(part);
    final streamed = await req.send();
    final res = await http.Response.fromStream(streamed);
    return _parse(res);
  }

  Future<Map<String, dynamic>> getEmployerStats(String employerId) async {
    final uri = Uri.parse('$_baseUrl/api/employers/$employerId/stats');
    final res = await http.get(uri, headers: _headers());
    return _parse(res);
  }

  Future<List<dynamic>> getEmployerNotifications(String employerId) async {
    final uri = Uri.parse('$_baseUrl/api/employers/$employerId/notifications');
    final res = await http.get(uri, headers: _headers());
    final parsed = _parse(res);
    if (parsed['success'] == true && parsed['data'] is List) {
      return parsed['data'] as List<dynamic>;
    }
    return [];
  }

  // Push token registration
  Future<Map<String, dynamic>> registerPushToken(
      {required String userId,
      required String token,
      String userType = 'employer',
      String platform = 'flutter'}) async {
    final uri = Uri.parse('$_baseUrl/api/notifications/register-token');
    final res = await http.post(uri,
        headers: _headers({'Content-Type': 'application/json'}),
        body: jsonEncode({
          'userId': userId,
          'token': token,
          'userType': userType,
          'platform': platform
        }));
    return _parse(res);
  }

  Map<String, dynamic> _parse(http.Response res) {
    try {
      final json = jsonDecode(res.body);
      return json as Map<String, dynamic>;
    } catch (e) {
      return {
        'success': false,
        'status': res.statusCode,
        'error': 'Invalid JSON response'
      };
    }
  }

  // ============================================================================
  // NOTIFICATION SERVICE METHODS
  // ============================================================================

  /// Send notification via multiple channels
  Future<Map<String, dynamic>> sendNotification({
    required String type, // 'email', 'whatsapp', 'push', 'web'
    String? recipientEmail,
    String? userId,
    String? phoneNumber,
    String? candidateName,
    String? candidateId,
    String? subject,
    String? title,
    String? body,
    String? icon,
    String? notificationType,
    String? templateName,
    required Map<String, dynamic> data,
  }) async {
    try {
      final payload = <String, dynamic>{
        'type': type,
        'data': data,
        'sentAt': DateTime.now().toIso8601String(),
      };

      if (recipientEmail != null) payload['recipientEmail'] = recipientEmail;
      if (userId != null) payload['userId'] = userId;
      if (phoneNumber != null) payload['phoneNumber'] = phoneNumber;
      if (candidateName != null) payload['candidateName'] = candidateName;
      if (candidateId != null) payload['candidateId'] = candidateId;
      if (subject != null) payload['subject'] = subject;
      if (title != null) payload['title'] = title;
      if (body != null) payload['body'] = body;
      if (icon != null) payload['icon'] = icon;
      if (notificationType != null) {
        payload['notificationType'] = notificationType;
      }
      if (templateName != null) payload['templateName'] = templateName;

      final uri = Uri.parse('$_baseUrl/api/notifications/send');
      final res = await http.post(
        uri,
        headers: _headers({'Content-Type': 'application/json'}),
        body: jsonEncode(payload),
      );
      return _parse(res);
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  /// Create candidate account with credentials
  Future<Map<String, dynamic>> createCandidateAccount(
      Map<String, dynamic> body) async {
    try {
      final uri = Uri.parse('$_baseUrl/api/candidates/register');
      final res = await http.post(uri,
          headers: _headers({'Content-Type': 'application/json'}),
          body: jsonEncode(body));
      return _parse(res);
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  /// Get user by email
  Future<Map<String, dynamic>> getUserByEmail(String email) async {
    try {
      final uri =
          Uri.parse('$_baseUrl/api/users/email/${Uri.encodeComponent(email)}');
      final res = await http.get(uri, headers: _headers());
      return _parse(res);
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  /// Update user password
  Future<Map<String, dynamic>> updateUserPassword({
    required String userId,
    required String newPassword,
  }) async {
    try {
      final uri = Uri.parse('$_baseUrl/api/users/$userId/password');
      final res = await http.put(uri,
          headers: _headers({'Content-Type': 'application/json'}),
          body: jsonEncode({'password': newPassword}));
      return _parse(res);
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  /// Update payment status
  Future<Map<String, dynamic>> updatePaymentStatus({
    required String candidateId,
    required String status,
    Map<String, dynamic>? data,
  }) async {
    try {
      final uri = Uri.parse('$_baseUrl/api/payments/status');
      final res = await http.put(uri,
          headers: _headers({'Content-Type': 'application/json'}),
          body: jsonEncode({
            'candidateId': candidateId,
            'status': status,
            'metadata': data ?? {},
            'updatedAt': DateTime.now().toIso8601String(),
          }));
      return _parse(res);
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  /// Log registration event
  Future<Map<String, dynamic>> logRegistrationEvent({
    required String candidateId,
    required String eventType,
    required Map<String, dynamic> details,
  }) async {
    try {
      final uri = Uri.parse('$_baseUrl/api/logs/registration');
      final res = await http.post(uri,
          headers: _headers({'Content-Type': 'application/json'}),
          body: jsonEncode({
            'candidateId': candidateId,
            'eventType': eventType,
            'details': details,
            'timestamp': DateTime.now().toIso8601String(),
          }));
      return _parse(res);
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  /// Log admin action
  Future<Map<String, dynamic>> logAdminAction({
    required String adminId,
    required String action,
    required String candidateId,
    required Map<String, dynamic> details,
  }) async {
    try {
      final uri = Uri.parse('$_baseUrl/api/logs/admin-actions');
      final res = await http.post(uri,
          headers: _headers({'Content-Type': 'application/json'}),
          body: jsonEncode({
            'adminId': adminId,
            'action': action,
            'candidateId': candidateId,
            'details': details,
            'timestamp': DateTime.now().toIso8601String(),
          }));
      return _parse(res);
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  /// Submit medical booking payment
  Future<Map<String, dynamic>> submitMedicalPayment(
      Map<String, dynamic> payload) async {
    try {
      final uri = Uri.parse('$_baseUrl/api/medical/booking');
      final res = await http.post(
        uri,
        headers: _headers({'Content-Type': 'application/json'}),
        body: jsonEncode(payload),
      );
      return _parse(res);
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  Future<List<Map<String, dynamic>>> getPendingMedicalBookings() async {
    try {
      final uri = Uri.parse('$_baseUrl/api/medical/admin/pending');
      final res = await http.get(uri, headers: _headers());
      final parsed = _parse(res);
      if (parsed['success'] == true && parsed['data'] is List) {
        return (parsed['data'] as List)
            .map((item) => Map<String, dynamic>.from(item as Map))
            .toList();
      }
      return const [];
    } catch (e) {
      return const [];
    }
  }

  Future<Map<String, dynamic>> approveMedicalBooking(
    String bookingId, {
    String approvedBy = 'admin',
    String? notes,
  }) async {
    try {
      final uri =
          Uri.parse('$_baseUrl/api/medical/admin/booking/$bookingId/approve');
      final res = await http.put(
        uri,
        headers: _headers({'Content-Type': 'application/json'}),
        body: jsonEncode({
          'approvedBy': approvedBy,
          if (notes != null && notes.isNotEmpty) 'notes': notes,
        }),
      );
      return _parse(res);
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  Future<Map<String, dynamic>> rejectMedicalBooking(
    String bookingId, {
    required String reason,
  }) async {
    try {
      final uri =
          Uri.parse('$_baseUrl/api/medical/admin/booking/$bookingId/reject');
      final res = await http.put(
        uri,
        headers: _headers({'Content-Type': 'application/json'}),
        body: jsonEncode({'reason': reason}),
      );
      return _parse(res);
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }
}
