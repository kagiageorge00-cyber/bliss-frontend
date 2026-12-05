import 'package:flutter/material.dart';
import 'package:bliss_mobile/candidate_portal/auth/candidate_auth_service.dart';
import 'package:bliss_mobile/candidate_portal/models/candidate_model.dart';
import 'package:bliss_mobile/candidate_portal/screens/application_screen.dart';
import 'package:bliss_mobile/candidate_portal/screens/documents_screen.dart';
import 'package:bliss_mobile/candidate_portal/screens/interview_screen.dart';
import 'package:bliss_mobile/candidate_portal/screens/messages_screen.dart';
import 'package:bliss_mobile/candidate_portal/screens/notifications_screen.dart';
import 'package:bliss_mobile/candidate_portal/services/api_service.dart';
import 'package:bliss_mobile/theme.dart';
import 'package:bliss_mobile/widgets/premium_dashboard_widgets.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  CandidateProfile? _profile;
  List<NotificationItem> _notifications = [];
  List<ApplicationRecord> _applications = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final profile = await ApiService.getProfile();
    final notifications = await ApiService.getNotifications();
    List<ApplicationRecord> applications = [];
    try {
      applications = await ApiService.getApplications(
        candidateCode: CandidateAuthService.instance.currentCandidateId,
      );
    } catch (_) {
      // Keep the dashboard usable if the applications endpoint is temporarily
      // unavailable; the Applications screen still shows its own load error.
    }
    if (!mounted) return;
    setState(() {
      _profile = profile;
      _notifications = notifications;
      _applications = applications;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isCompact = screenWidth < 380;
    final isWide = screenWidth >= 760;

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1080),
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: isCompact ? 16 : 24,
                      vertical: 22,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        PremiumHeroSection(
                          title:
                              'Welcome back, ${_profile?.fullName.split(' ').first ?? 'Candidate'}',
                          subtitle:
                              'Your Bliss journey continues. Check your applications, interviews, and next opportunities.',
                          accentColor: BrandColors.green,
                          trailing: SizedBox(
                            width: isCompact ? 68 : (isWide ? 112 : 88),
                            height: isCompact ? 76 : (isWide ? 124 : 98),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: (_profile?.avatarUrl ?? '').isNotEmpty
                                  ? Image.network(
                                      _profile!.avatarUrl,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) =>
                                          _profileAvatarFallback(),
                                    )
                                  : _profileAvatarFallback(),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        PremiumDataGrid(
                          crossAxisCount: isWide ? 4 : 2,
                          spacing: 12,
                          childAspectRatio:
                              isWide ? 1.25 : (isCompact ? 0.82 : 0.9),
                          children: [
                            PremiumStatCard(
                              label: 'Applications',
                              value: '${_applications.length}',
                              icon: Icons.work_outline_rounded,
                              iconColor: BrandColors.green,
                            ),
                            PremiumStatCard(
                              label: 'Profile status',
                              value: _profile?.status ?? 'In progress',
                              icon: Icons.verified_user_outlined,
                              iconColor: BrandColors.blue,
                            ),
                            PremiumStatCard(
                              label: 'Recent updates',
                              value: '${_notifications.length}',
                              icon: Icons.notifications_none_rounded,
                              iconColor: BrandColors.green,
                            ),
                            PremiumStatCard(
                              label: 'Unread updates',
                              value:
                                  '${_notifications.where((item) => item.unread).length}',
                              icon: Icons.mark_email_unread_outlined,
                              iconColor: BrandColors.blue,
                            ),
                          ],
                        ),
                        const SizedBox(height: 28),
                        PremiumSectionHeader(
                          title: 'Recent updates',
                          subtitle: 'Stay informed about your applications',
                          icon: Icons.notifications_active_outlined,
                          onViewAll: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const NotificationsScreen(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                        if (_notifications.isEmpty)
                          PremiumDashboardCard(
                            padding: const EdgeInsets.all(20),
                            child: Center(
                              child: Text(
                                'No updates yet. Check back soon!',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          )
                        else
                          Column(
                            children:
                                _notifications.take(3).map((notification) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: PremiumListItem(
                                  title: notification.title,
                                  subtitle: notification.body,
                                  leading: Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: notification.unread
                                          ? BrandColors.green.withOpacity(0.12)
                                          : BrandColors.blue.withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Icon(
                                      notification.unread
                                          ? Icons.notifications_active_outlined
                                          : Icons.notifications_none_rounded,
                                      color: notification.unread
                                          ? BrandColors.green
                                          : BrandColors.blue,
                                      size: 21,
                                    ),
                                  ),
                                  trailing: Text(
                                    notification.createdAt,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            const NotificationsScreen(),
                                      ),
                                    );
                                  },
                                  showDivider: false,
                                ),
                              );
                            }).toList(),
                          ),
                        const SizedBox(height: 28),
                        PremiumSectionHeader(
                          title: 'Quick actions',
                          subtitle: 'Access your key features instantly',
                          icon: Icons.bolt_rounded,
                        ),
                        const SizedBox(height: 16),
                        GridView.count(
                          crossAxisCount: isWide ? 4 : 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: isCompact ? 0.92 : 1.08,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          children: [
                            _buildQuickActionCard(
                              context,
                              'Applications',
                              Icons.work_outline_rounded,
                              BrandColors.green,
                              () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const ApplicationScreen(),
                                ),
                              ),
                            ),
                            _buildQuickActionCard(
                              context,
                              'Interviews',
                              Icons.video_camera_back_outlined,
                              BrandColors.blue,
                              () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const InterviewScreen(),
                                ),
                              ),
                            ),
                            _buildQuickActionCard(
                              context,
                              'Documents',
                              Icons.folder_open_outlined,
                              BrandColors.green,
                              () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const DocumentsScreen(),
                                ),
                              ),
                            ),
                            _buildQuickActionCard(
                              context,
                              'Messages',
                              Icons.chat_bubble_outline_rounded,
                              BrandColors.blue,
                              () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const MessagesScreen(),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }

  Widget _profileAvatarFallback() {
    return Container(
      color: Colors.white.withOpacity(0.2),
      child: const Center(
        child:
            Icon(Icons.person_outline_rounded, size: 38, color: Colors.white),
      ),
    );
  }

  Widget _buildQuickActionCard(
    BuildContext context,
    String label,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return PremiumFeatureCard(
      title: label,
      description: 'Access now',
      icon: icon,
      iconColor: color,
      backgroundColor: color.withOpacity(0.035),
      onTap: onTap,
    );
  }
}
