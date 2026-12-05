import 'package:flutter/material.dart';
import 'apply_job_theme.dart';
import 'job_application_choice_screen.dart';
import 'job_application_form_screen.dart';

class JobApplicationPageScreen extends StatefulWidget {
  static const routeName = '/jobApplication';

  const JobApplicationPageScreen({super.key});

  @override
  State<JobApplicationPageScreen> createState() =>
      _JobApplicationPageScreenState();
}

class _JobApplicationPageScreenState extends State<JobApplicationPageScreen> {
  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final jobId = args?['jobId']?.toString() ?? '';
    final jobData = args?['jobData'] as Map<String, dynamic>?;
    final isInternationalArg = args?['isInternational'];
    final bool? isInternational = isInternationalArg is bool
        ? isInternationalArg
        : isInternationalArg != null
            ? isInternationalArg.toString().toLowerCase() == 'true'
            : null;

    return Theme(
      data: ApplyJobTheme.theme(context),
      child: isInternational != null
          ? JobApplicationFormScreen(
              jobId: jobId,
              isInternational: isInternational,
              jobData: jobData,
            )
          : JobApplicationChoiceScreen(
              jobId: jobId,
              jobData: jobData,
            ),
    );
  }
}
