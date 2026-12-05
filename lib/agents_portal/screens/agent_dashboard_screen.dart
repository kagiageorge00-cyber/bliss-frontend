import 'package:flutter/material.dart';
import 'package:bliss_mobile/theme.dart';
import 'package:bliss_mobile/widgets/premium_dashboard_widgets.dart';

import '../models/agent_model.dart';
import '../services/agent_service.dart';
import 'agent_profile_screen.dart';

class AgentDashboardScreen extends StatefulWidget {
  const AgentDashboardScreen({super.key, required this.profile});

  final AgentProfile profile;

  @override
  State<AgentDashboardScreen> createState() => _AgentDashboardScreenState();
}

class _AgentDashboardScreenState extends State<AgentDashboardScreen> {
  final AgentService _service = AgentService();
  late AgentProfile _profile;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _profile = widget.profile;
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    final stored = await _service.loadStoredProfile();
    if (!mounted) return;
    if (stored != null) {
      setState(() {
        _profile = stored;
        _loading = false;
      });
      return;
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final wallet = _profile.wallet;
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Theme.of(context).colorScheme.surface,
        automaticallyImplyLeading: false,
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () {
            final navigator = Navigator.of(context);
            if (navigator.canPop()) {
              navigator.pop();
            } else {
              navigator.pushNamedAndRemoveUntil('/home', (route) => false);
            }
          },
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Agent Dashboard',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Manage your portfolio and earnings',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Premium Hero Section
                  PremiumHeroSection(
                    title: 'Welcome back, ${_profile.displayType}',
                    subtitle:
                        'Your commission wallet is KES ${wallet.availableBalance.toStringAsFixed(0)}. Track earnings, referrals, and manage your agent portfolio.',
                    accentColor: BrandColors.blue,
                  ),
                  const SizedBox(height: 28),

                  // Key Metrics Grid
                  PremiumDataGrid(
                    crossAxisCount: 2,
                    spacing: 14,
                    children: [
                      PremiumStatCard(
                        label: 'Total Referrals',
                        value: '0',
                        icon: Icons.people_alt_outlined,
                        iconColor: BrandColors.green,
                        backgroundColor: Theme.of(context).colorScheme.surface,
                      ),
                      PremiumStatCard(
                        label: 'Successful Deployments',
                        value: '0',
                        icon: Icons.check_circle_outline,
                        iconColor: BrandColors.blue,
                        backgroundColor: Theme.of(context).colorScheme.surface,
                      ),
                      PremiumStatCard(
                        label: 'Pending Deployments',
                        value: '0',
                        icon: Icons.hourglass_bottom_outlined,
                        iconColor: BrandColors.green,
                        backgroundColor: Theme.of(context).colorScheme.surface,
                      ),
                      PremiumStatCard(
                        label: 'Commission Wallet',
                        value:
                            'KES ${wallet.availableBalance.toStringAsFixed(0)}',
                        icon: Icons.wallet_outlined,
                        iconColor: BrandColors.blue,
                        backgroundColor: Theme.of(context).colorScheme.surface,
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // Agent Tools Section
                  PremiumSectionHeader(
                    title: 'Agent Tools',
                    subtitle:
                        'Complete agent management toolkit at your fingertips',
                    icon: Icons.settings,
                  ),
                  const SizedBox(height: 16),
                  PremiumDashboardCard(
                    backgroundColor: Theme.of(context).colorScheme.surface,
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'You are currently operating as a ${_profile.displayType.toLowerCase()} with wallet tracking, referrals, marketing assets, and notifications in one place.',
                          style: TextStyle(
                            fontSize: 14,
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                            height: 1.6,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            PremiumBadge(
                              label: _profile.agentType == 'candidate'
                                  ? 'Candidate Agent'
                                  : 'Employer Agent',
                              icon: Icons.verified_outlined,
                              backgroundColor:
                                  BrandColors.green.withOpacity(0.15),
                              textColor: BrandColors.green,
                            ),
                            PremiumBadge(
                              label: 'Wallet Active',
                              icon: Icons.wallet_outlined,
                              backgroundColor:
                                  BrandColors.blue.withOpacity(0.15),
                              textColor: BrandColors.blue,
                            ),
                            PremiumBadge(
                              label: 'Referrals',
                              icon: Icons.share_outlined,
                              backgroundColor:
                                  BrandColors.green.withOpacity(0.15),
                              textColor: BrandColors.green,
                            ),
                            PremiumBadge(
                              label: 'Marketing',
                              icon: Icons.campaign_outlined,
                              backgroundColor:
                                  BrandColors.blue.withOpacity(0.15),
                              textColor: BrandColors.blue,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Quick Profile Section
                  PremiumSectionHeader(
                    title: 'Quick Profile',
                    subtitle: 'Your agent information',
                    icon: Icons.person_outline,
                    onViewAll: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => AgentProfileScreen(profile: _profile),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  Column(
                    children: [
                      _buildInfoCard('Agent Code', _profile.agentCode),
                      const SizedBox(height: 12),
                      _buildInfoCard('Referral Code', _profile.referralCode),
                      const SizedBox(height: 12),
                      _buildInfoCard('Country', _profile.country),
                      const SizedBox(height: 12),
                      _buildInfoCard('Email', _profile.email),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // Edit Profile Button
                  SizedBox(
                    width: double.infinity,
                    child: PremiumActionButton(
                      label: 'Edit Full Profile',
                      icon: Icons.edit_outlined,
                      backgroundColor: BrandColors.blue,
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                AgentProfileScreen(profile: _profile),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }

  Widget _buildInfoCard(String label, String value) {
    return PremiumListItem(
      title: label,
      subtitle: value,
      backgroundColor: Theme.of(context).colorScheme.surface,
      trailing: GestureDetector(
        onTap: () {
          // Copy to clipboard
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Copied: $value')),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: BrandColors.green.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(
            Icons.copy_outlined,
            size: 18,
            color: BrandColors.green,
          ),
        ),
      ),
      showDivider: false,
    );
  }
}
