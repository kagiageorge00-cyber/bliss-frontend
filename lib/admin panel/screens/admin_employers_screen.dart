import 'package:flutter/material.dart';
import '../widgets/admin_panel_widgets.dart';
import '../../services/admin_service.dart';
import '../models/admin_models.dart';

class AdminEmployersScreen extends StatefulWidget {
  const AdminEmployersScreen({super.key});

  @override
  State<AdminEmployersScreen> createState() => _AdminEmployersScreenState();
}

class _AdminEmployersScreenState extends State<AdminEmployersScreen> {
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
      final rows = await _adminService.getAdminEmployers();
      if (!mounted) return;
      setState(() {
        _items = rows.map((row) {
          return AdminListItem(
            title: row['companyName']?.toString() ??
                row['name']?.toString() ??
                'Employer',
            subtitle: row['employerId']?.toString() ??
                row['id']?.toString() ??
                'Employer',
            status: row['status']?.toString() ?? 'Unknown',
            meta: row['country']?.toString() ??
                row['location']?.toString() ??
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
          Text('Employer Management',
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Text(
              'Manage companies, approval, verification, contracts, and deployment history.',
              style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 16),
          AdminSectionCard(
            title: 'Employer controls',
            children: [
              ListTile(
                title: const Text('Approve employer'),
                subtitle: const Text('Open approval operations'),
                trailing: const Icon(Icons.check_circle_outline),
                onTap: () => Navigator.pushNamed(context, '/admin/employers'),
              ),
              ListTile(
                title: const Text('Suspend employer'),
                subtitle: const Text('Move to control queue'),
                trailing: const Icon(Icons.block_outlined),
                onTap: () => Navigator.pushNamed(context, '/admin/security'),
              ),
              ListTile(
                title: const Text('View employer contracts'),
                subtitle: const Text('Open contract intelligence'),
                trailing: const Icon(Icons.description_outlined),
                onTap: () => Navigator.pushNamed(context, '/admin/recruitment'),
              ),
              ListTile(
                title: const Text('Review payment history'),
                subtitle: const Text('Finance payment ledger'),
                trailing: const Icon(Icons.receipt_long_outlined),
                onTap: () => Navigator.pushNamed(context, '/admin/finance'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          AdminSectionCard(
            title: 'Recent employer activity',
            children: _loading
                ? [
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  ]
                : _items.isEmpty
                    ? [
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Text(_loadError == null
                              ? 'No employer records are available.'
                              : 'Could not load employer records: $_loadError'),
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
