class NotificationModel {
  final String id;
  final String employerId;
  final String type; // interview_request, payment_received, contract_sent, etc.
  final String title;
  final String message;
  final String? category;
  final String? priority;
  final String? actionUrl;
  final String? relatedEntityId; // ID of candidate, contract, etc.
  final String? relatedEntityType; // candidate, interview, contract, etc.
  final String source;
  final bool isRead;
  final DateTime createdAt;
  final DateTime? readAt;

  NotificationModel({
    required this.id,
    required this.employerId,
    required this.type,
    required this.title,
    required this.message,
    this.category,
    this.priority,
    this.actionUrl,
    this.relatedEntityId,
    this.relatedEntityType,
    this.source = 'notification',
    required this.isRead,
    required this.createdAt,
    this.readAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'employerId': employerId,
        'type': type,
        'title': title,
        'message': message,
        'category': category,
        'priority': priority,
        'actionUrl': actionUrl,
        'relatedEntityId': relatedEntityId,
        'relatedEntityType': relatedEntityType,
        'source': source,
        'isRead': isRead,
        'createdAt': createdAt.toIso8601String(),
        'readAt': readAt?.toIso8601String(),
      };

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : const <String, dynamic>{};
    final status = json['status']?.toString().toLowerCase();
    return NotificationModel(
        id: (json['notificationId'] ?? json['id'] ?? json['_id'] ?? '')
            .toString(),
        employerId: (json['employerId'] ?? json['userId'] ?? '').toString(),
        type: (json['notificationType'] ??
                json['type'] ??
                json['category'] ??
                '')
            .toString(),
        title: (json['title'] ?? '').toString(),
        message: (json['message'] ?? '').toString(),
        category: json['category']?.toString(),
        priority: json['priority']?.toString(),
        actionUrl: (json['actionUrl'] ?? data['actionUrl'])?.toString(),
        relatedEntityId: (json['relatedEntityId'] ??
                json['entityId'] ??
                data['entityId'])
            ?.toString(),
        relatedEntityType:
            (json['relatedEntityType'] ??
                    json['entityType'] ??
                    data['entityType'])
                ?.toString(),
        source: (json['source'] ?? 'notification').toString(),
        isRead: json['isRead'] == true || status == 'read',
        createdAt: json['createdAt'] != null
            ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
            : DateTime.now(),
        readAt: json['readAt'] != null
            ? DateTime.tryParse(json['readAt'].toString())
            : null,
      );
  }

  NotificationModel copyWith({
    String? id,
    String? employerId,
    String? type,
    String? title,
    String? message,
    String? category,
    String? priority,
    String? actionUrl,
    String? relatedEntityId,
    String? relatedEntityType,
    String? source,
    bool? isRead,
    DateTime? createdAt,
    DateTime? readAt,
  }) =>
      NotificationModel(
        id: id ?? this.id,
        employerId: employerId ?? this.employerId,
        type: type ?? this.type,
        title: title ?? this.title,
        message: message ?? this.message,
        category: category ?? this.category,
        priority: priority ?? this.priority,
        actionUrl: actionUrl ?? this.actionUrl,
        relatedEntityId: relatedEntityId ?? this.relatedEntityId,
        relatedEntityType: relatedEntityType ?? this.relatedEntityType,
        source: source ?? this.source,
        isRead: isRead ?? this.isRead,
        createdAt: createdAt ?? this.createdAt,
        readAt: readAt ?? this.readAt,
      );

  String get notificationIcon {
    switch (type) {
      case 'interview_request':
        return '📅';
      case 'interview_accepted':
        return '✅';
      case 'interview_failed':
        return '❌';
      case 'interview_passed':
        return '🎉';
      case 'deployment_payment':
        return '💳';
      case 'contract_sent':
        return '📄';
      case 'contract_signed':
        return '✍️';
      case 'visa_uploaded':
        return '📋';
      case 'visa_approved':
        return '🎫';
      case 'ticket_uploaded':
        return '🎫';
      case 'travel_reminder':
        return '✈️';
      case 'arrival_confirmation':
        return '👍';
      case 'contract_activated':
        return '🚀';
      default:
        return '📢';
    }
  }

  @override
  String toString() => 'NotificationModel(id: $id, type: $type)';
}
