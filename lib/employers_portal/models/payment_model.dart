class PaymentModel {
  final String id;
  final String employerId;
  final String candidateId;
  final double amount;
  final String currency; // USD, KES, etc.
  final String paymentMethod; // card, bank, mobile
  final String description;
  final String status; // pending, completed, failed, refunded
  final String gatewayReference;
  final String receipt;
  final DateTime createdAt;
  final DateTime? completedAt;
  final String deploymentType; // 'local' or 'international'
  final String jobLocation; // country or city
  final double? candidateSalary; // for local deployment calculation
  final String candidateName;
  final String jobPosition;

  PaymentModel({
    required this.id,
    required this.employerId,
    required this.candidateId,
    required this.amount,
    required this.currency,
    required this.paymentMethod,
    required this.description,
    required this.status,
    required this.gatewayReference,
    required this.receipt,
    required this.createdAt,
    this.completedAt,
    this.deploymentType = 'local',
    this.jobLocation = '',
    this.candidateSalary,
    this.candidateName = '',
    this.jobPosition = '',
  });

  /// Convert to JSON for API requests
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'employerId': employerId,
      'candidateId': candidateId,
      'amount': amount,
      'currency': currency,
      'paymentMethod': paymentMethod,
      'description': description,
      'status': status,
      'gatewayReference': gatewayReference,
      'receipt': receipt,
      'createdAt': createdAt.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'deploymentType': deploymentType,
      'jobLocation': jobLocation,
      'candidateSalary': candidateSalary,
      'candidateName': candidateName,
      'jobPosition': jobPosition,
    };
  }

  /// Create from JSON response
  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      id: json['id'] ?? json['_id'] ?? '',
      employerId: json['employerId'] ?? '',
      candidateId: json['candidateId'] ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      currency: json['currency'] ?? 'USD',
      paymentMethod: json['paymentMethod'] ?? '',
      description: json['description'] ?? '',
      status: json['status'] ?? json['paymentStatus'] ?? 'pending',
      gatewayReference: json['gatewayReference'] ?? '',
      receipt: json['receipt'] ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'] as String)
          : null,
      deploymentType: json['deploymentType'] ?? 'local',
      jobLocation: json['jobLocation'] ?? '',
      candidateSalary: (json['candidateSalary'] as num?)?.toDouble(),
      candidateName: json['candidateName'] ?? '',
      jobPosition: json['jobPosition'] ?? '',
    );
  }

  /// Create a copy with modified fields
  PaymentModel copyWith({
    String? id,
    String? employerId,
    String? candidateId,
    double? amount,
    String? currency,
    String? paymentMethod,
    String? description,
    String? status,
    String? gatewayReference,
    String? receipt,
    DateTime? createdAt,
    DateTime? completedAt,
    String? deploymentType,
    String? jobLocation,
    double? candidateSalary,
    String? candidateName,
    String? jobPosition,
  }) {
    return PaymentModel(
      id: id ?? this.id,
      employerId: employerId ?? this.employerId,
      candidateId: candidateId ?? this.candidateId,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      description: description ?? this.description,
      status: status ?? this.status,
      gatewayReference: gatewayReference ?? this.gatewayReference,
      receipt: receipt ?? this.receipt,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      deploymentType: deploymentType ?? this.deploymentType,
      jobLocation: jobLocation ?? this.jobLocation,
      candidateSalary: candidateSalary ?? this.candidateSalary,
      candidateName: candidateName ?? this.candidateName,
      jobPosition: jobPosition ?? this.jobPosition,
    );
  }

  @override
  String toString() =>
      'PaymentModel(id: $id, amount: $amount $currency, status: $status, type: $deploymentType)';
}
