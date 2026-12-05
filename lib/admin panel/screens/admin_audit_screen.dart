import 'package:flutter/material.dart';
import '../widgets/admin_panel_widgets.dart';

class AdminAuditScreen extends StatelessWidget {
  const AdminAuditScreen({super.key});

  @override
  Widget build(BuildContext context) => const AdminUnavailableModule(
        title: 'Audit & Compliance',
        message:
            'System audit logs and compliance records are not connected to a verified audit service yet.',
      );
}
