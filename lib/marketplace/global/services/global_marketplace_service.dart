import 'dart:convert';
import 'dart:developer' as developer;
import 'package:http/http.dart' as http;
import '../../../config/app_config.dart';
import '../../../employers_portal/services/api_client.dart';
import '../../../staff_portal/auth/staff_auth.dart';
import '../models/global_marketplace_models.dart';

class MarketplaceApiException implements Exception {
  const MarketplaceApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class MarketplaceJobsPage {
  const MarketplaceJobsPage({
    required this.jobs,
    required this.page,
    required this.hasMore,
  });

  final List<GlobalJob> jobs;
  final int page;
  final bool hasMore;
}

class GlobalMarketplaceService {
  GlobalMarketplaceService({String? baseUrl})
      : _baseUrl = baseUrl ?? AppConfig.backendUrl;

  final String _baseUrl;

  Map<String, String> _employerHeaders() {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
    try {
      final token = ApiClient().getAuthToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    } catch (_) {}
    return headers;
  }

  List<Map<String, dynamic>>? _extractJobList(dynamic body) {
    if (body is List) {
      return body
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList(growable: false);
    }

    if (body is Map) {
      for (final key in ['data', 'jobs', 'results', 'items']) {
        final value = body[key];
        if (value is List) {
          return value
              .map((item) => Map<String, dynamic>.from(item))
              .toList(growable: false);
        }
        if (value is Map && value['items'] is List) {
          return (value['items'] as List)
              .map((item) => Map<String, dynamic>.from(item))
              .toList(growable: false);
        }
      }
      if (body['data'] is Map && body['data']['jobs'] is List) {
        return (body['data']['jobs'] as List)
            .map((item) => Map<String, dynamic>.from(item))
            .toList(growable: false);
      }
    }

    return null;
  }

  Future<List<GlobalJob>> getJobs({String search = '', String? country}) async {
    final result = await getJobsPage(search: search, country: country);
    return result.jobs;
  }

  Future<MarketplaceJobsPage> getJobsPage({
    String search = '',
    String? country,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final uri = Uri.parse('$_baseUrl/api/jobs').replace(queryParameters: {
        if (search.isNotEmpty) 'search': search,
        if (country != null && country.isNotEmpty) 'country': country,
        'page': '$page',
        'limit': '$pageSize',
      });
      final response =
          await http.get(uri, headers: {'Accept': 'application/json'});

      developer.log(
        'Global jobs request',
        name: 'GlobalMarketplaceService',
        error: 'url=${uri.toString()}, status=${response.statusCode}',
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw MarketplaceApiException(
          'Unable to load marketplace jobs.',
          statusCode: response.statusCode,
        );
      }
      final body = jsonDecode(response.body);
      final jobs = _extractJobList(body);
      if (jobs == null) {
        throw const MarketplaceApiException(
            'Marketplace returned an invalid job list.');
      }
      final parsedJobs =
          jobs.map((item) => GlobalJob.fromJson(item)).toList(growable: false);
      final metadata = body is Map ? body['pagination'] ?? body['meta'] : null;
      final hasMore = metadata is Map && metadata['hasMore'] is bool
          ? metadata['hasMore'] as bool
          : parsedJobs.length >= pageSize;
      return MarketplaceJobsPage(
        jobs: parsedJobs,
        page: page,
        hasMore: hasMore,
      );
    } on MarketplaceApiException {
      rethrow;
    } catch (error) {
      developer.log(
        'Global jobs request exception',
        name: 'GlobalMarketplaceService',
        error: error.toString(),
      );
      throw MarketplaceApiException('Unable to load marketplace jobs.');
    }
  }

  Map<String, dynamic>? _extractSingleJobMap(dynamic body) {
    if (body is! Map) return null;

    final candidates = <dynamic>[
      body['job'],
      body['data'],
      body['result'],
      body['item'],
      body['listing'],
      body,
    ];

    for (final candidate in candidates) {
      if (candidate is! Map) continue;

      final map = Map<String, dynamic>.from(candidate);
      final nestedJob = map['job'];
      if (nestedJob is Map) {
        return Map<String, dynamic>.from(nestedJob);
      }

      final nestedData = map['data'];
      if (nestedData is Map &&
          (nestedData.containsKey('jobId') ||
              nestedData.containsKey('id') ||
              nestedData.containsKey('title') ||
              nestedData.containsKey('jobTitle'))) {
        return Map<String, dynamic>.from(nestedData);
      }

      if (map.containsKey('jobId') ||
          map.containsKey('id') ||
          map.containsKey('title') ||
          map.containsKey('jobTitle') ||
          map.containsKey('employer')) {
        return map;
      }
    }

    return null;
  }

  Future<GlobalJob?> getJob(String jobId) async {
    try {
      final uri = Uri.parse('$_baseUrl/api/jobs/${Uri.encodeComponent(jobId)}');
      final response =
          await http.get(uri, headers: {'Accept': 'application/json'});
      developer.log(
        'Global job details request',
        name: 'GlobalMarketplaceService',
        error: 'url=${uri.toString()}, status=${response.statusCode}',
      );
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        final jobData = _extractSingleJobMap(body);
        if (jobData != null) {
          return GlobalJob.fromJson(jobData);
        }
        developer.log(
          'Global job details response did not contain a job',
          name: 'GlobalMarketplaceService',
        );
      }
    } catch (error) {
      developer.log(
        'Global job details request exception',
        name: 'GlobalMarketplaceService',
        error: error.toString(),
      );
    }
    return null;
  }

  Future<bool> setJobSaved(String jobId, bool saved) async {
    try {
      final uri =
          Uri.parse('$_baseUrl/api/jobs/${Uri.encodeComponent(jobId)}/saved');
      final response = saved
          ? await http.put(uri, headers: _employerHeaders())
          : await http.delete(uri, headers: _employerHeaders());
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  Future<bool> setJobShortlisted(String jobId, bool shortlisted) async {
    try {
      final uri = Uri.parse(
          '$_baseUrl/api/jobs/${Uri.encodeComponent(jobId)}/shortlisted');
      final response = shortlisted
          ? await http.put(uri, headers: _employerHeaders())
          : await http.delete(uri, headers: _employerHeaders());
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  Future<List<GlobalCandidate>> getFeaturedCandidates() async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/api/featured'),
          headers: {'Accept': 'application/json'});
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        if (body is Map && body['data'] is List) {
          return (body['data'] as List)
              .map((item) =>
                  GlobalCandidate.fromJson(Map<String, dynamic>.from(item)))
              .toList();
        }
        if (body is List) {
          return body
              .map((item) =>
                  GlobalCandidate.fromJson(Map<String, dynamic>.from(item)))
              .toList();
        }
      }
    } catch (_) {}
    return const [];
  }

  /// Delete a job. Uses employer token (if set) or staff token when available.
  Future<bool> deleteJob(String jobId) async {
    try {
      final headers = <String, String>{'Accept': 'application/json'};

      // Try employer token first (synchronously available in ApiClient)
      try {
        final api = ApiClient();
        final token = api.getAuthToken();
        if (token != null && token.isNotEmpty) {
          headers['Authorization'] = 'Bearer $token';
        }
      } catch (_) {}

      // If no employer token, try staff token
      if (!headers.containsKey('Authorization')) {
        try {
          final staffToken = await StaffAuth.getToken();
          if (staffToken != null && staffToken.isNotEmpty) {
            headers['Authorization'] = 'Bearer $staffToken';
          }
        } catch (_) {}
      }

      final uri = Uri.parse('$_baseUrl/api/jobs/${Uri.encodeComponent(jobId)}');
      final resp = await http.delete(uri, headers: headers);
      if (resp.statusCode == 200 || resp.statusCode == 204) return true;
      return false;
    } catch (_) {
      return false;
    }
  }
}
