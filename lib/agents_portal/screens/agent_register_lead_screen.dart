import 'package:flutter/material.dart';
import 'package:bliss_mobile/apply_job/job_application_choice_screen.dart';
import 'package:bliss_mobile/employers_portal/screens/employer_registration_screen.dart';

import '../models/agent_model.dart';
import '../services/agent_service.dart';

class AgentRegisterLeadScreen extends StatefulWidget {
  const AgentRegisterLeadScreen({super.key, required this.profile});

  final AgentProfile profile;

  @override
  State<AgentRegisterLeadScreen> createState() =>
      _AgentRegisterLeadScreenState();
}

class _AgentRegisterLeadScreenState extends State<AgentRegisterLeadScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _countryController = TextEditingController();
  final _notesController = TextEditingController();
  final AgentService _service = AgentService();
  String _leadType = 'candidate';
  bool _loading = false;
  bool _contactPermissionConfirmed = false;
  String? _error;
  String? _success;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_contactPermissionConfirmed) {
      setState(() {
        _error =
            'Confirm that this person agreed to share their details and be contacted.';
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
      _success = null;
    });

    try {
      final response = await _service.registerLead(
        leadType: _leadType,
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        country: _countryController.text.trim(),
        agent: widget.profile,
        contactPermissionConfirmed: _contactPermissionConfirmed,
        notes: _notesController.text.trim(),
      );

      if (!mounted) return;
      if (response['success'] == true) {
        setState(() => _success =
            'Referral linked. Continue with the normal registration flow.');
        await Future<void>.delayed(const Duration(milliseconds: 400));
        if (mounted) {
          if (_leadType == 'candidate') {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (_) => JobApplicationChoiceScreen(),
              ),
            );
          } else {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (_) => const EmployerRegistrationScreen(
                  registrationType: 'company',
                ),
              ),
            );
          }
        }
      } else {
        setState(
            () => _error = response['message'] ?? 'Unable to register lead.');
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register Candidate or Employer')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Referral attribution',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text('Agent: ${widget.profile.fullName}'),
                        Text(
                            'Referral code: ${widget.profile.referralCode.isEmpty ? 'Not available' : widget.profile.referralCode}'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _leadType,
                  decoration: const InputDecoration(labelText: 'Register as'),
                  items: const [
                    DropdownMenuItem(
                        value: 'candidate', child: Text('Candidate')),
                    DropdownMenuItem(
                        value: 'employer', child: Text('Employer')),
                  ],
                  onChanged: (value) =>
                      setState(() => _leadType = value ?? 'candidate'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Full name'),
                  validator: (value) =>
                      value == null || value.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(labelText: 'Email address'),
                  validator: (value) =>
                      value == null || value.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _phoneController,
                  decoration: const InputDecoration(labelText: 'Phone number'),
                  validator: (value) =>
                      value == null || value.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _countryController,
                  decoration: const InputDecoration(labelText: 'Country'),
                  validator: (value) =>
                      value == null || value.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _notesController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Notes (optional)',
                    helperText:
                        'Do not include passwords, identity documents, or medical details.',
                  ),
                ),
                const SizedBox(height: 20),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _contactPermissionConfirmed,
                  onChanged: _loading
                      ? null
                      : (value) => setState(
                            () => _contactPermissionConfirmed = value == true,
                          ),
                  title: const Text(
                    'I have told this person Bliss may contact them and have their permission to share these details for this referral.',
                  ),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
                const SizedBox(height: 8),
                if (_error != null)
                  Text(_error!, style: const TextStyle(color: Colors.red)),
                if (_success != null)
                  Text(_success!, style: const TextStyle(color: Colors.green)),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: _loading ? null : _submit,
                  child: _loading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : Text(_leadType == 'candidate'
                          ? 'Continue to candidate application'
                          : 'Continue to employer registration'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
