class CandidateProfile {
  final String id;
  final String fullName;
  final String email;
  final String role;
  final String status;
  final String avatarUrl;
  final String location;
  final String phone;
  final String about;

  const CandidateProfile({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    required this.status,
    required this.avatarUrl,
    required this.location,
    required this.phone,
    required this.about,
  });

  factory CandidateProfile.fromJson(Map<String, dynamic> json) {
    final fullName = (json['fullName'] ??
            json['name'] ??
            json['candidateName'] ??
            'Candidate')
        .toString();
    final avatarUrl = [
      json['avatarUrl'],
      json['photoUrl'],
      json['profilePhoto']
    ]
        .whereType<String>()
        .firstWhere((value) => value.isNotEmpty, orElse: () => '');

    return CandidateProfile(
      id: json['id']?.toString() ??
          json['candidateId']?.toString() ??
          json['uniqueCode']?.toString() ??
          '',
      fullName: fullName,
      email: json['email']?.toString() ?? 'candidate@blissconnect.com',
      role: json['role']?.toString() ?? 'Candidate',
      status:
          (json['status'] ?? json['currentStatus'] ?? 'Application in progress')
              .toString(),
      avatarUrl: avatarUrl,
      location: (json['country'] ?? json['location'] ?? 'Remote').toString(),
      phone: json['phone']?.toString() ?? '+1 000 000',
      about: (json['about'] ??
              json['description'] ??
              'A focused professional ready for the next global opportunity.')
          .toString(),
    );
  }
}

class ApplicationRecord {
  final String id;
  final String position;
  final String salary;
  final String country;
  final String status;
  final String appliedOn;
  final Map<String, dynamic> jobDetails;

  const ApplicationRecord({
    required this.id,
    required this.position,
    required this.salary,
    required this.country,
    required this.status,
    required this.appliedOn,
    required this.jobDetails,
  });

  factory ApplicationRecord.fromJson(Map<String, dynamic> json) {
    final job = json['job'];
    final jobMap = job is Map<String, dynamic>
        ? job
        : (job is Map ? Map<String, dynamic>.from(job) : null);
    const jobDetailFields = {
      'jobId',
      'jobReference',
      'jobTitle',
      'appliedJobTitle',
      'position',
      'title',
      'jobType',
      'employer',
      'employerName',
      'companyName',
      'country',
      'destinationCountry',
      'city',
      'location',
      'salary',
      'expectedSalary',
      'currency',
      'employmentType',
      'jobSummary',
      'description',
      'applicationDeadline',
      'deadline',
      'vacancies',
      'numberOfVacancies',
      'workLocation',
    };
    final rawDetails = jobMap != null && jobMap.isNotEmpty
        ? Map<String, dynamic>.from(jobMap)
        : Map<String, dynamic>.fromEntries(
            json.entries.where((entry) => jobDetailFields.contains(entry.key)),
          );
    final details = Map<String, dynamic>.fromEntries(
      rawDetails.entries.where((entry) {
        final key = entry.key.toLowerCase().replaceAll(RegExp(r'[_-]'), '');
        return !key.contains('image') &&
            !key.contains('photo') &&
            !key.contains('picture') &&
            !key.contains('avatar') &&
            !key.contains('logo') &&
            !key.contains('banner') &&
            !key.contains('cover') &&
            !key.endsWith('url');
      }),
    );

    return ApplicationRecord(
      id: json['_id']?.toString() ??
          json['id']?.toString() ??
          json['interviewId']?.toString() ??
          '',
      position: (jobMap?['position'] ??
              jobMap?['title'] ??
              json['jobTitle'] ??
              json['position'] ??
              'Role')
          .toString(),
      salary: (jobMap?['salary'] ??
              json['salary'] ??
              json['expectedSalary'] ??
              'Pending')
          .toString(),
      country: (jobMap?['country'] ??
              json['country'] ??
              json['destinationCountry'] ??
              'Pending')
          .toString(),
      status: json['status']?.toString() ?? 'Submitted',
      appliedOn: json['createdAt'] != null
          ? json['createdAt'].toString()
          : 'Recently submitted',
      jobDetails: details,
    );
  }
}

class NotificationItem {
  final String id;
  final String title;
  final String body;
  final String createdAt;
  final bool unread;

  const NotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.unread,
  });

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    return NotificationItem(
      id: json['notificationId']?.toString() ??
          json['_id']?.toString() ??
          json['id']?.toString() ??
          '',
      title: (json['title'] ?? json['message'] ?? 'Update').toString(),
      body: (json['message'] ?? json['body'] ?? 'You have a new update.')
          .toString(),
      createdAt: json['createdAt']?.toString() ?? 'Now',
      unread: json['isRead'] == null ? true : !(json['isRead'] as bool),
    );
  }
}

class DocumentItem {
  final String id;
  final String name;
  final String uploadedAt;
  final String type;
  final String url;

  const DocumentItem({
    required this.id,
    required this.name,
    required this.uploadedAt,
    required this.type,
    required this.url,
  });

  factory DocumentItem.fromJson(Map<String, dynamic> json) {
    final file = json['file'] is Map
        ? Map<String, dynamic>.from(json['file'] as Map)
        : const <String, dynamic>{};
    return DocumentItem(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: (json['name'] ??
              json['fileName'] ??
              file['name'] ??
              json['documentType'] ??
              json['type'] ??
              'Document')
          .toString(),
      uploadedAt: json['createdAt']?.toString() ?? 'Pending',
      type: (json['mimeType'] ??
              file['mimeType'] ??
              json['documentType'] ??
              json['type'] ??
              'document')
          .toString(),
      url: (json['url'] ??
              json['fileUrl'] ??
              json['documentUrl'] ??
              json['downloadUrl'] ??
              json['secure_url'] ??
              file['url'] ??
              file['fileUrl'] ??
              json['path'] ??
              '')
          .toString(),
    );
  }

  String get previewType {
    final value =
        '${type.toLowerCase()} ${url.toLowerCase()} ${name.toLowerCase()}';
    if (value.contains('video') ||
        RegExp(r'\.(mp4|mov|webm)(\?|$)').hasMatch(value)) {
      return 'video';
    }
    if (value.contains('image') ||
        RegExp(r'\.(png|jpe?g|gif|webp)(\?|$)').hasMatch(value)) {
      return 'image';
    }
    return 'document';
  }
}

class InterviewSession {
  final String id;
  final String title;
  final String scheduledAt;
  final String joinUrl;
  final String employerName;
  final String channelName;
  final String chatChannelId;
  final String token;
  final String rtcAppId;
  final String interviewType;
  final String status;
  final String meetingStatus;
  final String message;
  final String location;

  const InterviewSession({
    required this.id,
    required this.title,
    required this.scheduledAt,
    required this.joinUrl,
    required this.employerName,
    required this.channelName,
    this.chatChannelId = '',
    required this.token,
    required this.rtcAppId,
    required this.interviewType,
    required this.status,
    this.meetingStatus = 'scheduled',
    this.message = '',
    this.location = '',
  });

  factory InterviewSession.fromJson(Map<String, dynamic> json) {
    final dateValue = json['interviewDate'] ?? json['scheduledAt'];
    final rawDate = dateValue?.toString() ?? '';
    final parsedDate = DateTime.tryParse(rawDate);
    final displayDate = parsedDate == null
        ? rawDate
        : '${parsedDate.year.toString().padLeft(4, '0')}-'
            '${parsedDate.month.toString().padLeft(2, '0')}-'
            '${parsedDate.day.toString().padLeft(2, '0')}';
    final interviewTime = json['interviewTime']?.toString().trim() ?? '';
    final scheduledAt = [
      if (displayDate.isNotEmpty) displayDate,
      if (interviewTime.isNotEmpty) interviewTime,
    ].join(' at ');
    final employer = json['employer'];
    final employerCompanyName =
        employer is Map ? employer['companyName']?.toString() : null;

    return InterviewSession(
      id: json['interviewId']?.toString() ??
          json['id']?.toString() ??
          json['_id']?.toString() ??
          '',
      title: (json['jobTitle'] ?? json['title'] ?? 'Interview').toString(),
      scheduledAt: scheduledAt.isEmpty ? 'TBA' : scheduledAt,
      joinUrl: (json['meetingLink'] ?? json['joinUrl'] ?? '').toString(),
      employerName: (json['employerName'] ?? employerCompanyName ?? 'Employer')
          .toString(),
      channelName: (json['channelName'] ?? '').toString(),
      chatChannelId: (json['chatChannelId'] ?? '').toString(),
      token: (json['agoraToken'] ?? json['token'] ?? '').toString(),
      rtcAppId: (json['rtcAppId'] ?? json['appId'] ?? '').toString(),
      interviewType: (json['interviewType'] ?? 'video').toString(),
      status:
          (json['interviewStatus'] ?? json['status'] ?? 'requested').toString(),
      meetingStatus: (json['meetingStatus'] ?? 'scheduled').toString(),
      message: (json['notes'] ?? json['message'] ?? '').toString(),
      location: (json['location'] ?? '').toString(),
    );
  }
}

class MessageThread {
  final String id;
  final String conversationId;
  final String sender;
  final String text;
  final String time;
  final bool isMine;
  final bool isSupportConversation;
  final bool isEmployerConversation;

  const MessageThread({
    required this.id,
    required this.conversationId,
    required this.sender,
    required this.text,
    required this.time,
    required this.isMine,
    this.isSupportConversation = false,
    this.isEmployerConversation = false,
  });

  factory MessageThread.fromJson(Map<String, dynamic> json) {
    final conversationType = json['conversationType']?.toString() ?? '';
    final sender = (json['name'] ?? json['sender'] ?? 'Support').toString();
    return MessageThread(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      conversationId: json['conversationId']?.toString() ??
          json['_id']?.toString() ??
          json['id']?.toString() ??
          '',
      sender: sender,
      text: (json['lastMessage'] ?? json['message'] ?? json['text'] ?? '')
          .toString(),
      time: (json['updatedAt'] ?? json['createdAt'] ?? json['time'] ?? 'Now')
          .toString(),
      isMine: json['isMine'] ?? false,
      isSupportConversation: conversationType == 'support' ||
          sender.toLowerCase().contains('support'),
      isEmployerConversation: conversationType == 'employer',
    );
  }
}
