import 'package:flutter/material.dart';
import 'package:bliss_mobile/visa_ticket_holidays/screens/travel_dashboard_screen.dart';
import 'package:bliss_mobile/visa_ticket_holidays/screens/visa_application_screen.dart';
import 'package:bliss_mobile/widgets/service_unavailable_screen.dart';

class TravelPortalShell extends StatefulWidget {
  const TravelPortalShell({super.key});

  @override
  State<TravelPortalShell> createState() => _TravelPortalShellState();
}

class _TravelPortalShellState extends State<TravelPortalShell> {
  int _index = 0;

  final List<Widget> _pages = const [
    TravelDashboardScreen(),
    VisaApplicationScreen(),
    ServiceUnavailableScreen(
      serviceName: 'Flights',
      icon: Icons.flight_takeoff_outlined,
    ),
    ServiceUnavailableScreen(
      serviceName: 'Holiday packages',
      icon: Icons.beach_access_outlined,
    ),
    ServiceUnavailableScreen(
      serviceName: 'Travel documents',
      icon: Icons.folder_open_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.dashboard_outlined), label: 'Dashboard'),
          NavigationDestination(
              icon: Icon(Icons.description_outlined), label: 'Visa'),
          NavigationDestination(
              icon: Icon(Icons.flight_takeoff_outlined), label: 'Flights'),
          NavigationDestination(
              icon: Icon(Icons.beach_access_outlined), label: 'Holidays'),
          NavigationDestination(
              icon: Icon(Icons.folder_open_outlined), label: 'Docs'),
        ],
      ),
    );
  }
}
