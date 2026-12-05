import 'package:flutter/material.dart';
import 'package:bliss_mobile/candidate_portal/screens/dashboard_screen.dart';
import 'package:bliss_mobile/candidate_portal/screens/application_screen.dart';
import 'package:bliss_mobile/candidate_portal/screens/documents_screen.dart';
import 'package:bliss_mobile/candidate_portal/screens/interview_screen.dart';
import 'package:bliss_mobile/candidate_portal/screens/messages_screen.dart';
import 'package:bliss_mobile/candidate_portal/screens/notifications_screen.dart';
import 'package:bliss_mobile/candidate_portal/screens/login_screen.dart';
import 'package:bliss_mobile/candidate_portal/auth/candidate_auth_service.dart';
import 'package:bliss_mobile/candidate_portal/screens/settings_screen.dart';
import 'package:bliss_mobile/candidate_portal/screens/progress_tracker_screen.dart';

class CandidatePortalShell extends StatefulWidget {
  const CandidatePortalShell({super.key});

  @override
  State<CandidatePortalShell> createState() => _CandidatePortalShellState();
}

class _CandidatePortalShellState extends State<CandidatePortalShell> {
  int _index = 0;
  static const _mainNavigationIndexes = [0, 1, 2, 5];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!CandidateAuthService.instance.isAuthenticated) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      }
    });
  }

  final List<Widget> _screens = const [
    DashboardScreen(),
    ApplicationScreen(),
    InterviewScreen(),
    DocumentsScreen(),
    NotificationsScreen(),
    MessagesScreen(),
    ProgressTrackerScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final visibleIndex = _mainNavigationIndexes.indexOf(_index);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Candidate Portal'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout),
            onPressed: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
          ),
        ],
      ),
      body: _screens[_index],
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          border: Border(
            top: BorderSide(color: theme.colorScheme.outlineVariant),
          ),
        ),
        child: NavigationBar(
          selectedIndex:
              visibleIndex < 0 ? _mainNavigationIndexes.length : visibleIndex,
          onDestinationSelected: (value) {
            if (value == _mainNavigationIndexes.length) {
              _showMoreMenu(context);
            } else {
              setState(() => _index = _mainNavigationIndexes[value]);
            }
          },
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard_rounded),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Icon(Icons.work_outline_rounded),
              selectedIcon: Icon(Icons.work_rounded),
              label: 'Applications',
            ),
            NavigationDestination(
              icon: Icon(Icons.video_camera_back_outlined),
              selectedIcon: Icon(Icons.video_camera_back_rounded),
              label: 'Interviews',
            ),
            NavigationDestination(
              icon: Icon(Icons.chat_bubble_outline_rounded),
              selectedIcon: Icon(Icons.chat_bubble_rounded),
              label: 'Messages',
            ),
            NavigationDestination(
              icon: Icon(Icons.grid_view_rounded),
              selectedIcon: Icon(Icons.grid_view_rounded),
              label: 'More',
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showMoreMenu(BuildContext context) async {
    const destinations = [
      (index: 3, label: 'Documents', icon: Icons.folder_copy_outlined),
      (index: 4, label: 'Notifications', icon: Icons.notifications_outlined),
      (index: 6, label: 'Progress', icon: Icons.timeline_rounded),
      (index: 7, label: 'Settings', icon: Icons.settings_outlined),
    ];

    final selectedIndex = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'More',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 16),
              ...destinations.map(
                (destination) => ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                  leading: CircleAvatar(
                    backgroundColor:
                        Theme.of(context).colorScheme.primaryContainer,
                    foregroundColor: Theme.of(context).colorScheme.primary,
                    child: Icon(destination.icon),
                  ),
                  title: Text(destination.label),
                  trailing:
                      const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                  onTap: () => Navigator.pop(context, destination.index),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (selectedIndex != null && mounted) {
      setState(() => _index = selectedIndex);
    }
  }
}
