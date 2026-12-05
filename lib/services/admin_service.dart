import 'dart:typed_data';

import 'package:shared_preferences/shared_preferences.dart';
import 'api_client.dart';

class AdminService {
  static const String _adminTokenKey = 'admin_token';
  static const String _adminRoleKey = 'admin_role';

  static final AdminService _instance = AdminService._internal();
  final ApiClient _apiClient = ApiClient();
  String? _token;
  String? _role;

  factory AdminService() => _instance;

  AdminService._internal();

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString(_adminTokenKey);
    _role = prefs.getString(_adminRoleKey);
    if (_token != null && _token!.isNotEmpty) {
      _apiClient.setAuthToken(_token!);
    }
  }

  bool get isAuthenticated => _token != null && _token!.isNotEmpty;

  String? get token => _token;
  String? get role => _role;

  Future<Map<String, dynamic>> login({
    required String username,
    required String password,
    String? role,
  }) async {
    final response = await _apiClient.adminLogin(
      username: username,
      password: password,
      role: role,
    );

    if (response['success'] == true && response['token'] != null) {
      _token = response['token'] as String;
      _role = response['role'] as String? ?? role;
      _apiClient.setAuthToken(_token!);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_adminTokenKey, _token!);
      if (_role != null) {
        await prefs.setString(_adminRoleKey, _role!);
      }
    }

    return response;
  }

  Future<void> logout() async {
    _token = null;
    _role = null;
    _apiClient.setAuthToken('');
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_adminTokenKey);
    await prefs.remove(_adminRoleKey);
  }

  Future<Map<String, dynamic>> getDashboardSummary() async {
    return _apiClient.getAdminDashboardSummary();
  }

  Future<List<Map<String, dynamic>>> getAdminCandidates() async {
    final response = await _apiClient.getAdminCandidates();
    return response.whereType<Map<String, dynamic>>().toList(growable: false);
  }

  Future<List<Map<String, dynamic>>> getAdminEmployers() async {
    final response = await _apiClient.getAdminEmployers();
    return response.whereType<Map<String, dynamic>>().toList(growable: false);
  }

  Future<List<Map<String, dynamic>>> getAdminNotifications() async {
    final response = await _apiClient.getAdminNotifications();
    return response.whereType<Map<String, dynamic>>().toList(growable: false);
  }

  Future<Map<String, dynamic>> uploadSocialShareImage(
    Uint8List bytes,
    String fileName,
  ) {
    return _apiClient.uploadFileBytes(
      bytes,
      fileName,
      field: 'social_share_image',
    );
  }

  Future<Map<String, dynamic>> createSocialSharePost({
    required String caption,
    required String imageUrl,
    required String jobId,
  }) {
    return _apiClient.createAdminSocialSharePost(
      caption: caption,
      imageUrl: imageUrl,
      jobId: jobId,
    );
  }

  Future<List<Map<String, dynamic>>> getMarketplaceJobs() async {
    final response = await _apiClient.getMarketplaceJobs();
    return response.whereType<Map<String, dynamic>>().toList(growable: false);
  }

  Future<List<Map<String, dynamic>>> getSocialSharePosts() async {
    final response = await _apiClient.getAdminSocialSharePosts();
    return response.whereType<Map<String, dynamic>>().toList(growable: false);
  }

  Future<List<Map<String, dynamic>>> getMarketingVideos(
    String audience,
  ) =>
      _apiClient.getMarketingVideos(audience, admin: true);

  Future<Map<String, dynamic>> uploadMarketingVideo({
    required Uint8List bytes,
    required String fileName,
    required String title,
    required String audience,
  }) =>
      _apiClient.uploadMarketingVideo(
        bytes: bytes,
        fileName: fileName,
        title: title,
        audience: audience,
      );

  Future<Map<String, dynamic>> updateMarketingVideo(
    String videoId, {
    String? title,
    bool? isActive,
  }) =>
      _apiClient.updateMarketingVideo(
        videoId,
        title: title,
        isActive: isActive,
      );

  Future<Map<String, dynamic>> reorderMarketingVideos(
    String audience,
    List<String> videoIds,
  ) =>
      _apiClient.reorderMarketingVideos(audience, videoIds);

  Future<Map<String, dynamic>> deleteMarketingVideo(String videoId) =>
      _apiClient.deleteMarketingVideo(videoId);

  Future<List<Map<String, dynamic>>> getMarketingAssets({
    String? kind,
    String? audience,
  }) =>
      _apiClient.getMarketingAssets(kind: kind, audience: audience);

  Future<List<Map<String, dynamic>>> searchPixabay(String query) =>
      _apiClient.searchPixabay(query);

  Future<Map<String, dynamic>> importPixabayAsset({
    required String title,
    required String audience,
    required String sourcePageUrl,
    required String previewUrl,
    required String attribution,
  }) =>
      _apiClient.importPixabayAsset(
        title: title,
        audience: audience,
        sourcePageUrl: sourcePageUrl,
        previewUrl: previewUrl,
        attribution: attribution,
      );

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
  }) =>
      _apiClient.createMarketingSlideshow(
        title: title,
        audience: audience,
        imageAssetIds: imageAssetIds,
        template: template,
        format: format,
        headline: headline,
        subheadline: subheadline,
        callToAction: callToAction,
        brandColor: brandColor,
        musicAssetId: musicAssetId,
        voiceoverAssetId: voiceoverAssetId,
        brandLogoAssetId: brandLogoAssetId,
      );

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
  }) =>
      _apiClient.uploadMarketingAsset(
        bytes: bytes,
        fileName: fileName,
        kind: kind,
        audience: audience,
        title: title,
        licenseName: licenseName,
        licenseUrl: licenseUrl,
        attribution: attribution,
        allowedPlatforms: allowedPlatforms,
        rightsConfirmed: rightsConfirmed,
      );

  Future<Map<String, dynamic>> deleteMarketingAsset(String assetId) =>
      _apiClient.deleteMarketingAsset(assetId);

  Future<List<Map<String, dynamic>>> getPendingPayments() async {
    final response = await _apiClient.getAdminPendingPayments();
    return response.whereType<Map<String, dynamic>>().toList();
  }

  Future<List<Map<String, dynamic>>> getPendingDeploymentPayments() async {
    final response = await _apiClient.getAdminPendingDeploymentPayments();
    return response.whereType<Map<String, dynamic>>().toList();
  }

  Future<List<Map<String, dynamic>>> getPendingMedicalBookings() async {
    final response = await _apiClient.getPendingMedicalBookings();
    return response;
  }

  Future<Map<String, dynamic>> approveMedicalBooking(
    String bookingId, {
    String approvedBy = 'admin',
    String? notes,
  }) async {
    return _apiClient.approveMedicalBooking(bookingId,
        approvedBy: approvedBy, notes: notes);
  }

  Future<Map<String, dynamic>> rejectMedicalBooking(
    String bookingId, {
    required String reason,
  }) async {
    return _apiClient.rejectMedicalBooking(bookingId, reason: reason);
  }

  Future<Map<String, dynamic>> approvePayment(String paymentId) async {
    return _apiClient.approveAdminPayment(paymentId);
  }

  Future<Map<String, dynamic>> approveDeploymentPayment(String paymentId) {
    return _apiClient.approveAdminDeploymentPayment(paymentId);
  }

  Future<List<String>> getAvailableRoles() async {
    final response = await _apiClient.getAdminRoles();
    if (response['success'] == true && response['roles'] is List) {
      return List<String>.from(response['roles'] as List);
    }
    return [];
  }

  Future<List<Map<String, dynamic>>> getAdminAgents() async {
    final agents = await _apiClient.getAdminAgents();
    return agents.whereType<Map<String, dynamic>>().toList();
  }

  Future<List<Map<String, dynamic>>> getStaffAccounts() async {
    final staff = await _apiClient.getAdminStaffAccounts();
    return staff.whereType<Map<String, dynamic>>().toList();
  }

  Future<Map<String, dynamic>> createStaffAccount(
      Map<String, dynamic> body) async {
    return _apiClient.createAdminStaffAccount(body);
  }

  Future<List<Map<String, dynamic>>> fetchMarketplaceCandidates({
    String search = '',
    String country = '',
    String jobPosition = '',
    String availability = '',
    int page = 1,
    int limit = 50,
  }) async {
    final response = await _apiClient.getMarketplaceCandidates(
      page: page,
      limit: limit,
      searchQuery: search,
      country: country,
      position: jobPosition,
      status: availability,
    );
    return response.whereType<Map<String, dynamic>>().toList(growable: false);
  }

  Future<List<Map<String, dynamic>>> searchMarketplaceCandidates({
    String query = '',
    String status = '',
  }) async {
    final response = await _apiClient.searchAdminMarketplaceCandidates(
      query: query,
      status: status,
    );
    return response.whereType<Map<String, dynamic>>().toList(growable: false);
  }

  Future<Map<String, dynamic>> updateMarketplaceCandidate(
      String candidateId, Map<String, dynamic> body) async {
    return _apiClient.updateAdminMarketplaceCandidate(candidateId, body);
  }

  Future<List<Map<String, dynamic>>> getCandidateConversations() async {
    final response = await _apiClient.getCandidatePortalConversations();
    return response.whereType<Map<String, dynamic>>().toList();
  }

  Future<List<Map<String, dynamic>>> getCandidateMessages(
      String conversationId) async {
    final response =
        await _apiClient.getCandidatePortalMessages(conversationId);
    return response.whereType<Map<String, dynamic>>().toList();
  }

  Future<bool> sendCandidateMessage(
      String conversationId, String message) async {
    final response =
        await _apiClient.sendCandidatePortalMessage(conversationId, message);
    return response['success'] == true;
  }
}
