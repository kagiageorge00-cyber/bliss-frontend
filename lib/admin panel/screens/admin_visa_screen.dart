import 'package:flutter/material.dart';
import '../widgets/admin_panel_widgets.dart';

class AdminVisaScreen extends StatelessWidget {
  const AdminVisaScreen({super.key});

  @override
  Widget build(BuildContext context) => const AdminUnavailableModule(
        title: 'Visa Processing',
        message:
            'Visa case records, document reviews, and embassy appointments are not connected to live data yet.',
      );
}
