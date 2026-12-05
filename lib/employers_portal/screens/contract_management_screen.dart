import 'package:flutter/material.dart';
import '../services/contract_service.dart';

class ContractManagementScreen extends StatefulWidget {
  const ContractManagementScreen({super.key});

  @override
  State<ContractManagementScreen> createState() =>
      _ContractManagementScreenState();
}

class _ContractManagementScreenState extends State<ContractManagementScreen> {
  final ContractService _contractService = ContractService();
  final List<Map<String, dynamic>> _contracts = [];
  bool _loading = false;
  String _message = '';

  @override
  void initState() {
    super.initState();
    _loadContracts();
  }

  Future<void> _loadContracts() async {
    setState(() => _loading = true);
    final result = await _contractService.getContracts();
    if (!mounted) return;
    if (result['success'] == true) {
      setState(() {
        _contracts.clear();
        for (final contract in result['contracts'] as List) {
          _contracts.add({
            'candidate': contract.candidateId,
            'position': contract.jobPosition,
            'status': contract.status,
            'deadline':
                contract.contractStartDate.toLocal().toString().split(' ')[0],
          });
        }
      });
    } else {
      setState(() => _message = result['error'] ?? 'Unable to load contracts');
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Contract Management')),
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
                    Text('Contracts Overview',
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(
                        'Track contract readiness, signatures, and expiry timelines for every deployment.'),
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
              ..._contracts.map((contract) => Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      title: Text(contract['candidate'] as String),
                      subtitle: Text(
                          '${contract['position']} • ${contract['deadline']}'),
                      trailing: Chip(label: Text(contract['status'] as String)),
                    ),
                  )),
          ],
        ),
      ),
    );
  }
}
