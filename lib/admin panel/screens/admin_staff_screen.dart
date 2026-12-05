import 'package:flutter/material.dart';
import '../auth/admin_auth_service.dart';
import '../widgets/admin_panel_widgets.dart';
import '../../services/admin_service.dart';

class AdminStaffScreen extends StatefulWidget {
  const AdminStaffScreen({super.key});

  @override
  State<AdminStaffScreen> createState() => _AdminStaffScreenState();
}

class _AdminStaffScreenState extends State<AdminStaffScreen> {
  final AdminService _adminService = AdminService();
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _roleController = TextEditingController();
  final _departmentController = TextEditingController();
  bool _loading = false;
  bool _creating = false;
  String? _error;
  String _selectedRank = 'Staff';
  List<Map<String, dynamic>> _staffAccounts = [];

  @override
  void initState() {
    super.initState();
    _departmentController.text = 'Customer Care';
    _roleController.text = 'Customer Care Officer';
    _loadStaffAccounts();
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _roleController.dispose();
    _departmentController.dispose();
    super.dispose();
  }

  Future<void> _loadStaffAccounts() async {
    setState(() => _loading = true);
    try {
      final accounts = await _adminService.getStaffAccounts();
      if (!mounted) return;
      setState(() {
        _staffAccounts = accounts;
      });
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _error = 'Unable to load staff accounts.';
      });
    } finally {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  Future<void> _showCreateStaffDialog() async {
    _fullNameController.clear();
    _emailController.clear();
    _phoneController.clear();
    _passwordController.clear();
    _roleController.text = 'Customer Care Officer';
    _departmentController.text = 'Customer Care';
    _selectedRank = 'Staff';
    _error = null;

    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Create Staff Account'),
          content: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _fullNameController,
                    decoration: const InputDecoration(labelText: 'Full name'),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Enter a full name';
                      }
                      return null;
                    },
                  ),
                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(labelText: 'Email'),
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Enter an email';
                      }
                      return null;
                    },
                  ),
                  TextFormField(
                    controller: _phoneController,
                    decoration:
                        const InputDecoration(labelText: 'Phone number'),
                    keyboardType: TextInputType.phone,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Enter a phone number';
                      }
                      return null;
                    },
                  ),
                  TextFormField(
                    controller: _passwordController,
                    decoration: const InputDecoration(labelText: 'Password'),
                    obscureText: true,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Enter a password';
                      }
                      return null;
                    },
                  ),
                  TextFormField(
                    controller: _roleController,
                    decoration:
                        const InputDecoration(labelText: 'Role (example)'),
                  ),
                  TextFormField(
                    controller: _departmentController,
                    decoration: const InputDecoration(
                      labelText: 'Work area / department',
                      helperText:
                          'Use Marketing, Recruitment, Marketplace, Customer Care, Visa, or Travel',
                    ),
                  ),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedRank,
                    decoration: const InputDecoration(
                      labelText: 'Staff rank',
                      helperText:
                          'Supervisors and administrators receive elevated access',
                    ),
                    items: const [
                      'Staff',
                      'Senior Staff',
                      'Team Lead',
                      'Supervisor',
                      'Administrator'
                    ]
                        .map((rank) =>
                            DropdownMenuItem(value: rank, child: Text(rank)))
                        .toList(),
                    onChanged: (rank) {
                      if (rank != null) setState(() => _selectedRank = rank);
                    },
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(_error!, style: const TextStyle(color: Colors.red)),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: _creating ? null : () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: _creating ? null : _createStaffAccount,
              child: _creating
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Create'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _createStaffAccount() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _creating = true;
      _error = null;
    });

    try {
      final response = await _adminService.createStaffAccount({
        'fullName': _fullNameController.text.trim(),
        'email': _emailController.text.trim().toLowerCase(),
        'phone': _phoneController.text.trim(),
        'password': _passwordController.text,
        'role': _roleController.text.trim().isNotEmpty
            ? _roleController.text.trim()
            : 'Customer Care Officer',
        'department': _departmentController.text.trim().isNotEmpty
            ? _departmentController.text.trim()
            : 'Customer Care',
        'rank': _selectedRank,
      });
      if (!mounted) return;
      if (response['success'] == true) {
        Navigator.pop(context);
        await _loadStaffAccounts();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Staff account created successfully')),
        );
      } else {
        setState(() {
          _error =
              response['error']?.toString() ?? 'Unable to create staff account';
        });
      }
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _error = 'Failed to create staff account. Please try again.';
      });
    } finally {
      if (!mounted) return;
      setState(() => _creating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userRole = AdminAuthService.instance.currentUser?.role ?? '';
    final isAdmin =
        userRole == 'Administrator' || userRole == 'Super Administrator';
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Staff Management',
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Text(
              'Set each staff member’s work area and rank. Access is enforced by the API.',
              style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 16),
          AdminSectionCard(
            title: 'Staff operations',
            trailing: ElevatedButton.icon(
              onPressed: isAdmin ? _showCreateStaffDialog : null,
              icon: const Icon(Icons.person_add_outlined),
              label: const Text('Create account'),
            ),
            children: [
              ListTile(
                title: const Text('Create staff account'),
                subtitle: Text(isAdmin
                    ? 'Register staff who can manage support, recruitment, visas, and travel.'
                    : 'Only administrators can register staff'),
                trailing: Icon(Icons.chevron_right,
                    color: isAdmin
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).disabledColor),
                onTap: isAdmin ? _showCreateStaffDialog : null,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Card(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.08),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.lock_outline, size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Only authorized administrators may register staff in this system.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          AdminSectionCard(
            title: 'Staff accounts',
            children: [
              if (_loading)
                const Center(child: CircularProgressIndicator())
              else if (_staffAccounts.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(_error == null
                      ? 'No staff accounts are available.'
                      : 'Could not load staff accounts.'),
                )
              else
                ..._staffAccounts.map((account) {
                  return ListTile(
                    title: Text(account['fullName']?.toString() ?? 'Unnamed'),
                    subtitle: Text(
                        '${account['role'] ?? 'Staff'} • ${account['department'] ?? 'Unknown department'}'),
                    trailing: const Text('Presence not tracked'),
                  );
                }),
            ],
          ),
        ],
      ),
    );
  }
}
