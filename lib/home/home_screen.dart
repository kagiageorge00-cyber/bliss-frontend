// lib/screens/home_screen.dart
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:bliss_mobile/widgets/how_bliss_connect_works_section.dart';
import 'package:bliss_mobile/widgets/logo.dart';
import 'package:bliss_mobile/services/socket_service.dart';
import 'package:bliss_mobile/theme_notifier.dart';
import 'package:bliss_mobile/theme.dart';
import 'package:bliss_mobile/apply_job/book_medical_screen.dart';
import 'package:bliss_mobile/marketplace/screens/candidate_marketplace_screen.dart';
import 'package:bliss_mobile/customer_auth/customer_access.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  late PageController _bannerPageController;
  int _currentBannerIndex = 0;
  bool _storySectionVisible = false;
  bool _howWorksSectionVisible = false;
  Timer? _bannerTimer;
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  final GlobalKey _storySectionKey = GlobalKey();
  final GlobalKey _howWorksSectionKey = GlobalKey();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  final List<String> bannerImages = [
    'assets/images/slide1.jpeg',
    'assets/images/slide2.jpeg',
    'assets/images/slide3.jpeg',
    'assets/images/slide4.jpeg',
    'assets/images/slide5.jpeg',
  ];

  bool _heroVisible = false;

  final List<NavItem> navItems = [
    NavItem('Apply Job', Icons.work, '/apply', BrandColors.green),
    NavItem('Visa & Ticketing (Unavailable)', Icons.airplane_ticket,
        '/visaTicketProcessing', BrandColors.blue),
    NavItem('Travel Documents', Icons.description, '/travel_docs',
        BrandColors.green),
    NavItem('Travel Portal (Unavailable)', Icons.rocket_launch, '/travelPortal',
        BrandColors.blue),
    NavItem('Office Appointment', Icons.event_available, '/office-appointment',
        BrandColors.green),
    NavItem('Candidates Portal', Icons.people, '/candidate-login',
        BrandColors.green),
    NavItem('Agents Portal', Icons.security, '/agentPortal', BrandColors.green),
    NavItem('Support', Icons.help, '/support', BrandColors.blue),
  ];

  final List<NavItem> morePortalItems = [
    NavItem('Employers Portal', Icons.business, '/employer-login',
        BrandColors.green),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _bannerPageController = PageController(viewportFraction: 0.95);
    _startBannerAutoPlay();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateStorySectionVisibility();
      _updateHowWorksSectionVisibility();
      Future.delayed(const Duration(milliseconds: 150), () {
        if (mounted) {
          setState(() {
            _heroVisible = true;
          });
        }
      });
    });

    // Socket notification handler
    try {
      SocketService().onNotification = (data) {
        final title = data['title'] ?? 'Notification';
        final message = data['message'] ?? data['body'] ?? '';
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('$title: $message')),
          );
        }
      };
    } catch (e) {
      debugPrint('Socket hook failed: $e');
    }
  }

  void _startBannerAutoPlay() {
    _bannerTimer?.cancel();
    _bannerTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (!mounted) return;
      final nextIndex = (_currentBannerIndex + 1) % bannerImages.length;
      _currentBannerIndex = nextIndex;
      _bannerPageController.animateToPage(
        nextIndex,
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _bannerTimer?.cancel();
    } else if (state == AppLifecycleState.resumed) {
      _startBannerAutoPlay();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _bannerTimer?.cancel();
    _bannerPageController.dispose();
    super.dispose();
  }

  Future<void> _signOutCustomer() async {
    try {
      await CustomerAccessService().signOut();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(
          builder: (_) => const HomeScreen(),
        ),
        (_) => false,
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not sign out: $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 768;
    final isDesktop = width >= 1100;
    final theme = Theme.of(context);
    final backgroundGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        theme.colorScheme.surface,
        theme.colorScheme.surface.withOpacity(0.98),
      ],
    );

    final bodyContent = NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        _updateStorySectionVisibility();
        _updateHowWorksSectionVisibility();
        return false;
      },
      child: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 700),
                opacity: _heroVisible ? 1 : 0,
                curve: Curves.easeOut,
                child: AnimatedSlide(
                  duration: const Duration(milliseconds: 700),
                  offset: _heroVisible ? Offset.zero : const Offset(0, 0.03),
                  curve: Curves.easeOut,
                  child: _buildHomeHeroHeader(context, isMobile),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildBannerCarousel(isMobile),
            ),
            _buildOurStorySection(context, isMobile),
            const SizedBox(height: 16),
            _buildActionCards(context, isMobile),
            const SizedBox(height: 16),
            _buildSuccessStoriesSection(context, isMobile),
            const SizedBox(height: 16),
            _buildHowWorksSection(context, isMobile),
            const SizedBox(height: 24),
            _buildFooter(context, isMobile),
          ],
        ),
      ),
    );

    return Scaffold(
      key: scaffoldKey,
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        backgroundColor: theme.colorScheme.surface,
        elevation: 0,
        leading: isDesktop
            ? null
            : IconButton(
                icon: Icon(Icons.menu, color: theme.colorScheme.primary),
                onPressed: () {
                  scaffoldKey.currentState?.openDrawer();
                },
              ),
        title: GestureDetector(
          onDoubleTap: () {
            Navigator.pushNamed(context, '/admin/login');
          },
          onLongPress: () {
            Navigator.pushNamed(context, '/admin/login');
          },
          child: const Logo(height: 45, width: 45, fit: BoxFit.contain),
        ),
        centerTitle: true,
        actions: [
          Semantics(
            label: 'Candidates marketplace',
            button: true,
            child: IconButton(
              onPressed: _openEmployerMarketplaceGate,
              constraints: const BoxConstraints.tightFor(width: 18, height: 18),
              padding: EdgeInsets.zero,
              visualDensity: VisualDensity.compact,
              icon: Icon(
                Icons.circle,
                size: 7,
                color: theme.colorScheme.onSurface.withOpacity(0.16),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Center(
              child: Consumer<ThemeNotifier>(
                builder: (context, themeNotifier, _) {
                  return IconButton(
                    icon: Icon(
                      themeNotifier.isDarkMode
                          ? Icons.dark_mode
                          : Icons.light_mode,
                      color: themeNotifier.isDarkMode
                          ? Colors.amber
                          : Colors.orange,
                    ),
                    onPressed: () {
                      themeNotifier.setDarkMode(!themeNotifier.isDarkMode);
                    },
                  );
                },
              ),
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Account',
            onSelected: (value) {
              if (value == 'signOut') _signOutCustomer();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'signOut', child: Text('Sign out')),
            ],
            icon: Icon(Icons.account_circle_outlined,
                color: theme.colorScheme.primary),
          ),
        ],
      ),
      drawer: isDesktop ? null : Drawer(child: _buildSidebar(isMobile)),
      body: Container(
        decoration: BoxDecoration(gradient: backgroundGradient),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isDesktop)
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 280),
                child: _buildSidebar(false),
              ),
            Expanded(child: bodyContent),
          ],
        ),
      ),
    );
  }

  void _updateStorySectionVisibility() {
    if (_storySectionVisible) return;
    final buildContext = _storySectionKey.currentContext;
    if (buildContext == null) return;

    final renderObject = buildContext.findRenderObject();
    if (renderObject is RenderBox &&
        renderObject.hasSize &&
        renderObject.attached) {
      final position = renderObject.localToGlobal(Offset.zero);
      final screenHeight = MediaQuery.of(buildContext).size.height;

      if (position.dy < screenHeight * 0.85) {
        setState(() {
          _storySectionVisible = true;
        });
      }
    }
  }

  void _updateHowWorksSectionVisibility() {
    if (_howWorksSectionVisible) return;
    final buildContext = _howWorksSectionKey.currentContext;
    if (buildContext == null) return;

    final renderObject = buildContext.findRenderObject();
    if (renderObject is RenderBox &&
        renderObject.hasSize &&
        renderObject.attached) {
      final position = renderObject.localToGlobal(Offset.zero);
      final screenHeight = MediaQuery.of(buildContext).size.height;

      if (position.dy < screenHeight * 0.85) {
        setState(() {
          _howWorksSectionVisible = true;
        });
      }
    }
  }

  Future<void> _openEmployerMarketplaceGate() async {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const CandidateMarketplaceScreen(),
      ),
    );
  }

  Widget _buildHomeHeroHeader(BuildContext context, bool isMobile) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            theme.colorScheme.primary.withOpacity(0.98),
            theme.colorScheme.secondary.withOpacity(0.92),
          ],
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.primary.withOpacity(0.18),
            blurRadius: 24,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: isMobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bliss Connect',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Your gateway to trusted international recruitment and travel support.',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: Colors.white.withOpacity(0.92),
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    ElevatedButton(
                      onPressed: () => Navigator.pushNamed(context, '/apply'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: theme.colorScheme.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text('Apply Now'),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton(
                      onPressed: () => Navigator.pushNamed(context, '/support'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: BorderSide(color: Colors.white.withOpacity(0.75)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text('Get Support'),
                    ),
                  ],
                ),
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bliss Connect',
                        style: theme.textTheme.displayLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Your gateway to trusted international recruitment and travel support.',
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: Colors.white.withOpacity(0.95),
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Wrap(
                        spacing: 16,
                        runSpacing: 12,
                        children: [
                          ElevatedButton(
                            onPressed: () =>
                                Navigator.pushNamed(context, '/apply'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: theme.colorScheme.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 16,
                              ),
                            ),
                            child: const Text('Apply Now'),
                          ),
                          const SizedBox(width: 16),
                          OutlinedButton(
                            onPressed: () =>
                                Navigator.pushNamed(context, '/support'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: BorderSide(
                                  color: Colors.white.withOpacity(0.75)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 16,
                              ),
                            ),
                            child: const Text('Get Support'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: Image.asset(
                      'assets/images/slide1.jpeg',
                      fit: BoxFit.cover,
                      height: 260,
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildHowWorksSection(BuildContext context, bool isMobile) {
    return Container(
      key: _howWorksSectionKey,
      child: HowBlissConnectWorksSection(
        isVisible: _howWorksSectionVisible,
        isMobile: isMobile,
      ),
    );
  }

  Widget _buildOurStorySection(BuildContext context, bool isMobile) {
    final theme = Theme.of(context);
    final gradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        theme.colorScheme.primary.withOpacity(0.16),
        theme.colorScheme.secondary.withOpacity(0.12),
      ],
    );

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 700),
      opacity: _storySectionVisible ? 1 : 0,
      curve: Curves.easeOut,
      child: AnimatedSlide(
        duration: const Duration(milliseconds: 650),
        offset: _storySectionVisible ? Offset.zero : const Offset(0, 0.05),
        curve: Curves.easeOut,
        child: Container(
          key: _storySectionKey,
          width: double.infinity,
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
            border: Border.all(color: Colors.grey.withOpacity(0.15)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Our Story',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Bringing Transparency and Trust to International Recruitment.',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    width: 56,
                    height: 4,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'A premium recruitment experience grounded in clarity, reliability, and thoughtful support.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.74),
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                'Bliss Connect was created to make international recruitment more transparent, organized, and reliable.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  height: 1.6,
                  color: theme.colorScheme.onSurface.withOpacity(0.9),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'After years of working in the recruitment industry, we witnessed common challenges faced by both job seekers and employers. Candidates often submitted their documents without knowing the progress of their applications, while recruitment agencies and employers relied on overseas brokers whose processes were sometimes unclear or unreliable.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  height: 1.6,
                  color: theme.colorScheme.onSurface.withOpacity(0.9),
                ),
                textAlign: TextAlign.justify,
              ),
              const SizedBox(height: 14),
              Text(
                'Bliss Connect was built to improve this experience by using technology to connect candidates with employers through a structured recruitment process. Our goal is to improve communication, increase transparency wherever possible, and provide a professional platform that helps candidates and employers stay informed throughout the recruitment journey.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  height: 1.6,
                  color: theme.colorScheme.onSurface.withOpacity(0.9),
                ),
                textAlign: TextAlign.justify,
              ),
              const SizedBox(height: 24),
              isMobile
                  ? Column(
                      children: [
                        _buildStoryCard(
                          context,
                          icon: Icons.rocket_launch,
                          title: 'Our Mission',
                          description:
                              'To connect qualified candidates with genuine international job opportunities while helping employers access verified talent through a transparent and organized recruitment process.',
                        ),
                        const SizedBox(height: 16),
                        _buildStoryCard(
                          context,
                          icon: Icons.visibility,
                          title: 'Our Vision',
                          description:
                              'To become one of Africa\'s most trusted technology-driven international recruitment platforms, connecting employers and job seekers across the world.',
                        ),
                        const SizedBox(height: 16),
                        _buildValuesCard(context),
                      ],
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _buildStoryCard(
                            context,
                            icon: Icons.rocket_launch,
                            title: 'Our Mission',
                            description:
                                'To connect qualified candidates with genuine international job opportunities while helping employers access verified talent through a transparent and organized recruitment process.',
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildStoryCard(
                            context,
                            icon: Icons.visibility,
                            title: 'Our Vision',
                            description:
                                'To become one of Africa\'s most trusted technology-driven international recruitment platforms, connecting employers and job seekers across the world.',
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(child: _buildValuesCard(context)),
                      ],
                    ),
              const SizedBox(height: 24),
              Center(
                child: Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(maxWidth: 640),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        theme.colorScheme.primary,
                        theme.colorScheme.secondary,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: theme.colorScheme.primary.withOpacity(0.18),
                        blurRadius: 22,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildAccentIcon(theme, Icons.handshake, 'Trusted'),
                          const SizedBox(width: 10),
                          _buildAccentIcon(theme, Icons.language, 'Global'),
                          const SizedBox(width: 10),
                          _buildAccentIcon(
                              theme, Icons.workspace_premium, 'Verified'),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Building Trust. Connecting Opportunities. Changing Lives.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStoryCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
  }) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.withOpacity(0.12)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withOpacity(0.14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, size: 28, color: theme.colorScheme.primary),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: theme.textTheme.bodyMedium?.copyWith(
              height: 1.6,
              color: theme.colorScheme.onSurface.withOpacity(0.85),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildValuesCard(BuildContext context) {
    final theme = Theme.of(context);
    final values = [
      'Transparency',
      'Integrity',
      'Professionalism',
      'Innovation',
      'Accountability',
    ];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.withOpacity(0.12)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.secondary.withOpacity(0.14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(Icons.shield,
                size: 28, color: theme.colorScheme.secondary),
          ),
          const SizedBox(height: 14),
          Text(
            'Core Values',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ...values.map(
            (value) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Icon(Icons.check_circle,
                      size: 18, color: theme.colorScheme.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      value,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.85),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccentIcon(ThemeData theme, IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: Colors.white),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar(bool isMobile) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF1E293B),
      ),
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: BrandColors.darkBackground),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                SizedBox(
                  height: 50,
                  child: Logo(height: 50, width: 50, fit: BoxFit.contain),
                ),
                SizedBox(height: 12),
                Text(
                  'Your Opportunity Portal',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          _sidebarMenuItem(Icons.home, "Home", "/home"),
          _sidebarMenuItem(Icons.work, "Apply Job", "/apply"),
          _sidebarMenuItem(
              Icons.public, "Global Marketplace", "/global-marketplace"),
          _sidebarMenuItem(Icons.airplane_ticket,
              "Visa & Ticketing (Unavailable)", "/visaTicketProcessing"),
          _sidebarMenuItem(
              Icons.description, "Travel Documents", "/travel_docs"),
          _medicalBookingMenuItem(),
          _sidebarMenuItem(Icons.event_available, "Office Appointment",
              "/office-appointment"),
          _sidebarMenuItem(
              Icons.people, "Candidates Portal", "/candidate-login"),
          _sidebarMenuItem(
              Icons.business, "Employers Portal", "/employer-login"),
          _sidebarMenuItem(Icons.security, "Agents Portal", "/agentPortal"),
          _sidebarMenuItem(
              Icons.admin_panel_settings, "Staff Portal", "/staffPortal"),
          _sidebarMenuItem(
              Icons.shield_outlined, "Admin Panel", "/admin/login"),
          _whatsappMenuItem(),
          _sidebarMenuItem(Icons.help, "Support", "/support"),
          const Divider(color: Colors.white24),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Consumer<ThemeNotifier>(
              builder: (context, themeNotifier, _) {
                return Container(
                  decoration: BoxDecoration(
                    color: BrandColors.darkBackground,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    leading: Icon(
                      themeNotifier.isDarkMode
                          ? Icons.dark_mode
                          : Icons.light_mode,
                      color: themeNotifier.isDarkMode
                          ? Colors.amber
                          : Colors.orange,
                    ),
                    title: const Text(
                      'Dark Mode',
                      style: TextStyle(color: Colors.white, fontSize: 14),
                    ),
                    trailing: Switch(
                      value: themeNotifier.isDarkMode,
                      onChanged: (value) {
                        themeNotifier.setDarkMode(value);
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  ListTile _sidebarMenuItem(IconData icon, String label, String route) {
    return ListTile(
      leading: Icon(icon, color: Colors.white70),
      title: Text(
        label,
        style: const TextStyle(color: Colors.white, fontSize: 14),
      ),
      onTap: () async {
        final isMobile = MediaQuery.of(context).size.width < 768;
        if (isMobile) {
          Navigator.pop(context);
          await Future.delayed(const Duration(milliseconds: 80));
        }
        Navigator.pushNamed(context, route);
      },
    );
  }

  ListTile _medicalBookingMenuItem() {
    return ListTile(
      leading: const Icon(Icons.local_hospital_rounded, color: Colors.white70),
      title: const Text(
        "Book Medical Test",
        style: TextStyle(color: Colors.white, fontSize: 14),
      ),
      onTap: () async {
        final isMobile = MediaQuery.of(context).size.width < 768;
        if (isMobile) {
          Navigator.pop(context);
          await Future.delayed(const Duration(milliseconds: 80));
        }

        // Navigate to medical booking screen
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BookMedicalScreen(
              candidateId: 'candidate-001',
              candidateName: 'Candidate',
              phoneNumber: '+254712345678',
              email: 'candidate@blissconnect.com',
            ),
          ),
        );
      },
    );
  }

  ListTile _whatsappMenuItem() {
    return ListTile(
      leading: const Icon(Icons.chat_bubble, color: Colors.white70),
      title: const Text(
        "WhatsApp Support",
        style: TextStyle(color: Colors.white, fontSize: 14),
      ),
      onTap: () async {
        const whatsappUrl =
            "https://wa.me/1234567890"; // Replace with your WhatsApp number
        try {
          if (await canLaunchUrl(Uri.parse(whatsappUrl))) {
            await launchUrl(Uri.parse(whatsappUrl),
                mode: LaunchMode.externalApplication);
          } else {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('WhatsApp is not installed or URL is invalid'),
                ),
              );
            }
          }
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Error opening WhatsApp: $e')),
            );
          }
        }
        // Close drawer if on mobile
        if (mounted && MediaQuery.of(context).size.width < 768) {
          Navigator.pop(context);
        }
      },
    );
  }

  Widget _buildMorePortalsSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context)
            .colorScheme
            .surfaceContainerHighest
            .withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'More Portals',
            style: Theme.of(context)
                .textTheme
                .titleSmall
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: morePortalItems.map((item) {
              return InkWell(
                onTap: () => Navigator.pushNamed(context, item.route),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: item.color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: item.color.withOpacity(0.25)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(item.icon, color: item.color, size: 18),
                      const SizedBox(width: 8),
                      Text(item.label,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(NavItem item) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            if (item.label == 'Apply Job') {
              _showTermsAndPoliciesDialog();
            } else {
              Navigator.pushNamed(context, item.route);
            }
          },
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: item.color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(item.icon, color: item.color, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    item.label,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w500),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showTermsAndPoliciesDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Bliss Connect Terms & Policies'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView(
              shrinkWrap: true,
              children: [
                Text(
                  'Please carefully read and agree to all terms and policies before submitting your job application. By clicking "Agree & Continue", you confirm your understanding and acceptance of these terms.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                        color: Colors.blue.shade700,
                      ),
                ),
                const SizedBox(height: 16),
                _buildTermsSection(
                  context,
                  '1. Application Authenticity & Accuracy',
                  'You certify that all information provided in your application is true, complete, and accurate. You understand that providing false, misleading, or fraudulent information may result in immediate disqualification, legal action, and blacklisting from our platform. All documents submitted must be valid government-issued or officially recognized credentials.',
                ),
                const SizedBox(height: 12),
                _buildTermsSection(
                  context,
                  '2. Data Privacy & Information Protection',
                  'Bliss Connect collects and processes your personal information in compliance with GDPR, CCPA, and applicable international data protection laws. Your data will be used exclusively for recruitment, visa processing, and related employment services. We encrypt all sensitive information and do not share your data with third parties without explicit written consent. You have the right to access, correct, or request deletion of your personal data at any time.',
                ),
                const SizedBox(height: 12),
                _buildTermsSection(
                  context,
                  '3. Application Processing & Communication',
                  'You authorize Bliss Connect and partner employers/agents to contact you via email, phone, SMS, or video call regarding your application status. Processing times vary by role and location (typically 5-30 business days). You agree to respond promptly to interview requests and hiring communications. Failure to respond within 7 days may result in application cancellation.',
                ),
                const SizedBox(height: 12),
                _buildTermsSection(
                  context,
                  '4. Visa & Travel Documentation Requirements',
                  'If applying for international positions, you acknowledge visa requirements and associated costs. You confirm eligibility to work in the destination country and will provide all required documentation (passport, health certificates, police clearance). Bliss Connect provides guidance but does not guarantee visa approval. Visa denial is not grounds for refund of processing fees.',
                ),
                const SizedBox(height: 12),
                _buildTermsSection(
                  context,
                  '5. Processing Fees & Payment Terms',
                  'Certain positions and services incur processing fees (typically 10-15% of first month salary). Fees are paid in advance and cover application review, document verification, and initial visa consultation. Fees are non-refundable unless the employer cancels the position. You agree to pay via M-Pesa, bank transfer, or credit card as offered on our platform.',
                ),
                const SizedBox(height: 12),
                _buildTermsSection(
                  context,
                  '6. Equal Opportunity & Non-Discrimination',
                  'Bliss Connect is an equal opportunity employer platform. We do not discriminate based on race, religion, gender, age, disability, or sexual orientation. Any discriminatory content in applications will be reported to relevant authorities. You agree not to make false discrimination claims without evidence.',
                ),
                const SizedBox(height: 12),
                _buildTermsSection(
                  context,
                  '7. Limitation of Liability',
                  'Bliss Connect does not guarantee employment or successful visa approval. We are not responsible for employer decisions, contract disputes, or unfulfilled promises. We act as a platform connector only. Maximum liability is limited to fees paid by applicants.',
                ),
                const SizedBox(height: 12),
                _buildTermsSection(
                  context,
                  '8. Platform Rules & Conduct',
                  'You agree to use Bliss Connect for legitimate job seeking only. Prohibited activities include fraud, harassment, spamming, hacking, or misuse of platform features. Violations will result in immediate account suspension and legal consequences. You may not post offensive, discriminatory, or unlawful content.',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Disagree',
                  style: TextStyle(
                      color: Colors.red,
                      fontSize: 16,
                      fontWeight: FontWeight.w600)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.pushNamed(context, '/apply');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade600,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              child: const Text(
                'Agree & Continue',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTermsSection(
      BuildContext context, String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.bold, color: Colors.indigo),
        ),
        const SizedBox(height: 6),
        Text(
          content,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                height: 1.5,
                color: Colors.grey.shade700,
              ),
          textAlign: TextAlign.justify,
        ),
      ],
    );
  }

  Widget _buildBannerCarousel(bool isMobile) {
    final height = isMobile ? 280.0 : 420.0;
    final bannerTitles = [
      'Global Opportunities',
      'Trusted Recruitment',
      'Career Growth',
      'Seamless Travel Support',
      'Your Next Chapter',
    ];
    final bannerSubtitles = [
      'Connect with verified employers worldwide',
      'Professional guidance from application to deployment',
      'Build your future with confidence',
      'Visa, travel, and onboarding support included',
      'Start your international journey today',
    ];

    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.18),
                blurRadius: 26,
                offset: const Offset(0, 16),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Stack(
              children: [
                Container(
                  height: height,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Theme.of(context).colorScheme.primary.withOpacity(0.18),
                        Theme.of(context)
                            .colorScheme
                            .secondary
                            .withOpacity(0.14),
                      ],
                    ),
                  ),
                ),
                SizedBox(
                  height: height,
                  child: PageView.builder(
                    controller: _bannerPageController,
                    itemCount: bannerImages.length,
                    onPageChanged: (index) {
                      setState(() {
                        _currentBannerIndex = index;
                      });
                    },
                    itemBuilder: (context, index) {
                      return Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset(
                            bannerImages[index],
                            fit: BoxFit.cover,
                            gaplessPlayback: true,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: Theme.of(context).colorScheme.surface,
                                child: const Center(
                                  child:
                                      Icon(Icons.image_not_supported, size: 48),
                                ),
                              );
                            },
                          ),
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.black.withOpacity(0.08),
                                  Colors.black.withOpacity(0.42),
                                ],
                              ),
                            ),
                          ),
                          // Removed overlay title/subtitle per UX request: slides play alone
                          // Removed top-left badge ("Bliss Premium") per request
                        ],
                      );
                    },
                  ),
                ),
                Positioned(
                  left: 12,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: IconButton(
                      onPressed: () {
                        final previousIndex =
                            (_currentBannerIndex - 1) % bannerImages.length;
                        _currentBannerIndex = previousIndex < 0
                            ? bannerImages.length - 1
                            : previousIndex;
                        _bannerPageController.animateToPage(
                          _currentBannerIndex,
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.easeInOut,
                        );
                      },
                      icon: const Icon(Icons.chevron_left, color: Colors.white),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.black.withOpacity(0.32),
                        shape: const CircleBorder(),
                        padding: const EdgeInsets.all(10),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: 12,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: IconButton(
                      onPressed: () {
                        final nextIndex =
                            (_currentBannerIndex + 1) % bannerImages.length;
                        _currentBannerIndex = nextIndex;
                        _bannerPageController.animateToPage(
                          nextIndex,
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.easeInOut,
                        );
                      },
                      icon:
                          const Icon(Icons.chevron_right, color: Colors.white),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.black.withOpacity(0.32),
                        shape: const CircleBorder(),
                        padding: const EdgeInsets.all(10),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(bannerImages.length, (index) {
            final isActive = index == _currentBannerIndex;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: isActive ? 26 : 10,
              height: 10,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: isActive
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.onSurface.withOpacity(0.28),
                borderRadius: BorderRadius.circular(999),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildQuickAccessCard(NavItem item) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, item.route),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                item.color.withOpacity(0.1),
                item.color.withOpacity(0.05)
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(color: item.color.withOpacity(0.3), width: 2),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: item.color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(item.icon, color: item.color, size: 20),
              ),
              const SizedBox(height: 4),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    item.label,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: 10,
                          color: Colors.grey.shade800,
                        ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPromoCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primary,
            Theme.of(context).colorScheme.secondary,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 12,
              offset: const Offset(0, 8))
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.star, color: Colors.white, size: 48),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Exclusive Offer!',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Get 20% off processing fees when you complete your profile today!',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDownloadApkCard(BuildContext context) {
    final theme = Theme.of(context);
    const apkUrl =
        'https://github.com/kagiageorge00-cyber/bliss-connect/releases/latest/download/app-release.apk';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            theme.colorScheme.primary.withOpacity(0.95),
            theme.colorScheme.secondary.withOpacity(0.92),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.primary.withOpacity(0.22),
            blurRadius: 28,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Download Bliss Connect APK',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Install the app directly and get started with recruitment, visa support, and candidate tracking.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.white70,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 18),
          Center(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.96),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 16,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: QrImageView(
                data: apkUrl,
                version: QrVersions.auto,
                size: 140,
                backgroundColor: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 18),
          ElevatedButton(
            onPressed: () async {
              final uri = Uri.parse(apkUrl);
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: theme.colorScheme.primary,
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text('Download APK'),
          ),
        ],
      ),
    );
  }

  Widget _buildContactUsCard(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: theme.colorScheme.primary.withOpacity(0.12)),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.primary.withOpacity(0.14),
            blurRadius: 20,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Contact Us',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Raise a ticket or contact us via email or WhatsApp.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.78),
              height: 1.6,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _buildContactInfoRow(
                  context,
                  icon: Icons.email,
                  label: 'blssspprtteam@gmail.com',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildContactInfoRow(
                  context,
                  icon: Icons.phone,
                  label: '+254102084855',
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => Navigator.pushNamed(context, '/support'),
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.colorScheme.primary,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text('Raise Support Ticket'),
          ),
        ],
      ),
    );
  }

  Widget _buildContactInfoRow(BuildContext context,
      {required IconData icon, required String label}) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: Colors.grey.shade700),
          ),
        ),
      ],
    );
  }

  Widget _buildActionCards(BuildContext context, bool isMobile) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: isMobile
          ? Column(
              children: [
                _buildDownloadApkCard(context),
                const SizedBox(height: 16),
                _buildContactUsCard(context),
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildDownloadApkCard(context)),
                const SizedBox(width: 16),
                Expanded(child: _buildContactUsCard(context)),
              ],
            ),
    );
  }

  Widget _buildSuccessStoriesSection(BuildContext context, bool isMobile) {
    final stories = [
      {
        'asset': 'assets/images/success1.png',
        'title': 'Wanjiru’s Success',
        'subtitle': 'Placed as a nanny with a trusted Gulf family.',
      },
      {
        'asset': 'assets/images/success2.png',
        'title': 'Amina’s Journey',
        'subtitle': 'Placed as a nanny with verified overseas employers.',
      },
      {
        'asset': 'assets/images/success3.png',
        'title': 'Faith’s Growth',
        'subtitle': 'Joined a nanny placement with full visa support.',
      },
      {
        'asset': 'assets/images/success4.png',
        'title': 'Mercy’s Story',
        'subtitle': 'Matched to a nanny role with a trusted employer abroad.',
      },
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Success Stories',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 14),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: isMobile ? 1 : 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 2.3,
            ),
            itemCount: stories.length,
            itemBuilder: (context, index) {
              final story = stories[index];
              return Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.grey.withOpacity(0.14)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 12,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: const BorderRadius.horizontal(
                          left: Radius.circular(18),
                        ),
                        child: Image.asset(
                          story['asset'] as String,
                          fit: BoxFit.cover,
                          height: double.infinity,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: Colors.grey.shade200,
                              child: const Center(
                                child: Icon(Icons.image_not_supported),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              story['title'] as String,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              story['subtitle'] as String,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: Colors.grey.shade700),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context, bool isMobile) {
    final theme = Theme.of(context);
    final footerItems = [...navItems, ...morePortalItems];

    return Container(
      width: double.infinity,
      color: theme.colorScheme.surfaceContainerHighest,
      padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Bliss Connect',
            style: theme.textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Text(
            'Contact us via email or WhatsApp for support.',
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: Colors.grey.shade700),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(builder: (context, constraints) {
            final int rows = 3;
            final int itemCount = footerItems.length;
            final int columns = (itemCount / rows).ceil().clamp(1, itemCount);

            return GridView.count(
              crossAxisCount: columns,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
              childAspectRatio: 3.6,
              children: footerItems.map((item) {
                return TextButton(
                  style: TextButton.styleFrom(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                    backgroundColor:
                        theme.colorScheme.primary.withOpacity(0.06),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    minimumSize: Size(0, 28),
                  ),
                  onPressed: () => Navigator.pushNamed(context, item.route),
                  child: Text(
                    item.label,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.primary,
                      fontSize: 12,
                    ),
                  ),
                );
              }).toList(),
            );
          }),
          const SizedBox(height: 18),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 20,
            runSpacing: 12,
            children: [
              SizedBox(
                width: isMobile ? double.infinity : 320,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Contact',
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text('blssspprtteam@gmail.com',
                        style: theme.textTheme.bodySmall),
                    const SizedBox(height: 4),
                    Text('+254102084855', style: theme.textTheme.bodySmall),
                    const SizedBox(height: 4),
                    Text('WhatsApp: +254102084855',
                        style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              SizedBox(
                width: isMobile ? double.infinity : 320,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Follow Us',
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        _buildFooterIconButton(
                            context,
                            FontAwesomeIcons.facebookF,
                            'https://facebook.com/blissconnect'),
                        _buildFooterIconButton(
                            context,
                            FontAwesomeIcons.instagram,
                            'https://instagram.com/blissconnect'),
                        _buildFooterIconButton(
                            context,
                            FontAwesomeIcons.linkedinIn,
                            'https://linkedin.com/company/blissconnect'),
                        _buildFooterIconButton(
                            context,
                            FontAwesomeIcons.whatsapp,
                            'https://wa.me/254102084855'),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFooterIconButton(
      BuildContext context, IconData icon, String url) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () async {
        final uri = Uri.parse(url);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        }
      },
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey.withOpacity(0.18)),
        ),
        child:
            Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
      ),
    );
  }

  Widget _buildFeaturedSection(BuildContext context, bool isMobile) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isMobile ? 1 : 3,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: isMobile ? 1.2 : 1.1,
      ),
      itemCount: 3,
      itemBuilder: (context, index) {
        final features = [
          {'title': '10K+ Jobs', 'icon': Icons.work, 'color': BrandColors.blue},
          {
            'title': 'Visa Support',
            'icon': Icons.verified_user,
            'color': BrandColors.green
          },
          {
            'title': '24/7 Support',
            'icon': Icons.support_agent,
            'color': Color(0xFFA855F7)
          },
        ];
        final feature = features[index];
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 8)
            ],
            border: Border.all(color: Colors.grey.shade200),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(feature['icon'] as IconData,
                  color: feature['color'] as Color, size: 40),
              const SizedBox(height: 12),
              Text(
                feature['title'] as String,
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
    );
  }
}

class NavItem {
  final String label;
  final IconData icon;
  final String route;
  final Color color;

  NavItem(this.label, this.icon, this.route, this.color);
}
