import 'package:flutter/material.dart';

import '../models/agent_model.dart';

class AgentMarketingScreen extends StatelessWidget {
  const AgentMarketingScreen({super.key, required this.profile});

  final AgentProfile profile;

  @override
  Widget build(BuildContext context) {
    final items = <Map<String, String>>[
      {
        'title': 'Referral link',
        'value': 'https://blissconnect.com/apply?ref=${profile.agentCode}'
      },
      {
        'title': 'Referral QR code',
        'value': 'Scan to share your personal agent link'
      },
      {
        'title': 'Referral poster',
        'value': 'Download professional recruitment posters'
      },
      {
        'title': 'Training materials',
        'value': 'Guide to onboarding candidates and employers'
      },
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Marketing Center')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final item = items[index];
          return Card(
            child: ListTile(
              title: Text(item['title'] ?? ''),
              subtitle: Text(item['value'] ?? ''),
              trailing: const Icon(Icons.download_outlined),
            ),
          );
        },
      ),
    );
  }
}
