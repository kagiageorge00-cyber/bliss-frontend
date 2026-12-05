import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:intl/intl.dart';
import 'package:video_player/video_player.dart';
import 'package:bliss_mobile/employers_portal/screens/registration_type_screen.dart';

import '../models/candidate_marketplace_models.dart';
import '../services/candidate_marketplace_service.dart';
import '../widgets/interview_request_modal.dart';

class CandidateProfileScreen extends StatefulWidget {
  const CandidateProfileScreen({
    super.key,
    required this.candidateCode,
    this.service,
    this.onInterview,
  });

  final String candidateCode;
  final CandidateMarketplaceService? service;
  final Future<void> Function()? onInterview;

  @override
  State<CandidateProfileScreen> createState() => _CandidateProfileScreenState();
}

class _CandidateProfileScreenState extends State<CandidateProfileScreen> {
  late final CandidateMarketplaceService _service =
      widget.service ?? CandidateMarketplaceService();
  CandidateProfile? _profile;
  VideoPlayerController? _videoController;
  bool _loading = false;
  // ignore: prefer_final_fields
  bool _submitting = false;
  bool _videoInitialized = false;
  bool _showAuthPrompt = false;
  final _secureStorage = const FlutterSecureStorage();
  String _message = '';

  Future<bool> get _isEmployerSignedIn async {
    final token = await _secureStorage.read(key: 'bliss_auth_token');
    return token != null && token.trim().isNotEmpty;
  }

  @override
  void initState() {
    super.initState();
    log('CandidateProfileScreen init candidateCode=${widget.candidateCode}',
        name: 'CandidateProfileScreen');
    _loadProfile();
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _loading = true;
      _message = '';
      _showAuthPrompt = false;
    });

    if (widget.candidateCode.trim().isEmpty) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _message = 'Candidate ID is invalid. Please return and try again.';
      });
      return;
    }

    final result =
        await _service.fetchCandidateProfile(widget.candidateCode.trim());
    if (!mounted) return;

    if (result.isSuccess && result.profile != null) {
      setState(() {
        _profile = result.profile;
        _videoInitialized = false;
      });
      if (_profile!.videoUrl?.isNotEmpty == true) {
        try {
          await _initializeVideo(_profile!.videoUrl!);
        } catch (error) {
          log('Video initialization failed: $error',
              name: 'CandidateProfileScreen');
          _videoController?.dispose();
          _videoController = null;
          if (!mounted) return;
          setState(() => _videoInitialized = false);
        }
      } else {
        _videoController?.dispose();
        _videoController = null;
      }
    } else {
      setState(() {
        _profile = null;
        _message = result.errorMessage ?? 'Unable to load candidate profile.';
        _showAuthPrompt = result.statusCode == 401;
      });
    }

    if (mounted) {
      setState(() => _loading = false);
    }
  }

  Future<void> _initializeVideo(String url) async {
    _videoController?.dispose();
    _videoController = VideoPlayerController.networkUrl(Uri.parse(url));
    await _videoController!.initialize();
    if (!mounted) return;
    setState(() => _videoInitialized = true);
  }

  Future<void> _requestInterview() async {
    if (widget.onInterview != null) {
      await widget.onInterview!();
      return;
    }

    final currentContext = context;
    if (!(await _isEmployerSignedIn)) {
      await _promptEmployerAuth();
      return;
    }

    if (_profile == null) return;
    final opened = await showDialog<bool>(
      // ignore: use_build_context_synchronously
      context: currentContext,
      builder: (_) =>
          InterviewRequestModal(candidate: _profile!, service: _service),
    );
    if (!mounted) return;

    if (opened == true) {
      setState(() => _message = 'Interview request sent.');
    }
  }

  Future<void> _promptEmployerAuth() async {
    final dialogContext = context;
    final navigator = Navigator.of(dialogContext);
    final choice = await showDialog<String>(
      context: dialogContext,
      builder: (context) {
        return AlertDialog(
          title: const Text('Employer Sign In Required'),
          content: const Text(
            'Please sign in or register for the employer portal to schedule an interview.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop('register'),
              child: const Text('Register'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop('signIn'),
              child: const Text('Sign In'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    );

    if (!mounted) return;

    if (choice == 'signIn') {
      navigator.pushNamed('/employer-login');
    } else if (choice == 'register') {
      navigator.push(
        MaterialPageRoute(
          builder: (_) => const RegistrationTypeScreen(),
        ),
      );
    } else {
      setState(() =>
          _message = 'Please sign in or register to schedule an interview.');
    }
  }

  String _displayValue(String? value, {bool capitalize = false}) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty ||
        {'n/a', 'na', 'nill', 'nil', 'null', 'undefined'}
            .contains(trimmed.toLowerCase())) {
      return '';
    }
    return capitalize ? _capitalizeDisplayText(trimmed) : trimmed;
  }

  String _capitalizeDisplayText(String value) {
    return value.trim().split(RegExp(r'\s+')).map((word) {
      final letters = word.replaceAll(RegExp(r'[^A-Za-z]'), '');
      if (letters.isNotEmpty && letters == letters.toUpperCase()) return word;
      return word.isEmpty
          ? word
          : '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}';
    }).join(' ');
  }

  String _formatSalary(String value) {
    final trimmed = _displayValue(value);
    if (trimmed.isEmpty) return '';
    final amount = RegExp(r'\d+(?:\.\d+)?').firstMatch(trimmed)?.group(0);
    if (amount == null) return trimmed;
    final parsed = double.tryParse(amount);
    if (parsed == null) return trimmed;
    if (parsed <= 0) return '';
    final pattern = parsed % 1 == 0 ? '#,##0' : '#,##0.##';
    return 'AED ${NumberFormat(pattern, 'en_US').format(parsed)} / month';
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_profile == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Candidate Profile')),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 32),
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Icon(Icons.error_outline,
                            size: 56, color: Colors.red.shade700),
                        const SizedBox(height: 16),
                        Text(
                          _message.isNotEmpty
                              ? _message
                              : 'Candidate profile not available.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ElevatedButton(
                              onPressed: _loadProfile,
                              child: const Text('Retry'),
                            ),
                            if (_showAuthPrompt) ...[
                              const SizedBox(width: 12),
                              OutlinedButton(
                                onPressed: () {
                                  Navigator.of(context)
                                      .pushNamed('/employer-login');
                                },
                                child: const Text('Sign in'),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final profile = _profile!;
    final documentChecks = <String, bool>{
      'Introduction Video Available': profile.videoUrl?.isNotEmpty == true,
      'Passport Available': profile.passportReady ||
          profile.documentsVerification['passport']?.toLowerCase() ==
              'verified' ||
          profile.documentsVerification['passport']?.toLowerCase() ==
              'available',
      'Medical Report Available': profile.medicalVerified ||
          profile.documentsVerification['medical']?.toLowerCase() ==
              'verified' ||
          profile.documentsVerification['medical']?.toLowerCase() ==
              'available',
      'Certificate of Good Conduct Available': profile
                  .documentsVerification['policeClearance']
                  ?.toLowerCase() ==
              'verified' ||
          profile.documentsVerification['policeClearance']?.toLowerCase() ==
              'available' ||
          profile.documentsVerification['goodConduct']?.toLowerCase() ==
              'verified' ||
          profile.documentsVerification['goodConduct']?.toLowerCase() ==
              'available',
      'CV Available': profile.certificates.isNotEmpty ||
          profile.documentsVerification['resume']?.toLowerCase() ==
              'verified' ||
          profile.documentsVerification['resume']?.toLowerCase() ==
              'available' ||
          profile.documentsVerification['cv']?.toLowerCase() == 'verified' ||
          profile.documentsVerification['cv']?.toLowerCase() == 'available',
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Candidate Details')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      if (profile.videoUrl != null &&
                          profile.videoUrl!.isNotEmpty)
                        _buildIntroductionVideoPanel(profile.videoUrl!)
                      else
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: const Text(
                            'INTRODUCTION VIDEO',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                      const SizedBox(height: 18),
                      if (_displayValue(profile.id).isNotEmpty)
                        Text(
                          'Candidate ID : ${_displayValue(profile.id)}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      if (profile.candidateCode.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Candidate Code : ${_displayValue(profile.candidateCode)}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      if (_displayValue(profile.fullName).isNotEmpty)
                        Text(
                          'Candidate Name : ${_displayValue(profile.fullName)}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      const SizedBox(height: 16),
                      const Divider(),
                      const SizedBox(height: 10),
                      _buildProfileLine(
                        'Job Position',
                        _displayValue(profile.preferredJobPosition,
                            capitalize: true),
                      ),
                      _buildProfileLine(
                        'Destination',
                        _displayValue(profile.preferredCountry,
                            capitalize: true),
                      ),
                      _buildProfileLine(
                        'Nationality',
                        _displayValue(profile.nationality, capitalize: true),
                      ),
                      _buildProfileLine(
                        'Religion',
                        _displayValue(profile.religion, capitalize: true),
                      ),
                      _buildProfileLine(
                        'Age',
                        profile.age > 0 ? '${profile.age} Years' : '',
                      ),
                      _buildProfileLine(
                        'Marital Status',
                        _displayValue(profile.maritalStatus, capitalize: true),
                      ),
                      _buildProfileLine(
                        'Children',
                        _displayValue(profile.children),
                      ),
                      _buildProfileLine(
                        'Education',
                        _displayValue(profile.educationLevel, capitalize: true),
                      ),
                      _buildProfileLine(
                        'Experience',
                        profile.yearsOfExperience > 0
                            ? '${profile.yearsOfExperience} Years'
                            : '',
                      ),
                      _buildProfileLine(
                        'Expected Salary',
                        _formatSalary(profile.expectedSalary),
                      ),
                      _buildProfileLine(
                        'Availability',
                        _displayValue(profile.availabilityStatus),
                      ),
                      if (profile.professionalSummary?.trim().isNotEmpty ==
                          true)
                        _buildDataSection(
                          'Professional Summary',
                          profile.professionalSummary!.trim(),
                        ),
                      if (profile.careerObjective?.trim().isNotEmpty == true)
                        _buildDataSection(
                          'Career Objective',
                          profile.careerObjective!.trim(),
                        ),
                      _buildRecordSection(
                        'Work Experience',
                        profile.workExperience,
                      ),
                      _buildRecordSection('Education', profile.education),
                      if (profile.employmentHistory.isNotEmpty)
                        _buildRecordSection(
                          'Employment History',
                          profile.employmentHistory,
                        ),
                      const SizedBox(height: 10),
                      const Divider(),
                      const SizedBox(height: 12),
                      _buildChecklistHeader('Skills'),
                      const SizedBox(height: 8),
                      if (profile.skills.isNotEmpty)
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          children: profile.skills
                              .map(
                                (skill) => _buildBulletItem(
                                  _capitalizeDisplayText(skill),
                                ),
                              )
                              .toList(),
                        )
                      else
                        const Text('No skills listed'),
                      const SizedBox(height: 18),
                      _buildChecklistHeader('Languages'),
                      const SizedBox(height: 8),
                      if (profile.languages.isNotEmpty)
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          children: profile.languages
                              .map(
                                (language) => _buildBulletItem(
                                  _capitalizeDisplayText(language),
                                ),
                              )
                              .toList(),
                        )
                      else
                        const Text('No languages listed'),
                      if (profile.certificates.isNotEmpty) ...[
                        const SizedBox(height: 18),
                        _buildChecklistHeader('Certificates'),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          children: profile.certificates
                              .map(_buildBulletItem)
                              .toList(),
                        ),
                      ],
                      if (profile.gallery.isNotEmpty) ...[
                        const SizedBox(height: 18),
                        _buildChecklistHeader('Photos'),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 110,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: profile.gallery.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 8),
                            itemBuilder: (context, index) => ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.network(
                                profile.gallery[index],
                                width: 110,
                                height: 110,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 18),
                      _buildChecklistHeader('Documents'),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: documentChecks.entries
                            .where((entry) => entry.value)
                            .map(
                              (entry) => _buildBulletItem(entry.key),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: 220,
                        child: ElevatedButton(
                          onPressed: _submitting ? null : _requestInterview,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: Text(
                            _submitting
                                ? 'Requesting Interview...'
                                : 'Request Interview',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIntroductionVideoPanel(String videoUrl) {
    if (!_videoInitialized || _videoController == null) {
      return Container(
        width: double.infinity,
        height: 180,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: Colors.grey.shade200,
        ),
        child: const Center(
          child: Text(
            'INTRODUCTION VIDEO',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              letterSpacing: 0.8,
            ),
          ),
        ),
      );
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: Colors.black,
      ),
      child: AspectRatio(
        aspectRatio: _videoController!.value.aspectRatio,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: FittedBox(
                fit: BoxFit.contain,
                child: SizedBox(
                  width: _videoController!.value.size.width,
                  height: _videoController!.value.size.height,
                  child: VideoPlayer(_videoController!),
                ),
              ),
            ),
            Positioned(
              bottom: 8,
              child: IconButton(
                onPressed: () {
                  if (_videoController!.value.isPlaying) {
                    _videoController!.pause();
                  } else {
                    _videoController!.play();
                  }
                  setState(() {});
                },
                icon: Icon(
                  _videoController!.value.isPlaying
                      ? Icons.pause_circle_filled
                      : Icons.play_circle_fill,
                  color: Colors.white,
                  size: 42,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileLine(String label, String value) {
    if (value.trim().isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 148,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          const Text(' : '),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }

  Widget _buildDataSection(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 5),
            Text(value),
          ],
        ),
      ),
    );
  }

  Widget _buildRecordSection(
    String title,
    List<Map<String, String>> records,
  ) {
    final visibleRecords = records
        .map(
          (record) => record.entries
              .where((entry) => _displayValue(entry.value).isNotEmpty)
              .map((entry) => '${entry.key}: ${entry.value}')
              .join(' • '),
        )
        .where((record) => record.isNotEmpty)
        .toList();
    if (visibleRecords.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 5),
            ...visibleRecords.map(
              (record) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(record),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChecklistHeader(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 16,
        ),
      ),
    );
  }

  Widget _buildBulletItem(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check, size: 16, color: Colors.green.shade700),
          const SizedBox(width: 6),
          Text(text),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget _buildChecklist(String title, Map<String, bool> items) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            ...items.entries.map(
              (entry) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Icon(
                      entry.value ? Icons.check_circle : Icons.circle_outlined,
                      color: entry.value ? Colors.green : Colors.grey,
                      size: 18,
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text(entry.key)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, String value) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style:
                    const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 8),
            Text(value),
          ],
        ),
      ),
    );
  }

  Widget _buildExpandedSection(String title, List<String> items) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style:
                    const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 12),
            ...items.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(item.isNotEmpty ? item : 'N/A'),
                )),
          ],
        ),
      ),
    );
  }

  Widget _infoChip(IconData icon, String label) {
    return Chip(avatar: Icon(icon, size: 16), label: Text(label));
  }
}
