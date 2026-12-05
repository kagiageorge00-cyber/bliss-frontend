import 'package:flutter/material.dart';
import 'package:bliss_mobile/candidate_portal/services/api_service.dart';
import 'package:bliss_mobile/candidate_portal/widgets/progress_stepper.dart';

class ProgressTrackerScreen extends StatefulWidget {
  const ProgressTrackerScreen({super.key});

  @override
  State<ProgressTrackerScreen> createState() => _ProgressTrackerScreenState();
}

class _ProgressTrackerScreenState extends State<ProgressTrackerScreen> {
  int _progress = 0;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final progress = await ApiService.getProgress();
      if (!mounted) return;
      setState(() => _progress = progress);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final steps = [
      'Account created',
      'Application posted to the marketplace',
      'Waiting for employer',
      'Interview scheduled',
      'Waiting for deployment',
      'Waiting for visa',
      'Waiting for ticket',
      'Contract active',
    ];
    final currentStep = (_progress / 100 * (steps.length - 1)).round();

    return Scaffold(
      appBar: AppBar(title: const Text('Progress tracker')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your application journey',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            const Text(
                'Track the milestones of your hiring journey in real time.'),
            const SizedBox(height: 20),
            if (_loading)
              const Center(child: CircularProgressIndicator())
            else
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Current progress: $_progress%'),
                      const SizedBox(height: 12),
                      if (_error != null)
                        Text(_error!, style: const TextStyle(color: Colors.red))
                      else
                        ProgressStepperWidget(
                            steps: steps,
                            currentStep:
                                currentStep.clamp(0, steps.length - 1)),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
