import 'package:flutter/material.dart';
import 'package:bliss_mobile/candidate_portal/auth/candidate_auth_service.dart';
import 'package:bliss_mobile/candidate_portal/models/candidate_model.dart';
import 'package:bliss_mobile/candidate_portal/services/api_service.dart';

class ApplicationScreen extends StatefulWidget {
  const ApplicationScreen({super.key});

  @override
  State<ApplicationScreen> createState() => _ApplicationScreenState();
}

class _ApplicationScreenState extends State<ApplicationScreen> {
  bool _loading = true;
  List<ApplicationRecord> _applications = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final candidateCode = CandidateAuthService.instance.currentCandidateId;
      final list =
          await ApiService.getApplications(candidateCode: candidateCode);
      if (!mounted) return;
      setState(() => _applications = list);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Applications')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : _applications.isEmpty
                  ? const Center(child: Text('No applications found.'))
                  : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _applications.length,
                  itemBuilder: (_, i) {
                    final application = _applications[i];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    application.position,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Chip(label: Text(application.status)),
                              ],
                            ),
                            const SizedBox(height: 8),
                            _detailRow('Country', application.country),
                            _detailRow('Salary', application.salary),
                            _detailRow('Applied', application.appliedOn),
                            if (application.jobDetails.isNotEmpty) ...[
                              const Divider(height: 24),
                              Text(
                                'Job details',
                                style: Theme.of(context).textTheme.titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 8),
                              ...application.jobDetails.entries
                                  .where((entry) =>
                                      !_isMediaOrUrlField(entry.key) &&
                                      _displayValue(entry.value).isNotEmpty)
                                  .map(
                                (entry) => _detailRow(
                                  _label(entry.key),
                                  _displayValue(entry.value),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }

  Widget _detailRow(String label, String value) {
    if (value.trim().isEmpty || value == 'null') return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text('$label: $value'),
    );
  }

  String _label(String key) {
    final spaced = key.replaceAllMapped(
      RegExp(r'([a-z0-9])([A-Z])'),
      (match) => '${match[1]} ${match[2]}',
    ).replaceAll('_', ' ');
    return spaced.isEmpty
        ? spaced
        : '${spaced[0].toUpperCase()}${spaced.substring(1)}';
  }

  String _displayValue(dynamic value) {
    if (value == null) return '';
    if (value is String &&
        RegExp(r'^https?://', caseSensitive: false).hasMatch(value.trim())) {
      return '';
    }
    if (value is Map) {
      return value.entries
          .where((entry) => !_isMediaOrUrlField(entry.key.toString()))
          .map((entry) => '${_label(entry.key.toString())}: ${_displayValue(entry.value)}')
          .where((item) => !item.endsWith(': '))
          .join(', ');
    }
    if (value is Iterable) {
      return value.map(_displayValue).where((item) => item.isNotEmpty).join(', ');
    }
    return value.toString();
  }

  bool _isMediaOrUrlField(String key) {
    final normalized = key.toLowerCase().replaceAll(RegExp(r'[_-]'), '');
    return normalized.contains('image') ||
        normalized.contains('photo') ||
        normalized.contains('picture') ||
        normalized.contains('avatar') ||
        normalized.contains('logo') ||
        normalized.contains('banner') ||
        normalized.contains('cover') ||
        normalized.endsWith('url');
  }
}
