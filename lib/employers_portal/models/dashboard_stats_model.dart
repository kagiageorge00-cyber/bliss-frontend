class DashboardStatsModel {
  final int activeInterviews;
  final int candidatesBooked;
  final int contractsPending;
  final int visasProcessing;
  final int totalDeployments;
  final int completedContracts;
  final int unreadNotifications;
  final int pendingPayments;
  final double totalPaymentsProcessed;
  final DateTime lastUpdated;

  DashboardStatsModel({
    required this.activeInterviews,
    required this.candidatesBooked,
    required this.contractsPending,
    required this.visasProcessing,
    required this.totalDeployments,
    required this.completedContracts,
    required this.unreadNotifications,
    required this.pendingPayments,
    required this.totalPaymentsProcessed,
    required this.lastUpdated,
  });

  Map<String, dynamic> toJson() => {
        'activeInterviews': activeInterviews,
        'candidatesBooked': candidatesBooked,
        'contractsPending': contractsPending,
        'visasProcessing': visasProcessing,
        'totalDeployments': totalDeployments,
        'completedContracts': completedContracts,
        'unreadNotifications': unreadNotifications,
        'pendingPayments': pendingPayments,
        'totalPaymentsProcessed': totalPaymentsProcessed,
        'lastUpdated': lastUpdated.toIso8601String(),
      };

  factory DashboardStatsModel.fromJson(Map<String, dynamic> json) =>
      DashboardStatsModel(
        activeInterviews: json['activeInterviews'] ?? 0,
        candidatesBooked: json['candidatesBooked'] ?? 0,
        contractsPending: json['contractsPending'] ?? 0,
        visasProcessing: json['visasProcessing'] ?? 0,
        totalDeployments: json['totalDeployments'] ?? 0,
        completedContracts: json['completedContracts'] ?? 0,
        unreadNotifications: json['unreadNotifications'] ?? 0,
        pendingPayments: json['pendingPayments'] ?? 0,
        totalPaymentsProcessed:
            (json['totalPaymentsProcessed'] as num?)?.toDouble() ?? 0.0,
        lastUpdated: json['lastUpdated'] != null
            ? DateTime.parse(json['lastUpdated'] as String)
            : DateTime.now(),
      );

  @override
  String toString() =>
      'DashboardStatsModel(interviews: $activeInterviews, booked: $candidatesBooked)';
}
