import 'package:flutter/material.dart';
import 'package:bliss_mobile/staff_portal/services/staff_api_service.dart';

class StaffEmployerManagementScreen extends StatefulWidget {
  const StaffEmployerManagementScreen({super.key});

  @override
  State<StaffEmployerManagementScreen> createState() =>
      _StaffEmployerManagementScreenState();
}

class _StaffEmployerManagementScreenState
    extends State<StaffEmployerManagementScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _companyController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _notesController = TextEditingController();
  String _region = '';
  bool _isSubmitting = false;
  late Future<List<Map<String, dynamic>>> _employersFuture;

  String _fieldLabel(String key) {
    return key
        .replaceAllMapped(
            RegExp(r'([a-z0-9])([A-Z])'), (match) => '${match[1]} ${match[2]}')
        .replaceAll('_', ' ')
        .split(' ')
        .where((word) => word.isNotEmpty)
        .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
        .join(' ');
  }

  String _fieldValue(dynamic value) {
    if (value is bool) return value ? 'Yes' : 'No';
    if (value is List) return value.map((item) => item.toString()).join(', ');
    if (value is Map) {
      return value.entries
          .map((entry) => '${entry.key}: ${entry.value}')
          .join(', ');
    }
    return value?.toString() ?? 'Not provided';
  }

  @override
  void initState() {
    super.initState();
    _employersFuture = StaffApiService.fetchEmployers();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _companyController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    try {
      await StaffApiService.registerEmployer(
        employerData: {
          'name': _nameController.text.trim(),
          'companyName': _companyController.text.trim(),
          'email': _emailController.text.trim(),
          'phone': _phoneController.text.trim(),
          'country': _region,
          'notes': _notesController.text.trim(),
        },
      );
      if (!mounted) return;
      _nameController.clear();
      _companyController.clear();
      _emailController.clear();
      _phoneController.clear();
      _notesController.clear();
      _region = '';
      _formKey.currentState?.reset();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Employer registered successfully.')),
      );
      setState(() {
        _employersFuture = StaffApiService.fetchEmployers();
      });
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Registration failed: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Employer Management')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Employer registration and onboarding',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Register employers, assign onboarding tasks, and keep the hiring pipeline moving.',
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'Employer name',
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                                  ? 'Required'
                                  : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _companyController,
                          decoration: const InputDecoration(
                            labelText: 'Company name',
                            prefixIcon: Icon(Icons.business_outlined),
                          ),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                                  ? 'Required'
                                  : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _emailController,
                          decoration: const InputDecoration(
                            labelText: 'Work email',
                            prefixIcon: Icon(Icons.email_outlined),
                          ),
                          keyboardType: TextInputType.emailAddress,
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                                  ? 'Required'
                                  : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _phoneController,
                          decoration: const InputDecoration(
                            labelText: 'Phone number',
                            prefixIcon: Icon(Icons.phone_outlined),
                          ),
                          keyboardType: TextInputType.phone,
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                                  ? 'Required'
                                  : null,
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: _region.isEmpty ? null : _region,
                          decoration: const InputDecoration(
                            labelText: 'Regional focus',
                            prefixIcon: Icon(Icons.location_on_outlined),
                          ),
                          items: const [
                            DropdownMenuItem(
                                value: 'East Africa',
                                child: Text('East Africa')),
                            DropdownMenuItem(
                                value: 'Middle East',
                                child: Text('Middle East')),
                            DropdownMenuItem(
                                value: 'Europe', child: Text('Europe')),
                          ],
                          validator: (value) =>
                              value == null ? 'Select a regional focus' : null,
                          onChanged: (value) =>
                              setState(() => _region = value ?? ''),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _notesController,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Onboarding notes',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _isSubmitting ? null : _submit,
                          icon: const Icon(Icons.person_add_alt_1),
                          label: Text(_isSubmitting
                              ? 'Saving...'
                              : 'Register Employer'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Employer directory',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              FutureBuilder<List<Map<String, dynamic>>>(
                future: _employersFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }
                  final employers = snapshot.data ?? [];
                  if (employers.isEmpty) {
                    return const Text('No employers found yet.');
                  }
                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: employers.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final employer = employers[index];
                      final displayName = employer['companyName']?.toString() ??
                          employer['fullName']?.toString() ??
                          employer['name']?.toString() ??
                          employer['contactPerson']?.toString() ??
                          'Unnamed employer';
                      final details = employer.entries.where((entry) {
                        final value = entry.value;
                        if (entry.key == '_id' || entry.key == '__v') {
                          return false;
                        }
                        if (value == null || value == '') return false;
                        if (value is List || value is Map) {
                          return value.isNotEmpty;
                        }
                        return true;
                      }).toList();
                      return Card(
                        child: ExpansionTile(
                          leading:
                              const CircleAvatar(child: Icon(Icons.business)),
                          title: Text(displayName),
                          subtitle: Text([
                            employer['contactPerson']?.toString(),
                            employer['email']?.toString() ??
                                employer['contactEmail']?.toString(),
                            employer['phone']?.toString(),
                          ]
                              .where(
                                  (value) => value != null && value.isNotEmpty)
                              .join(' · ')),
                          collapsedBackgroundColor:
                              Theme.of(context).colorScheme.surface,
                          backgroundColor:
                              Theme.of(context).colorScheme.surface,
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Chip(
                                  label: Text(employer['status']?.toString() ??
                                      'Unknown')),
                              const Icon(Icons.expand_more),
                            ],
                          ),
                          children: [
                            const Divider(height: 1),
                            ...details.map((entry) => Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 8),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      SizedBox(
                                        width: 140,
                                        child: Text(
                                          _fieldLabel(entry.key),
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w600),
                                        ),
                                      ),
                                      Expanded(
                                          child:
                                              Text(_fieldValue(entry.value))),
                                    ],
                                  ),
                                )),
                            const SizedBox(height: 8),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
