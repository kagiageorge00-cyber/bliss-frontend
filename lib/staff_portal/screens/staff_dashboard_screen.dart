import 'package:flutter/material.dart';
import 'package:bliss_mobile/theme.dart';
import 'package:bliss_mobile/staff_portal/screens/staff_assignments_screen.dart';
import 'package:bliss_mobile/staff_portal/screens/staff_broadcast_screen.dart';
import 'package:bliss_mobile/staff_portal/screens/staff_operations_screen.dart';
import 'package:bliss_mobile/staff_portal/services/staff_api_service.dart';
import 'package:bliss_mobile/widgets/premium_dashboard_widgets.dart';

class StaffDashboardScreen extends StatefulWidget {
  const StaffDashboardScreen({super.key});

  @override
  State<StaffDashboardScreen> createState() => _StaffDashboardScreenState();
}

class _StaffDashboardScreenState extends State<StaffDashboardScreen> {
  bool _loadingMedicalBookings = true;
  String? _medicalBookingsError;
  List<Map<String, dynamic>> _medicalBookings = [];

  @override
  void initState() {
    super.initState();
    _loadMedicalBookings();
  }

  Future<void> _loadMedicalBookings() async {
    setState(() {
      _loadingMedicalBookings = true;
      _medicalBookingsError = null;
    });

    try {
      final result = await StaffApiService.fetchPendingMedicalBookings();
      if (!mounted) return;
      setState(() {
        _medicalBookings = result;
      });
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _medicalBookingsError = err.toString();
      });
    } finally {
      if (!mounted) return;
      setState(() {
        _loadingMedicalBookings = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Theme.of(context).colorScheme.surface,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bliss Connect Staff Portal',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Real-time team operations & insights',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      body: FutureBuilder<StaffDashboardResponse>(
        future: StaffApiService.fetchDashboard(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData) {
            return Center(
              child: PremiumDashboardCard(
                child: Text('Unable to load staff dashboard'),
              ),
            );
          }

          final dashboard = snapshot.data!;
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Premium Hero Section
                PremiumHeroSection(
                  title: 'Bliss Connect Staff Dashboard',
                  subtitle:
                      'Live team performance, key operations, and alerts in one place.',
                  accentColor: BrandColors.green,
                ),
                const SizedBox(height: 28),

                // Key Metrics
                PremiumDataGrid(
                  crossAxisCount: 2,
                  spacing: 14,
                  children: [
                    PremiumStatCard(
                      label: 'Online Users',
                      value: dashboard.data.totalOnlineUsers?.toString() ?? '—',
                      icon: Icons.people_alt_outlined,
                      iconColor: BrandColors.green,
                      backgroundColor: Theme.of(context).colorScheme.surface,
                    ),
                    PremiumStatCard(
                      label: 'Active Chats',
                      value: dashboard.data.activeChats?.toString() ?? '—',
                      icon: Icons.chat_bubble_outline,
                      iconColor: BrandColors.blue,
                      backgroundColor: Theme.of(context).colorScheme.surface,
                    ),
                    PremiumStatCard(
                      label: 'Pending Interviews',
                      value:
                          dashboard.data.pendingInterviews?.toString() ?? '—',
                      icon: Icons.video_camera_back_outlined,
                      iconColor: BrandColors.green,
                      backgroundColor: Theme.of(context).colorScheme.surface,
                    ),
                    PremiumStatCard(
                      label: 'Visa Applications',
                      value:
                          dashboard.data.pendingVisaApplications?.toString() ??
                              '—',
                      icon: Icons.document_scanner_outlined,
                      iconColor: BrandColors.blue,
                      backgroundColor: Theme.of(context).colorScheme.surface,
                    ),
                    PremiumStatCard(
                      label: 'Pending Payments',
                      value: dashboard.data.pendingPayments?.toString() ?? '—',
                      icon: Icons.payment_outlined,
                      iconColor: BrandColors.green,
                      backgroundColor: Theme.of(context).colorScheme.surface,
                    ),
                    PremiumStatCard(
                      label: 'Pending Contracts',
                      value: dashboard.data.pendingContracts?.toString() ?? '—',
                      icon: Icons.description_outlined,
                      iconColor: BrandColors.blue,
                      backgroundColor: Theme.of(context).colorScheme.surface,
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // Operations Summary Section
                PremiumSectionHeader(
                  title: 'Operations Summary',
                  subtitle: 'Key figures for today',
                  icon: Icons.trending_up,
                ),
                const SizedBox(height: 16),
                GridView.count(
                  crossAxisCount: 3,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 1.2,
                  children: [
                    _buildOpsSummaryCard(
                      'Revenue',
                      '₦${dashboard.data.revenueSummary?.toStringAsFixed(0) ?? '—'}',
                      Icons.monetization_on,
                      BrandColors.green,
                    ),
                    _buildOpsSummaryCard(
                      'Registrations',
                      dashboard.data.todaysRegistrations?.toString() ?? '—',
                      Icons.person_add,
                      BrandColors.blue,
                    ),
                    _buildOpsSummaryCard(
                      'Deployments',
                      dashboard.data.pendingDeployments?.toString() ?? '—',
                      Icons.cloud_upload,
                      BrandColors.green,
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                PremiumSectionHeader(
                  title: 'Medical Booking Reviews',
                  subtitle: 'Pending candidate medical submissions',
                  icon: Icons.medical_services_outlined,
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_loadingMedicalBookings)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (_medicalBookingsError != null)
                        Text(
                          'Unable to load medical bookings: $_medicalBookingsError',
                          style: TextStyle(color: theme.colorScheme.error),
                        )
                      else if (_medicalBookings.isEmpty)
                        const Text('No pending medical bookings to review.')
                      else
                        ..._medicalBookings.map((booking) {
                          final name =
                              booking['fullName']?.toString() ?? 'Candidate';
                          final location =
                              booking['location']?.toString() ?? 'N/A';
                          final phone =
                              booking['phoneNumber']?.toString() ?? 'N/A';
                          final ref =
                              booking['mpesaReference']?.toString() ?? 'N/A';
                          final type =
                              booking['medicalType']?.toString() ?? 'N/A';
                          final amount = booking['amount'];

                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Theme.of(context)
                                  .colorScheme
                                  .surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: theme.colorScheme.outlineVariant,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text('Phone: $phone'),
                                Text('Location: $location'),
                                Text('Type: ${type.replaceAll('_', ' ')}'),
                                Text('M-PESA ref: $ref'),
                                if (amount != null)
                                  Text(
                                      'Amount: KSh ${double.tryParse(amount.toString())?.toStringAsFixed(0) ?? amount}'),
                              ],
                            ),
                          );
                        }),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                // Quick Actions
                PremiumSectionHeader(
                  title: 'Quick Actions',
                  subtitle: 'Common staff operations',
                  icon: Icons.flash_on,
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _buildActionButton(
                      'Bliss Chat',
                      Icons.chat_bubble_outline,
                      BrandColors.green,
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const StaffOperationsScreen(),
                        ),
                      ),
                    ),
                    _buildActionButton(
                      'Assignments',
                      Icons.task_alt_outlined,
                      BrandColors.blue,
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const StaffAssignmentsScreen(),
                        ),
                      ),
                    ),
                    _buildActionButton(
                      'Broadcast',
                      Icons.campaign_outlined,
                      BrandColors.blue,
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const StaffBroadcastScreen(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // Team Announcements
                PremiumSectionHeader(
                  title: 'Team Announcements',
                  subtitle: 'Latest updates from management',
                  icon: Icons.announcement,
                ),
                const SizedBox(height: 16),
                if (dashboard.data.announcements.isEmpty)
                  PremiumDashboardCard(
                    backgroundColor: Theme.of(context).colorScheme.surface,
                    padding: const EdgeInsets.all(20),
                    child: Center(
                      child: Text(
                        'No announcements at the moment. Stay focused on your next goal.',
                        style: TextStyle(
                          fontSize: 14,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  )
                else
                  Column(
                    children: dashboard.data.announcements.map((item) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: PremiumListItem(
                          title: item,
                          backgroundColor:
                              Theme.of(context).colorScheme.surface,
                          leading: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: BrandColors.green.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.campaign_outlined,
                              color: BrandColors.green,
                              size: 20,
                            ),
                          ),
                          showDivider: false,
                        ),
                      );
                    }).toList(),
                  ),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildOpsSummaryCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return PremiumDashboardCard(
      backgroundColor: Theme.of(context).colorScheme.surface,
      padding: const EdgeInsets.all(12),
      borderRadius: 14,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    String label,
    IconData icon,
    Color color,
    VoidCallback onPressed,
  ) {
    return ActionChip(
      avatar: Icon(icon, color: color, size: 18),
      label: Text(label),
      onPressed: onPressed,
      backgroundColor: color.withOpacity(0.15),
      labelStyle: TextStyle(
        color: Theme.of(context).colorScheme.onSurface,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
