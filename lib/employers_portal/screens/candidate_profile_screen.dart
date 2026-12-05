import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/candidate_service.dart';
import '../services/employer_chat_service.dart';
import '../services/employer_kyc_guard.dart';
import 'employer_chat_screen.dart';
import 'unified_deployment_screen.dart';

class CandidateProfileScreen extends StatefulWidget {
  final String candidateId;
  final String employerId;
  final String? candidateCode;
  final CandidateService? service;

  const CandidateProfileScreen({
    super.key,
    required this.candidateId,
    this.employerId = '',
    this.candidateCode,
    this.service,
  });

  @override
  State<CandidateProfileScreen> createState() => _CandidateProfileScreenState();
}

class _CandidateProfileScreenState extends State<CandidateProfileScreen> {
  late final CandidateService _candidateService =
      widget.service ?? CandidateService();
  bool _submitting = false;
  bool _loading = false;
  String _statusMessage = '';
  Map<String, dynamic> _profile = {};

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _loading = true;
      _statusMessage = '';
      _profile = {};
    });
    try {
      final result = await _candidateService.getCandidateProfile(
        widget.candidateCode?.trim().isNotEmpty == true
            ? widget.candidateCode!.trim()
            : widget.candidateId,
      );
      if (!mounted) return;
      final candidate = result['candidate'];
      if (result['success'] == true && candidate is Map<String, dynamic>) {
        setState(() => _profile = _normalizeProfile(candidate));
      } else {
        setState(() => _statusMessage =
            result['error']?.toString() ?? 'Unable to load candidate profile');
      }
    } catch (error) {
      if (!mounted) return;
      setState(() =>
          _statusMessage = error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = _profile;
    return Scaffold(
      appBar: AppBar(
        title: Text(profile['fullName']?.toString().isNotEmpty == true
            ? profile['fullName'].toString()
            : 'Candidate Profile'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : profile.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _statusMessage.isEmpty
                              ? 'Candidate profile is unavailable.'
                              : _statusMessage,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: _loadProfile,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 36,
                                    backgroundImage: (profile['photoUrl'] ?? '')
                                            .toString()
                                            .isNotEmpty
                                        ? NetworkImage(
                                            profile['photoUrl'].toString())
                                        : null,
                                    child: (profile['photoUrl'] ?? '')
                                            .toString()
                                            .isEmpty
                                        ? Text(_initialFor(profile['fullName']))
                                        : null,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          profile['fullName']
                                                      ?.toString()
                                                      .isNotEmpty ==
                                                  true
                                              ? profile['fullName'].toString()
                                              : 'Candidate',
                                          style: const TextStyle(
                                              fontSize: 22,
                                              fontWeight: FontWeight.bold),
                                        ),
                                        Text(
                                          profile['candidateCode']
                                                  ?.toString() ??
                                              '',
                                          style: const TextStyle(
                                              color: Colors.grey),
                                        ),
                                        const SizedBox(height: 4),
                                        Chip(
                                          label: Text(
                                            profile['verificationBadge'] ??
                                                'Verified Candidate',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  if (_hasProfileValue(
                                      profile['preferredJobPosition']))
                                    _infoChip(
                                      Icons.work,
                                      profile['preferredJobPosition'],
                                    ),
                                  if (_hasProfileValue(
                                      profile['preferredCountry']))
                                    _infoChip(
                                      Icons.flag,
                                      profile['preferredCountry'],
                                    ),
                                  if (_hasProfileValue(
                                      profile['expectedSalary']))
                                    _infoChip(
                                      Icons.attach_money,
                                      profile['expectedSalary'],
                                    ),
                                  if (_hasProfileValue(
                                      profile['availabilityStatus']))
                                    _infoChip(
                                      Icons.schedule,
                                      profile['availabilityStatus'],
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _section('Professional Summary',
                          profile['professionalSummary'] ?? ''),
                      _section('Skills', _formatTagValues(profile['skills'])),
                      _section(
                          'Work Experience', profile['workExperience'] ?? ''),
                      _section('Education', profile['education'] ?? ''),
                      _section(
                          'Languages', _formatTagValues(profile['languages'])),
                      _section('Certificates', profile['certificates'] ?? ''),
                      const SizedBox(height: 16),
                      if (_statusMessage.isNotEmpty) ...[
                        Text(_statusMessage,
                            style: TextStyle(
                                color: Theme.of(context).colorScheme.primary)),
                        const SizedBox(height: 8),
                      ],
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _openCandidateChat,
                          icon: const Icon(Icons.chat_bubble_outline),
                          label: const Text('Chat with candidate'),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed:
                              _submitting ? null : _startDeploymentProcess,
                          icon: const Icon(Icons.rocket_launch),
                          label: Text(_submitting
                              ? 'Opening deployment process...'
                              : 'Start Deployment Process'),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }

  Future<void> _startDeploymentProcess() async {
    if (!await EmployerKycGuard.ensureApproved(context)) return;
    if (!mounted) return;
    setState(() => _submitting = true);
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => UnifiedDeploymentScreen(
          employerId: widget.employerId,
          candidateId: widget.candidateId,
          candidateName: profileName,
          jobPosition: profilePosition,
          jobLocation: profileCountry,
          salary: profileSalary,
          country: profileCountry,
          isInternational: _isInternationalCountry(profileCountry),
        ),
      ),
    );
    if (!mounted) return;
    setState(() => _submitting = false);
  }

  Future<void> _openCandidateChat() async {
    try {
      final result =
          await EmployerChatService().startConversation(widget.candidateId);
      if (!mounted) return;
      final conversation = result['conversation'] as Map<String, dynamic>;
      final candidate = result['candidate'] as Map<String, dynamic>;
      final conversationId =
          (conversation['_id'] ?? conversation['conversationId'] ?? '')
              .toString();
      if (conversationId.isEmpty)
        throw Exception('Chat conversation was not created');
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => EmployerConversationScreen(
            conversationId: conversationId,
            employerId: widget.employerId,
            candidateId: (candidate['id'] ?? '').toString(),
            candidateName: (candidate['name'] ?? profileName).toString(),
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(error.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  String get profileName => _profile['fullName'] ?? 'Candidate';
  String get profilePosition =>
      _profile['preferredJobPosition'] ?? 'Position pending';
  String get profileCountry =>
      _profile['preferredCountry'] ?? 'Country pending';
  double get profileSalary =>
      (_profile['expectedSalaryValue'] as double?) ?? 0.0;

  Widget _infoChip(IconData icon, String text) {
    return Chip(avatar: Icon(icon, size: 16), label: Text(text));
  }

  Widget _section(String title, String value) {
    if (value.trim().isEmpty) return const SizedBox.shrink();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          Text(value),
        ]),
      ),
    );
  }

  Map<String, dynamic> _normalizeProfile(Map<String, dynamic> raw) {
    final data = Map<String, dynamic>.from(raw);
    data['candidateId'] = data['candidateId'] ?? data['id'] ?? '';
    data['fullName'] = data['fullName'] ?? data['name'] ?? '';
    data['candidateCode'] = data['candidateCode'] ?? '';
    data['preferredJobPosition'] = _capitalizeProfileValue(
      data['preferredJobPosition'] ?? data['jobPosition'],
    );
    data['preferredCountry'] = _capitalizeProfileValue(
      data['preferredCountry'] ?? data['country'],
    );
    final salaryString = data['expectedSalary']?.toString() ?? '';
    data['expectedSalary'] = _formatSalary(salaryString);
    data['expectedSalaryValue'] = _parseSalaryValue(salaryString);
    data['availabilityStatus'] =
        _formatProfileValue(data['availabilityStatus']);
    data['verificationBadge'] = data['isVerified'] == true
        ? 'Verified Candidate'
        : 'Pending Verification';
    data['isInternational'] =
        (data['jobType']?.toString().toLowerCase().contains('international') ??
                false) ||
            _isInternationalCountry(data['preferredCountry']?.toString() ?? '');
    data['professionalSummary'] = data['professionalSummary']?.toString() ?? '';
    data['skills'] = _formatProfileValue(data['skills']);
    data['workExperience'] = _formatProfileValue(
      data['workExperience'] ?? data['experience'],
    );
    data['education'] =
        _capitalizeProfileValue(_formatProfileValue(data['education']));
    data['languages'] = _formatProfileValue(data['languages']);
    data['certificates'] = _formatProfileValue(data['certificates']);
    data['nationality'] = _capitalizeProfileValue(data['nationality']);
    data['religion'] = _capitalizeProfileValue(data['religion']);
    data['maritalStatus'] = _capitalizeProfileValue(data['maritalStatus']);
    return data;
  }

  String _initialFor(dynamic name) {
    final text = name?.toString().trim() ?? '';
    return text.isEmpty ? 'C' : text.substring(0, 1).toUpperCase();
  }

  String _formatProfileValue(dynamic value) {
    if (value == null) return '';
    if (value is List) {
      return value
          .map(_formatProfileValue)
          .where((item) => item.isNotEmpty)
          .join(', ');
    }
    if (value is Map) {
      return value.entries
          .where((entry) => _hasProfileValue(entry.value))
          .map((entry) => '${entry.key}: ${entry.value}')
          .join(' · ');
    }
    final text = value.toString().trim();
    return _isMissingProfileValue(text) ? '' : text;
  }

  String _formatTagValues(dynamic value) {
    final text = value is List ? value.join(',') : value?.toString() ?? '';
    return text
        .trim()
        .replaceAll(RegExp(r'^\[|\]$'), '')
        .split(',')
        .map((item) => _capitalizeProfileValue(
            item.trim().replaceAll('"', '').replaceAll("'", '')))
        .where((item) => item.isNotEmpty)
        .join(', ');
  }

  String _capitalizeProfileValue(dynamic value) {
    final text = _formatProfileValue(value);
    if (text.isEmpty) return '';
    return text.split(RegExp(r'\s+')).map((word) {
      final letters = word.replaceAll(RegExp(r'[^A-Za-z]'), '');
      if (letters.isNotEmpty && letters == letters.toUpperCase()) return word;
      return '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}';
    }).join(' ');
  }

  String _formatSalary(String value) {
    if (_isMissingProfileValue(value)) return '';
    final amount = _parseSalaryValue(value);
    if (amount <= 0) return '';
    final pattern = amount % 1 == 0 ? '#,##0' : '#,##0.##';
    return 'AED ${NumberFormat(pattern, 'en_US').format(amount)} / month';
  }

  bool _hasProfileValue(dynamic value) =>
      !_isMissingProfileValue(_formatProfileValue(value));

  bool _isMissingProfileValue(String value) {
    final normalized = value.trim().toLowerCase();
    return normalized.isEmpty ||
        {'n/a', 'na', 'nill', 'nil', 'null', 'undefined'}.contains(normalized);
  }

  double _parseSalaryValue(String salaryText) {
    final cleaned = salaryText.replaceAll(RegExp(r'[^0-9.]'), '');
    return double.tryParse(cleaned) ?? 0.0;
  }

  bool _isInternationalCountry(String country) {
    final normalized = country.trim().toLowerCase();
    if (normalized.isEmpty) return false;

    const localCountries = ['kenya'];
    return !localCountries.contains(normalized);
  }
}
