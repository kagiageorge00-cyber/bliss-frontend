import 'package:flutter/material.dart';

import '../models/agent_model.dart';

class AgentWithdrawalsScreen extends StatelessWidget {
  const AgentWithdrawalsScreen({super.key, required this.profile});

  final AgentProfile profile;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Withdrawals')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: Colors.green.shade700,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Eligible for payout',
                      style: TextStyle(color: Colors.white70)),
                  const SizedBox(height: 8),
                  Text(
                      'KES ${profile.wallet.availableBalance.toStringAsFixed(0)}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  const Text(
                      'Payouts are processed through IntaSend, bank transfer or mobile money.',
                      style: TextStyle(color: Colors.white70)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Withdrawal options',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const ListTile(
                      leading: Icon(Icons.account_balance),
                      title: Text('Bank transfer')),
                  const ListTile(
                      leading: Icon(Icons.phone_android),
                      title: Text('Mobile money')),
                  const ListTile(
                      leading: Icon(Icons.payment),
                      title: Text('IntaSend payout')),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
