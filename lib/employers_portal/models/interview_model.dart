class InterviewModel {
  final String id;
  final String employerId;
  final String candidateId;
  final String? candidateMongoId;
  final String? candidateName;
  final String? rtcAppId;
  final String interviewType; // video_call, voice_call, physical_meeting
  final String? channelName;
  final String? agoraToken;
  final String? chatChannelId;
  final DateTime interviewDate;
  final String interviewTime;
  final String? meetingLink;
  final String? location;
  final String message;
  final String
      status; // requested, accepted, rescheduled, declined, completed, passed, failed
  final String? candidateResponse;
  final String? candidateResponseTime;
  final String? interviewResult;
  final String? remarks;
  final DateTime createdAt;
  final DateTime? completedAt;

  InterviewModel({
    required this.id,
    required this.employerId,
    required this.candidateId,
    this.candidateMongoId,
    this.candidateName,
    this.rtcAppId,
    required this.interviewType,
    this.channelName,
    this.agoraToken,
    this.chatChannelId,
    required this.interviewDate,
    required this.interviewTime,
    this.meetingLink,
    this.location,
    required this.message,
    required this.status,
    this.candidateResponse,
    this.candidateResponseTime,
    this.interviewResult,
    this.remarks,
    required this.createdAt,
    this.completedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'employerId': employerId,
        'candidateId': candidateId,
        'candidateMongoId': candidateMongoId,
        'candidateName': candidateName,
        'rtcAppId': rtcAppId,
        'interviewType': interviewType,
        'channelName': channelName,
        'agoraToken': agoraToken,
        'chatChannelId': chatChannelId,
        'interviewDate': interviewDate.toIso8601String(),
        'interviewTime': interviewTime,
        'meetingLink': meetingLink,
        'location': location,
        'message': message,
        'status': status,
        'candidateResponse': candidateResponse,
        'candidateResponseTime': candidateResponseTime,
        'interviewResult': interviewResult,
        'remarks': remarks,
        'createdAt': createdAt.toIso8601String(),
        'completedAt': completedAt?.toIso8601String(),
      };

  factory InterviewModel.fromJson(Map<String, dynamic> json) => InterviewModel(
        id: json['interviewId']?.toString() ??
            json['id']?.toString() ??
            json['_id']?.toString() ??
            '',
        employerId: json['employerId'] ?? '',
        candidateId: json['candidateId'] ?? '',
        candidateMongoId: json['candidateMongoId']?.toString(),
        candidateName: json['candidateName']?.toString(),
        rtcAppId: json['rtcAppId']?.toString() ?? json['appId']?.toString(),
        interviewType: json['interviewType'] ?? 'video_call',
        channelName:
            json['channelName']?.toString() ?? json['channel']?.toString(),
        agoraToken: json['agoraToken']?.toString() ?? json['token']?.toString(),
        chatChannelId: json['chatChannelId']?.toString(),
        interviewDate: json['interviewDate'] != null
            ? DateTime.parse(json['interviewDate'] as String)
            : DateTime.now(),
        interviewTime: json['interviewTime'] ?? '',
        meetingLink: json['meetingLink'],
        location: json['location'],
        message: json['message'] ?? '',
        status: json['status'] ?? json['interviewStatus'] ?? 'requested',
        candidateResponse: json['candidateResponse'],
        candidateResponseTime: json['candidateResponseTime'],
        interviewResult: json['interviewResult'],
        remarks: json['remarks'],
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'] as String)
            : DateTime.now(),
        completedAt: json['completedAt'] != null
            ? DateTime.parse(json['completedAt'] as String)
            : null,
      );

  InterviewModel copyWith({
    String? id,
    String? employerId,
    String? candidateId,
    String? candidateMongoId,
    String? candidateName,
    String? rtcAppId,
    String? interviewType,
    String? channelName,
    String? agoraToken,
    String? chatChannelId,
    DateTime? interviewDate,
    String? interviewTime,
    String? meetingLink,
    String? location,
    String? message,
    String? status,
    String? candidateResponse,
    String? candidateResponseTime,
    String? interviewResult,
    String? remarks,
    DateTime? createdAt,
    DateTime? completedAt,
  }) =>
      InterviewModel(
        id: id ?? this.id,
        employerId: employerId ?? this.employerId,
        candidateId: candidateId ?? this.candidateId,
        candidateMongoId: candidateMongoId ?? this.candidateMongoId,
        candidateName: candidateName ?? this.candidateName,
        rtcAppId: rtcAppId ?? this.rtcAppId,
        interviewType: interviewType ?? this.interviewType,
        channelName: channelName ?? this.channelName,
        agoraToken: agoraToken ?? this.agoraToken,
        chatChannelId: chatChannelId ?? this.chatChannelId,
        interviewDate: interviewDate ?? this.interviewDate,
        interviewTime: interviewTime ?? this.interviewTime,
        meetingLink: meetingLink ?? this.meetingLink,
        location: location ?? this.location,
        message: message ?? this.message,
        status: status ?? this.status,
        candidateResponse: candidateResponse ?? this.candidateResponse,
        candidateResponseTime:
            candidateResponseTime ?? this.candidateResponseTime,
        interviewResult: interviewResult ?? this.interviewResult,
        remarks: remarks ?? this.remarks,
        createdAt: createdAt ?? this.createdAt,
        completedAt: completedAt ?? this.completedAt,
      );

  @override
  String toString() => 'InterviewModel(id: $id, status: $status)';
}
