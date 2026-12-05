class StaffUserModel {
  final String id;
  final String fullName;
  final String email;
  final String role;
  final String department;
  final String blissId;
  final String country;

  StaffUserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    required this.department,
    required this.blissId,
    required this.country,
  });
}

class StaffConversationModel {
  final String conversationId;
  final String customerName;
  final String blissId;
  final String userType;
  final String country;
  final String status;
  final String priority;
  final String assignedTo;
  final String department;
  final String queueType;
  final String queueName;
  final int? unreadCount;
  final String lastMessage;
  final String lastActive;
  final DateTime? lastMessageAt;
  final List<String> channels;
  final List<String> notes;
  final DateTime? nextFollowUpAt;
  final String followUpNote;
  final bool online;
  final bool canReply;

  StaffConversationModel({
    required this.conversationId,
    required this.customerName,
    required this.blissId,
    required this.userType,
    required this.country,
    required this.status,
    required this.priority,
    required this.assignedTo,
    required this.department,
    required this.queueType,
    required this.queueName,
    required this.unreadCount,
    required this.lastMessage,
    required this.lastActive,
    this.lastMessageAt,
    this.channels = const [],
    required this.notes,
    required this.nextFollowUpAt,
    required this.followUpNote,
    this.online = false,
    this.canReply = true,
  });

  factory StaffConversationModel.fromJson(Map<String, dynamic> json) {
    final lastMessage = _firstNonEmpty(json, const [
      'lastMessage',
      'last_message',
      'last_message_text',
      'message_text',
      'messageText',
      'text',
    ]);

    return StaffConversationModel(
      conversationId: json['conversationId']?.toString() ?? '',
      customerName: json['customerName']?.toString() ?? 'Name unavailable',
      blissId: json['blissId']?.toString() ?? '',
      userType: json['userType']?.toString() ?? '—',
      country: json['country']?.toString() ?? '—',
      status: json['status']?.toString() ?? 'Unknown',
      priority: json['priority']?.toString() ?? '—',
      assignedTo: json['assignedTo']?.toString() ?? 'Unassigned',
      department: json['department']?.toString() ?? '—',
      queueType: json['queueType']?.toString() ?? '',
      queueName: _firstNonEmpty(json, const [
        'queueName',
        'queue',
        'serviceQueue',
        'serviceCategory',
        'category',
        'conversationType',
        'topic',
      ]),
      unreadCount: json['unreadCount'] == null
          ? null
          : int.tryParse(json['unreadCount'].toString()),
      lastMessage: lastMessage.isEmpty ? '—' : lastMessage,
      lastActive: json['lastActive']?.toString() ?? '—',
      lastMessageAt: DateTime.tryParse(json['lastMessageAt']?.toString() ?? ''),
      channels: (json['channels'] as List<dynamic>? ?? const [])
          .map((channel) => channel.toString().toLowerCase())
          .toSet()
          .toList(),
      notes: List<String>.from(json['notes'] ?? []),
      nextFollowUpAt:
          DateTime.tryParse(json['nextFollowUpAt']?.toString() ?? ''),
      followUpNote: json['followUpNote']?.toString() ?? '',
      online: json['online'] == true,
      canReply: json['canReply'] != false,
    );
  }

  StaffConversationModel copyWith({
    String? status,
    String? assignedTo,
    String? department,
    int? unreadCount,
    String? lastMessage,
    String? lastActive,
    DateTime? lastMessageAt,
    bool? online,
    bool? canReply,
  }) {
    return StaffConversationModel(
      conversationId: conversationId,
      customerName: customerName,
      blissId: blissId,
      userType: userType,
      country: country,
      status: status ?? this.status,
      priority: priority,
      assignedTo: assignedTo ?? this.assignedTo,
      department: department ?? this.department,
      queueType: queueType,
      queueName: queueName,
      unreadCount: unreadCount ?? this.unreadCount,
      lastMessage: lastMessage ?? this.lastMessage,
      lastActive: lastActive ?? this.lastActive,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      channels: channels,
      notes: notes,
      nextFollowUpAt: nextFollowUpAt,
      followUpNote: followUpNote,
      online: online ?? this.online,
      canReply: canReply ?? this.canReply,
    );
  }

  static String _firstNonEmpty(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key]?.toString().trim();
      if (value != null && value.isNotEmpty) return value;
    }
    return '';
  }
}

class StaffMessageModel {
  final String sender;
  final String senderName;
  final String text;
  final String type;
  final String channel;
  final String attachmentUrl;
  final String attachmentName;
  final String attachmentMimeType;
  final Map<String, dynamic>? jobData;
  final bool delivered;
  final bool read;
  final String timestamp;

  StaffMessageModel({
    required this.sender,
    required this.senderName,
    required this.text,
    required this.type,
    required this.channel,
    required this.attachmentUrl,
    required this.attachmentName,
    required this.attachmentMimeType,
    this.jobData,
    required this.delivered,
    required this.read,
    required this.timestamp,
  });

  factory StaffMessageModel.fromJson(Map<String, dynamic> json) {
    final dynamic timestampValue = [
      json['timestamp'],
      json['sentAt'],
      json['createdAt'],
      json['time'],
      json['updatedAt'],
      json['date'],
      json['messageTime'],
    ].firstWhere(
      (value) => value != null && value.toString().isNotEmpty,
      orElse: () => '',
    );

    return StaffMessageModel(
      sender:
          json['sender']?.toString() ?? json['senderName']?.toString() ?? '—',
      senderName: json['senderName']?.toString() ?? '',
      text: [
        json['text'],
        json['message_text'],
        json['messageText'],
        json['message'],
        json['body'],
      ]
          .map((value) => value?.toString() ?? '')
          .firstWhere((value) => value.trim().isNotEmpty, orElse: () => ''),
      type: json['type']?.toString() ?? 'text',
      channel: json['channel']?.toString() ?? '',
      attachmentUrl:
          (json['attachmentUrl'] ?? json['attachment_url'] ?? '').toString(),
      attachmentName:
          (json['attachmentName'] ?? json['attachment_name'] ?? '').toString(),
      attachmentMimeType:
          (json['attachmentMimeType'] ?? json['attachment_mime_type'] ?? '')
              .toString(),
      jobData: json['jobData'] is Map
          ? Map<String, dynamic>.from(json['jobData'] as Map)
          : json['job_data'] is Map
              ? Map<String, dynamic>.from(json['job_data'] as Map)
              : null,
      delivered: json['delivered'] == true ||
          json['deliveredAt'] != null ||
          json['delivered_at'] != null,
      read: json['read'] == true ||
          json['readAt'] != null ||
          json['read_at'] != null ||
          json['readStatus']?.toString().toLowerCase() == 'read',
      timestamp: timestampValue?.toString() ?? '',
    );
  }
}

class StaffAccountModel {
  final String id;
  final String fullName;
  final String email;
  final String role;
  final String department;
  final String blissId;
  final String country;
  final bool online;

  StaffAccountModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    required this.department,
    required this.blissId,
    required this.country,
    required this.online,
  });

  factory StaffAccountModel.fromJson(Map<String, dynamic> json) {
    return StaffAccountModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      fullName: json['fullName']?.toString() ?? '—',
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
      department: json['department']?.toString() ?? '',
      blissId: json['blissId']?.toString() ?? '',
      country: json['country']?.toString() ?? '',
      online: json['online'] == true,
    );
  }
}
