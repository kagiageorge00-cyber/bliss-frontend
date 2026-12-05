import 'package:flutter/material.dart';
import 'package:bliss_mobile/staff_portal/services/staff_api_service.dart';

class StaffCampaignScreen extends StatefulWidget {
  const StaffCampaignScreen({super.key});

  @override
  State<StaffCampaignScreen> createState() => _StaffCampaignScreenState();
}

class _StaffCampaignScreenState extends State<StaffCampaignScreen> {
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();
  String _audience = 'all_contacted_users';
  bool _isSubmitting = false;

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    try {
      final result = await StaffApiService.sendCampaign(
        subject: _subjectController.text.trim(),
        message: _messageController.text.trim(),
        targetGroup: _audience,
      );
      if (!mounted) return;
      _messageController.clear();
      _subjectController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Campaign queued for ${result['queued'] ?? 0} opted-in WhatsApp contacts',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Campaign failed: $error')),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('WhatsApp Campaigns')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'WhatsApp campaign messaging',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Messages are queued for opted-in WhatsApp contacts. Audience segments use contact tags.',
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
                        DropdownButtonFormField<String>(
                          initialValue: _audience,
                          decoration: const InputDecoration(
                            labelText: 'Audience',
                            prefixIcon: Icon(Icons.group_outlined),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'all_contacted_users',
                              child: Text('All contacted users'),
                            ),
                            DropdownMenuItem(
                              value: 'active_applicants',
                              child: Text('Active applicants'),
                            ),
                            DropdownMenuItem(
                              value: 'interested_employers',
                              child: Text('Interested employers'),
                            ),
                          ],
                          onChanged: (value) =>
                              setState(() => _audience = value ?? _audience),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _subjectController,
                          decoration: const InputDecoration(
                            labelText: 'Campaign subject',
                            prefixIcon: Icon(Icons.title),
                          ),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                                  ? 'Required'
                                  : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _messageController,
                          maxLines: 6,
                          decoration: const InputDecoration(
                            labelText: 'Message body',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                                  ? 'Required'
                                  : null,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _isSubmitting ? null : _submit,
                          icon: const Icon(Icons.campaign_outlined),
                          label: Text(
                              _isSubmitting ? 'Sending...' : 'Send Campaign'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
