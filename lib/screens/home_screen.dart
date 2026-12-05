// lib/screens/home_screen.dart
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/how_bliss_connect_works_section.dart';
import '../widgets/logo.dart';
import '../services/socket_service.dart';
import '../theme_notifier.dart';
import 'package:bliss_mobile/theme.dart';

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

  final List<String> bannerImages = [
    'assets/images/screen1.png',
    'assets/images/screen2.png',
    'assets/images/screen3.png',
    'assets/images/screen4.png',
    'assets/images/screen5.png',
    'assets/images/screen6.png',
    'assets/images/screen7.png',
  ];

  final List<NavItem> navItems = [
    NavItem('Apply Job', Icons.work, '/apply', BrandColors.green),
    NavItem('Visa & Ticketing (Unavailable)', Icons.airplane_ticket,
        '/visaTicketProcessing', BrandColors.blue),
    NavItem('Travel Documents', Icons.description, '/travel_docs',
        BrandColors.green),
    NavItem('Travel Portal (Unavailable)', Icons.rocket_launch, '/travelPortal',
        BrandColors.blue),
    NavItem('Candidates Portal', Icons.people, '/candidate-login',
        BrandColors.green),
    NavItem('Employers Portal', Icons.business, '/employer-login',
        BrandColors.green),
    NavItem('Candidate Marketplace', Icons.dashboard, '/candidate-marketplace',
        BrandColors.blue),
    NavItem('Agents Portal', Icons.security, '/agentPortal', BrandColors.green),
    NavItem('Support', Icons.help, '/support', BrandColors.blue),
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

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 900;
    final theme = Theme.of(context);

    return Scaffold(
      key: scaffoldKey,
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        backgroundColor: theme.colorScheme.surface,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.menu, color: theme.colorScheme.primary),
          onPressed: () {
            scaffoldKey.currentState?.openDrawer();
          },
        ),
        title: const Logo(height: 45, width: 45, fit: BoxFit.contain),
        centerTitle: true,
        actions: [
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
        ],
      ),
      drawer: Drawer(child: _buildSidebar(context)),
      body: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          _updateStorySectionVisibility();
          _updateHowWorksSectionVisibility();
          return false;
        },
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                child: _buildHeroSection(context, isMobile),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _buildFeaturedHighlightsSection(context, isMobile),
              ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                child: _buildTrustCardsSection(context, isMobile),
              ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: _buildStepIndicatorSection(context, isMobile),
              ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                child: _buildOurStorySection(context, isMobile),
              ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                child: _buildHowWorksSection(context, isMobile),
              ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                child: _buildDownloadSection(context, isMobile),
              ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                child: _buildSuccessStoriesSection(context, isMobile),
              ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                child: _buildFaqSupportSection(context, isMobile),
              ),
              const SizedBox(height: 24),
            ],
          ),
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

  Widget _buildTrustBadges(BuildContext context, bool isMobile) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildBadge('🏆', '10K+ Users', 'Trusted by thousands'),
          const SizedBox(width: 12),
          _buildBadge('✓', 'Verified Safe', 'SSL Encrypted'),
          const SizedBox(width: 12),
          _buildBadge('⭐', '4.8 Rating', 'Highly Rated'),
          const SizedBox(width: 12),
          _buildBadge('🌍', 'Global Network', '150+ Countries'),
        ],
      ),
    );
  }

  Widget _buildBadge(String icon, String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(icon, style: const TextStyle(fontSize: 24)),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
          Text(
            subtitle,
            style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _buildTrustSection(BuildContext context, bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Why Choose Bliss Connect?',
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: isMobile ? 1 : 3,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: isMobile ? 1.3 : 1.2,
          ),
          itemCount: 3,
          itemBuilder: (context, index) {
            final reasons = [
              {
                'icon': Icons.verified_user,
                'title': 'Secure & Verified',
                'desc': 'All employers and agents are verified for your safety',
              },
              {
                'icon': Icons.support_agent,
                'title': '24/7 Support',
                'desc': 'Dedicated support team ready to help anytime',
              },
              {
                'icon': Icons.trending_up,
                'title': 'Success Stories',
                'desc': '10,000+ people found opportunities through us',
              },
            ];
            final reason = reasons[index];
            return _buildReasonCard(context, reason);
          },
        ),
      ],
    );
  }

  Widget _buildReasonCard(BuildContext context, Map<String, dynamic> reason) {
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
          Icon(
            reason['icon'] as IconData,
            color: Theme.of(context).colorScheme.primary,
            size: 36,
          ),
          const SizedBox(height: 12),
          Text(
            reason['title'] as String,
            style: Theme.of(context)
                .textTheme
                .titleSmall
                ?.copyWith(fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            reason['desc'] as String,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: Colors.grey.shade600),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
      ),
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: theme.colorScheme.primary),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(
                  height: 50,
                  child: Logo(height: 50, width: 50, fit: BoxFit.contain),
                ),
                const SizedBox(height: 12),
                Text(
                  'Your Opportunity Portal',
                  style: TextStyle(
                    color: theme.colorScheme.onPrimary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          _sidebarMenuItem(Icons.home, "Home", "/home"),
          _sidebarMenuItem(Icons.work, "Apply Job", "/apply"),
          _sidebarMenuItem(Icons.airplane_ticket,
              "Visa & Ticketing (Unavailable)", "/visaTicketProcessing"),
          _sidebarMenuItem(
              Icons.description, "Travel Documents", "/travel_docs"),
          _sidebarMenuItem(
              Icons.people, "Candidates Portal", "/candidate-login"),
          _sidebarMenuItem(
              Icons.business, "Employers Portal", "/employer-login"),
          _sidebarMenuItem(Icons.security, "Agents Portal", "/agentPortal"),
          _sidebarMenuItem(Icons.message, "Messages", "/messages"),
          _sidebarMenuItem(Icons.help, "Support", "/support"),
          const Divider(color: Colors.white24),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Consumer<ThemeNotifier>(
              builder: (context, themeNotifier, _) {
                return Container(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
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
      onTap: () {
        Navigator.pushNamed(context, route);
        // Close drawer if on mobile
        if (MediaQuery.of(context).size.width < 768) {
          Navigator.pop(context);
        }
      },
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
                backgroundColor: Theme.of(context).colorScheme.primary,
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
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary),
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
    final height = isMobile ? 250.0 : 380.0;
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
        Stack(
          children: [
            Container(
              height: height,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 12,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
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
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: Colors.grey.shade200,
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
                                Colors.transparent,
                                Colors.black.withOpacity(0.35),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 20,
                          right: 20,
                          bottom: 24,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.35),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  bannerTitles[index],
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleLarge
                                      ?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  bannerSubtitles[index],
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(color: Colors.white70),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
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
                    backgroundColor: Colors.black.withOpacity(0.35),
                    shape: const CircleBorder(),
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
                  icon: const Icon(Icons.chevron_right, color: Colors.white),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.black.withOpacity(0.35),
                    shape: const CircleBorder(),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(bannerImages.length, (index) {
            final isActive = index == _currentBannerIndex;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: isActive ? 24 : 8,
              height: 8,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: isActive
                    ? Theme.of(context).colorScheme.primary
                    : Colors.grey.shade400,
                borderRadius: BorderRadius.circular(999),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildHeroSection(BuildContext context, bool isMobile) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            theme.colorScheme.primary,
            theme.colorScheme.primary.withOpacity(0.92),
            theme.colorScheme.secondary.withOpacity(0.94),
          ],
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.primary.withOpacity(0.18),
            blurRadius: 26,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: isMobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeroContent(context),
                const SizedBox(height: 20),
                _buildHeroStatRow(context),
                const SizedBox(height: 20),
                _buildHeroHighlightCards(context, isMobile),
              ],
            )
          : Row(
              children: [
                Expanded(child: _buildHeroContent(context)),
                const SizedBox(width: 24),
                Expanded(child: _buildHeroHighlightCards(context, isMobile)),
              ],
            ),
    );
  }

  Widget _buildHeroContent(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.18),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            'Explore the world',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Global Jobs. Local Jobs. Work Abroad Opportunities.',
          style: theme.textTheme.displayLarge?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            height: 1.05,
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Your journey to verified international recruitment, travel support, and candidate success starts here.',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: Colors.white.withOpacity(0.92),
            height: 1.6,
          ),
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, '/candidate-login'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: theme.colorScheme.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.symmetric(
                  vertical: 16,
                  horizontal: 28,
                ),
              ),
              child: const Text('Candidate Portal'),
            ),
            OutlinedButton(
              onPressed: () => Navigator.pushNamed(context, '/candidate-login'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: BorderSide(color: Colors.white.withOpacity(0.8)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.symmetric(
                  vertical: 16,
                  horizontal: 24,
                ),
              ),
              child: const Text('Sign In'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildHeroStatRow(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        _buildStatChip(context, '320+ Employers'),
        _buildStatChip(context, '1.2K+ Candidates'),
        _buildStatChip(context, '24/7 Support'),
      ],
    );
  }

  Widget _buildStatChip(BuildContext context, String label) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.18),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
      ),
      child: Text(
        label,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildHeroHighlightCards(BuildContext context, bool isMobile) {
    final cards = [
      {
        'icon': Icons.verified,
        'title': 'Verified candidates',
        'subtitle': 'Only approved profiles are listed.',
      },
      {
        'icon': Icons.public,
        'title': 'Global employer network',
        'subtitle': 'Trusted employers across borders.',
      },
      {
        'icon': Icons.lock,
        'title': 'Secure recruitment flow',
        'subtitle': 'Protected candidate journeys.',
      },
      {
        'icon': Icons.location_on,
        'title': 'Visa & travel support',
        'subtitle': 'End-to-end onboarding guidance.',
      },
    ];

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: cards.map((card) {
        return SizedBox(
          width: isMobile ? double.infinity : 180,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.12),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withOpacity(0.12)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    card['icon'] as IconData,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  card['title'] as String,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  card['subtitle'] as String,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.white70,
                        height: 1.6,
                      ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildFeaturedHighlightsSection(BuildContext context, bool isMobile) {
    final theme = Theme.of(context);
    final cards = [
      {
        'icon': Icons.shield,
        'title': 'Verified profiles only',
        'subtitle': 'Every candidate is reviewed and approved before listing.',
      },
      {
        'icon': Icons.track_changes,
        'title': 'End-to-end tracking',
        'subtitle':
            'Follow every step of the recruitment journey with clarity.',
      },
      {
        'icon': Icons.workspace_premium,
        'title': 'Premium employer access',
        'subtitle': 'Only trusted employers can review candidate profiles.',
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: cards.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isMobile ? 1 : 3,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: isMobile ? 2.3 : 1.35,
      ),
      itemBuilder: (context, index) {
        final card = cards[index];
        return Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.grey.withOpacity(0.18)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 20,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  card['icon'] as IconData,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      card['title'] as String,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      card['subtitle'] as String,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.78),
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTrustCardsSection(BuildContext context, bool isMobile) {
    final reasons = [
      {
        'icon': Icons.verified_user,
        'title': 'Verified Recruitment',
        'desc':
            'Candidates and employers are matched through vetted opportunities and verified profiles.',
      },
      {
        'icon': Icons.lock,
        'title': 'Secure Candidate Data',
        'desc':
            'Your documents and information are protected with secure candidate accounts.',
      },
      {
        'icon': Icons.trending_up,
        'title': 'Transparent Progress',
        'desc':
            'Real-time updates make it easy to track application, interview, visa, and deployment status.',
      },
      {
        'icon': Icons.headset_mic,
        'title': 'Dedicated Support',
        'desc':
            'Live support and official communications are available to guide candidates at every stage.',
      },
    ];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: reasons.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isMobile ? 1 : 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: isMobile ? 1.1 : 2.2,
      ),
      itemBuilder: (context, index) {
        final reason = reasons[index];
        return Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.grey.withOpacity(0.15)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 14,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color:
                      Theme.of(context).colorScheme.primary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  reason['icon'] as IconData,
                  color: Theme.of(context).colorScheme.primary,
                  size: 28,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      reason['title'] as String,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      reason['desc'] as String,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey.shade700,
                            height: 1.6,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStepIndicatorSection(BuildContext context, bool isMobile) {
    final steps = [
      'Apply',
      'Register',
      'Verify',
      'Match',
      'Interview',
      'Offer',
    ];
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.withOpacity(0.15)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'How Bliss Connect Works',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 10),
          Text(
            'Your journey from application to international employment.',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 18),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(steps.length, (index) {
                return Container(
                  width: 120,
                  margin:
                      EdgeInsets.only(right: index < steps.length - 1 ? 12 : 0),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
                  decoration: BoxDecoration(
                    color:
                        Theme.of(context).colorScheme.primary.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: Theme.of(context)
                            .colorScheme
                            .primary
                            .withOpacity(0.16)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        child: Text(
                          '${index + 1}',
                          style: const TextStyle(
                              color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        steps[index],
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDownloadSection(BuildContext context, bool isMobile) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.withOpacity(0.15)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: isMobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDownloadText(context),
                const SizedBox(height: 18),
                _buildQrDownloadCard(context),
              ],
            )
          : Row(
              children: [
                Expanded(child: _buildDownloadText(context)),
                const SizedBox(width: 20),
                _buildQrDownloadCard(context),
              ],
            ),
    );
  }

  Widget _buildDownloadText(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Download Bliss Connect',
          style:
              theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        Text(
          'Get the latest Android app directly to your device. Works offline and on slow networks.',
          style: theme.textTheme.bodyMedium?.copyWith(height: 1.6),
        ),
        const SizedBox(height: 18),
        _buildDownloadFeature(context, 'Works on Android 6.0+'),
        _buildDownloadFeature(context, 'Fast, lightweight download'),
        _buildDownloadFeature(context, 'Auto-updates from backend'),
        _buildDownloadFeature(context, 'No Play Store required'),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: () => Navigator.pushNamed(context, '/support'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          child: const Text('Download APK Now'),
        ),
      ],
    );
  }

  Widget _buildDownloadFeature(BuildContext context, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(Icons.check_circle,
              color: Theme.of(context).colorScheme.primary, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQrDownloadCard(BuildContext context) {
    return Container(
      width: 250,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.withOpacity(0.12)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 16,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          const Icon(Icons.qr_code_2, size: 82, color: Colors.black54),
          const SizedBox(height: 18),
          Text(
            'Scan to Download',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          Text(
            'Visit: https://backened_server_1.onrender.com/downloads',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey.shade600,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessStoriesSection(BuildContext context, bool isMobile) {
    final stories = [
      {
        'name': 'Njeri N.',
        'subtitle':
            'The platform helped her access verified employers and travel documentation quickly.'
      },
      {
        'name': 'Lina O.',
        'subtitle':
            'She secured an international contract with full guidance from Bliss Connect.'
      },
      {
        'name': 'Muthoni T.',
        'subtitle':
            'A seamless transition into a new career abroad with clear communication.'
      },
      {
        'name': 'Amina M.',
        'subtitle':
            'Found a trusted overseas employer and completed her travel expectations with ease.'
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Success Stories',
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Text(
          'Real candidates. Real journeys. Real opportunities.',
          style: Theme.of(context)
              .textTheme
              .bodyMedium
              ?.copyWith(color: Colors.grey.shade700),
        ),
        const SizedBox(height: 18),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: stories.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: isMobile ? 1 : 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.15,
          ),
          itemBuilder: (context, index) {
            final story = stories[index];
            return Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.grey.withOpacity(0.15)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 14,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius:
                          const BorderRadius.vertical(top: Radius.circular(24)),
                      child: Image.asset(
                        bannerImages[index % bannerImages.length],
                        fit: BoxFit.cover,
                        width: double.infinity,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          story['name'] as String,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          story['subtitle'] as String,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.grey.shade700,
                                    height: 1.5,
                                  ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 18),
        Center(
          child: ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18)),
            ),
            child: const Text('View All Success Stories'),
          ),
        ),
      ],
    );
  }

  Widget _buildFaqSupportSection(BuildContext context, bool isMobile) {
    final faqs = [
      {
        'question': 'How do I apply for a job?',
        'answer':
            'Use the Apply Job button, complete the form, and track your application through Bliss Connect.',
      },
      {
        'question': 'Can employers find verified candidates here?',
        'answer':
            'Yes. Employers can register, review candidate profiles, schedule interviews, and manage hires.',
      },
      {
        'question': 'How do I reach support?',
        'answer':
            'Use the AI Support Widget below or email blssspprteam@gmail.com.',
      },
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.withOpacity(0.15)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: isMobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildFaqContent(context, faqs),
                const SizedBox(height: 20),
                _buildSupportCard(context),
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildFaqContent(context, faqs)),
                const SizedBox(width: 20),
                Expanded(child: _buildSupportCard(context)),
              ],
            ),
    );
  }

  Widget _buildFaqContent(
      BuildContext context, List<Map<String, String>> faqs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Frequently Asked Questions',
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 14),
        ...faqs.map((faq) {
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  faq['question']!,
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(
                  faq['answer']!,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: Colors.grey.shade700),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildSupportCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Support & Live Help',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Text(
            'Quick help from Bliss Connect support plus an AI-guided chat widget for immediate answers.',
            style:
                Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.6),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(Icons.flash_on,
                  color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 10),
              Expanded(
                  child: Text('Answers in seconds',
                      style: Theme.of(context).textTheme.bodyMedium)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.attach_file,
                  color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 10),
              Expanded(
                  child: Text('File uploads & attachments',
                      style: Theme.of(context).textTheme.bodyMedium)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.support_agent,
                  color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 10),
              Expanded(
                  child: Text('24/7 candidate, employer, admin help',
                      style: Theme.of(context).textTheme.bodyMedium)),
            ],
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.email),
            label: const Text('Email blssspprteam@gmail.com'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.primary,
              side: BorderSide(
                  color:
                      Theme.of(context).colorScheme.primary.withOpacity(0.3)),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAccessGrid(bool isMobile) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: navItems.map((item) {
        return SizedBox(
          width: isMobile ? double.infinity : 140,
          height: 100,
          child: _buildQuickAccessCard(item),
        );
      }).toList(),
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
