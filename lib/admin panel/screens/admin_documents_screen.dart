import 'package:flutter/material.dart';
import '../widgets/admin_panel_widgets.dart';

class AdminDocumentsScreen extends StatelessWidget {
  const AdminDocumentsScreen({super.key});

  @override
  Widget build(BuildContext context) => const AdminUnavailableModule(
        title: 'Document Management',
        message:
            'Document review queues and compliance file counts are not connected to live records yet.',
      );
}
