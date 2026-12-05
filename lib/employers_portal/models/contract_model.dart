class ContractModel {
  final String id;
  final String contractId;
  final String employerId;
  final String candidateId;
  final String employerName;
  final String candidateName;
  final String jobPosition;
  final String country;
  final String employerAddress;
  final double salary;
  final String currency;
  final String workingHours;
  final String contractDuration;
  final bool accommodation;
  final bool food;
  final bool medicalCover;
  final bool transportation;
  final String airTicketResponsibility;
  final String overtimePolicy;
  final int leaveDays;
  final String probationPeriod;
  final DateTime contractStartDate;
  final String specialTerms;
  final String
      status; // draft, sent, pending_signature, signed, activated, completed
  final String? employerSignature;
  final String? candidateSignature;
  final String? contractPdfUrl;
  final String? qrCodeUrl;
  final DateTime createdAt;
  final DateTime? signedAt;
  final DateTime? activatedAt;

  ContractModel({
    required this.id,
    required this.contractId,
    required this.employerId,
    required this.candidateId,
    required this.employerName,
    required this.candidateName,
    required this.jobPosition,
    required this.country,
    required this.employerAddress,
    required this.salary,
    required this.currency,
    required this.workingHours,
    required this.contractDuration,
    required this.accommodation,
    required this.food,
    required this.medicalCover,
    required this.transportation,
    required this.airTicketResponsibility,
    required this.overtimePolicy,
    required this.leaveDays,
    required this.probationPeriod,
    required this.contractStartDate,
    required this.specialTerms,
    required this.status,
    this.employerSignature,
    this.candidateSignature,
    this.contractPdfUrl,
    this.qrCodeUrl,
    required this.createdAt,
    this.signedAt,
    this.activatedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'contractId': contractId,
        'employerId': employerId,
        'candidateId': candidateId,
        'employerName': employerName,
        'candidateName': candidateName,
        'jobPosition': jobPosition,
        'country': country,
        'employerAddress': employerAddress,
        'salary': salary,
        'currency': currency,
        'workingHours': workingHours,
        'contractDuration': contractDuration,
        'accommodation': accommodation,
        'food': food,
        'medicalCover': medicalCover,
        'transportation': transportation,
        'airTicketResponsibility': airTicketResponsibility,
        'overtimePolicy': overtimePolicy,
        'leaveDays': leaveDays,
        'probationPeriod': probationPeriod,
        'contractStartDate': contractStartDate.toIso8601String(),
        'specialTerms': specialTerms,
        'status': status,
        'employerSignature': employerSignature,
        'candidateSignature': candidateSignature,
        'contractPdfUrl': contractPdfUrl,
        'qrCodeUrl': qrCodeUrl,
        'createdAt': createdAt.toIso8601String(),
        'signedAt': signedAt?.toIso8601String(),
        'activatedAt': activatedAt?.toIso8601String(),
      };

  factory ContractModel.fromJson(Map<String, dynamic> json) => ContractModel(
        id: json['id'] ?? json['_id'] ?? '',
        contractId: json['contractId'] ?? '',
        employerId: json['employerId'] ?? '',
        candidateId: json['candidateId'] ?? '',
        employerName: json['employerName'] ?? '',
        candidateName: json['candidateName'] ?? '',
        jobPosition: json['jobPosition'] ?? '',
        country: json['country'] ?? '',
        employerAddress: json['employerAddress'] ?? '',
        salary: (json['salary'] as num?)?.toDouble() ?? 0.0,
        currency: json['currency'] ?? 'USD',
        workingHours: json['workingHours'] ?? '',
        contractDuration: json['contractDuration'] ?? '',
        accommodation: json['accommodation'] ?? false,
        food: json['food'] ?? false,
        medicalCover: json['medicalCover'] ?? false,
        transportation: json['transportation'] ?? false,
        airTicketResponsibility: json['airTicketResponsibility'] ?? '',
        overtimePolicy: json['overtimePolicy'] ?? '',
        leaveDays: json['leaveDays'] ?? 0,
        probationPeriod: json['probationPeriod'] ?? '',
        contractStartDate: json['contractStartDate'] != null
            ? DateTime.parse(json['contractStartDate'] as String)
            : DateTime.now(),
        specialTerms: json['specialTerms'] ?? '',
        status: json['status'] ?? 'draft',
        employerSignature: json['employerSignature'],
        candidateSignature: json['candidateSignature'],
        contractPdfUrl: json['contractPdfUrl'],
        qrCodeUrl: json['qrCodeUrl'],
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'] as String)
            : DateTime.now(),
        signedAt: json['signedAt'] != null
            ? DateTime.parse(json['signedAt'] as String)
            : null,
        activatedAt: json['activatedAt'] != null
            ? DateTime.parse(json['activatedAt'] as String)
            : null,
      );

  ContractModel copyWith({
    String? id,
    String? contractId,
    String? employerId,
    String? candidateId,
    String? employerName,
    String? candidateName,
    String? jobPosition,
    String? country,
    String? employerAddress,
    double? salary,
    String? currency,
    String? workingHours,
    String? contractDuration,
    bool? accommodation,
    bool? food,
    bool? medicalCover,
    bool? transportation,
    String? airTicketResponsibility,
    String? overtimePolicy,
    int? leaveDays,
    String? probationPeriod,
    DateTime? contractStartDate,
    String? specialTerms,
    String? status,
    String? employerSignature,
    String? candidateSignature,
    String? contractPdfUrl,
    String? qrCodeUrl,
    DateTime? createdAt,
    DateTime? signedAt,
    DateTime? activatedAt,
  }) =>
      ContractModel(
        id: id ?? this.id,
        contractId: contractId ?? this.contractId,
        employerId: employerId ?? this.employerId,
        candidateId: candidateId ?? this.candidateId,
        employerName: employerName ?? this.employerName,
        candidateName: candidateName ?? this.candidateName,
        jobPosition: jobPosition ?? this.jobPosition,
        country: country ?? this.country,
        employerAddress: employerAddress ?? this.employerAddress,
        salary: salary ?? this.salary,
        currency: currency ?? this.currency,
        workingHours: workingHours ?? this.workingHours,
        contractDuration: contractDuration ?? this.contractDuration,
        accommodation: accommodation ?? this.accommodation,
        food: food ?? this.food,
        medicalCover: medicalCover ?? this.medicalCover,
        transportation: transportation ?? this.transportation,
        airTicketResponsibility:
            airTicketResponsibility ?? this.airTicketResponsibility,
        overtimePolicy: overtimePolicy ?? this.overtimePolicy,
        leaveDays: leaveDays ?? this.leaveDays,
        probationPeriod: probationPeriod ?? this.probationPeriod,
        contractStartDate: contractStartDate ?? this.contractStartDate,
        specialTerms: specialTerms ?? this.specialTerms,
        status: status ?? this.status,
        employerSignature: employerSignature ?? this.employerSignature,
        candidateSignature: candidateSignature ?? this.candidateSignature,
        contractPdfUrl: contractPdfUrl ?? this.contractPdfUrl,
        qrCodeUrl: qrCodeUrl ?? this.qrCodeUrl,
        createdAt: createdAt ?? this.createdAt,
        signedAt: signedAt ?? this.signedAt,
        activatedAt: activatedAt ?? this.activatedAt,
      );

  @override
  String toString() => 'ContractModel(id: $contractId, status: $status)';
}
