import 'package:flutter/material.dart';

import '../models/agent_model.dart';
import '../services/agent_service.dart';

class AgentWalletScreen extends StatefulWidget {
  const AgentWalletScreen({super.key, required this.profile});

  final AgentProfile profile;

  @override
  State<AgentWalletScreen> createState() => _AgentWalletScreenState();
}

class _AgentWalletScreenState extends State<AgentWalletScreen> {
  final AgentService _service = AgentService();
  late AgentProfile _profile;

  @override
  void initState() {
    super.initState();
    _profile = widget.profile;
    _load();
  }

  Future<void> _load() async {
    final stored = await _service.loadStoredProfile();
    if (!mounted) return;
    if (stored != null) {
      setState(() => _profile = stored);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wallet = _profile.wallet;
    return Scaffold(
      appBar: AppBar(title: const Text('Wallet & Commission')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: Colors.indigo,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Withdrawable balance',
                      style: TextStyle(color: Colors.white70)),
                  const SizedBox(height: 8),
                  Text('KES ${wallet.availableBalance.toStringAsFixed(0)}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  const Text(
                      'Secure payouts via IntaSend, bank transfer or mobile money.',
                      style: TextStyle(color: Colors.white70)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            children: [
              _metric('Pending balance', wallet.pendingBalance),
              _metric('Lifetime earnings', wallet.lifetimeEarnings),
              _metric('Withdrawn', wallet.withdrawnAmount),
              _metric('Pending withdrawals', wallet.pendingWithdrawals),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metric(String label, double value) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(label,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 8),
            Text('KES ${value.toStringAsFixed(0)}',
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
