import 'package:flutter/material.dart';
import '../auth/admin_auth_service.dart';
import '../models/admin_models.dart';
import '../../services/admin_service.dart';
import '../services/admin_panel_service.dart';
import '../widgets/admin_panel_widgets.dart';
import 'admin_agents_screen.dart';
import 'admin_audit_screen.dart';
import 'admin_candidates_screen.dart';
import 'admin_chat_screen.dart';
import 'admin_documents_screen.dart';
import 'admin_employers_screen.dart';
import 'admin_finance_screen.dart';
import 'admin_marketplace_screen.dart';
import 'admin_marketing_screen.dart';
import 'admin_analytics_screen.dart';
import 'admin_recruitment_screen.dart';
import 'admin_reports_screen.dart';
import 'admin_security_screen.dart';
import 'admin_settings_screen.dart';
import 'admin_staff_screen.dart';
import 'admin_support_screen.dart';
import 'admin_travel_screen.dart';
import 'admin_visa_screen.dart';

class AdminDashboardShell extends StatefulWidget {
  const AdminDashboardShell({super.key});

  @override
  State<AdminDashboardShell> createState() => _AdminDashboardShellState();
}

class _AdminDashboardShellState extends State<AdminDashboardShell> {
  int _selectedIndex = 0;
  late final List<_AdminNavItem> _navItems;
  late final List<Widget> _navViews;
  late final AdminPanelService _service;

  AdminDashboardStats? _stats;
  List<AdminTimelineItem>? _timeline;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _service = AdminPanelService();
    final modules = AdminAuthService.instance.currentUser?.modules ?? [];
    _navItems = _buildNavItemsForRole(modules);
    _navViews = _navItems.map((item) => _screenForModule(item.title)).toList();
    _load();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _load() async {
    await AdminService().initialize();
    final role =
        AdminAuthService.instance.currentUser?.role ?? 'Super Administrator';
    _timeline = await _service.loadRecentActivity();

    try {
      final summaryResponse = await AdminService().getDashboardSummary();
      if (summaryResponse['success'] == true) {
        _stats = _buildStatsFromResponse(summaryResponse);
      } else {
        _stats = await _service.loadDashboardStats(role);
      }
    } catch (_) {
      _stats = await _service.loadDashboardStats(role);
    }

    if (!mounted) return;
    setState(() {
      _timeline = _timeline;
      _loading = false;
    });
  }

  AdminDashboardStats _buildStatsFromResponse(Map<String, dynamic> response) {
    return AdminDashboardStats(
      totalCandidates: response['totalCandidates'] as int? ??
          response['candidates'] as int? ??
          response['total_candidates'] as int? ??
          -1,
      verifiedCandidates: response['verifiedCandidates'] as int? ??
          response['verified_candidates'] as int? ??
          response['verified'] as int? ??
          -1,
      activeEmployers: response['activeEmployers'] as int? ??
          response['employers'] as int? ??
          response['active_employers'] as int? ??
          -1,
      activeStaff: response['activeStaff'] as int? ??
          response['staff'] as int? ??
          response['active_staff'] as int? ??
          -1,
      visaApplications: response['visaApplications'] as int? ??
          response['visa_applications'] as int? ??
          -1,
      flightBookings: response['flightBookings'] as int? ??
          response['flight_bookings'] as int? ??
          response['flightsBooked'] as int? ??
          -1,
      holidayBookings: response['holidayBookings'] as int? ??
          response['holiday_bookings'] as int? ??
          -1,
      activeChats: response['activeChats'] as int? ??
          response['active_chats'] as int? ??
          response['liveChats'] as int? ??
          -1,
      pendingInterviews: response['pendingInterviews'] as int? ??
          response['pending_interviews'] as int? ??
          -1,
      successfulDeployments: response['successfulDeployments'] as int? ??
          response['successful_deployments'] as int? ??
          response['deployments'] as int? ??
          -1,
      activeContracts: response['activeContracts'] as int? ??
          response['active_contracts'] as int? ??
          -1,
      revenueToday: (response['revenueToday'] as num?)?.toDouble() ??
          (response['revenue_today'] as num?)?.toDouble() ??
          -1.0,
      revenueMonth: (response['revenueMonth'] as num?)?.toDouble() ??
          (response['revenue_month'] as num?)?.toDouble() ??
          -1.0,
      pendingPayments: response['pendingPayments'] as int? ??
          response['pending_payments'] as int? ??
          -1,
      completedPayments: response['completedPayments'] as int? ??
          response['completed_payments'] as int? ??
          response['approvedPayments'] as int? ??
          -1,
      pendingWithdrawals: response['pendingWithdrawals'] as int? ??
          response['pending_withdrawals'] as int? ??
          -1,
      notifications:
          response['notifications'] as int? ?? response['alerts'] as int? ?? -1,
    );
  }

  String _metricValue(int value) => value < 0 ? '—' : value.toString();

  String _moneyValue(double value) =>
      value < 0 ? '—' : 'KSh ${value.toStringAsFixed(0)}';

  @override
  Widget build(BuildContext context) {
    final user = AdminAuthService.instance.currentUser;
    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          Navigator.of(context)
              .pushNamedAndRemoveUntil('/home', (route) => false);
        }
      },
      child: Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back to Home',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context)
              .pushNamedAndRemoveUntil('/home', (route) => false),
        ),
        title: Text(user?.role ?? 'Enterprise Admin'),
        actions: [
          Builder(
            builder: (context) => IconButton(
              tooltip: 'Open admin menu',
              icon: const Icon(Icons.menu),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          ),
          IconButton(onPressed: _showSearch, icon: const Icon(Icons.search)),
          IconButton(
              onPressed: _logout, icon: const Icon(Icons.logout_outlined)),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration:
                  BoxDecoration(color: Theme.of(context).colorScheme.primary),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(user?.fullName ?? 'Admin',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text(user?.department ?? 'Administration',
                      style: const TextStyle(color: Colors.white70)),
                  const SizedBox(height: 8),
                  Text(user?.email ?? '',
                      style: const TextStyle(color: Colors.white70)),
                ],
              ),
            ),
            ..._navItems.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              return ListTile(
                leading: Icon(item.icon),
                title: Text(item.title),
                selected: _selectedIndex == index,
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _selectedIndex = index);
                },
              );
            }),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : IndexedStack(
              index: _selectedIndex,
              children: _navItems.asMap().entries.map((entry) {
                final index = entry.key;
                final item = entry.value;
                return item.title == 'Dashboard'
                    ? _buildDashboardView()
                    : _navViews[index];
              }).toList(),
            ),
      ),
    );
  }

  Widget _buildDashboardView() {
    final stats = _stats;
    if (stats == null) return const SizedBox();
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Admin Dashboard',
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(
              'Counts appear only where live records are connected; unavailable metrics are shown as dashes.',
              style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 2.3,
            children: [
              AdminMetricCard(
                  title: 'Total candidates',
                  value: _metricValue(stats.totalCandidates),
                  icon: Icons.people_alt_outlined),
              AdminMetricCard(
                  title: 'Verified candidates',
                  value: _metricValue(stats.verifiedCandidates),
                  icon: Icons.verified_user_outlined),
              AdminMetricCard(
                  title: 'Active employers',
                  value: _metricValue(stats.activeEmployers),
                  icon: Icons.business_outlined),
              AdminMetricCard(
                  title: 'Active staff',
                  value: _metricValue(stats.activeStaff),
                  icon: Icons.badge_outlined),
              AdminMetricCard(
                  title: 'Visa applications',
                  value: _metricValue(stats.visaApplications),
                  icon: Icons.flight_outlined),
              AdminMetricCard(
                  title: 'Flight bookings',
                  value: _metricValue(stats.flightBookings),
                  icon: Icons.airplane_ticket_outlined),
              AdminMetricCard(
                  title: 'Holiday bookings',
                  value: _metricValue(stats.holidayBookings),
                  icon: Icons.beach_access_outlined),
              AdminMetricCard(
                  title: 'Active chats',
                  value: _metricValue(stats.activeChats),
                  icon: Icons.chat_bubble_outline),
            ],
          ),
          const SizedBox(height: 16),
          AdminSectionCard(title: 'At-a-glance enterprise metrics', children: [
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _miniChip(
                    'Pending interviews', _metricValue(stats.pendingInterviews)),
                _miniChip('Successful deployments',
                    _metricValue(stats.successfulDeployments)),
                _miniChip('Active contracts', _metricValue(stats.activeContracts)),
                _miniChip('Revenue today', _moneyValue(stats.revenueToday)),
                _miniChip('Revenue month', _moneyValue(stats.revenueMonth)),
                _miniChip('Pending payments', _metricValue(stats.pendingPayments)),
                _miniChip(
                    'Completed payments', _metricValue(stats.completedPayments)),
                _miniChip(
                    'Withdrawals pending', _metricValue(stats.pendingWithdrawals)),
              ],
            ),
          ]),
          const SizedBox(height: 16),
          AdminSectionCard(title: 'Recent activity', children: [
            if (_timeline == null || _timeline!.isEmpty)
              const AdminEmptyState(
                  title: 'No activity yet',
                  subtitle: 'Live events will appear here as they happen.')
            else
              ..._timeline!.map((item) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(item.title,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text('${item.subtitle} • ${item.time}'),
                    trailing: AdminStatusPill(
                        label: item.tag,
                        color: Theme.of(context).colorScheme.primary),
                  )),
          ]),
        ],
      ),
    );
  }

  Widget _miniChip(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withAlpha(26),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text('$label: $value',
          style: const TextStyle(fontWeight: FontWeight.w600)),
    );
  }

  List<_AdminNavItem> _buildNavItemsForRole(List<String> modules) {
    final orderedItems = [
      _AdminNavItem('Dashboard', Icons.dashboard_outlined),
      _AdminNavItem('Candidates', Icons.people_alt_outlined),
      _AdminNavItem('Employers', Icons.business_outlined),
      _AdminNavItem('Marketplace', Icons.storefront_outlined),
      _AdminNavItem('Recruitment', Icons.work_outline),
      _AdminNavItem('Agents', Icons.support_agent_outlined),
      _AdminNavItem('Staff', Icons.badge_outlined),
      _AdminNavItem('Chat', Icons.chat_bubble_outline),
      _AdminNavItem('Travel', Icons.flight_takeoff_outlined),
      _AdminNavItem('Visa', Icons.picture_as_pdf_outlined),
      _AdminNavItem('Support', Icons.support_agent_outlined),
      _AdminNavItem('Finance', Icons.account_balance_wallet_outlined),
      _AdminNavItem('Security', Icons.security_outlined),
      _AdminNavItem('Reports', Icons.bar_chart_outlined),
      _AdminNavItem('Analytics', Icons.insights_outlined),
      _AdminNavItem('Documents', Icons.description_outlined),
      _AdminNavItem('Marketing', Icons.campaign_outlined),
      _AdminNavItem('Audit', Icons.gavel_outlined),
      _AdminNavItem('Settings', Icons.tune_outlined),
    ];

    if (modules.isEmpty) {
      return orderedItems;
    }

    return orderedItems.where((item) => modules.contains(item.title)).toList();
  }

  Widget _screenForModule(String title) {
    switch (title) {
      case 'Dashboard':
        return _buildDashboardView();
      case 'Candidates':
        return const AdminCandidatesScreen();
      case 'Employers':
        return const AdminEmployersScreen();
      case 'Marketplace':
        return const AdminMarketplaceScreen();
      case 'Recruitment':
        return const AdminRecruitmentScreen();
      case 'Agents':
        return const AdminAgentsScreen();
      case 'Staff':
        return const AdminStaffScreen();
      case 'Chat':
        return const AdminChatScreen();
      case 'Finance':
        return const AdminFinanceScreen();
      case 'Security':
        return const AdminSecurityScreen();
      case 'Reports':
        return const AdminReportsScreen();
      case 'Analytics':
        return const AdminAnalyticsScreen();
      case 'Documents':
        return const AdminDocumentsScreen();
      case 'Marketing':
        return const AdminMarketingScreen();
      case 'Audit':
        return const AdminAuditScreen();
      case 'Support':
        return const AdminSupportScreen();
      case 'Travel':
        return const AdminTravelScreen();
      case 'Visa':
        return const AdminVisaScreen();
      case 'Settings':
        return const AdminSettingsScreen();
      default:
        return const SizedBox();
    }
  }

  void _showSearch() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Global search unavailable'),
        content: const Text(
          'Global search is not connected to the admin data services yet.',
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close')),
        ],
      ),
    );
  }

  Future<void> _logout() async {
    await AdminAuthService.instance.logout();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(
        context, '/admin/login', (route) => false);
  }
}

class _AdminNavItem {
  const _AdminNavItem(this.title, this.icon);

  final String title;
  final IconData icon;
}
