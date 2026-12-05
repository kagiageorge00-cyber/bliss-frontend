import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'api_client.dart';

class DeploymentProgress {
  const DeploymentProgress({
    required this.employerId,
    required this.deploymentId,
    required this.candidateId,
    required this.candidateName,
    required this.jobPosition,
    required this.jobLocation,
    required this.country,
    required this.salary,
    required this.companyName,
    required this.isInternational,
    required this.currentStep,
    required this.formState,
  });

  final String employerId;
  final String deploymentId;
  final String candidateId;
  final String candidateName;
  final String jobPosition;
  final String jobLocation;
  final String country;
  final double salary;
  final String companyName;
  final bool isInternational;
  final int currentStep;
  final Map<String, dynamic> formState;

  factory DeploymentProgress.fromJson(Map<String, dynamic> json) {
    final formState = json['formState'];
    return DeploymentProgress(
      employerId: json['employerId']?.toString() ?? '',
      deploymentId: json['deploymentId']?.toString() ?? '',
      candidateId: json['candidateId']?.toString() ?? '',
      candidateName: json['candidateName']?.toString() ?? '',
      jobPosition: json['jobPosition']?.toString() ?? '',
      jobLocation: json['jobLocation']?.toString() ?? '',
      country: json['country']?.toString() ?? '',
      salary: _toDouble(json['salary']),
      companyName: json['companyName']?.toString() ?? '',
      isInternational: json['isInternational'] == true,
      currentStep: _toInt(json['currentStep']),
      formState: formState is Map
          ? Map<String, dynamic>.from(formState)
          : const <String, dynamic>{},
    );
  }

  Map<String, dynamic> toJson() => {
        'employerId': employerId,
        'deploymentId': deploymentId,
        'candidateId': candidateId,
        'candidateName': candidateName,
        'jobPosition': jobPosition,
        'jobLocation': jobLocation,
        'country': country,
        'salary': salary,
        'companyName': companyName,
        'isInternational': isInternational,
        'currentStep': currentStep,
        'formState': formState,
      };

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  static int _toInt(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}

class DeploymentResumeService {
  final ApiClient _apiClient = ApiClient();

  String _storageKey(String employerId) =>
      'employer_deployment_progress_${Uri.encodeComponent(employerId)}';

  Future<DeploymentProgress?> load(String employerId) async {
    if (employerId.trim().isEmpty) return null;
    final preferences = await SharedPreferences.getInstance();
    final jsonValue = preferences.getString(_storageKey(employerId));
    if (jsonValue == null || jsonValue.isEmpty) return null;

    final decoded = jsonDecode(jsonValue);
    if (decoded is! Map) {
      throw const FormatException('Saved deployment progress is invalid.');
    }
    return DeploymentProgress.fromJson(Map<String, dynamic>.from(decoded));
  }

  Future<void> save(DeploymentProgress progress) async {
    if (progress.employerId.trim().isEmpty ||
        progress.deploymentId.trim().isEmpty) {
      return;
    }
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _storageKey(progress.employerId),
      jsonEncode(progress.toJson()),
    );
  }

  Future<void> clear(String employerId) async {
    if (employerId.trim().isEmpty) return;
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_storageKey(employerId));
  }

  Future<void> sendWhatsAppResumeReminder({
    required String phoneNumber,
    required DeploymentProgress progress,
  }) async {
    final phone = phoneNumber.trim();
    if (phone.isEmpty) {
      throw Exception('Add a WhatsApp number to your employer profile first.');
    }

    final recipient = phone.startsWith('whatsapp:') ? phone : 'whatsapp:$phone';
    const steps = [
      'Schedule Interview',
      'Conduct Interview',
      'Review Contract Details',
      'Process Payment',
      'Generate Contract',
    ];
    final stepIndex = progress.currentStep.clamp(0, steps.length - 1).toInt();
    final candidate = progress.candidateName.trim().isEmpty
        ? 'your candidate'
        : progress.candidateName.trim();
    final message =
        'Your deployment process for $candidate is still in progress. '
        'Please open your Bliss Connect employer dashboard and select '
        '"Continue deployment" to resume at ${steps[stepIndex]}. '
        'Your saved progress will be restored.';

    final response = await _apiClient.post(
      '/api/notifications/send',
      body: {
        'whatsappTo': recipient,
        'subject': 'Continue your Bliss Connect deployment',
        'message': message,
        'template': 'deployment_resume',
        'pushData': {
          'deploymentId': progress.deploymentId,
          'currentStep': progress.currentStep,
        },
      },
    );
    final responseData = response['data'];
    final wrappedData = responseData is Map ? responseData['data'] : null;
    final results = responseData is Map
        ? responseData['results'] ??
            (wrappedData is Map ? wrappedData['results'] : null)
        : null;
    final whatsappResult = results is Map ? results['whatsapp'] : null;
    final status =
        whatsappResult is Map ? whatsappResult['status']?.toString() : null;
    if (response['success'] != true || status != 'sent') {
      final reason =
          whatsappResult is Map ? whatsappResult['reason']?.toString() : null;
      throw Exception(
        reason?.isNotEmpty == true
            ? 'WhatsApp reminder was not sent: $reason'
            : 'WhatsApp reminder could not be sent.',
      );
    }
  }
}
