import 'package:flutter/material.dart';
import 'package:bliss_mobile/staff_portal/services/staff_api_service.dart';

class StaffBroadcastScreen extends StatefulWidget {
  const StaffBroadcastScreen({super.key});

  @override
  State<StaffBroadcastScreen> createState() => _StaffBroadcastScreenState();
}

class _StaffBroadcastScreenState extends State<StaffBroadcastScreen> {
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();
  final _templateNameController = TextEditingController();
  final _templateParametersController = TextEditingController();
  bool _isSending = false;

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    _templateNameController.dispose();
    _templateParametersController.dispose();
    super.dispose();
  }

  Future<void> _sendBroadcast() async {
    final message = _messageController.text.trim();
    final subject = _subjectController.text.trim();
    final templateName = _templateNameController.text.trim();
    if (subject.isEmpty || message.isEmpty || templateName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a subject, message, and approved WhatsApp template name.')),
      );
      return;
    }
    final parametersText = _templateParametersController.text.trim();
    final templateParameters = parametersText.isEmpty
        ? [message]
        : parametersText.split('\n').map((value) => value.trim()).toList();

    setState(() => _isSending = true);
    try {
      await StaffApiService.sendBroadcast(
        subject: subject,
        message: message,
        templateName: templateName,
        templateParameters: templateParameters,
      );
      if (!mounted) return;
      _messageController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Campaign launched successfully')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Broadcast failed: $error')),
      );
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('WhatsApp Campaign')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Campaign to opted-in contacts',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text(
                'WhatsApp campaigns use an approved Meta template. The template name must match the approved template in your WhatsApp Business account.'),
            const SizedBox(height: 16),
            TextField(
              controller: _subjectController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Campaign subject',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _templateNameController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Approved WhatsApp template name',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _messageController,
              maxLines: 6,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Campaign message',
                hintText: 'Used as the first template parameter when no parameters are entered below.',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _templateParametersController,
              maxLines: 3,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Template parameters (optional)',
                hintText: 'One value per line, in the order used by the approved template.',
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _isSending ? null : _sendBroadcast,
              icon: const Icon(Icons.send),
              label: Text(_isSending ? 'Sending...' : 'Send Campaign'),
            ),
          ],
        ),
      ),
    );
  }
}
