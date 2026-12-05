import 'dart:convert';
import 'dart:developer' as developer;

import 'package:http/http.dart' as http;

import '../../config/app_config.dart';
import '../../employers_portal/services/api_client.dart';
import '../models/candidate_marketplace_models.dart';

class CandidateProfileFetchResult {
  CandidateProfileFetchResult({
    required this.requestUrl,
    required this.statusCode,
    this.profile,
    this.responseBody,
    this.exception,
    this.errorMessage,
  });

  final String requestUrl;
  final int statusCode;
  final CandidateProfile? profile;
  final String? responseBody;
  final Exception? exception;
  final String? errorMessage;

  bool get isSuccess => statusCode == 200 && profile != null;
}

class CandidateMarketplaceService {
  CandidateMarketplaceService({String? baseUrl})
      : _baseUrl = baseUrl ?? AppConfig.backendUrl;

  final String _baseUrl;
  String? _authToken;

  void setAuthToken(String token) {
    _authToken = token;
  }

  Future<List<CandidateMarketplaceItem>> getCandidates({
    String search = '',
    String? country,
    String? jobCategory,
    String? availability,
    String? sort,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final uri = Uri.parse('$_baseUrl/api/marketplace/candidates')
          .replace(queryParameters: {
        if (search.isNotEmpty) 'search': search,
        if (country != null && country.isNotEmpty) 'country': country,
        if (jobCategory != null && jobCategory.isNotEmpty)
          'jobPosition': jobCategory,
        if (availability != null && availability.isNotEmpty)
          'availability': availability,
        if (sort != null && sort.isNotEmpty) 'sort': sort,
        'page': '$page',
        'limit': '$limit',
      });

      final response = await http.get(uri, headers: _headers());
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        final list = _extractList(body);
        if (list != null) {
          return list
              .map((item) => CandidateMarketplaceItem.fromJson(
                  Map<String, dynamic>.from(item)))
              .toList();
        }
      } else {
        developer.log('Marketplace getCandidates non-200',
            name: 'CandidateMarketplaceService',
            error:
                'url=${uri.toString()}, status=${response.statusCode}, body=${response.body}');
      }
    } catch (error) {
      developer.log('Marketplace getCandidates exception',
          name: 'CandidateMarketplaceService', error: error.toString());
    }

    return [];
  }

  Future<CandidateProfileFetchResult> fetchCandidateProfile(
      String candidateCode) async {
    final url = '$_baseUrl/api/marketplace/candidates/$candidateCode';
    try {
      final uri = Uri.parse(url);
      final response = await http.get(uri, headers: _headers());
      final bodyText = response.body;
      developer.log(
        'Candidate profile request',
        name: 'CandidateMarketplaceService',
        error:
            'candidateCode=$candidateCode, url=$url, status=${response.statusCode}',
      );
      developer.log(
        'Candidate profile response body',
        name: 'CandidateMarketplaceService',
        error: bodyText,
      );

      if (response.statusCode == 200) {
        final body = jsonDecode(bodyText);
        final profilePayload = _extractObject(body);
        if (profilePayload != null) {
          final profile = CandidateProfile.fromJson(profilePayload);
          return CandidateProfileFetchResult(
            requestUrl: url,
            statusCode: response.statusCode,
            profile: profile,
            responseBody: bodyText,
          );
        }
        return CandidateProfileFetchResult(
          requestUrl: url,
          statusCode: response.statusCode,
          responseBody: bodyText,
          errorMessage: 'Unexpected profile payload format.',
        );
      }

      String errorMessage;
      if (response.statusCode == 404) {
        errorMessage = 'Candidate not found.';
      } else if (response.statusCode == 401) {
        errorMessage = 'Authentication required.';
      } else if (response.statusCode >= 500) {
        errorMessage = 'Server error. Please try again.';
      } else {
        errorMessage = 'Unable to load candidate profile.';
      }

      return CandidateProfileFetchResult(
        requestUrl: url,
        statusCode: response.statusCode,
        responseBody: bodyText,
        errorMessage: errorMessage,
      );
    } catch (error) {
      developer.log(
        'Candidate profile request exception',
        name: 'CandidateMarketplaceService',
        error: 'candidateCode=$candidateCode, url=$url, exception=$error',
      );
      final message = error is http.ClientException
          ? 'Unable to connect.'
          : 'Unable to load candidate profile.';
      return CandidateProfileFetchResult(
        requestUrl: url,
        statusCode: 0,
        responseBody: error.toString(),
        exception: error is Exception ? error : Exception(error.toString()),
        errorMessage: message,
      );
    }
  }

  Future<CandidateProfile?> getCandidateProfile(String candidateId) async {
    final result = await fetchCandidateProfile(candidateId);
    return result.profile;
  }

  Future<bool> bookmarkCandidate(BookmarkPayload payload) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/candidates/bookmark'),
        headers: _headers(extra: {'Content-Type': 'application/json'}),
        body: jsonEncode(payload.toJson()),
      );
      if (response.statusCode >= 400) {
        return false;
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> requestInterview(InterviewRequestPayload payload) async {
    try {
      final authToken = _authToken ?? await ApiClient().readStoredAuthToken();
      final candidateId = payload.candidateId.trim();
      if (candidateId.isEmpty) {
        return false;
      }
      final response = await http.post(
        Uri.parse('$_baseUrl/api/interviews/request'),
        headers: _headers(
          extra: {'Content-Type': 'application/json'},
          authToken: authToken,
        ),
        body: jsonEncode({
          'candidateId': candidateId,
          'interviewDate': payload.interviewDate,
          'interviewTime': payload.interviewTime,
          'interviewType': payload.interviewType,
          'notes': payload.message ?? '',
        }),
      );
      if (response.statusCode >= 400) {
        return false;
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<List<CandidateMarketplaceItem>> getRecommendedCandidates() async {
    try {
      final response = await http.get(
          Uri.parse('$_baseUrl/api/marketplace/recommended'),
          headers: _headers());
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        final list = _extractList(body);
        if (list != null) {
          return list
              .map((item) => CandidateMarketplaceItem.fromJson(
                  Map<String, dynamic>.from(item)))
              .toList();
        }
      }
    } catch (_) {
      // fall through
    }
    return [];
  }

  Future<bool> signInEmployer(String email, String password) async {
    if (email.trim().isEmpty || password.trim().isEmpty) {
      return false;
    }

    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/employers/login'),
        headers: _headers(extra: {'Content-Type': 'application/json'}),
        body: jsonEncode({'email': email.trim(), 'password': password.trim()}),
      );

      if (response.statusCode >= 400) {
        return false;
      }

      final body = jsonDecode(response.body);
      final token = body['token']?.toString();
      if (token == null || token.isEmpty) {
        return false;
      }

      _authToken = token;
      return true;
    } catch (_) {
      return false;
    }
  }

  Map<String, String> _headers({
    Map<String, String>? extra,
    String? authToken,
  }) {
    final headers = <String, String>{'Accept': 'application/json'};
    final token = authToken ?? _authToken;
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    if (extra != null) {
      headers.addAll(extra);
    }
    return headers;
  }

  List<dynamic>? _extractList(dynamic body) {
    if (body is List) return body;
    if (body is Map) {
      if (body['data'] is List) return body['data'] as List;
      if (body['candidates'] is List) return body['candidates'] as List;
      if (body['items'] is List) return body['items'] as List;
      if (body['results'] is List) return body['results'] as List;
    }
    return null;
  }

  Map<String, dynamic>? _extractObject(dynamic body) {
    if (body is Map) {
      if (body['data'] is Map) {
        return Map<String, dynamic>.from(body['data']);
      }
      if (body['candidate'] is Map) {
        return Map<String, dynamic>.from(body['candidate']);
      }
      if (body['candidateProfile'] is Map) {
        return Map<String, dynamic>.from(body['candidateProfile']);
      }
      if (body['profile'] is Map) {
        return Map<String, dynamic>.from(body['profile']);
      }
      if (body is Map<String, dynamic>) {
        return body;
      }
    }
    return null;
  }
}
