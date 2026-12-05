import 'package:flutter/material.dart';
import '../widgets/admin_panel_widgets.dart';

class AdminAnalyticsScreen extends StatelessWidget {
  const AdminAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) => const AdminUnavailableModule(
        title: 'Analytics & Performance',
        message:
            'Analytics and KPI data are not connected to a reporting service yet.',
      );
}
