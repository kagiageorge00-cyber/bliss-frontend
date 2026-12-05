import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:bliss_mobile/support/video_call_screen.dart';

import '../../branding/bliss_brand.dart';
import '../../theme_notifier.dart';
import '../models/candidate_model.dart';
import '../models/dashboard_stats_model.dart';
import '../models/interview_model.dart';
import '../services/auth_service.dart';
import '../services/candidate_service.dart';
import '../services/dashboard_service.dart';
import '../services/deployment_resume_service.dart';
import '../services/interview_service.dart';
import 'candidate_marketplace_screen.dart';
import 'candidate_profile_screen.dart';
import 'contract_management_screen.dart';
import 'employer_chat_screen.dart';
import 'employer_kyc_screen.dart';
import 'employer_post_global_job_screen.dart';
import 'employer_login_screen.dart';
import 'interview_management_screen.dart';
import 'notifications_screen.dart';
import 'support_center_screen.dart';
import 'unified_deployment_screen.dart';

class SimplifiedEmployerDashboardScreen extends StatefulWidget {
  final String employerId;
  final String employerName;
  final String companyName;

  const SimplifiedEmployerDashboardScreen({
    super.key,
    this.employerId = '',
    this.employerName = '',
    this.companyName = '',
  });

  @override
  State<SimplifiedEmployerDashboardScreen> createState() =>
      _SimplifiedEmployerDashboardScreenState();
}

class _SimplifiedEmployerDashboardScreenState
    extends State<SimplifiedEmployerDashboardScreen> {
  final DashboardService _dashboardService = DashboardService();
  final CandidateService _candidateService = CandidateService();
  final InterviewService _interviewService = InterviewService();
  final AuthService _authService = AuthService();
  final DeploymentResumeService _deploymentResumeService =
      DeploymentResumeService();

  DashboardStatsModel? _stats;
  DeploymentProgress? _deploymentProgress;
  List<CandidateModel> _candidates = [];
  List<InterviewModel> _interviews = [];
  final Set<String> _startingInterviewIds = {};
  bool _loading = true;
  String? _error;
  String? _interviewError;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    setState(() {
      _loading = true;
      _error = null;
      _interviewError = null;
    });

    try {
      await _authService.initializeAuth();
      final employerId = widget.employerId.trim().isNotEmpty
          ? widget.employerId.trim()
          : (_authService.currentEmployer?.employerCode ?? '');
      final interviewsFuture = _interviewService.getInterviews();
      await Future.wait<void>([
        _dashboardService.fetchDashboardStats(),
        _candidateService.fetchCandidates(limit: 4, refresh: true),
      ]);
      final interviewResult = await interviewsFuture;
      final deploymentProgress =
          await _deploymentResumeService.load(employerId);
      if (!mounted) return;
      setState(() {
        _stats = _dashboardService.stats;
        _deploymentProgress = deploymentProgress;
        _candidates = _candidateService.candidates.take(4).toList();
        if (interviewResult['success'] == true) {
          _interviews =
              (interviewResult['interviews'] as List).cast<InterviewModel>();
          _interviewError = null;
        } else {
          _interviewError = interviewResult['error']?.toString() ??
              'Unable to load scheduled interviews.';
        }
        _loading = false;
        _error = _dashboardService.lastError;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'We could not refresh your dashboard. Please try again.';
      });
    }
  }

  @override
  void dispose() {
    _dashboardService.dispose();
    _authService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final employer = _authService.currentEmployer;
    final registeredName = [
      employer?.fullName ?? '',
      employer?.contactPerson ?? '',
      widget.employerName,
    ].firstWhere(
      (name) => name.trim().isNotEmpty,
      orElse: () => '',
    );
    final employerGreetingName =
        registeredName.trim().split(RegExp(r'\s+')).first;
    final greeting = employerGreetingName.isEmpty
        ? 'Good day'
        : 'Good day, $employerGreetingName';
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      drawer: _buildDrawer(context),
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: Builder(
          builder: (context) => IconButton(
            tooltip: 'Open navigation',
            icon: const Icon(Icons.menu_rounded),
            color: Theme.of(context).colorScheme.onSurface,
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        titleSpacing: 4,
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [BlissBrand.primaryGreen, BlissBrand.secondaryBlue],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(BlissBrand.radiusMD),
              ),
              child: const Icon(
                Icons.hub_rounded,
                color: BlissBrand.whiteColor,
                size: 21,
              ),
            ),
            const SizedBox(width: BlissBrand.spacingSM),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'BLISS CONNECT',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontWeight: BlissBrand.fontWeightExtraBold,
                        letterSpacing: 1.1,
                      ),
                ),
                Text(
                  'Employer workspace',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip:
                isDarkMode ? 'Switch to light mode' : 'Switch to dark mode',
            icon: Icon(
              isDarkMode ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
            onPressed: () => context.read<ThemeNotifier>().toggleTheme(),
          ),
          IconButton(
            tooltip: 'Notifications',
            icon: const Icon(Icons.notifications_none_rounded),
            color: Theme.of(context).colorScheme.primary,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) =>
                    NotificationsScreen(employerId: widget.employerId),
              ),
            ),
          ),
          const SizedBox(width: BlissBrand.spacingSM),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadDashboard,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            BlissBrand.spacingLG,
            BlissBrand.spacingLG,
            BlissBrand.spacingLG,
            BlissBrand.spacingXXL,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1240),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(greeting),
                  const SizedBox(height: BlissBrand.spacingLG),
                  _buildKycStatus(),
                  const SizedBox(height: BlissBrand.spacingXL),
                  if (_deploymentProgress != null) ...[
                    _buildDeploymentResumeBanner(),
                    const SizedBox(height: BlissBrand.spacingXL),
                  ],
                  if (_error != null) _buildErrorBanner(),
                  if (_error != null)
                    const SizedBox(height: BlissBrand.spacingLG),
                  _buildSectionHeader(
                    'Hiring overview',
                    'A clear view of your hiring activity',
                  ),
                  const SizedBox(height: BlissBrand.spacingMD),
                  _buildMetrics(),
                  const SizedBox(height: BlissBrand.spacingXL),
                  _buildScheduledInterviewsSection(),
                  const SizedBox(height: BlissBrand.spacingXL),
                  _buildSectionHeader(
                    'Next actions',
                    'Keep your hiring process moving',
                  ),
                  const SizedBox(height: BlissBrand.spacingMD),
                  _buildActionList(),
                  const SizedBox(height: BlissBrand.spacingXL),
                  _buildOperationsSection(),
                  const SizedBox(height: BlissBrand.spacingXL),
                  _buildCandidatesSection(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDeploymentResumeBanner() {
    final progress = _deploymentProgress!;
    final steps = [
      'Schedule interview',
      'Conduct interview',
      'Review contract details',
      'Process payment',
      'Generate contract',
      'Awaiting staff travel-document processing',
    ];
    final stepIndex = progress.currentStep.clamp(0, steps.length - 1).toInt();
    final candidateName = progress.candidateName.trim().isEmpty
        ? 'your candidate'
        : progress.candidateName.trim();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(BlissBrand.spacingLG),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(BlissBrand.radiusLG),
        border: Border.all(
          color: BlissBrand.primaryGreen.withValues(alpha: 0.35),
        ),
        boxShadow: const [BlissBrand.subtleShadow],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.notifications_active_outlined,
                color: BlissBrand.primaryGreenDark,
              ),
              const SizedBox(width: BlissBrand.spacingSM),
              Expanded(
                child: Text(
                  'Continue your deployment',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: BlissBrand.fontWeightBold,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: BlissBrand.spacingSM),
          Text(
            'Your deployment for $candidateName is saved at '
            '${steps[stepIndex]}. Continue without starting over.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: BlissBrand.spacingMD),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _resumeDeployment,
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Continue deployment'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _resumeDeployment() async {
    final progress = _deploymentProgress;
    if (progress == null) return;

    final result = await Navigator.of(context).push<Map<String, dynamic>>(
      MaterialPageRoute(
        builder: (_) => UnifiedDeploymentScreen(
          employerId: progress.employerId,
          candidateId: progress.candidateId,
          candidateName: progress.candidateName,
          jobPosition: progress.jobPosition,
          jobLocation: progress.jobLocation,
          salary: progress.salary,
          country: progress.country,
          companyName: progress.companyName,
          isInternational: progress.isInternational,
          initialDeploymentId: progress.deploymentId,
          initialStep: progress.currentStep,
        ),
      ),
    );
    if (!mounted) return;
    if (result?['resumeNotificationSent'] == false) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result?['resumeNotificationError']?.toString() ??
                'Deployment saved, but the WhatsApp reminder could not be sent.',
          ),
        ),
      );
    }
    await _loadDashboard();
  }

  Widget _buildHeader(String greeting) {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            BlissBrand.secondaryBlueDark,
            BlissBrand.secondaryBlue,
            BlissBrand.primaryGreenDark,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(BlissBrand.radiusXL),
        boxShadow: const [BlissBrand.premiumShadow],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -56,
            top: -72,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: BlissBrand.whiteColor.withValues(alpha: 0.1),
                  width: 30,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(BlissBrand.spacingXL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: BlissBrand.spacingMD,
                    vertical: BlissBrand.spacingSM,
                  ),
                  decoration: BoxDecoration(
                    color: BlissBrand.whiteColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(40),
                    border: Border.all(
                      color: BlissBrand.whiteColor.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.auto_awesome_rounded,
                        size: 15,
                        color: BlissBrand.accentGold,
                      ),
                      const SizedBox(width: BlissBrand.spacingSM),
                      Text(
                        'YOUR BLISS EMPLOYER DASHBOARD',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: BlissBrand.whiteColor,
                              fontWeight: BlissBrand.fontWeightBold,
                              letterSpacing: 1,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: BlissBrand.spacingLG),
                Text(
                  greeting,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: BlissBrand.whiteColor,
                        fontWeight: BlissBrand.fontWeightExtraBold,
                        letterSpacing: -0.5,
                      ),
                ),
                const SizedBox(height: BlissBrand.spacingSM),
                Text(
                  'Your next great hire starts here.',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: BlissBrand.whiteColor.withValues(alpha: 0.88),
                        height: 1.4,
                      ),
                ),
                const SizedBox(height: BlissBrand.spacingXL),
                Wrap(
                  spacing: BlissBrand.spacingMD,
                  runSpacing: BlissBrand.spacingSM,
                  children: [
                    FilledButton.icon(
                      onPressed: _openMarketplace,
                      style: FilledButton.styleFrom(
                        backgroundColor: BlissBrand.whiteColor,
                        foregroundColor: BlissBrand.secondaryBlueDark,
                        padding: const EdgeInsets.symmetric(
                          horizontal: BlissBrand.spacingLG,
                          vertical: BlissBrand.spacingMD,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(BlissBrand.radiusMD),
                        ),
                      ),
                      icon: const Icon(Icons.people_alt_outlined),
                      label: const Text('Explore candidates'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const EmployerPostGlobalJobScreen(),
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: BlissBrand.whiteColor,
                        side: BorderSide(
                          color: BlissBrand.whiteColor.withValues(alpha: 0.55),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: BlissBrand.spacingLG,
                          vertical: BlissBrand.spacingMD,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(BlissBrand.radiusMD),
                        ),
                      ),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Post a job'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetrics() {
    if (_loading) {
      return const SizedBox(
        height: 108,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final stats = _stats;
    final statsAvailable = stats != null;
    final metrics = [
      (
        'Active interviews',
        statsAvailable ? '${stats.activeInterviews}' : '--',
        Icons.video_call_outlined
      ),
      (
        'Booked candidates',
        statsAvailable ? '${stats.candidatesBooked}' : '--',
        Icons.person_search_outlined
      ),
      (
        'Contracts pending',
        statsAvailable ? '${stats.contractsPending}' : '--',
        Icons.description_outlined
      ),
      (
        'Total deployments',
        statsAvailable ? '${stats.totalDeployments}' : '--',
        Icons.rocket_launch_outlined
      ),
      (
        'Completed contracts',
        statsAvailable ? '${stats.completedContracts}' : '--',
        Icons.task_alt_outlined
      ),
      (
        'Pending payments',
        statsAvailable ? '${stats.pendingPayments}' : '--',
        Icons.payments_outlined
      ),
      (
        'Unread notifications',
        statsAvailable ? '${stats.unreadNotifications}' : '--',
        Icons.notifications_active_outlined
      ),
      (
        'Payments processed',
        statsAvailable ? stats.totalPaymentsProcessed.toStringAsFixed(2) : '--',
        Icons.account_balance_wallet_outlined
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 1100
            ? 5
            : constraints.maxWidth >= 720
                ? 3
                : 2;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: metrics.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: BlissBrand.spacingMD,
            mainAxisSpacing: BlissBrand.spacingMD,
            mainAxisExtent: 124,
          ),
          itemBuilder: (context, index) {
            final metric = metrics[index];
            return _buildMetricCard(metric.$1, metric.$2, metric.$3, index);
          },
        );
      },
    );
  }

  Widget _buildMetricCard(
    String label,
    String value,
    IconData icon,
    int index,
  ) {
    final accent =
        index.isEven ? BlissBrand.primaryGreen : BlissBrand.secondaryBlue;
    return Container(
      padding: const EdgeInsets.all(BlissBrand.spacingLG),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(BlissBrand.radiusLG),
        border: Border.all(color: accent.withValues(alpha: 0.12)),
        boxShadow: const [BlissBrand.subtleShadow],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(BlissBrand.radiusSM),
                ),
                child: Icon(icon, size: 19, color: accent),
              ),
              Flexible(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontWeight: BlissBrand.fontWeightExtraBold,
                      ),
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontWeight: BlissBrand.fontWeightMedium,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduledInterviewsSection() {
    final activeInterviews = _interviews.where((interview) {
      return !const {'declined', 'completed', 'passed', 'failed'}
          .contains(interview.status.toLowerCase());
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _buildSectionHeader(
                'Scheduled interviews',
                'Start interviews you have already booked',
              ),
            ),
            TextButton(
              onPressed: () => _openScreen(const InterviewManagementScreen()),
              child: const Text('View all'),
            ),
          ],
        ),
        const SizedBox(height: BlissBrand.spacingMD),
        if (_loading)
          const Center(child: CircularProgressIndicator())
        else if (_interviewError != null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(BlissBrand.spacingMD),
            decoration: BoxDecoration(
              color: BlissBrand.warningColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(BlissBrand.radiusMD),
            ),
            child: Row(
              children: [
                Expanded(child: Text(_interviewError!)),
                TextButton(
                  onPressed: _loadDashboard,
                  child: const Text('Retry'),
                ),
              ],
            ),
          )
        else if (activeInterviews.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(BlissBrand.spacingLG),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(BlissBrand.radiusLG),
              boxShadow: const [BlissBrand.subtleShadow],
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: BlissBrand.secondaryBlue.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(BlissBrand.radiusMD),
                  ),
                  child: const Icon(
                    Icons.event_available_outlined,
                    color: BlissBrand.secondaryBlue,
                  ),
                ),
                const SizedBox(width: BlissBrand.spacingMD),
                const Expanded(
                  child: Text(
                    'No scheduled interviews yet. Interviews you book will appear here.',
                  ),
                ),
              ],
            ),
          )
        else
          ...activeInterviews.take(5).map(_buildScheduledInterviewCard),
      ],
    );
  }

  Widget _buildScheduledInterviewCard(InterviewModel interview) {
    final isStarting = _startingInterviewIds.contains(interview.id);
    final scheduledDate =
        interview.interviewDate.toLocal().toString().split(' ')[0];
    final candidateName = interview.candidateName?.trim();

    return Container(
      margin: const EdgeInsets.only(bottom: BlissBrand.spacingSM),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(BlissBrand.radiusLG),
        boxShadow: const [BlissBrand.subtleShadow],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: BlissBrand.spacingLG,
          vertical: BlissBrand.spacingSM,
        ),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: BlissBrand.primaryGreen.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(BlissBrand.radiusMD),
          ),
          child: const Icon(
            Icons.video_call_outlined,
            color: BlissBrand.primaryGreenDark,
          ),
        ),
        title: Text(
          candidateName != null && candidateName.isNotEmpty
              ? candidateName
              : interview.candidateId.isEmpty
                  ? 'Interview'
                  : 'Candidate ${interview.candidateId}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          '$scheduledDate ${interview.interviewTime} · ${interview.interviewType.replaceAll('_', ' ')} · ${interview.status}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: FilledButton.tonalIcon(
          onPressed:
              isStarting ? null : () => _startScheduledInterview(interview),
          icon: isStarting
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.play_arrow),
          label: Text(isStarting ? 'Starting' : 'Start'),
        ),
        isThreeLine: true,
      ),
    );
  }

  Future<void> _startScheduledInterview(InterviewModel interview) async {
    if (interview.id.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This interview is missing its ID.')),
      );
      return;
    }

    setState(() => _startingInterviewIds.add(interview.id));
    try {
      final result = await _interviewService.startInterview(interview.id);
      if (!mounted) return;
      if (result['success'] != true) {
        throw Exception(
          result['error']?.toString() ?? 'Unable to start this interview.',
        );
      }

      final startedInterview = result['interview'] as InterviewModel;
      setState(() {
        _interviews = _interviews
            .map((item) => item.id == startedInterview.id
                ? startedInterview.copyWith(
                    status: 'In Progress',
                    candidateName: item.candidateName,
                  )
                : item)
            .toList();
      });

      if (startedInterview.channelName?.isNotEmpty == true) {
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => VideoCallScreen(
              channelName: startedInterview.channelName!,
              token: startedInterview.agoraToken ?? '',
              appId: startedInterview.rtcAppId,
              videoEnabled:
                  isVideoInterviewType(startedInterview.interviewType),
            ),
          ),
        );
      } else if (startedInterview.meetingLink?.isNotEmpty == true) {
        final uri = Uri.tryParse(startedInterview.meetingLink!);
        if (uri == null || !await canLaunchUrl(uri)) {
          throw Exception('Unable to open the interview link.');
        }
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Interview started. Open the candidate chat to conduct it.',
            ),
          ),
        );
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _startingInterviewIds.remove(interview.id));
      }
    }
  }

  Widget _buildActionList() {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(BlissBrand.radiusLG),
        boxShadow: const [BlissBrand.subtleShadow],
      ),
      child: Column(
        children: [
          _buildActionTile(
            icon: Icons.people_alt_outlined,
            title: 'Browse candidates',
            subtitle: 'Review profiles and shortlist suitable talent',
            onTap: _openMarketplace,
          ),
          const Divider(height: 1),
          _buildActionTile(
            icon: Icons.chat_bubble_outline,
            title: 'Candidate chats',
            subtitle: 'Continue conversations with deployed candidates',
            onTap: _openChats,
          ),
          const Divider(height: 1),
          _buildActionTile(
            icon: Icons.video_camera_front_outlined,
            title: 'Manage interviews',
            subtitle: 'Start scheduled interviews and review outcomes',
            onTap: () => _openScreen(const InterviewManagementScreen()),
          ),
          const Divider(height: 1),
          _buildActionTile(
            icon: Icons.public_outlined,
            title: 'Post a global job',
            subtitle: 'Share an opening with candidates in the marketplace',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const EmployerPostGlobalJobScreen(),
              ),
            ),
          ),
          const Divider(height: 1),
          _buildActionTile(
            icon: Icons.description_outlined,
            title: 'Manage contracts',
            subtitle: 'Track signatures, readiness, and contract deadlines',
            onTap: () => _openScreen(const ContractManagementScreen()),
          ),
          const Divider(height: 1),
          _buildActionTile(
            icon: Icons.notifications_none_rounded,
            title: 'Review notifications',
            subtitle: 'Check updates that need your attention',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) =>
                    NotificationsScreen(employerId: widget.employerId),
              ),
            ),
          ),
          const Divider(height: 1),
          _buildActionTile(
            icon: Icons.verified_user_outlined,
            title: 'Complete employer KYC',
            subtitle: 'Keep verification ready for candidate deployment',
            onTap: _openKycScreen,
          ),
        ],
      ),
    );
  }

  Widget _buildKycStatus() {
    final status = _authService.currentEmployer?.kycStatus ?? 'not loaded';
    final approved = _authService.currentEmployer?.isKycApproved == true;
    final label = approved ? 'KYC complete' : 'KYC status: $status';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(BlissBrand.spacingMD),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(BlissBrand.radiusLG),
        border: Border.all(
          color: (approved ? BlissBrand.successColor : BlissBrand.warningColor)
              .withValues(alpha: 0.28),
        ),
        boxShadow: const [BlissBrand.subtleShadow],
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color:
                  (approved ? BlissBrand.successColor : BlissBrand.warningColor)
                      .withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(BlissBrand.radiusMD),
            ),
            child: Icon(
              approved ? Icons.verified_rounded : Icons.shield_outlined,
              color:
                  approved ? BlissBrand.successColor : BlissBrand.warningColor,
            ),
          ),
          const SizedBox(width: BlissBrand.spacingMD),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Employer verification',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontWeight: BlissBrand.fontWeightBold,
                      ),
                ),
                const SizedBox(height: BlissBrand.spacingXS),
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: approved
                            ? BlissBrand.successColor
                            : Theme.of(context).colorScheme.onSurfaceVariant,
                        fontWeight: BlissBrand.fontWeightMedium,
                      ),
                ),
              ],
            ),
          ),
          if (!approved)
            FilledButton.tonal(
              onPressed: _openKycScreen,
              style: FilledButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.primary,
                padding: const EdgeInsets.symmetric(
                  horizontal: BlissBrand.spacingMD,
                ),
              ),
              child: const Text('Verify now'),
            ),
        ],
      ),
    );
  }

  Widget _buildOperationsSection() {
    final operations = [
      (
        'Contracts',
        'Review and send contracts',
        Icons.description_outlined,
        () => _openScreen(const ContractManagementScreen()),
      ),
      (
        'Support center',
        'Get help with an operation',
        Icons.support_agent_outlined,
        () => _openScreen(const SupportCenterScreen()),
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('Operations', 'Manage every part of deployment'),
        const SizedBox(height: BlissBrand.spacingMD),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: operations.length,
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 280,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            mainAxisExtent: 104,
          ),
          itemBuilder: (context, index) {
            final operation = operations[index];
            return InkWell(
              onTap: operation.$4,
              borderRadius: BorderRadius.circular(BlissBrand.radiusMD),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(BlissBrand.radiusLG),
                  boxShadow: const [BlissBrand.subtleShadow],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: BlissBrand.secondaryBlue.withValues(alpha: 0.08),
                        borderRadius:
                            BorderRadius.circular(BlissBrand.radiusSM),
                      ),
                      child: Icon(
                        operation.$3,
                        color: BlissBrand.secondaryBlue,
                        size: 19,
                      ),
                    ),
                    Text(
                      operation.$1,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontWeight: BlissBrand.fontWeightBold,
                          ),
                    ),
                    Text(operation.$2,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            )),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      leading: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: BlissBrand.primaryGreen.withValues(alpha: 0.09),
          borderRadius: BorderRadius.circular(BlissBrand.radiusMD),
        ),
        child: Icon(icon, color: BlissBrand.primaryGreenDark, size: 21),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: BlissBrand.fontWeightSemiBold),
      ),
      subtitle: Text(subtitle),
      trailing: Icon(
        Icons.arrow_forward_ios_rounded,
        size: 15,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
      onTap: onTap,
    );
  }

  Widget _buildCandidatesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _buildSectionHeader(
                'Candidate marketplace',
                'Live marketplace results',
              ),
            ),
            TextButton(
              onPressed: _openMarketplace,
              child: const Text('View all'),
            ),
          ],
        ),
        const SizedBox(height: BlissBrand.spacingMD),
        if (_loading)
          const SizedBox(
            height: 90,
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_candidates.isEmpty)
          _buildEmptyCandidates()
        else
          ..._candidates.map(_buildCandidateRow),
      ],
    );
  }

  Widget _buildCandidateRow(CandidateModel candidate) {
    final name = candidate.name.trim().isEmpty ? 'Candidate' : candidate.name;
    final role = candidate.preferredJobPosition.trim().isEmpty
        ? 'Position not specified'
        : candidate.preferredJobPosition;
    final country = candidate.preferredCountry.trim().isEmpty
        ? 'Location not specified'
        : candidate.preferredCountry;

    return Container(
      margin: const EdgeInsets.only(bottom: BlissBrand.spacingSM),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(BlissBrand.radiusLG),
        boxShadow: const [BlissBrand.subtleShadow],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: BlissBrand.spacingLG,
          vertical: BlissBrand.spacingSM,
        ),
        leading: CircleAvatar(
          radius: 22,
          backgroundColor: BlissBrand.primaryGreen.withValues(alpha: 0.1),
          backgroundImage: candidate.passportPhoto.trim().isNotEmpty
              ? NetworkImage(candidate.passportPhoto.trim())
              : null,
          child: candidate.passportPhoto.trim().isEmpty
              ? const Icon(
                  Icons.person_outline_rounded,
                  color: BlissBrand.primaryGreenDark,
                )
              : null,
        ),
        title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          '$role  |  $country',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Icon(
          Icons.chevron_right_rounded,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        onTap: () {
          final candidateId = candidate.id.trim().isNotEmpty
              ? candidate.id
              : candidate.candidateCode;
          Navigator.of(context)
              .push(
            MaterialPageRoute(
              builder: (_) => CandidateProfileScreen(
                candidateId: candidateId,
                employerId: widget.employerId,
              ),
            ),
          )
              .then((_) {
            if (mounted) _loadDashboard();
          });
        },
      ),
    );
  }

  Widget _buildEmptyCandidates() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(BlissBrand.spacingLG),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(BlissBrand.radiusLG),
        boxShadow: const [BlissBrand.subtleShadow],
      ),
      child: const Row(
        children: [
          Icon(
            Icons.travel_explore_rounded,
            color: BlissBrand.secondaryBlue,
            size: 26,
          ),
          SizedBox(width: BlissBrand.spacingMD),
          Expanded(
            child: Text(
              'No candidate profiles are available yet. Open the marketplace to adjust your search or filters.',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: BlissBrand.fontWeightBold,
                letterSpacing: -0.2,
              ),
        ),
        const SizedBox(height: BlissBrand.spacingXS),
        Text(
          subtitle,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      ],
    );
  }

  Widget _buildErrorBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: BlissBrand.errorColor.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(BlissBrand.radiusLG),
        border: Border.all(
          color: BlissBrand.errorColor.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 20,
            color: BlissBrand.errorColor,
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(_error!)),
          TextButton(onPressed: _loadDashboard, child: const Text('Retry')),
        ],
      ),
    );
  }

  Drawer _buildDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  BlissBrand.secondaryBlueDark,
                  BlissBrand.primaryGreenDark,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Align(
              alignment: Alignment.bottomLeft,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.hub_rounded,
                    color: BlissBrand.whiteColor,
                    size: 30,
                  ),
                  const SizedBox(height: BlissBrand.spacingSM),
                  Text(
                    'BLISS CONNECT',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: BlissBrand.whiteColor,
                          fontWeight: BlissBrand.fontWeightExtraBold,
                          letterSpacing: 1,
                        ),
                  ),
                  Text(
                    'Employer workspace',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: BlissBrand.whiteColor.withValues(alpha: 0.82),
                        ),
                  ),
                ],
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard_outlined),
            title: const Text('Dashboard'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.people_alt_outlined),
            title: const Text('Candidate marketplace'),
            onTap: () {
              Navigator.pop(context);
              _openMarketplace();
            },
          ),
          ListTile(
            leading: const Icon(Icons.chat_bubble_outline),
            title: const Text('Candidate chats'),
            onTap: () {
              Navigator.pop(context);
              _openChats();
            },
          ),
          ListTile(
            leading: const Icon(Icons.public_outlined),
            title: const Text('Post global job'),
            onTap: () {
              Navigator.pop(context);
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const EmployerPostGlobalJobScreen(),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.notifications_none_rounded),
            title: const Text('Notifications'),
            onTap: () {
              Navigator.pop(context);
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                      NotificationsScreen(employerId: widget.employerId),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: const Text('Contracts'),
            onTap: () {
              Navigator.pop(context);
              _openScreen(const ContractManagementScreen());
            },
          ),
          ListTile(
            leading: const Icon(Icons.verified_user_outlined),
            title: const Text('Employer KYC'),
            onTap: () {
              Navigator.pop(context);
              _openKycScreen();
            },
          ),
          ListTile(
            leading: const Icon(Icons.support_agent_outlined),
            title: const Text('Support center'),
            onTap: () {
              Navigator.pop(context);
              _openScreen(const SupportCenterScreen());
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout_rounded),
            title: const Text('Log out'),
            onTap: _logout,
          ),
        ],
      ),
    );
  }

  Future<void> _openMarketplace() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            CandidateMarketplaceScreen(employerId: widget.employerId),
      ),
    );
    if (mounted) await _loadDashboard();
  }

  void _openChats() {
    _openScreen(EmployerChatListScreen(employerId: widget.employerId));
  }

  Future<void> _openScreen(Widget screen) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
    if (mounted) await _loadDashboard();
  }

  Future<void> _openKycScreen() async {
    final submitted = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const EmployerKycScreen()),
    );
    if (!mounted || submitted != true) return;

    await _authService.refreshEmployerProfile();
    if (mounted) setState(() {});
  }

  Future<void> _logout() async {
    Navigator.pop(context);
    await _authService.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const EmployerLoginScreen()),
      (_) => false,
    );
  }
}
