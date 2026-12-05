import 'package:flutter/material.dart';

import '../models/agent_model.dart';
import '../services/agent_service.dart';
import 'agent_register_lead_screen.dart';

class AgentReferralsScreen extends StatefulWidget {
  const AgentReferralsScreen({super.key, required this.profile});

  final AgentProfile profile;

  @override
  State<AgentReferralsScreen> createState() => _AgentReferralsScreenState();
}

class _AgentReferralsScreenState extends State<AgentReferralsScreen> {
  final AgentService _service = AgentService();
  List<AgentReferral> _referrals = const <AgentReferral>[];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final referrals = await _service.loadReferrals();
    if (!mounted) return;
    setState(() {
      _referrals = referrals;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Referrals'),
        actions: [
          IconButton(
            tooltip: 'Register candidate or employer',
            onPressed: () async {
              final refreshed = await Navigator.of(context).push<bool>(
                MaterialPageRoute(
                  builder: (_) =>
                      AgentRegisterLeadScreen(profile: widget.profile),
                ),
              );
              if (refreshed == true) {
                await _load();
              }
            },
            icon: const Icon(Icons.person_add_alt_1_outlined),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _referrals.isEmpty ? 1 : _referrals.length,
              itemBuilder: (context, index) {
                if (_referrals.isEmpty) {
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          const Text('No referrals yet',
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          Text(
                              'Use the add button to register a candidate or employer and link them to your referral code.'),
                        ],
                      ),
                    ),
                  );
                }

                final item = _referrals[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: const CircleAvatar(
                        child: Icon(Icons.group_add_outlined)),
                    title: Text(item.name),
                    subtitle: Text(
                      [
                        item.type,
                        item.status,
                        if (item.referredByAgentName.isNotEmpty)
                          'Referred by ${item.referredByAgentName}',
                        if (item.email.isNotEmpty) item.email,
                      ].join(' • '),
                    ),
                    trailing: Text(item.createdAt),
                  ),
                );
              },
            ),
    );
  }
}
