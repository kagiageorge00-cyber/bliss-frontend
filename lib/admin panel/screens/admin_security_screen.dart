import 'package:flutter/material.dart';
import '../widgets/admin_panel_widgets.dart';

class AdminSecurityScreen extends StatelessWidget {
  const AdminSecurityScreen({super.key});

  @override
  Widget build(BuildContext context) => const AdminUnavailableModule(
        title: 'Security & Compliance',
        message:
            'Security incidents, access logs, and compliance checks are not connected to a live service yet.',
      );
}
