import 'package:flutter/material.dart';
import '../widgets/admin_panel_widgets.dart';
import '../../services/admin_service.dart';
import '../models/admin_models.dart';

class AdminAgentsScreen extends StatefulWidget {
  const AdminAgentsScreen({super.key});

  @override
  State<AdminAgentsScreen> createState() => _AdminAgentsScreenState();
}

class _AdminAgentsScreenState extends State<AdminAgentsScreen> {
  final AdminService _adminService = AdminService();
  bool _loading = true;
  String? _loadError;
  List<AdminListItem> _items = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final rows = await _adminService.getAdminAgents();
      if (!mounted) return;
      setState(() {
        _items = rows.map((row) {
          return AdminListItem(
            title: row['fullName']?.toString() ??
                row['name']?.toString() ??
                'Agent',
            subtitle: row['agentCode']?.toString() ??
                row['referralCode']?.toString() ??
                row['id']?.toString() ??
                'Agent',
            status: row['status']?.toString() ?? 'Unknown',
            meta: row['country']?.toString() ??
                row['phone']?.toString() ??
                row['email']?.toString() ??
                '',
          );
        }).toList(growable: false);
        _loadError = null;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _items = const [];
        _loadError = error.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Agent Management',
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Text(
              'Approve agents, adjust commissions, blacklist, and monitor performance.',
              style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 16),
          AdminSectionCard(
            title: 'Agent flow',
            children: [
              ListTile(
                title: const Text('Approve agent'),
                subtitle: const Text('Open approval queue'),
                trailing: const Icon(Icons.thumb_up_outlined),
                onTap: () => Navigator.pushNamed(context, '/admin/agents'),
              ),
              ListTile(
                title: const Text('Reject or blacklist agent'),
                subtitle: const Text('Update access policy'),
                trailing: const Icon(Icons.thumb_down_outlined),
                onTap: () => Navigator.pushNamed(context, '/admin/security'),
              ),
              ListTile(
                title: const Text('Adjust commission percentage'),
                subtitle: const Text('Payments and account management'),
                trailing: const Icon(Icons.percent_outlined),
                onTap: () => Navigator.pushNamed(context, '/admin/finance'),
              ),
              ListTile(
                title: const Text('Generate referral reports'),
                subtitle: const Text('Submit analytics reports'),
                trailing: const Icon(Icons.bar_chart_outlined),
                onTap: () => Navigator.pushNamed(context, '/admin/reports'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          AdminSectionCard(
            title: 'Agent performance',
            children: _loading
                ? [
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  ]
                : _items.isEmpty
                    ? [
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Text(_loadError == null
                              ? 'No agent records are available.'
                              : 'Could not load agent records: $_loadError'),
                        )
                      ]
                    : _items
                        .map((item) => ListTile(
                              title: Text(item.title,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600)),
                              subtitle: Text('${item.subtitle} • ${item.meta}'),
                              trailing: AdminStatusPill(
                                  label: item.status,
                                  color: Theme.of(context).colorScheme.primary),
                            ))
                        .toList(),
          ),
        ],
      ),
    );
  }
}
