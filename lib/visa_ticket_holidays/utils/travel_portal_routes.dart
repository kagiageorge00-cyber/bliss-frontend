import 'package:flutter/material.dart';
import 'package:bliss_mobile/visa_ticket_holidays/screens/travel_portal_shell.dart';

class TravelPortalRoutes {
  static const String shell = '/travel-portal-shell';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case shell:
        return MaterialPageRoute(builder: (_) => const TravelPortalShell());
      default:
        return MaterialPageRoute(builder: (_) => const TravelPortalShell());
    }
  }
}
