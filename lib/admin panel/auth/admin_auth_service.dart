import 'package:shared_preferences/shared_preferences.dart';
import '../models/admin_models.dart';
import '../../services/admin_service.dart';

class AdminAuthService {
  AdminAuthService._();

  static final AdminAuthService instance = AdminAuthService._();

  AdminUser? _currentUser;

  AdminUser? get currentUser => _currentUser;

  bool get isAuthenticated => _currentUser != null;

  String? get authToken => AdminService().token;

  Future<void> loadSession() async {
    await AdminService().initialize();
    final prefs = await SharedPreferences.getInstance();
    final username = prefs.getString('admin_panel_username');
    final role = prefs.getString('admin_panel_role');
    if (username != null && role != null) {
      _currentUser = AdminUser(
        id: username,
        fullName: username,
        email: username,
        role: role,
        department: _departmentForRole(role),
        status: 'Active',
        modules: _modulesForRole(role),
      );
    }
  }

  Future<bool> login({
    required String username,
    required String password,
    required String role,
  }) async {
    final normalizedUsername = username.trim().toLowerCase();
    final normalizedRole = role.trim();

    if (normalizedUsername.isEmpty || password.isEmpty) {
      return false;
    }

    final response = await AdminService().login(
      username: normalizedUsername,
      password: password,
      role: normalizedRole,
    );

    if (response['success'] != true || response['token'] == null) {
      return false;
    }

    final roleValue = normalizedRole.isEmpty
        ? (response['role'] as String? ?? 'Administrator')
        : normalizedRole;
    final user = AdminUser(
      id: normalizedUsername,
      fullName: response['fullName']?.toString().trim().isNotEmpty == true
          ? response['fullName'].toString().trim()
          : normalizedUsername,
      email: response['email']?.toString().trim().isNotEmpty == true
          ? response['email'].toString().trim()
          : normalizedUsername,
      role: roleValue,
      department: _departmentForRole(roleValue),
      status: 'Active',
      modules: _modulesForRole(roleValue),
    );

    _currentUser = user;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('admin_panel_username', normalizedUsername);
    await prefs.setString('admin_panel_role', roleValue);
    await prefs.setString('admin_panel_name', user.fullName);
    return true;
  }

  Future<void> logout() async {
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('admin_panel_username');
    await prefs.remove('admin_panel_role');
    await prefs.remove('admin_panel_name');
  }

  List<String> getRoleOptions() {
    return [
      'Super Administrator',
      'Administrator',
      'Operations Manager',
      'Recruitment Manager',
      'Employer Relations Manager',
      'Customer Care Manager',
      'Travel Manager',
      'Visa Manager',
      'Finance Manager',
      'Marketing Manager',
      'HR Manager',
      'IT Administrator',
      'Support Supervisor',
      'Auditor',
    ];
  }

  List<String> _modulesForRole(String role) {
    switch (role) {
      case 'Super Administrator':
      case 'Administrator':
        return [
          'Dashboard',
          'Candidates',
          'Employers',
          'Marketplace',
          'Recruitment',
          'Agents',
          'Staff',
          'Chat',
          'Travel',
          'Visa',
          'Support',
          'Finance',
          'Marketing',
          'Reports',
          'Security',
          'Audit',
          'Documents',
          'Settings',
        ];
      case 'Operations Manager':
        return [
          'Dashboard',
          'Recruitment',
          'Chat',
          'Travel',
          'Reports',
          'Audit',
        ];
      case 'Recruitment Manager':
        return ['Dashboard', 'Candidates', 'Recruitment', 'Reports'];
      case 'Employer Relations Manager':
        return ['Dashboard', 'Employers', 'Recruitment', 'Reports'];
      case 'Customer Care Manager':
        return ['Dashboard', 'Chat', 'Staff', 'Support', 'Reports'];
      case 'Travel Manager':
        return ['Dashboard', 'Travel', 'Visa', 'Reports'];
      case 'Visa Manager':
        return ['Dashboard', 'Travel', 'Visa', 'Reports'];
      case 'Finance Manager':
        return ['Dashboard', 'Finance', 'Reports', 'Audit'];
      case 'Marketing Manager':
        return ['Dashboard', 'Marketing', 'Reports'];
      case 'HR Manager':
        return ['Dashboard', 'Staff', 'Reports'];
      case 'IT Administrator':
        return ['Dashboard', 'Security', 'Audit', 'Settings'];
      case 'Support Supervisor':
        return ['Dashboard', 'Chat', 'Staff', 'Reports'];
      case 'Auditor':
        return ['Dashboard', 'Audit', 'Finance', 'Reports'];
      default:
        return ['Dashboard'];
    }
  }

  String _departmentForRole(String role) {
    switch (role) {
      case 'Super Administrator':
        return 'Executive Office';
      case 'Administrator':
        return 'Administration';
      case 'Operations Manager':
        return 'Operations';
      case 'Recruitment Manager':
        return 'Recruitment';
      case 'Employer Relations Manager':
        return 'Employer Relations';
      case 'Customer Care Manager':
        return 'Customer Care';
      case 'Travel Manager':
        return 'Travel Services';
      case 'Visa Manager':
        return 'Visa Processing';
      case 'Finance Manager':
        return 'Finance';
      case 'Marketing Manager':
        return 'Marketing';
      case 'HR Manager':
        return 'Human Resources';
      case 'IT Administrator':
        return 'Technology';
      case 'Support Supervisor':
        return 'Support';
      case 'Auditor':
        return 'Internal Audit';
      default:
        return 'Administration';
    }
  }
}
