import 'package:flutter/material.dart';
import 'package:bliss_mobile/theme.dart';
import 'package:bliss_mobile/staff_portal/screens/staff_agent_management_screen.dart';
import 'package:bliss_mobile/staff_portal/screens/staff_bookings_screen.dart';
import 'package:bliss_mobile/staff_portal/screens/staff_campaign_screen.dart';
import 'package:bliss_mobile/staff_portal/screens/staff_candidate_completion_screen.dart';
import 'package:bliss_mobile/staff_portal/screens/staff_employer_management_screen.dart';
import 'package:bliss_mobile/staff_portal/screens/staff_performance_screen.dart';
import 'package:bliss_mobile/staff_portal/screens/staff_marketplace_screen.dart';
import 'package:bliss_mobile/staff_portal/screens/staff_notifications_screen.dart';

class StaffMoreScreen extends StatelessWidget {
  const StaffMoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'More staff operations',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Access employer onboarding, agent management, bookings, campaigns, and performance tools.',
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView(
                  children: [
                    _MoreTile(
                      icon: Icons.public_outlined,
                      title: 'Marketplace',
                      description: 'Manage jobs and marketplace listings.',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const StaffMarketplaceScreen(),
                        ),
                      ),
                    ),
                    _MoreTile(
                      icon: Icons.notifications_active_outlined,
                      title: 'Notifications',
                      description: 'Review recent staff inbox alerts.',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const StaffNotificationsScreen(),
                        ),
                      ),
                    ),
                    _MoreTile(
                      icon: Icons.business_center_outlined,
                      title: 'Employer onboarding',
                      description: 'Register employers and manage approvals.',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const StaffEmployerManagementScreen(),
                        ),
                      ),
                    ),
                    _MoreTile(
                      icon: Icons.support_agent_outlined,
                      title: 'Agent management',
                      description:
                          'Create agents, assign roles, and track commissions.',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const StaffAgentManagementScreen(),
                        ),
                      ),
                    ),
                    _MoreTile(
                      icon: Icons.calendar_month_outlined,
                      title: 'Booking management',
                      description:
                          'Review appointments and update booking status.',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const StaffBookingsScreen(),
                        ),
                      ),
                    ),
                    _MoreTile(
                      icon: Icons.campaign_outlined,
                      title: 'Campaign messaging',
                      description:
                          'Send promotions and announcements to contacted users.',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const StaffCampaignScreen(),
                        ),
                      ),
                    ),
                    _MoreTile(
                      icon: Icons.fact_check_outlined,
                      title: 'Candidate completion',
                      description:
                          'Finish candidate profiles and missing data.',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              const StaffCandidateCompletionScreen(),
                        ),
                      ),
                    ),
                    _MoreTile(
                      icon: Icons.insights_outlined,
                      title: 'Performance insights',
                      description:
                          'Review staff metrics and performance trends.',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const StaffPerformanceScreen(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MoreTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  const _MoreTile({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, size: 28, color: BrandColors.green),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(description),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
