import 'package:flutter/material.dart';
import '../widgets/admin_panel_widgets.dart';

class AdminReportsScreen extends StatelessWidget {
  const AdminReportsScreen({super.key});

  @override
  Widget build(BuildContext context) => const AdminUnavailableModule(
        title: 'Reports & Insights',
        message:
            'Report generation and scheduled exports are not connected to live reporting data yet.',
      );
}
