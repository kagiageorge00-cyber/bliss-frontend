import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Theme
import 'package:bliss_mobile/theme_notifier.dart';
import 'package:bliss_mobile/theme.dart';
import 'package:bliss_mobile/constants/app_constants.dart';

// Screens
import 'package:bliss_mobile/home/home_screen.dart';
import 'package:bliss_mobile/home/android_dashboard_screen.dart';
import 'package:bliss_mobile/apply_job/apply_screen.dart';
import 'package:bliss_mobile/candidate_portal/screens/candidate_portal_shell.dart';
import 'package:bliss_mobile/candidate_portal/screens/login_screen.dart';
import 'package:bliss_mobile/agents_portal/screens/agent_login_screen.dart';
import 'package:bliss_mobile/staff_portal/screens/staff_login_screen.dart';
import 'package:bliss_mobile/support/support_screen.dart';
import 'package:bliss_mobile/support/messages_screen.dart';
import 'package:bliss_mobile/payments/deployment_fee_payment_screen.dart';
import 'package:bliss_mobile/employers_portal/screens/contract_management_screen.dart';
import 'package:bliss_mobile/employers_portal/screens/employer_login_screen.dart';
import 'package:bliss_mobile/employers_portal/screens/registration_type_screen.dart';
import 'package:bliss_mobile/employers_portal/screens/simplified_employer_dashboard_screen.dart';
import 'package:bliss_mobile/employers_portal/screens/interview_management_screen.dart';
import 'package:bliss_mobile/employers_portal/screens/notifications_screen.dart';
import 'package:bliss_mobile/employers_portal/screens/support_center_screen.dart';
import 'package:bliss_mobile/marketplace/screens/candidate_marketplace_screen.dart';
import 'package:bliss_mobile/marketplace/screens/candidate_profile_screen.dart';
import 'package:bliss_mobile/marketplace/global/screens/global_marketplace_home_screen.dart';
import 'package:bliss_mobile/marketplace/global/screens/global_job_details_screen.dart';
import 'package:bliss_mobile/marketplace/global/screens/social_share_apply_screen.dart';
import 'package:bliss_mobile/employers_portal/screens/employer_post_global_job_screen.dart';
import 'package:bliss_mobile/office_appointments/office_appointment_admin_screen.dart';
import 'package:bliss_mobile/office_appointments/office_appointment_booking_screen.dart';
import 'package:bliss_mobile/apply_job/job_application_page_screen.dart';
import 'package:bliss_mobile/apply_job/candidate_form_screen.dart';
import 'admin panel/screens/admin_login_screen.dart';
import 'admin panel/screens/admin_dashboard_shell.dart';
import 'admin panel/screens/admin_candidates_screen.dart';
import 'admin panel/screens/admin_employers_screen.dart';
import 'admin panel/screens/admin_marketplace_screen.dart';
import 'admin panel/screens/admin_recruitment_screen.dart';
import 'admin panel/screens/admin_agents_screen.dart';
import 'admin panel/screens/admin_staff_screen.dart';
import 'admin panel/screens/admin_chat_screen.dart';
import 'admin panel/screens/admin_travel_screen.dart';
import 'admin panel/screens/admin_visa_screen.dart';
import 'admin panel/screens/admin_support_screen.dart';
import 'admin panel/screens/admin_finance_screen.dart';
import 'admin panel/screens/admin_security_screen.dart';
import 'admin panel/screens/admin_reports_screen.dart';
import 'admin panel/screens/admin_analytics_screen.dart';
import 'admin panel/screens/admin_documents_screen.dart';
import 'admin panel/screens/admin_marketing_screen.dart';
import 'admin panel/screens/admin_marketing_videos_screen.dart';
import 'admin panel/screens/admin_marketing_media_screen.dart';
import 'admin panel/screens/admin_audit_screen.dart';
import 'admin panel/screens/admin_settings_screen.dart';
import 'package:bliss_mobile/marketing/marketing_video_player_screen.dart';

// Services
import 'package:bliss_mobile/services/stripe_service.dart';
import 'package:bliss_mobile/services/admin_service.dart';
import 'package:bliss_mobile/services/socket_service.dart';
import 'package:bliss_mobile/services/firebase_bootstrap_service.dart';
import 'package:bliss_mobile/services/fcm_notification_service.dart';
import 'package:bliss_mobile/widgets/android_notification_permission_gate.dart';
import 'package:bliss_mobile/widgets/service_unavailable_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    try {
      await FirebaseBootstrapService.ensureInitialized();
      await FcmNotificationService.instance.initialize();
    } catch (error, stackTrace) {
      debugPrint('Push notifications could not be initialized: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  final app = ChangeNotifierProvider(
    create: (_) => ThemeNotifier()..loadThemeFromPrefs(),
    child: const BlissApp(),
  );

  // Render immediately; notification permission is required before routes open.
  runApp(app);

  try {
    if (!kIsWeb) StripeService.init();
  } catch (e) {
    debugPrint('Stripe init failed: $e');
  }

  _initializeServicesInBackground();
  try {
    SocketService().connect();
  } catch (e) {
    debugPrint('Socket init failed: $e');
  }
}

Future<void> _initializeServicesInBackground() async {
  try {
    await FirebaseBootstrapService.ensureInitialized();
    await FcmNotificationService.instance.initialize();
  } catch (e, st) {
    debugPrint('Firebase init failed: $e\n$st');
  }

  try {
    await AdminService().initialize();
  } catch (e, st) {
    debugPrint('Admin session init failed: $e\n$st');
  }
}

class BlissApp extends StatelessWidget {
  const BlissApp({super.key});

  static Widget _buildInitialScreen() {
    final uri = Uri.base;
    // Netlify share pages link into Flutter with hash routes (/#/jobs/<id>).
    // Resolve that fragment here as well as the normal path so a cold load
    // cannot silently render the home screen before the router sees the URL.
    final fragmentUri = uri.fragment.isEmpty
        ? null
        : Uri.tryParse(
            uri.fragment.startsWith('/') ? uri.fragment : '/${uri.fragment}');
    final routeUri = uri.pathSegments.isEmpty &&
            (fragmentUri?.pathSegments.isNotEmpty ?? false)
        ? fragmentUri!
        : uri;
    final path = routeUri.path.toLowerCase();
    final isCandidateFormPath =
        path == '/candidate-form' || path == '/candidate-form/';

    if (isCandidateFormPath) {
      final phone = Uri.base.queryParameters['phone']?.trim();
      return CandidateFormScreen(phone: phone);
    }

    final pathSegments = routeUri.pathSegments;
    final isSharedJobPath =
        pathSegments.length >= 2 && pathSegments.first.toLowerCase() == 'jobs';
    final sharedJobId =
        path == '/global-job-details' || path == '/global-job-details/'
            ? routeUri.queryParameters['jobId']?.trim()
            : isSharedJobPath
                ? pathSegments.last.trim()
                : null;
    if (sharedJobId?.isNotEmpty == true) {
      return GlobalJobDetailsScreen(jobId: sharedJobId!);
    }

    if (pathSegments.length == 2 &&
        pathSegments.first.toLowerCase() == 'apply-job') {
      return SocialShareApplyScreen(jobId: pathSegments.last);
    }

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return const AndroidDashboardScreen();
    }
    return const HomeScreen();
  }

  static Widget _buildHomeScreen() {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return const AndroidDashboardScreen();
    }
    return const HomeScreen();
  }

  static final Map<String, WidgetBuilder> _routes = {
    '/home': (_) => _buildHomeScreen(),
    '/apply': (_) => const ApplyScreen(),
    '/jobApplication': (_) => const JobApplicationPageScreen(),
    '/support': (_) => const SupportScreen(),
    '/candidatePortal': (_) => const CandidatePortalShell(),
    '/candidate-portal': (_) => const CandidatePortalShell(),
    '/candidate-form': (context) {
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      final applicationType = args?['isInternational'];
      final normalizedApplicationType =
          applicationType?.toString().trim().toLowerCase();
      final bool? isInternational = applicationType is bool
          ? applicationType
          : normalizedApplicationType == 'true' ||
                  normalizedApplicationType == 'international'
              ? true
              : normalizedApplicationType == 'false' ||
                      normalizedApplicationType == 'local'
                  ? false
                  : null;
      return CandidateFormScreen(
        candidateId: args?['candidateId']?.toString(),
        phone: args?['phone']?.toString(),
        isInternational: isInternational,
      );
    },
    '/candidate-login': (_) => const LoginScreen(),
    '/candidates': (_) => const CandidatePortalShell(),
    '/agentPortal': (_) => const AgentLoginScreen(),
    '/staffPortal': (_) => const StaffSignInScreen(),
    '/visaTicketProcessing': (_) => const ServiceUnavailableScreen(
          serviceName: 'Visa and ticketing services',
          icon: Icons.airplane_ticket_outlined,
        ),
    '/travel_docs': (_) => const ServiceUnavailableScreen(
          serviceName: 'Travel documents',
          icon: Icons.folder_open_outlined,
        ),
    '/travelPortal': (_) => const ServiceUnavailableScreen(
          serviceName: 'Flights and holiday bookings',
          icon: Icons.flight_takeoff_outlined,
        ),
    '/office-appointment': (context) {
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      return OfficeAppointmentBookingScreen(
        relatedJobTitle: args?['jobTitle']?.toString(),
        initialPurpose: args?['purpose']?.toString(),
      );
    },
    '/admin/office-appointments': (_) => const OfficeAppointmentAdminScreen(),
    '/staff/office-appointments': (_) => const OfficeAppointmentAdminScreen(),
    '/messages': (_) => const MessagesScreen(),
    '/payDeploymentFee': (context) {
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, String>?;
      return DeploymentFeePaymentScreen(
        candidateId: args?['candidateId'] ?? '',
        employerId: args?['employerId'] ?? '',
      );
    },
    '/employer-login': (_) => const EmployerLoginScreen(),
    '/employer/register': (_) => const RegistrationTypeScreen(),
    '/employer/registration': (_) => const RegistrationTypeScreen(),
    '/employer-register': (_) => const RegistrationTypeScreen(),
    '/employer-registration': (_) => const RegistrationTypeScreen(),
    '/employer-local-marketplace': (_) => const CandidateMarketplaceScreen(),
    '/employer-international-marketplace': (_) =>
        const CandidateMarketplaceScreen(),
    '/employer-local-interviews': (_) => const InterviewManagementScreen(),
    '/employer-international-interviews': (_) =>
        const InterviewManagementScreen(),
    '/employer-contracts': (_) => const ContractManagementScreen(),
    '/employer-notifications': (_) => const NotificationsScreen(),
    '/employer-support': (_) => const SupportCenterScreen(),
    '/employer-global-job-post': (_) => const EmployerPostGlobalJobScreen(),
    '/candidate-marketplace': (_) => const CandidateMarketplaceScreen(),
    '/global-marketplace': (_) => const GlobalMarketplaceHomeScreen(),
    '/global-marketplace-home': (_) => const GlobalMarketplaceHomeScreen(),
    '/global-job-details': (context) {
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      return GlobalJobDetailsScreen(
        jobId: args?['jobId']?.toString() ??
            Uri.base.queryParameters['jobId']?.trim() ??
            '',
      );
    },
    '/admin/login': (_) => const AdminLoginScreen(),
    '/admin/dashboard': (_) => const AdminDashboardShell(),
    '/admin/dashboard-shell': (_) => const AdminDashboardShell(),
    '/admin/candidates': (_) => const AdminCandidatesScreen(),
    '/admin/employers': (_) => const AdminEmployersScreen(),
    '/admin/marketplace': (_) => const AdminMarketplaceScreen(),
    '/admin/recruitment': (_) => const AdminRecruitmentScreen(),
    '/admin/agents': (_) => const AdminAgentsScreen(),
    '/admin/staff': (_) => const AdminStaffScreen(),
    '/admin/chat': (_) => const AdminChatScreen(),
    '/admin/travel': (_) => const AdminTravelScreen(),
    '/admin/visa': (_) => const AdminVisaScreen(),
    '/admin/support': (_) => const AdminSupportScreen(),
    '/admin/finance': (_) => const AdminFinanceScreen(),
    '/admin/security': (_) => const AdminSecurityScreen(),
    '/admin/reports': (_) => const AdminReportsScreen(),
    '/admin/analytics': (_) => const AdminAnalyticsScreen(),
    '/admin/documents': (_) => const AdminDocumentsScreen(),
    '/admin/marketing': (_) => const AdminMarketingScreen(),
    '/admin/marketing-videos': (_) => const AdminMarketingVideosScreen(),
    '/admin/marketing-media': (_) => const AdminMarketingMediaScreen(),
    '/admin/audit': (_) => const AdminAuditScreen(),
    '/admin/settings': (_) => const AdminSettingsScreen(),
    '/marketing/candidates': (_) =>
        const MarketingVideoPlayerScreen(audience: 'candidate'),
    '/marketing/employers': (_) =>
        const MarketingVideoPlayerScreen(audience: 'employer'),
    '/candidate-profile': (context) {
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      return CandidateProfileScreen(
        candidateCode: args?['candidateId']?.toString() ?? '',
      );
    },
    '/employersPortal': (context) {
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      return SimplifiedEmployerDashboardScreen(
        employerId: args?['employerId']?.toString() ?? '',
        employerName: args?['employerName']?.toString() ?? '',
        companyName: args?['companyName']?.toString() ?? '',
      );
    },
  };

  @override
  Widget build(BuildContext context) {
    final themeNotifier = Provider.of<ThemeNotifier>(context);
    return MaterialApp(
      navigatorKey: FcmNotificationService.navigatorKey,
      debugShowCheckedModeBanner: false,
      title: AppConstants.appName,
      theme: appLightTheme,
      darkTheme: appDarkTheme,
      themeMode: themeNotifier.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      builder: (context, child) => AndroidNotificationPermissionGate(
        child: child ?? const SizedBox.shrink(),
      ),
      routes: _routes,
      onGenerateInitialRoutes: (initialRoute) {
        final requestedUri = Uri.tryParse(initialRoute);
        final pageUri = Uri.base;
        final fragmentUri = pageUri.fragment.isEmpty
            ? null
            : Uri.tryParse(
                pageUri.fragment.startsWith('/')
                    ? pageUri.fragment
                    : '/${pageUri.fragment}',
              );
        final routeUri =
            requestedUri != null && requestedUri.pathSegments.isNotEmpty
                ? requestedUri
                : fragmentUri != null && fragmentUri.pathSegments.isNotEmpty
                    ? fragmentUri
                    : pageUri.pathSegments.isNotEmpty
                        ? pageUri
                        : requestedUri;
        final rawRoutePath = routeUri?.path ?? initialRoute;
        final routePath = rawRoutePath.length > 1
            ? rawRoutePath.replaceFirst(RegExp(r'/+$'), '')
            : rawRoutePath;
        final pathSegments = routeUri?.pathSegments ?? const <String>[];
        if (pathSegments.length >= 2 && pathSegments.first == 'jobs') {
          return [
            MaterialPageRoute<void>(
              settings: RouteSettings(name: initialRoute),
              builder: (_) => GlobalJobDetailsScreen(jobId: pathSegments.last),
            ),
          ];
        }
        if (pathSegments.length == 2 && pathSegments.first == 'apply-job') {
          return [
            MaterialPageRoute<void>(
              settings: RouteSettings(name: initialRoute),
              builder: (_) => SocialShareApplyScreen(jobId: pathSegments.last),
            ),
          ];
        }
        final routeBuilder = _routes[routePath];
        if (routeBuilder != null) {
          return [
            MaterialPageRoute<void>(
              settings: RouteSettings(name: initialRoute),
              builder: routeBuilder,
            ),
          ];
        }
        if (routePath == '/') {
          return [
            MaterialPageRoute<void>(
              settings: RouteSettings(name: initialRoute),
              builder: (_) => _buildInitialScreen(),
            ),
          ];
        }
        return [
          MaterialPageRoute<void>(
            settings: RouteSettings(name: initialRoute),
            builder: (_) => Scaffold(
              appBar: AppBar(title: const Text('Page not found')),
              body: Center(child: Text('No route defined for $initialRoute')),
            ),
          ),
        ];
      },
      onUnknownRoute: (settings) {
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text('Page not found')),
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
        );
      },
    );
  }
}
