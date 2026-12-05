import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/support_service.dart';

class SupportCenterScreen extends StatefulWidget {
  const SupportCenterScreen({super.key});

  @override
  State<SupportCenterScreen> createState() => _SupportCenterScreenState();
}

class _SupportCenterScreenState extends State<SupportCenterScreen> {
  final _supportService = SupportService();
  final _subjectController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  List<Map<String, dynamic>> _tickets = [];
  bool _loadingTickets = true;
  bool _submitting = false;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadTickets();
  }

  Future<void> _loadTickets() async {
    setState(() {
      _loadingTickets = true;
      _loadError = null;
    });
    try {
      final tickets = await _supportService.fetchTickets();
      if (!mounted) return;
      setState(() => _tickets = tickets);
    } catch (error) {
      if (!mounted) return;
      setState(
          () => _loadError = error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loadingTickets = false);
    }
  }

  Future<void> _submitTicket() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    try {
      final ticket = await _supportService.submitTicket(
        subject: _subjectController.text.trim(),
        description: _descriptionController.text.trim(),
      );
      if (!mounted) return;
      setState(() => _tickets.insert(0, ticket));
      _subjectController.clear();
      _descriptionController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Your support request was submitted.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(error.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _openContact(Uri uri) async {
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the contact app.')),
      );
    }
  }

  String _ticketDate(dynamic value) {
    final date = DateTime.tryParse(value?.toString() ?? '')?.toLocal();
    if (date == null) return 'Recently submitted';
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Support Center')),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadTickets,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Talk to our support team',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      const Text(
                          'Choose a contact method or send us a support request.'),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () => _openContact(
                                Uri.parse('https://wa.me/254102084855')),
                            icon: const Icon(Icons.chat_outlined),
                            label: const Text('WhatsApp'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () =>
                                _openContact(Uri.parse('tel:+254798242350')),
                            icon: const Icon(Icons.phone_outlined),
                            label: const Text('Call support'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => _openContact(Uri(
                                scheme: 'mailto',
                                path: 'support@blissconnect.com')),
                            icon: const Icon(Icons.email_outlined),
                            label: const Text('Email'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text('Submit a support request',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _subjectController,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Subject',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                              ? 'Enter a subject'
                              : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _descriptionController,
                      minLines: 4,
                      maxLines: 7,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'How can we help?',
                        alignLabelWithHint: true,
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                              ? 'Describe the issue'
                              : null,
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _submitting ? null : _submitTicket,
                        icon: _submitting
                            ? const SizedBox.square(
                                dimension: 18,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.send_outlined),
                        label: Text(
                            _submitting ? 'Submitting…' : 'Submit request'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: Text('Your support requests',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold)),
                  ),
                  IconButton(
                    tooltip: 'Refresh requests',
                    onPressed: _loadingTickets ? null : _loadTickets,
                    icon: const Icon(Icons.refresh),
                  ),
                ],
              ),
              if (_loadingTickets)
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_loadError != null)
                Card(
                  child: ListTile(
                    leading: Icon(Icons.error_outline, color: colors.error),
                    title: Text(_loadError!),
                    trailing: TextButton(
                        onPressed: _loadTickets, child: const Text('Retry')),
                  ),
                )
              else if (_tickets.isEmpty)
                const Card(
                  child: ListTile(
                    leading: Icon(Icons.inbox_outlined),
                    title: Text('No support requests yet'),
                    subtitle: Text('Requests you submit will appear here.'),
                  ),
                )
              else
                ..._tickets.map((ticket) {
                  final status = (ticket['status'] ?? 'open').toString();
                  final messages = ticket['messages'] is List
                      ? (ticket['messages'] as List)
                          .whereType<Map>()
                          .map((message) => Map<String, dynamic>.from(message))
                          .toList()
                      : <Map<String, dynamic>>[];
                  return Card(
                    child: ExpansionTile(
                      leading: const Icon(Icons.support_agent_outlined),
                      title: Text(
                          (ticket['subject'] ?? 'Support request').toString()),
                      subtitle: Text(
                          '${ticket['ticketId'] ?? ''}  •  ${_ticketDate(ticket['createdAt'])}'),
                      trailing: Chip(
                          label: Text(
                              status[0].toUpperCase() + status.substring(1))),
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text((ticket['description'] ?? '').toString()),
                        ),
                        for (final message in messages
                            .where((item) => item['from'] == 'staff')) ...[
                          const SizedBox(height: 12),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: colors.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child:
                                Text('Support reply: ${message['text'] ?? ''}'),
                          ),
                        ],
                      ],
                    ),
                  );
                }),
              const SizedBox(height: 20),
              Text('Common questions',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const _FaqTile(
                question: 'How do I review a pending deployment?',
                answer:
                    'Open Deployments from your dashboard, select the candidate, and review the interview and payment steps. Bliss staff handle final activation.',
              ),
              const _FaqTile(
                question: 'Who handles travel documents?',
                answer:
                    'Bliss staff will coordinate any required travel documents after the contract is sent.',
              ),
              const _FaqTile(
                question: 'Who should I contact about a payment?',
                answer:
                    'Submit a support request with the candidate name, deployment reference, payment date, and transaction reference. Do not include card details.',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FaqTile extends StatelessWidget {
  const _FaqTile({required this.question, required this.answer});

  final String question;
  final String answer;

  @override
  Widget build(BuildContext context) => Card(
        child: ExpansionTile(
          title: Text(question),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: [
            Align(alignment: Alignment.centerLeft, child: Text(answer))
          ],
        ),
      );
}
