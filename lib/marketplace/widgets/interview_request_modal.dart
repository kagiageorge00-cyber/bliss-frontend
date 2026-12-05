import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:bliss_mobile/employers_portal/screens/registration_type_screen.dart';

import '../models/candidate_marketplace_models.dart';
import '../services/candidate_marketplace_service.dart';

class InterviewRequestModal extends StatefulWidget {
  const InterviewRequestModal(
      {super.key, required this.candidate, this.service});

  // candidate may be a CandidateProfile or CandidateMarketplaceItem
  final dynamic candidate;
  final CandidateMarketplaceService? service;

  @override
  State<InterviewRequestModal> createState() => _InterviewRequestModalState();
}

class _InterviewRequestModalState extends State<InterviewRequestModal> {
  final _formKey = GlobalKey<FormState>();
  String _interviewType = 'Video Call';
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 2));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 10, minute: 0);
  final String _timezone = DateTime.now().timeZoneName;
  int _duration = 30;
  String _language = 'English';
  final _notesCtrl = TextEditingController();
  bool _sending = false;
  CandidateMarketplaceService get _service =>
      widget.service ?? CandidateMarketplaceService();

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _pickTime() async {
    final picked =
        await showTimePicker(context: context, initialTime: _selectedTime);
    if (picked != null) setState(() => _selectedTime = picked);
  }

  Future<void> _sendRequest() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _sending = true);

    final dt = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    final interviewTypeMap = {
      'Video Call': 'video',
      'Voice Call': 'voice',
    };

    final payload = InterviewRequestPayload(
      candidateId: widget.candidate.id?.toString().trim().isNotEmpty == true
          ? widget.candidate.id.toString().trim()
          : widget.candidate.candidateCode?.toString().trim() ?? '',
      interviewType: interviewTypeMap[_interviewType] ?? 'video',
      interviewDate: dt.toIso8601String(),
      interviewTime: DateFormat('hh:mm a').format(dt),
      message: _notesCtrl.text.trim(),
    );

    final success = await _service.requestInterview(payload);
    if (!mounted) return;
    setState(() => _sending = false);

    if (success) {
      Navigator.of(context).pop(true);
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Interview request sent')));
    } else {
      final choice = await showDialog<String>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('Sign in required'),
          content: const Text(
              'Please sign in as an employer to send interview requests.'),
          actions: [
            TextButton(
                onPressed: () => Navigator.of(c).pop('register'),
                child: const Text('Register')),
            TextButton(
                onPressed: () => Navigator.of(c).pop('signin'),
                child: const Text('Sign In')),
            TextButton(
                onPressed: () => Navigator.of(c).pop(),
                child: const Text('Cancel')),
          ],
        ),
      );

      if (!mounted) return;

      if (choice == 'signin') {
        Navigator.of(context).pushNamed('/employer-login',
            arguments: {'candidateId': widget.candidate.id});
      } else if (choice == 'register') {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const RegistrationTypeScreen()),
        );
      }
    }
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720, maxHeight: 620),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('Schedule Candidate Interview',
                        style: Theme.of(context).textTheme.titleLarge),
                  ),
                  IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close))
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: widget.candidate.photoUrl != null &&
                            widget.candidate.photoUrl!.isNotEmpty
                        ? Image.network(widget.candidate.photoUrl!,
                            width: 88, height: 88, fit: BoxFit.cover)
                        : Container(
                            width: 88,
                            height: 88,
                            color: Colors.grey[200],
                            child: const Icon(Icons.person, size: 44)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.candidate.fullName,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16)),
                        const SizedBox(height: 4),
                        Text('ID: ${widget.candidate.id}'),
                        const SizedBox(height: 4),
                        Text(
                            'Nationality: ${widget.candidate.nationality ?? 'N/A'}'),
                        const SizedBox(height: 4),
                        Text('Job: ${widget.candidate.preferredJobPosition}'),
                        const SizedBox(height: 4),
                        Text('Country: ${widget.candidate.preferredCountry}'),
                      ],
                    ),
                  )
                ],
              ),
              const SizedBox(height: 12),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: _interviewType,
                            decoration: const InputDecoration(
                                labelText: 'Interview Type'),
                            items: ['Video Call', 'Voice Call']
                                .map((e) =>
                                    DropdownMenuItem(value: e, child: Text(e)))
                                .toList(),
                            onChanged: (v) => setState(
                                () => _interviewType = v ?? _interviewType),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            initialValue: _duration,
                            decoration:
                                const InputDecoration(labelText: 'Duration'),
                            items: [15, 30, 45, 60]
                                .map((d) => DropdownMenuItem(
                                    value: d, child: Text('$d Minutes')))
                                .toList(),
                            onChanged: (v) =>
                                setState(() => _duration = v ?? _duration),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            readOnly: true,
                            decoration: InputDecoration(
                                labelText: 'Interview Date',
                                suffixIcon: IconButton(
                                    icon: const Icon(Icons.calendar_today),
                                    onPressed: _pickDate)),
                            controller: TextEditingController(
                                text: DateFormat('yyyy-MM-dd')
                                    .format(_selectedDate)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            readOnly: true,
                            decoration: InputDecoration(
                                labelText: 'Interview Time',
                                suffixIcon: IconButton(
                                    icon: const Icon(Icons.schedule),
                                    onPressed: _pickTime)),
                            controller: TextEditingController(
                                text: _selectedTime.format(context)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      initialValue: _timezone,
                      readOnly: true,
                      decoration: const InputDecoration(labelText: 'Timezone'),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      decoration: const InputDecoration(
                          labelText: 'Interview Language'),
                      initialValue: _language,
                      onChanged: (v) => _language = v,
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _notesCtrl,
                      decoration: const InputDecoration(
                          labelText: 'Interview Notes',
                          hintText:
                              'We would like to discuss your experience working in Dubai.'),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                            child: OutlinedButton(
                                onPressed: () => Navigator.of(context).pop(),
                                child: const Text('Cancel'))),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _sending ? null : _sendRequest,
                            child: _sending
                                ? const SizedBox(
                                    height: 16,
                                    width: 16,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2))
                                : const Text('Send Interview Request'),
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
