import 'package:flutter/material.dart';
import '../widgets/admin_panel_widgets.dart';

class AdminSettingsScreen extends StatelessWidget {
  const AdminSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) => const AdminUnavailableModule(
        title: 'System Settings',
        message:
            'Administrative configuration and system status are not connected to live settings yet.',
      );
}
