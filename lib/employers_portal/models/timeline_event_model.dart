class TimelineEventModel {
  final String id;
  final String employerId;
  final String candidateId;
  final String
      stage; // registered, interview_requested, interview_accepted, etc.
  final DateTime eventDate;
  final String eventTime;
  final String userName;
  final String remarks;
  final DateTime createdAt;

  TimelineEventModel({
    required this.id,
    required this.employerId,
    required this.candidateId,
    required this.stage,
    required this.eventDate,
    required this.eventTime,
    required this.userName,
    required this.remarks,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'employerId': employerId,
        'candidateId': candidateId,
        'stage': stage,
        'eventDate': eventDate.toIso8601String(),
        'eventTime': eventTime,
        'userName': userName,
        'remarks': remarks,
        'createdAt': createdAt.toIso8601String(),
      };

  factory TimelineEventModel.fromJson(Map<String, dynamic> json) =>
      TimelineEventModel(
        id: json['id'] ?? json['_id'] ?? '',
        employerId: json['employerId'] ?? '',
        candidateId: json['candidateId'] ?? '',
        stage: json['stage'] ?? '',
        eventDate: json['eventDate'] != null
            ? DateTime.parse(json['eventDate'] as String)
            : DateTime.now(),
        eventTime: json['eventTime'] ?? '',
        userName: json['userName'] ?? '',
        remarks: json['remarks'] ?? '',
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'] as String)
            : DateTime.now(),
      );

  TimelineEventModel copyWith({
    String? id,
    String? employerId,
    String? candidateId,
    String? stage,
    DateTime? eventDate,
    String? eventTime,
    String? userName,
    String? remarks,
    DateTime? createdAt,
  }) =>
      TimelineEventModel(
        id: id ?? this.id,
        employerId: employerId ?? this.employerId,
        candidateId: candidateId ?? this.candidateId,
        stage: stage ?? this.stage,
        eventDate: eventDate ?? this.eventDate,
        eventTime: eventTime ?? this.eventTime,
        userName: userName ?? this.userName,
        remarks: remarks ?? this.remarks,
        createdAt: createdAt ?? this.createdAt,
      );

  String get stageLabel {
    const stages = {
      'registered': 'Registered',
      'interview_requested': 'Interview Requested',
      'interview_accepted': 'Interview Accepted',
      'interview_scheduled': 'Interview Scheduled',
      'interview_completed': 'Interview Completed',
      'interview_passed': 'Interview Passed',
      'deployment_payment': 'Deployment Payment',
      'contract_generated': 'Contract Generated',
      'contract_sent': 'Contract Sent',
      'contract_signed': 'Contract Signed',
      'documents_released': 'Documents Released',
      'visa_uploaded': 'Visa Uploaded',
      'visa_approved': 'Visa Approved',
      'ticket_uploaded': 'Ticket Uploaded',
      'travelling': 'Travelling',
      'arrived': 'Arrived',
      'contract_active': 'Contract Active',
      'completed': 'Completed',
    };
    return stages[stage] ?? stage;
  }

  @override
  String toString() => 'TimelineEventModel(stage: $stage, date: $eventDate)';
}
