import '../models/contract_model.dart';
import 'api_client.dart';

class ContractService {
  final ApiClient _apiClient = ApiClient();

  /// Generate contract after payment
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
  }) async {
    try {
      final response = await _apiClient.generateContract(
        deploymentId: deploymentId,
        companyName: companyName,
        jobDescription: jobDescription,
        candidateId: candidateId,
        jobPosition: jobPosition,
        country: country,
        salary: salary,
        currency: currency,
        workingHours: workingHours,
        contractDuration: contractDuration,
        accommodation: accommodation,
        food: food,
        medicalCover: medicalCover,
        transportation: transportation,
        airTicketResponsibility: airTicketResponsibility,
        overtimePolicy: overtimePolicy,
        leaveDays: leaveDays,
        probationPeriod: probationPeriod,
        contractStartDate: contractStartDate,
        specialTerms: specialTerms,
      );

      final contractData = response['contract'] ?? response['data'];
      if (response['success'] == true && contractData is Map<String, dynamic>) {
        return {
          'success': true,
          'contract': ContractModel.fromJson(contractData),
          'contractId': contractData['contractId'],
        };
      } else {
        return {
          'success': false,
          'error': response['error'] ?? 'Failed to generate contract',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Error: $e',
      };
    }
  }

  /// Get all employer contracts
  Future<Map<String, dynamic>> getContracts({
    int page = 1,
    int limit = 20,
    String? status,
  }) async {
    try {
      final response = await _apiClient.getContracts(
        page: page,
        limit: limit,
        status: status,
      );

      if (response['success'] == true && response['data'] != null) {
        final contracts = (response['data'] as List)
            .map((c) => ContractModel.fromJson(c as Map<String, dynamic>))
            .toList();
        return {
          'success': true,
          'contracts': contracts,
          'total': response['total'] ?? contracts.length,
        };
      } else {
        return {
          'success': false,
          'error': response['error'] ?? 'Failed to fetch contracts',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Error: $e',
      };
    }
  }

  /// Get single contract details
  Future<Map<String, dynamic>> getContractDetails(String contractId) async {
    try {
      final response = await _apiClient.getContractDetails(contractId);

      if (response['success'] == true && response['data'] != null) {
        return {
          'success': true,
          'contract': ContractModel.fromJson(response['data']),
        };
      } else {
        return {
          'success': false,
          'error': response['error'] ?? 'Failed to fetch contract',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Error: $e',
      };
    }
  }

  /// Send contract to candidate
  Future<Map<String, dynamic>> sendContractToCandidate(
      String contractId) async {
    try {
      final response = await _apiClient.sendContractToCandidate(contractId);

      if (response['success'] == true) {
        return {
          'success': true,
          'message': 'Contract sent to candidate successfully',
          'contract': ContractModel.fromJson(response['data']),
        };
      } else {
        return {
          'success': false,
          'error': response['error'] ?? 'Failed to send contract',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Error: $e',
      };
    }
  }

  /// Get contract PDF
  Future<Map<String, dynamic>> getContractPdf(String contractId) async {
    try {
      final response = await _apiClient.getContractPdf(contractId);

      if (response['success'] == true) {
        return {
          'success': true,
          'pdfUrl': response['data']?['pdfUrl'],
        };
      } else {
        return {
          'success': false,
          'error': response['error'] ?? 'Failed to get PDF',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Error: $e',
      };
    }
  }

  /// Get pending contracts count
  Future<int> getPendingContractsCount() async {
    final result = await getContracts(status: 'pending_signature');
    if (result['success'] == true) {
      return (result['contracts'] as List).length;
    }
    return 0;
  }
}
