import 'package:flutter/material.dart';

import '../models/agent_model.dart';

class AgentAnalyticsScreen extends StatelessWidget {
  const AgentAnalyticsScreen({super.key, required this.profile});

  final AgentProfile profile;

  @override
  Widget build(BuildContext context) {
    final metrics = <Map<String, dynamic>>[
      {'label': 'Candidate conversion rate', 'value': '72%'},
      {'label': 'Employer conversion rate', 'value': '64%'},
      {'label': 'Interview success rate', 'value': '88%'},
      {'label': 'Deployment success rate', 'value': '81%'},
      {'label': 'Average monthly earnings', 'value': 'KES 145,000'},
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Performance Analytics')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: metrics.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final item = metrics[index];
          return Card(
            child: ListTile(
              title: Text(item['label'] as String),
              trailing: Text(item['value'] as String,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          );
        },
      ),
    );
  }
}
