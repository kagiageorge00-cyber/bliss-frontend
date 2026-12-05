import 'package:flutter/material.dart';
import 'package:bliss_mobile/staff_portal/services/staff_api_service.dart';

class StaffApplicationReviewScreen extends StatefulWidget {
  const StaffApplicationReviewScreen({super.key});

  @override
  State<StaffApplicationReviewScreen> createState() =>
      _StaffApplicationReviewScreenState();
}

class _StaffApplicationReviewScreenState
    extends State<StaffApplicationReviewScreen> {
  late Future<List<Map<String, dynamic>>> _applicationsFuture;

  @override
  void initState() {
    super.initState();
    _applicationsFuture = StaffApiService.fetchApplications();
  }

  String _readableLabel(String key) {
    final spaced = key
        .replaceAllMapped(
          RegExp(r'([a-z0-9])([A-Z])'),
          (match) => '${match[1]} ${match[2]}',
        )
        .replaceAll('_', ' ');
    if (spaced.isEmpty) return spaced;
    return '${spaced[0].toUpperCase()}${spaced.substring(1)}';
  }

  String _displayValue(dynamic value) {
    if (value == null) return '—';
    if (value is Map) {
      return value.entries
          .map((entry) =>
              '${_readableLabel(entry.key.toString())}: ${_displayValue(entry.value)}')
          .join('\n');
    }
    if (value is Iterable) {
      return value.map(_displayValue).join(', ');
    }
    return value.toString();
  }

  String _applicationTitle(Map<String, dynamic> application) {
    final candidate = application['candidate'];
    final candidateMap = candidate is Map ? candidate : const {};
    final job = application['job'];
    final jobMap = job is Map ? job : const {};
    final name = application['candidateName'] ??
        application['fullName'] ??
        application['name'] ??
        candidateMap['fullName'] ??
        candidateMap['name'];
    final position = application['jobTitle'] ??
        application['position'] ??
        jobMap['title'] ??
        jobMap['position'];
    final parts = [name, position]
        .where((value) => value != null && value.toString().trim().isNotEmpty)
        .map((value) => value.toString().trim())
        .toList();
    return parts.isEmpty ? 'Application' : parts.join(' • ');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Application Review')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _applicationsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Unable to load applications: ${snapshot.error}'),
              ),
            );
          }

          final applications = snapshot.data ?? const [];
          if (applications.isEmpty) {
            return const Center(child: Text('No applications to review.'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: applications.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final application = applications[index];
              final status = application['status']?.toString();
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _applicationTitle(application),
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      if (status != null && status.trim().isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Chip(label: Text(status)),
                      ],
                      const Divider(height: 24),
                      ...application.entries.map((entry) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: SelectableText.rich(
                              TextSpan(
                                style: Theme.of(context).textTheme.bodyMedium,
                                children: [
                                  TextSpan(
                                    text: '${_readableLabel(entry.key)}: ',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  TextSpan(text: _displayValue(entry.value)),
                                ],
                              ),
                            ),
                          )),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
