import 'package:flutter/material.dart';
import 'package:bliss_mobile/staff_portal/screens/staff_application_review_screen.dart';
import 'package:bliss_mobile/staff_portal/screens/staff_dashboard_screen.dart';
import 'package:bliss_mobile/staff_portal/screens/staff_more_screen.dart';
import 'package:bliss_mobile/staff_portal/screens/staff_notifications_screen.dart';
import 'package:bliss_mobile/staff_portal/screens/staff_operations_screen.dart';
import 'package:bliss_mobile/staff_portal/screens/staff_support_screen.dart';

class StaffPortalShellScreen extends StatefulWidget {
  const StaffPortalShellScreen({super.key});

  @override
  State<StaffPortalShellScreen> createState() => _StaffPortalShellScreenState();
}

class _StaffPortalShellScreenState extends State<StaffPortalShellScreen> {
  int _selectedIndex = 0;

  final List<_PortalTab> _tabs = [
    _PortalTab(
        title: 'Inbox',
        icon: Icons.forum_outlined,
        screen: const StaffOperationsScreen()),
    _PortalTab(
        title: 'Dashboard',
        icon: Icons.dashboard_outlined,
        screen: const StaffDashboardScreen()),
    _PortalTab(
        title: 'Applications',
        icon: Icons.description_outlined,
        screen: const StaffApplicationReviewScreen()),
    _PortalTab(
        title: 'Support',
        icon: Icons.support_agent_outlined,
        screen: const StaffSupportScreen()),
    _PortalTab(
        title: 'More', icon: Icons.more_horiz, screen: const StaffMoreScreen()),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _selectedIndex == 0
          ? null
          : AppBar(
              title: Text(_tabs[_selectedIndex].title),
              actions: [
                IconButton(
                  tooltip: 'Notifications',
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const StaffNotificationsScreen(),
                    ),
                  ),
                  icon: const Icon(Icons.notifications_outlined),
                ),
              ],
            ),
      body: IndexedStack(
          index: _selectedIndex,
          children: _tabs.map((tab) => tab.screen).toList()),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (value) =>
            setState(() => _selectedIndex = value),
        destinations: _tabs
            .map((tab) =>
                NavigationDestination(icon: Icon(tab.icon), label: tab.title))
            .toList(),
      ),
    );
  }
}

class _PortalTab {
  final String title;
  final IconData icon;
  final Widget screen;

  const _PortalTab(
      {required this.title, required this.icon, required this.screen});
}
