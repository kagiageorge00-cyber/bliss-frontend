import 'package:flutter/material.dart';
import '../services/visa_service.dart';

class VisaProcessingScreen extends StatefulWidget {
  const VisaProcessingScreen({super.key});

  @override
  State<VisaProcessingScreen> createState() => _VisaProcessingScreenState();
}

class _VisaProcessingScreenState extends State<VisaProcessingScreen> {
  final VisaService _visaService = VisaService();
  final List<Map<String, dynamic>> _visas = [];
  bool _loading = false;
  String _message = '';

  @override
  void initState() {
    super.initState();
    _loadVisas();
  }

  Future<void> _loadVisas() async {
    setState(() => _loading = true);
    final result = await _visaService.getVisaRecords();
    if (!mounted) return;
    if (result['success'] == true) {
      setState(() {
        _visas.clear();
        for (final visa in result['visas'] as List) {
          _visas.add({
            'name': visa.candidateId,
            'country': visa.country,
            'stage': visa.status,
            'progress': 0.5,
          });
        }
      });
    } else {
      setState(() => _message = result['error'] ?? 'Unable to load visas');
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Visa Processing')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Visa Operations',
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(
                        'Monitor required approvals, uploaded documents, and embassy timelines.'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (_message.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child:
                    Text(_message, style: const TextStyle(color: Colors.blue)),
              ),
            if (_loading)
              const Center(child: CircularProgressIndicator())
            else
              ..._visas.map((visa) => Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(visa['name'] as String,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                              Text(visa['country'] as String),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(visa['stage'] as String),
                          const SizedBox(height: 8),
                          LinearProgressIndicator(
                              value: visa['progress'] as double),
                        ],
                      ),
                    ),
                  )),
          ],
        ),
      ),
    );
  }
}
