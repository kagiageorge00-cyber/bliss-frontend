import 'package:flutter/material.dart';

import '../models/agent_model.dart';
import '../services/agent_service.dart';

class AgentProfileScreen extends StatefulWidget {
  const AgentProfileScreen({super.key, required this.profile});

  final AgentProfile profile;

  @override
  State<AgentProfileScreen> createState() => _AgentProfileScreenState();
}

class _AgentProfileScreenState extends State<AgentProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final AgentService _service = AgentService();
  late final TextEditingController _fullNameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _countryController;
  late final TextEditingController _stateController;
  late final TextEditingController _cityController;
  late final TextEditingController _addressController;
  late final TextEditingController _nationalIdController;
  late final TextEditingController _photoController;
  late final TextEditingController _paymentMethodController;
  bool _saving = false;
  String? _error;
  String? _success;

  @override
  void initState() {
    super.initState();
    final profile = widget.profile;
    _fullNameController = TextEditingController(text: profile.fullName);
    _emailController = TextEditingController(text: profile.email);
    _phoneController = TextEditingController(text: profile.phone);
    _countryController = TextEditingController(text: profile.country);
    _stateController = TextEditingController(text: profile.state);
    _cityController = TextEditingController(text: profile.city);
    _addressController = TextEditingController(text: profile.address);
    _nationalIdController = TextEditingController(text: profile.nationalId);
    _photoController = TextEditingController(text: profile.profilePhoto);
    _paymentMethodController =
        TextEditingController(text: profile.paymentMethod);
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _countryController.dispose();
    _stateController.dispose();
    _cityController.dispose();
    _addressController.dispose();
    _nationalIdController.dispose();
    _photoController.dispose();
    _paymentMethodController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
      _success = null;
    });

    try {
      final response = await _service.updateProfile({
        'fullName': _fullNameController.text.trim(),
        'email': _emailController.text.trim(),
        'phone': _phoneController.text.trim(),
        'country': _countryController.text.trim(),
        'state': _stateController.text.trim(),
        'city': _cityController.text.trim(),
        'address': _addressController.text.trim(),
        'nationalId': _nationalIdController.text.trim(),
        'profilePhoto': _photoController.text.trim(),
        'paymentMethod': _paymentMethodController.text.trim(),
      });

      if (!mounted) return;
      if (response['success'] == true) {
        final agentJson = response['agent'];
        if (agentJson is Map<String, dynamic>) {
          final profile = AgentProfile.fromJson(agentJson);
          await _service.persistProfile(profile);
          setState(() => _success = 'Profile updated successfully.');
        } else {
          setState(
              () => _error = 'Profile saved but no profile data was returned.');
        }
      } else {
        setState(
            () => _error = response['message'] ?? 'Unable to update profile.');
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Agent Profile')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _fullNameController,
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
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _countryController,
                  decoration: const InputDecoration(labelText: 'Country'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _stateController,
                  decoration:
                      const InputDecoration(labelText: 'State / County'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _cityController,
                  decoration: const InputDecoration(labelText: 'City'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _addressController,
                  decoration:
                      const InputDecoration(labelText: 'Physical address'),
                  maxLines: 2,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nationalIdController,
                  decoration: const InputDecoration(
                      labelText: 'National ID / Passport'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _photoController,
                  decoration:
                      const InputDecoration(labelText: 'Profile photo URL'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _paymentMethodController,
                  decoration: const InputDecoration(
                      labelText: 'Preferred payment method'),
                ),
                const SizedBox(height: 16),
                if (_error != null)
                  Text(_error!, style: const TextStyle(color: Colors.red)),
                if (_success != null)
                  Text(_success!, style: const TextStyle(color: Colors.green)),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: _saving ? null : _submit,
                  child: _saving
                      ? const CircularProgressIndicator()
                      : const Text('Save profile'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
