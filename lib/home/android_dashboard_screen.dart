import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:bliss_mobile/theme_notifier.dart';

class AndroidDashboardScreen extends StatefulWidget {
  const AndroidDashboardScreen({super.key});

  @override
  State<AndroidDashboardScreen> createState() => _AndroidDashboardScreenState();
}

class _AndroidDashboardScreenState extends State<AndroidDashboardScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  static const _teal = Color(0xFF22B89A);
  static const _services = [
    _DashboardAction('Apply for jobs', Icons.assignment_outlined,
        Color(0xFF15A88A), '/apply'),
    _DashboardAction('Find jobs', Icons.work_outline, Color(0xFF2878D0),
        '/global-marketplace'),
    _DashboardAction('Candidate portal', Icons.people_outline,
        Color(0xFF4778B8), '/candidate-login'),
    _DashboardAction('My profile', Icons.person_outline, Color(0xFF4778B8),
        '/candidate-portal'),
    _DashboardAction('Agents portal', Icons.support_agent_outlined,
        Color(0xFF7A66C2), '/agentPortal'),
    _DashboardAction('Employers portal', Icons.business_outlined,
        Color(0xFF43826D), '/employer-login'),
    _DashboardAction('Appointments', Icons.event_available_outlined,
        Color(0xFF159C9A), '/office-appointment'),
    _DashboardAction(
        'Support', Icons.support_agent_outlined, Color(0xFFDA7656), '/support'),
    _DashboardAction(
        'Visa services (Unavailable)',
        Icons.airplane_ticket_outlined,
        Color(0xFF8C64C8),
        '/visaTicketProcessing'),
    _DashboardAction('Flights and holidays (Unavailable)',
        Icons.flight_takeoff_outlined, Color(0xFF8C64C8), '/travelPortal'),
    _DashboardAction('Travel documents', Icons.folder_open_outlined,
        Color(0xFFE09831), '/travel_docs'),
    _DashboardAction('Candidate hub', Icons.groups_2_outlined,
        Color(0xFF7A66C2), '/candidate-marketplace'),
    _DashboardAction('Staff portal', Icons.admin_panel_settings_outlined,
        Color(0xFF4778B8), '/staffPortal'),
    _DashboardAction('Admin portal', Icons.shield_outlined, Color(0xFFDA7656),
        '/admin/login'),
  ];

  void _open(String route) => Navigator.of(context).pushNamed(route);

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: colorScheme.surface,
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Image.asset(
                      'assets/images/logo.png',
                      height: 42,
                      width: 180,
                      fit: BoxFit.contain,
                      alignment: Alignment.centerLeft,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'More Bliss Connect services',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  children: _services.skip(8).map((service) {
                    return ListTile(
                      leading: Icon(service.icon, color: service.color),
                      title: Text(service.label),
                      onTap: () {
                        Navigator.pop(context);
                        _open(service.route);
                      },
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _buildHeader()),
            SliverToBoxAdapter(child: _buildWelcome()),
            SliverToBoxAdapter(child: _buildServices()),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildHeader() => Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
        child: Row(
          children: [
            IconButton(
              tooltip: 'Open services menu',
              onPressed: () => _scaffoldKey.currentState?.openDrawer(),
              icon: const Icon(Icons.menu_rounded),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Image.asset(
                'assets/images/logo.png',
                height: 42,
                fit: BoxFit.contain,
                alignment: Alignment.centerLeft,
              ),
            ),
            IconButton(
              onPressed: () => Provider.of<ThemeNotifier>(
                context,
                listen: false,
              ).toggleTheme(),
              tooltip: Theme.of(context).brightness == Brightness.dark
                  ? 'Switch to light theme'
                  : 'Switch to dark theme',
              icon: Icon(
                Theme.of(context).brightness == Brightness.dark
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
              ),
            ),
            IconButton(
              onPressed: () => _open('/messages'),
              tooltip: 'Messages and support',
              icon: const Icon(Icons.chat_bubble_outline_rounded),
            ),
          ],
        ),
      );

  Widget _buildWelcome() => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome to Bliss Connect',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              'Opportunities, connected.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      );

  Widget _buildServices() {
    final services = _services.take(8).toList(growable: false);
    final crossAxisCount = MediaQuery.sizeOf(context).width >= 600 ? 5 : 4;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: services.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: 4,
          mainAxisSpacing: 4,
          mainAxisExtent: 92,
        ),
        itemBuilder: (context, index) {
          final service = services[index];
          return InkWell(
            onTap: () => _open(service.route),
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(service.icon, size: 30, color: service.color),
                  const SizedBox(height: 7),
                  Text(
                    service.label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBottomBar() => BottomAppBar(
        child: SizedBox(
          height: 58,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _bottomItem(Icons.home_outlined, 'Home', null, true),
              _bottomItem(
                Icons.travel_explore_outlined,
                'Jobs',
                '/global-marketplace',
              ),
              _bottomItem(
                Icons.person_outline_rounded,
                'Portal',
                '/candidate-portal',
              ),
            ],
          ),
        ),
      );

  Widget _bottomItem(
    IconData icon,
    String label,
    String? route, [
    bool active = false,
  ]) =>
      Expanded(
        child: InkWell(
          onTap: active ? null : () => _open(route!),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 20,
                color: active
                    ? _teal
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: 3),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  color: active
                      ? Theme.of(context).colorScheme.onSurface
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      );
}

class _DashboardAction {
  const _DashboardAction(this.label, this.icon, this.color, this.route);

  final String label;
  final IconData icon;
  final Color color;
  final String route;
}
