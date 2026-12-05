import 'package:flutter/material.dart';
import 'package:bliss_mobile/staff_portal/services/staff_api_service.dart';

class StaffAgentManagementScreen extends StatefulWidget {
  const StaffAgentManagementScreen({super.key});

  @override
  State<StaffAgentManagementScreen> createState() =>
      _StaffAgentManagementScreenState();
}

class _StaffAgentManagementScreenState
    extends State<StaffAgentManagementScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _countryController = TextEditingController();
  final _notesController = TextEditingController();
  String _agentType = '';
  bool _isSubmitting = false;
  late Future<List<Map<String, dynamic>>> _agentsFuture;

  @override
  void initState() {
    super.initState();
    _agentsFuture = StaffApiService.fetchAgents();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _countryController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    try {
      await StaffApiService.registerAgent(
        agentData: {
          'fullName': _nameController.text.trim(),
          'email': _emailController.text.trim(),
          'phone': _phoneController.text.trim(),
          'country': _countryController.text.trim(),
          'agentType': _agentType,
          'notes': _notesController.text.trim(),
        },
      );
      if (!mounted) return;
      _nameController.clear();
      _emailController.clear();
      _phoneController.clear();
      _countryController.clear();
      _notesController.clear();
      _agentType = '';
      _formKey.currentState?.reset();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Agent registered successfully.')),
      );
      setState(() {
        _agentsFuture = StaffApiService.fetchAgents();
      });
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Agent registration failed: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Agent Management')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Agent registration and support',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Create agent profiles, define support scope, and track live commissions.',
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
                            labelText: 'Agent name',
                            prefixIcon: Icon(Icons.person_outline),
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
                            labelText: 'Email',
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
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _countryController,
                          decoration: const InputDecoration(
                            labelText: 'Country',
                            prefixIcon: Icon(Icons.public_outlined),
                          ),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                                  ? 'Required'
                                  : null,
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: _agentType.isEmpty ? null : _agentType,
                          decoration: const InputDecoration(
                            labelText: 'Agent focus',
                            prefixIcon: Icon(Icons.work_outline),
                          ),
                          items: const [
                            DropdownMenuItem(
                                value: 'Recruitment',
                                child: Text('Recruitment')),
                            DropdownMenuItem(
                                value: 'Visa support',
                                child: Text('Visa support')),
                            DropdownMenuItem(
                                value: 'Employer outreach',
                                child: Text('Employer outreach')),
                          ],
                          validator: (value) =>
                              value == null ? 'Select an agent focus' : null,
                          onChanged: (value) =>
                              setState(() => _agentType = value ?? ''),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _notesController,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Notes',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _isSubmitting ? null : _submit,
                          icon: const Icon(Icons.support_agent_outlined),
                          label: Text(_isSubmitting
                              ? 'Saving...'
                              : 'Save Agent'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Active agents',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              FutureBuilder<List<Map<String, dynamic>>>(
                future: _agentsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }
                  final agents = snapshot.data ?? [];
                  if (agents.isEmpty) {
                    return const Text('No agents available yet.');
                  }
                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: agents.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final agent = agents[index];
                      return Card(
                        child: ListTile(
                          leading: const CircleAvatar(
                            child: Icon(Icons.support_agent),
                          ),
                          title: Text(
                            (agent['name'] ?? agent['fullName'])?.toString() ??
                                'Name unavailable',
                          ),
                          subtitle: Text(
                              '${agent['email']?.toString() ?? ''} • ${agent['country']?.toString() ?? ''}'),
                          trailing: Text(
                            (agent['agentType'] ?? agent['type'])?.toString() ??
                                '—',
                          ),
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
