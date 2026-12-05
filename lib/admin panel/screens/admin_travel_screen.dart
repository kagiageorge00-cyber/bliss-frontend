import 'package:flutter/material.dart';
import '../widgets/admin_panel_widgets.dart';

class AdminTravelScreen extends StatelessWidget {
  const AdminTravelScreen({super.key});

  @override
  Widget build(BuildContext context) => const AdminUnavailableModule(
        title: 'Travel Operations',
        message:
            'Flight, hotel, and itinerary records are not connected to this admin module yet.',
      );
}
