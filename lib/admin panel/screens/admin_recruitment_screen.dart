import 'package:flutter/material.dart';
import '../widgets/admin_panel_widgets.dart';

class AdminRecruitmentScreen extends StatelessWidget {
  const AdminRecruitmentScreen({super.key});

  @override
  Widget build(BuildContext context) => const AdminUnavailableModule(
        title: 'Recruitment Operations',
        message:
            'Recruitment pipeline, recruiter assignments, and interview metrics are not connected to live data yet.',
      );
}
