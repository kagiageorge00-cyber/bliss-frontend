import '../models/interview_model.dart';
import 'api_client.dart';

class InterviewService {
  final ApiClient _apiClient = ApiClient();

  Future<Map<String, dynamic>> createDeployment({
    required String candidateId,
    String? candidateName,
    String? candidateCountry,
    String? jobPosition,
    bool isInternational = false,
  }) =>
      _apiClient.createDeployment(
        candidateId: candidateId,
        candidateName: candidateName,
        candidateCountry: candidateCountry,
        jobPosition: jobPosition,
        isInternational: isInternational,
      );

  Future<Map<String, dynamic>> getDeploymentDetails(String deploymentId) =>
      _apiClient.getDeploymentDetails(deploymentId);

  Future<Map<String, dynamic>> startInterview(String interviewId) async {
    final response = await _apiClient.startInterview(interviewId);
    if (response['success'] == true) {
      return {
        ...response,
        'interview': InterviewModel.fromJson(
          (response['interview'] ?? response['data']) as Map<String, dynamic>,
        ),
      };
    }
    return response;
  }

  /// Request interview
  Future<Map<String, dynamic>> requestInterview({
    required String candidateId,
    String? deploymentId,
    required String interviewType,
    required String interviewDate,
    required String interviewTime,
    required String message,
    String? location,
  }) async {
    try {
      final response = await _apiClient.requestInterview(
        candidateId: candidateId,
        deploymentId: deploymentId,
        interviewType: interviewType,
        interviewDate: interviewDate,
        interviewTime: interviewTime,
        message: message,
        location: location,
      );

      if (response['success'] == true) {
        return {
          'success': true,
          'interviewId': response['data']?['id'] ?? response['data']?['_id'],
          'interview': InterviewModel.fromJson(
            (response['interview'] ?? response['data']) as Map<String, dynamic>,
          ),
        };
      } else {
        return {
          'success': false,
          'error': response['error'] ?? 'Failed to request interview',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Error: $e',
      };
    }
  }

  /// Get all interviews
  Future<Map<String, dynamic>> getInterviews({
    int page = 1,
    int limit = 20,
    String? status,
  }) async {
    try {
      final response = await _apiClient.getInterviews(
        page: page,
        limit: limit,
        status: status,
      );

      if (response['success'] == true && response['data'] != null) {
        final interviews = (response['data'] as List)
            .map((i) => InterviewModel.fromJson(i as Map<String, dynamic>))
            .toList();
        return {
          'success': true,
          'interviews': interviews,
          'total': response['total'] ?? interviews.length,
        };
      } else {
        return {
          'success': false,
          'error': response['error'] ?? 'Failed to fetch interviews',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Error: $e',
      };
    }
  }

  /// Get interview details
  Future<Map<String, dynamic>> getInterviewDetails(String interviewId) async {
    try {
      final response = await _apiClient.getInterviewDetails(interviewId);

      if (response['success'] == true && response['data'] != null) {
        return {
          'success': true,
          'interview': InterviewModel.fromJson(
            (response['interview'] ?? response['data']) as Map<String, dynamic>,
          ),
        };
      } else {
        return {
          'success': false,
          'error': response['error'] ?? 'Failed to fetch interview',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Error: $e',
      };
    }
  }

  /// Record interview result (Pass/Fail)
  Future<Map<String, dynamic>> recordInterviewResult({
    required String interviewId,
    required String result, // 'pass' or 'fail'
    String? remarks,
  }) async {
    try {
      final response = await _apiClient.recordInterviewResult(
        interviewId: interviewId,
        result: result,
        remarks: remarks,
      );

      if (response['success'] == true) {
        return {
          'success': true,
          'interview': InterviewModel.fromJson(
            (response['interview'] ?? response['data']) as Map<String, dynamic>,
          ),
          'message': result == 'pass'
              ? 'Interview passed. Candidate is now booked.'
              : 'Interview failed. Candidate is now available again.',
        };
      } else {
        return {
          'success': false,
          'error': response['error'] ?? 'Failed to record result',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Error: $e',
      };
    }
  }

  /// Get active interviews count
  Future<int> getActiveInterviewsCount() async {
    final result = await getInterviews(status: 'scheduled');
    if (result['success'] == true) {
      return (result['interviews'] as List).length;
    }
    return 0;
  }
}
