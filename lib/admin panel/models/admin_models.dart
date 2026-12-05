class AdminUser {
  const AdminUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    required this.department,
    required this.status,
    required this.modules,
  });

  final String id;
  final String fullName;
  final String email;
  final String role;
  final String department;
  final String status;
  final List<String> modules;
}

class AdminDashboardStats {
  const AdminDashboardStats({
    required this.totalCandidates,
    required this.verifiedCandidates,
    required this.activeEmployers,
    required this.activeStaff,
    required this.visaApplications,
    required this.flightBookings,
    required this.holidayBookings,
    required this.activeChats,
    required this.pendingInterviews,
    required this.successfulDeployments,
    required this.activeContracts,
    required this.revenueToday,
    required this.revenueMonth,
    required this.pendingPayments,
    required this.completedPayments,
    required this.pendingWithdrawals,
    required this.notifications,
  });

  final int totalCandidates;
  final int verifiedCandidates;
  final int activeEmployers;
  final int activeStaff;
  final int visaApplications;
  final int flightBookings;
  final int holidayBookings;
  final int activeChats;
  final int pendingInterviews;
  final int successfulDeployments;
  final int activeContracts;
  final double revenueToday;
  final double revenueMonth;
  final int pendingPayments;
  final int completedPayments;
  final int pendingWithdrawals;
  final int notifications;
}

class AdminModule {
  const AdminModule({
    required this.id,
    required this.title,
    required this.icon,
    required this.description,
    required this.requiredRole,
  });

  final String id;
  final String title;
  final String icon;
  final String description;
  final String requiredRole;
}

class AdminTimelineItem {
  const AdminTimelineItem({
    required this.title,
    required this.subtitle,
    required this.time,
    required this.tag,
  });

  final String title;
  final String subtitle;
  final String time;
  final String tag;
}

class AdminListItem {
  const AdminListItem({
    required this.title,
    required this.subtitle,
    required this.status,
    required this.meta,
    this.avatarUrl,
  });

  final String title;
  final String subtitle;
  final String status;
  final String meta;
  final String? avatarUrl;
}

class AdminPaymentItem {
  const AdminPaymentItem({
    required this.id,
    required this.userId,
    required this.amount,
    required this.method,
    required this.status,
    required this.transactionReference,
    this.candidateName,
    this.email,
    this.createdAt,
  });

  final String id;
  final String userId;
  final double amount;
  final String method;
  final String status;
  final String transactionReference;
  final String? candidateName;
  final String? email;
  final DateTime? createdAt;

  factory AdminPaymentItem.fromJson(Map<String, dynamic> json) {
    final metadata = json['metadata'] is Map
        ? Map<String, dynamic>.from(json['metadata'] as Map)
        : <String, dynamic>{};
    final rawAmount = json['amount'];
    final amount = rawAmount is num
        ? rawAmount.toDouble()
        : double.tryParse(rawAmount?.toString() ?? '') ?? 0.0;
    final createdAtRaw = json['createdAt'] ?? json['created_at'];
    DateTime? createdAt;
    if (createdAtRaw is DateTime) {
      createdAt = createdAtRaw;
    } else if (createdAtRaw != null) {
      createdAt = DateTime.tryParse(createdAtRaw.toString());
    }

    return AdminPaymentItem(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      userId: json['userId']?.toString() ?? json['user_id']?.toString() ?? '',
      amount: amount,
      method: json['method']?.toString() ??
          json['paymentMethod']?.toString() ??
          'unknown',
      status: json['status']?.toString() ?? 'pending',
      transactionReference: json['transactionId']?.toString() ??
          json['transaction_id']?.toString() ??
          json['transactionCode']?.toString() ??
          '',
      candidateName: metadata['name']?.toString(),
      email: metadata['email']?.toString(),
      createdAt: createdAt,
    );
  }
}
