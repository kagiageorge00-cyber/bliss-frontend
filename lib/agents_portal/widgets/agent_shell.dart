import 'package:flutter/material.dart';

import '../models/agent_model.dart';
import '../screens/agent_dashboard_screen.dart';
import '../screens/agent_referrals_screen.dart';
import '../screens/agent_wallet_screen.dart';
import '../screens/agent_marketing_screen.dart';
import '../screens/agent_notifications_screen.dart';
import '../screens/agent_leaderboard_screen.dart';
import '../screens/agent_analytics_screen.dart';
import '../screens/agent_tracking_screen.dart';
import '../screens/agent_withdrawals_screen.dart';
import '../screens/agent_profile_screen.dart';

class AgentShell extends StatefulWidget {
  const AgentShell({super.key, required this.profile});

  final AgentProfile profile;

  @override
  State<AgentShell> createState() => _AgentShellState();
}

class _AgentShellState extends State<AgentShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      AgentDashboardScreen(profile: widget.profile),
      AgentReferralsScreen(profile: widget.profile),
      AgentTrackingScreen(profile: widget.profile),
      AgentWalletScreen(profile: widget.profile),
      AgentWithdrawalsScreen(profile: widget.profile),
      AgentLeaderboardScreen(profile: widget.profile),
      AgentAnalyticsScreen(profile: widget.profile),
      AgentMarketingScreen(profile: widget.profile),
      AgentNotificationsScreen(profile: widget.profile),
      AgentProfileScreen(profile: widget.profile),
    ];

    return Scaffold(
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.dashboard_outlined), label: 'Dashboard'),
          NavigationDestination(
              icon: Icon(Icons.people_outline), label: 'Referrals'),
          NavigationDestination(
              icon: Icon(Icons.track_changes_outlined), label: 'Tracking'),
          NavigationDestination(
              icon: Icon(Icons.account_balance_wallet_outlined),
              label: 'Wallet'),
          NavigationDestination(
              icon: Icon(Icons.money_outlined), label: 'Payouts'),
          NavigationDestination(
              icon: Icon(Icons.emoji_events_outlined), label: 'Leaderboard'),
          NavigationDestination(
              icon: Icon(Icons.insights_outlined), label: 'Analytics'),
          NavigationDestination(
              icon: Icon(Icons.rocket_launch_outlined), label: 'Marketing'),
          NavigationDestination(
              icon: Icon(Icons.notifications_outlined), label: 'Alerts'),
          NavigationDestination(
              icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }
}
