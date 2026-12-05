import 'package:flutter/material.dart';

import '../models/agent_model.dart';
import '../services/agent_service.dart';

class AgentLeaderboardScreen extends StatefulWidget {
  const AgentLeaderboardScreen({super.key, required this.profile});

  final AgentProfile profile;

  @override
  State<AgentLeaderboardScreen> createState() => _AgentLeaderboardScreenState();
}

class _AgentLeaderboardScreenState extends State<AgentLeaderboardScreen> {
  final AgentService _service = AgentService();
  List<LeaderboardEntry> _entries = const <LeaderboardEntry>[];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final entries = await _service.loadLeaderboard();
    if (!mounted) return;
    setState(() {
      _entries = entries;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Leaderboard')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _entries.isEmpty ? 1 : _entries.length,
              itemBuilder: (context, index) {
                if (_entries.isEmpty) {
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: const [
                          Icon(Icons.emoji_events_outlined, size: 40),
                          SizedBox(height: 8),
                          Text(
                              'Leaderboard will appear here once referrals convert.'),
                        ],
                      ),
                    ),
                  );
                }

                final entry = _entries[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(child: Text(entry.rank.toString())),
                    title: Text(entry.name),
                    subtitle: Text(
                        '${entry.country} • ${entry.deployments} deployments'),
                    trailing: Text('KES ${entry.earnings.toStringAsFixed(0)}'),
                  ),
                );
              },
            ),
    );
  }
}
