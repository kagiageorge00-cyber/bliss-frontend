import 'package:bliss_mobile/config/app_config.dart';
import 'package:bliss_mobile/services/admin_service.dart';
import '../models/admin_models.dart';

class AdminPanelService {
  Future<AdminDashboardStats> loadDashboardStats(String role) async {
    try {
      final response = await AdminService().getDashboardSummary();
      if (response['success'] == true) {
        return AdminDashboardStats(
          totalCandidates: _readInt(response, 'totalCandidates', fallback: -1),
          verifiedCandidates:
              _readInt(response, 'verifiedCandidates', fallback: -1),
          activeEmployers: _readInt(response, 'activeEmployers', fallback: -1),
          activeStaff: _readInt(response, 'activeStaff', fallback: -1),
          visaApplications: _readInt(response, 'visaApplications', fallback: -1),
          flightBookings: _readInt(response, 'flightBookings', fallback: -1),
          holidayBookings: _readInt(response, 'holidayBookings', fallback: -1),
          activeChats: _readInt(response, 'activeChats', fallback: -1),
          pendingInterviews:
              _readInt(response, 'pendingInterviews', fallback: -1),
          successfulDeployments:
              _readInt(response, 'successfulDeployments', fallback: -1),
          activeContracts: _readInt(response, 'activeContracts', fallback: -1),
          revenueToday: _readDouble(response, 'revenueToday', fallback: -1.0),
          revenueMonth: _readDouble(response, 'revenueMonth', fallback: -1.0),
          pendingPayments: _readInt(response, 'pendingPayments', fallback: -1),
          completedPayments:
              _readInt(response, 'completedPayments', fallback: -1),
          pendingWithdrawals:
              _readInt(response, 'pendingWithdrawals', fallback: -1),
          notifications: _readInt(response, 'notifications', fallback: -1),
        );
      }
    } catch (_) {
      // Fall through to safe fallback.
    }

    return AdminDashboardStats(
      totalCandidates: -1,
      verifiedCandidates: -1,
      activeEmployers: -1,
      activeStaff: -1,
      visaApplications: -1,
      flightBookings: -1,
      holidayBookings: -1,
      activeChats: -1,
      pendingInterviews: -1,
      successfulDeployments: -1,
      activeContracts: -1,
      revenueToday: -1.0,
      revenueMonth: -1.0,
      pendingPayments: -1,
      completedPayments: -1,
      pendingWithdrawals: -1,
      notifications: -1,
    );
  }

  Future<List<AdminTimelineItem>> loadRecentActivity() async {
    try {
      final notifications = await AdminService().getAdminNotifications();
      if (notifications.isEmpty) return const [];
      return notifications.map((entry) {
        final payload = entry;
        return AdminTimelineItem(
          title: payload['title']?.toString() ??
              payload['message']?.toString() ??
              'Admin activity',
          subtitle: payload['description']?.toString() ?? '',
          time: payload['createdAt']?.toString() ?? '',
          tag: payload['category']?.toString() ??
              payload['type']?.toString() ??
              'Admin',
        );
      }).toList(growable: false);
    } catch (_) {
      return const [
        AdminTimelineItem(
          title: 'Activity unavailable',
          subtitle: 'Could not load admin notifications',
          time: '',
          tag: 'Unavailable',
        ),
      ];
    }
  }

  Future<List<AdminListItem>> loadCandidates() async {
    try {
      final rows = await AdminService().getAdminCandidates();
      return _mapRows(rows, 'candidate');
    } catch (_) {
      return const [];
    }
  }

  Future<List<AdminListItem>> loadEmployers() async {
    try {
      final rows = await AdminService().getAdminEmployers();
      return _mapRows(rows, 'employer');
    } catch (_) {
      return const [];
    }
  }

  Future<List<AdminListItem>> loadAgents() async {
    return const [];
  }

  Future<List<AdminListItem>> loadStaff() async {
    try {
      final rows = await AdminService().getStaffAccounts();
      return _mapRows(rows, 'staff');
    } catch (_) {
      return const [];
    }
  }

  Future<List<AdminListItem>> loadPayments() async {
    try {
      final rows = await AdminService().getPendingPayments();
      return rows.map((row) {
        final payload = row;
        return AdminListItem(
          title: payload['title']?.toString() ??
              payload['paymentId']?.toString() ??
              'Payment record',
          subtitle: payload['invoiceNumber']?.toString() ??
              payload['invoiceId']?.toString() ??
              'Payment record',
          status: payload['status']?.toString() ?? 'Unknown',
          meta: payload['amount']?.toString() ?? '',
        );
      }).toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  Future<List<AdminListItem>> loadAuditEntries() async {
    try {
      final rows = await AdminService().getAdminNotifications();
      return rows.take(8).map((row) {
        final payload = row;
        return AdminListItem(
          title: payload['title']?.toString() ??
              payload['message']?.toString() ??
              'Admin activity',
          subtitle: payload['description']?.toString() ?? '',
          status: payload['category']?.toString() ??
              payload['type']?.toString() ??
              'Audit',
          meta: payload['createdAt']?.toString() ?? '',
        );
      }).toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  List<AdminListItem> _mapRows(List<Map<String, dynamic>> rows, String mode) {
    return rows.map((row) {
      final title = switch (mode) {
        'employer' => row['companyName']?.toString() ??
            row['name']?.toString() ??
            'Unnamed employer',
        'staff' => row['fullName']?.toString() ??
            row['name']?.toString() ??
            'Unnamed staff account',
        _ =>
          row['fullName']?.toString() ?? row['name']?.toString() ?? 'Unnamed candidate',
      };

      final subtitle = switch (mode) {
        'employer' =>
          row['employerId']?.toString() ?? row['id']?.toString() ?? 'Employer',
        'staff' =>
          row['role']?.toString() ?? row['department']?.toString() ?? 'Staff',
        _ => row['uniqueCode']?.toString() ??
            row['candidateCode']?.toString() ??
            row['id']?.toString() ??
            'Candidate',
      };

      final meta = switch (mode) {
        'employer' => row['country']?.toString() ??
            row['location']?.toString() ??
            row['email']?.toString() ??
            '',
        'staff' => row['email']?.toString() ?? row['phone']?.toString() ?? '',
        _ => row['nationality']?.toString() ??
            row['country']?.toString() ??
            row['phone']?.toString() ??
            '',
      };

      return AdminListItem(
        title: title,
        subtitle: subtitle,
        status: row['status']?.toString() ??
            row['verificationStatus']?.toString() ??
            'Unknown',
        meta: meta,
      );
    }).toList(growable: false);
  }

  static int _readInt(Map<String, dynamic> response, String key,
      {int fallback = 0}) {
    final value = response[key] ??
        response[_legacyName(key)] ??
        response[_snakeName(key)];
    if (value is int) return value;
    if (value is num) return value.toInt();
    return fallback;
  }

  static double _readDouble(Map<String, dynamic> response, String key,
      {double fallback = 0.0}) {
    final value = response[key] ??
        response[_legacyName(key)] ??
        response[_snakeName(key)];
    if (value is num) return value.toDouble();
    return fallback;
  }

  static String _legacyName(String key) {
    return key.replaceAllMapped(
      RegExp(r'([a-z])([A-Z])'),
      (m) => '${m.group(1)}_${m.group(2)}',
    );
  }

  static String _snakeName(String key) {
    return key
        .replaceAllMapped(
          RegExp(r'([a-z])([A-Z])'),
          (m) => '${m.group(1)}_${m.group(2)}',
        )
        .toLowerCase();
  }

  Future<bool> confirmAdminCredentials(String username, String password) async {
    await Future.delayed(const Duration(milliseconds: 300));
    if (!AppConfig.hasBossDevCredentials) {
      return false;
    }
    return username == AppConfig.bossDevUsername &&
        password == AppConfig.bossDevPassword;
  }
}
