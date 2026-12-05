import '../models/visa_model.dart';
import 'api_client.dart';

class VisaService {
  final ApiClient _apiClient = ApiClient();

  Future<Map<String, dynamic>> uploadDeploymentVisa({
    required String deploymentId,
    required String visaNumber,
    required String filePath,
    required String visaIssueDate,
    required String visaExpiryDate,
    String? remarks,
  }) =>
      _apiClient.uploadDeploymentVisa(
        deploymentId: deploymentId,
        visaNumber: visaNumber,
        filePath: filePath,
        visaIssueDate: visaIssueDate,
        visaExpiryDate: visaExpiryDate,
        remarks: remarks,
      );

  /// Upload visa
  Future<Map<String, dynamic>> uploadVisa({
    required String candidateId,
    required String visaNumber,
    required String visaPdfUrl,
    required String visaIssueDate,
    required String visaExpiryDate,
    String? remarks,
  }) async {
    try {
      final response = await _apiClient.uploadVisa(
        candidateId: candidateId,
        visaNumber: visaNumber,
        visaPdfUrl: visaPdfUrl,
        visaIssueDate: visaIssueDate,
        visaExpiryDate: visaExpiryDate,
        remarks: remarks,
      );

      if (response['success'] == true && response['data'] != null) {
        return {
          'success': true,
          'visaId': response['data']['id'] ?? response['data']['_id'],
          'visa': VisaModel.fromJson(response['data']),
        };
      } else {
        return {
          'success': false,
          'error': response['error'] ?? 'Failed to upload visa',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Error: $e',
      };
    }
  }

  /// Get visa records
  Future<Map<String, dynamic>> getVisaRecords({
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final response = await _apiClient.getVisaRecords(
        page: page,
        limit: limit,
      );

      if (response['success'] == true && response['data'] != null) {
        final visas = (response['data'] as List)
            .map((v) => VisaModel.fromJson(v as Map<String, dynamic>))
            .toList();
        return {
          'success': true,
          'visas': visas,
          'total': response['total'] ?? visas.length,
        };
      } else {
        return {
          'success': false,
          'error': response['error'] ?? 'Failed to fetch visa records',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Error: $e',
      };
    }
  }

  /// Get visas processing count
  Future<int> getVisasProcessingCount() async {
    final result = await getVisaRecords();
    if (result['success'] == true) {
      final visas = result['visas'] as List<VisaModel>;
      return visas.where((v) => v.status == 'pending').length;
    }
    return 0;
  }
}
