import 'package:flutter/material.dart';
import 'package:bliss_mobile/theme.dart';
import 'apply_job_theme.dart';
import 'job_application_form_screen.dart';

class JobApplicationChoiceScreen extends StatelessWidget {
  final String? jobId;
  final Map<String, dynamic>? jobData;

  const JobApplicationChoiceScreen({super.key, this.jobId, this.jobData});

  @override
  Widget build(BuildContext context) {
    final selectedJobId = jobId ?? '';
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    return Theme(
      data: ApplyJobTheme.theme(context),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Apply for Job'),
          centerTitle: true,
          elevation: 0,
        ),
        body: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Section
              Container(
                margin: const EdgeInsets.only(bottom: 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Choose Your Application Type',
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: isDark
                                    ? const Color(0xFFEAF8EE)
                                    : const Color(0xFF163128),
                              ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Select the application route that best matches your target role and location.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: isDark ? Colors.grey[300] : Colors.grey[600],
                          ),
                    ),
                  ],
                ),
              ),

              // Local Application Card
              _buildApplicationCard(
                context: context,
                title: 'Local Job Application',
                description:
                    'Apply for positions available in your current country',
                icon: Icons.location_on_rounded,
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => JobApplicationFormScreen(
                        jobId: selectedJobId,
                        isInternational: false,
                        jobData: jobData,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),

              // International Application Card
              _buildApplicationCard(
                context: context,
                title: 'International Job Application',
                description: 'Apply for international opportunities abroad',
                icon: Icons.public_rounded,
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => JobApplicationFormScreen(
                        jobId: selectedJobId,
                        isInternational: true,
                        jobData: jobData,
                      ),
                    ),
                  );
                },
                isSecondary: true,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildApplicationCard({
    required BuildContext context,
    required String title,
    required String description,
    required IconData icon,
    required VoidCallback onPressed,
    bool isSecondary = false,
  }) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    return Card(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icon and Title Row
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isSecondary
                            ? BrandColors.blue.withOpacity(0.1)
                            : BrandColors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        icon,
                        color:
                            isSecondary ? BrandColors.blue : BrandColors.green,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_rounded,
                      color: isSecondary ? BrandColors.blue : BrandColors.green,
                      size: 20,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Description
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: isDark ? Colors.grey[300] : Colors.grey[600],
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
