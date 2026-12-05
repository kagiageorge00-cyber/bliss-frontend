import 'package:flutter/material.dart';

import '../models/agent_model.dart';

class AgentTrackingScreen extends StatelessWidget {
  const AgentTrackingScreen({super.key, required this.profile});

  final AgentProfile profile;

  @override
  Widget build(BuildContext context) {
    final items = <Map<String, String>>[
      {
        'name': 'James Otieno',
        'code': 'CND-001',
        'status': 'Interview scheduled'
      },
      {'name': 'Mary Wambua', 'code': 'CND-002', 'status': 'Verified'},
      {
        'name': 'Benson Kiplagat',
        'code': 'EMP-001',
        'status': 'Deployment paid'
      },
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Tracking Center')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final item = items[index];
          return Card(
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.person_outline)),
              title: Text(item['name'] ?? ''),
              subtitle: Text('${item['code']} • ${item['status']}'),
              trailing: const Icon(Icons.chevron_right),
            ),
          );
        },
      ),
    );
  }
}
