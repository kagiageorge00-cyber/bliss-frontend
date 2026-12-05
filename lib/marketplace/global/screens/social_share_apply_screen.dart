import 'package:flutter/material.dart';

import '../services/global_marketplace_service.dart';

/// Resolves the job attached to a social post, then enters the same application
/// route used by the global marketplace's Apply button.
class SocialShareApplyScreen extends StatefulWidget {
  const SocialShareApplyScreen({super.key, required this.jobId});

  final String jobId;

  @override
  State<SocialShareApplyScreen> createState() => _SocialShareApplyScreenState();
}

class _SocialShareApplyScreenState extends State<SocialShareApplyScreen> {
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _openApplication());
  }

  Future<void> _openApplication() async {
    final jobId = widget.jobId.trim();
    if (jobId.isEmpty) {
      setState(() => _error = 'This post does not have a valid job attached.');
      return;
    }

    final job = await GlobalMarketplaceService().getJob(jobId);
    if (!mounted) return;
    if (job == null || job.id != jobId) {
      setState(() => _error = 'This job is no longer available.');
      return;
    }

    Navigator.of(context).pushReplacementNamed(
      '/jobApplication',
      arguments: {
        'jobId': job.id,
        'isInternational': job.isInternational,
        'jobData': {
          'jobId': job.id,
          'jobTitle': job.title,
          'employerName': job.employer,
          'postedBy': job.postedByLabel,
          'posterType': job.posterType,
          'country': job.country,
          'city': job.city,
          'salary': job.salaryLabel,
          'employmentType': job.employmentType,
          'jobCategory': job.jobCategory,
          'vacancies': job.vacancies,
          'deadline': job.deadline,
        },
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: _error == null
            ? const CircularProgressIndicator()
            : Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_error!, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil(
                        '/',
                        (route) => false,
                      ),
                      child: const Text('Return to Bliss Connect'),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
