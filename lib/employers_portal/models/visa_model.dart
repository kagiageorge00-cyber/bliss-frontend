class VisaModel {
  final String id;
  final String employerId;
  final String candidateId;
  final String visaNumber;
  final String visaPdfUrl;
  final DateTime visaIssueDate;
  final DateTime visaExpiryDate;
  final String status; // pending, approved, rejected, correction_requested
  final String remarks;
  final DateTime uploadedAt;
  final DateTime? approvedAt;

  VisaModel({
    required this.id,
    required this.employerId,
    required this.candidateId,
    required this.visaNumber,
    required this.visaPdfUrl,
    required this.visaIssueDate,
    required this.visaExpiryDate,
    required this.status,
    required this.remarks,
    required this.uploadedAt,
    this.approvedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'employerId': employerId,
        'candidateId': candidateId,
        'visaNumber': visaNumber,
        'visaPdfUrl': visaPdfUrl,
        'visaIssueDate': visaIssueDate.toIso8601String(),
        'visaExpiryDate': visaExpiryDate.toIso8601String(),
        'status': status,
        'remarks': remarks,
        'uploadedAt': uploadedAt.toIso8601String(),
        'approvedAt': approvedAt?.toIso8601String(),
      };

  factory VisaModel.fromJson(Map<String, dynamic> json) => VisaModel(
        id: json['id'] ?? json['_id'] ?? '',
        employerId: json['employerId'] ?? '',
        candidateId: json['candidateId'] ?? '',
        visaNumber: json['visaNumber'] ?? '',
        visaPdfUrl: json['visaPdfUrl'] ?? '',
        visaIssueDate: json['visaIssueDate'] != null
            ? DateTime.parse(json['visaIssueDate'] as String)
            : DateTime.now(),
        visaExpiryDate: json['visaExpiryDate'] != null
            ? DateTime.parse(json['visaExpiryDate'] as String)
            : DateTime.now(),
        status: json['status'] ?? 'pending',
        remarks: json['remarks'] ?? '',
        uploadedAt: json['uploadedAt'] != null
            ? DateTime.parse(json['uploadedAt'] as String)
            : DateTime.now(),
        approvedAt: json['approvedAt'] != null
            ? DateTime.parse(json['approvedAt'] as String)
            : null,
      );

  bool get isExpired => visaExpiryDate.isBefore(DateTime.now());

  VisaModel copyWith({
    String? id,
    String? employerId,
    String? candidateId,
    String? visaNumber,
    String? visaPdfUrl,
    DateTime? visaIssueDate,
    DateTime? visaExpiryDate,
    String? status,
    String? remarks,
    DateTime? uploadedAt,
    DateTime? approvedAt,
  }) =>
      VisaModel(
        id: id ?? this.id,
        employerId: employerId ?? this.employerId,
        candidateId: candidateId ?? this.candidateId,
        visaNumber: visaNumber ?? this.visaNumber,
        visaPdfUrl: visaPdfUrl ?? this.visaPdfUrl,
        visaIssueDate: visaIssueDate ?? this.visaIssueDate,
        visaExpiryDate: visaExpiryDate ?? this.visaExpiryDate,
        status: status ?? this.status,
        remarks: remarks ?? this.remarks,
        uploadedAt: uploadedAt ?? this.uploadedAt,
        approvedAt: approvedAt ?? this.approvedAt,
      );

  @override
  String toString() => 'VisaModel(id: $id, status: $status)';
}
