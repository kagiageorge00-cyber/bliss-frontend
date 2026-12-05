import 'package:flutter/material.dart';
import '../widgets/admin_panel_widgets.dart';

class AdminSupportScreen extends StatelessWidget {
  const AdminSupportScreen({super.key});

  @override
  Widget build(BuildContext context) => const AdminUnavailableModule(
        title: 'Support Desk',
        message:
            'Support tickets and response-time metrics are not connected to this admin module yet.',
      );
}
