class AgentProfile {
  const AgentProfile({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.country,
    required this.agentType,
    required this.agentCode,
    required this.referralCode,
    required this.status,
    required this.wallet,
    required this.createdAt,
    this.lastLoginAt,
    this.temporaryPassword,
    this.state = '',
    this.city = '',
    this.address = '',
    this.nationalId = '',
    this.profilePhoto = '',
    this.paymentMethod = 'bank_transfer',
  });

  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String country;
  final String agentType;
  final String agentCode;
  final String referralCode;
  final String status;
  final AgentWallet wallet;
  final DateTime createdAt;
  final DateTime? lastLoginAt;
  final String? temporaryPassword;
  final String state;
  final String city;
  final String address;
  final String nationalId;
  final String profilePhoto;
  final String paymentMethod;

  String get displayType => agentType == 'candidate'
      ? 'Candidate Recruitment Agent'
      : 'Employer Acquisition Agent';

  factory AgentProfile.fromJson(Map<String, dynamic> json) {
    return AgentProfile(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      fullName: json['fullName']?.toString() ?? 'Agent',
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      country: json['country']?.toString() ?? 'Unknown',
      agentType: json['agentType']?.toString() ?? 'candidate',
      agentCode: json['agentCode']?.toString() ?? '',
      referralCode: json['referralCode']?.toString() ?? '',
      status: json['status']?.toString() ?? 'active',
      wallet: AgentWallet.fromJson(
        json['wallet'] is Map<String, dynamic>
            ? json['wallet'] as Map<String, dynamic>
            : <String, dynamic>{},
      ),
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      lastLoginAt: json['lastLoginAt'] != null
          ? DateTime.tryParse(json['lastLoginAt'].toString())
          : null,
      temporaryPassword: json['temporaryPassword']?.toString(),
      state: json['state']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      nationalId: json['nationalId']?.toString() ?? '',
      profilePhoto: json['profilePhoto']?.toString() ?? '',
      paymentMethod: json['paymentMethod']?.toString() ?? 'bank_transfer',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'country': country,
      'agentType': agentType,
      'agentCode': agentCode,
      'referralCode': referralCode,
      'status': status,
      'wallet': wallet.toJson(),
      'createdAt': createdAt.toIso8601String(),
      if (lastLoginAt != null) 'lastLoginAt': lastLoginAt!.toIso8601String(),
      if (temporaryPassword != null) 'temporaryPassword': temporaryPassword,
      'state': state,
      'city': city,
      'address': address,
      'nationalId': nationalId,
      'profilePhoto': profilePhoto,
      'paymentMethod': paymentMethod,
    };
  }
}

class AgentWallet {
  const AgentWallet({
    this.availableBalance = 0,
    this.pendingBalance = 0,
    this.lifetimeEarnings = 0,
    this.withdrawnAmount = 0,
    this.pendingWithdrawals = 0,
    this.completedWithdrawals = 0,
  });

  final double availableBalance;
  final double pendingBalance;
  final double lifetimeEarnings;
  final double withdrawnAmount;
  final double pendingWithdrawals;
  final double completedWithdrawals;

  factory AgentWallet.fromJson(Map<String, dynamic> json) {
    return AgentWallet(
      availableBalance: _toDouble(json['availableBalance']),
      pendingBalance: _toDouble(json['pendingBalance']),
      lifetimeEarnings: _toDouble(json['lifetimeEarnings']),
      withdrawnAmount: _toDouble(json['withdrawnAmount']),
      pendingWithdrawals: _toDouble(json['pendingWithdrawals']),
      completedWithdrawals: _toDouble(json['completedWithdrawals']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'availableBalance': availableBalance,
      'pendingBalance': pendingBalance,
      'lifetimeEarnings': lifetimeEarnings,
      'withdrawnAmount': withdrawnAmount,
      'pendingWithdrawals': pendingWithdrawals,
      'completedWithdrawals': completedWithdrawals,
    };
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }
}

class AgentReferral {
  const AgentReferral({
    required this.id,
    required this.name,
    required this.type,
    required this.status,
    required this.createdAt,
    this.referralCode = '',
    this.referredByAgentName = '',
    this.referredByAgentId = '',
    this.email = '',
    this.phone = '',
  });

  final String id;
  final String name;
  final String type;
  final String status;
  final String createdAt;
  final String referralCode;
  final String referredByAgentName;
  final String referredByAgentId;
  final String email;
  final String phone;

  factory AgentReferral.fromJson(Map<String, dynamic> json) {
    return AgentReferral(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Referral',
      type: json['type']?.toString() ?? 'candidate',
      status: json['status']?.toString() ?? 'Pending',
      createdAt: json['createdAt']?.toString() ?? 'Recent',
      referralCode: json['referralCode']?.toString() ?? '',
      referredByAgentName: json['referredByAgentName']?.toString() ??
          json['referredBy']?.toString() ??
          '',
      referredByAgentId: json['referredByAgentId']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'status': status,
      'createdAt': createdAt,
      'referralCode': referralCode,
      'referredByAgentName': referredByAgentName,
      'referredByAgentId': referredByAgentId,
      'email': email,
      'phone': phone,
    };
  }
}

class AgentCommission {
  const AgentCommission({
    required this.id,
    required this.title,
    required this.amount,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String title;
  final double amount;
  final String status;
  final String createdAt;

  factory AgentCommission.fromJson(Map<String, dynamic> json) {
    return AgentCommission(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      title: json['title']?.toString() ?? 'Commission',
      amount: AgentWallet._toDouble(json['amount']),
      status: json['status']?.toString() ?? 'Pending',
      createdAt: json['createdAt']?.toString() ?? 'Recent',
    );
  }
}

class AgentNotificationItem {
  const AgentNotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String message;
  final String createdAt;

  factory AgentNotificationItem.fromJson(Map<String, dynamic> json) {
    return AgentNotificationItem(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      title: json['title']?.toString() ?? 'Notification',
      message: json['message']?.toString() ?? '',
      createdAt: json['createdAt']?.toString() ?? 'Just now',
    );
  }
}

class LeaderboardEntry {
  const LeaderboardEntry({
    required this.rank,
    required this.name,
    required this.country,
    required this.earnings,
    required this.deployments,
  });

  final int rank;
  final String name;
  final String country;
  final double earnings;
  final int deployments;

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) {
    return LeaderboardEntry(
      rank: int.tryParse(json['rank']?.toString() ?? '0') ?? 0,
      name: json['name']?.toString() ?? 'Agent',
      country: json['country']?.toString() ?? 'Unknown',
      earnings: AgentWallet._toDouble(json['earnings']),
      deployments: int.tryParse(json['deployments']?.toString() ?? '0') ?? 0,
    );
  }
}
