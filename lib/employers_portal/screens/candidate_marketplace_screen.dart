import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:bliss_mobile/branding/bliss_brand.dart';
import 'package:bliss_mobile/marketplace/models/candidate_marketplace_models.dart';
import 'package:bliss_mobile/marketplace/screens/candidate_profile_screen.dart'
    as marketplace_profile;
import 'package:bliss_mobile/marketplace/services/candidate_marketplace_service.dart';
import 'package:bliss_mobile/marketplace/widgets/candidate_card.dart'
    as marketplace;
import '../models/candidate_model.dart';
import '../services/candidate_service.dart';
import '../services/employer_kyc_guard.dart';
import 'unified_deployment_screen.dart';

class CandidateMarketplaceScreen extends StatefulWidget {
  final CandidateService? service;
  final CandidateMarketplaceService? profileService;
  final String employerId;

  const CandidateMarketplaceScreen({
    super.key,
    this.service,
    this.profileService,
    this.employerId = '',
  });

  @override
  State<CandidateMarketplaceScreen> createState() =>
      _CandidateMarketplaceScreenState();
}

class _CandidateMarketplaceScreenState
    extends State<CandidateMarketplaceScreen> {
  final TextEditingController _searchController = TextEditingController();
  late final CandidateService _candidateService =
      widget.service ?? CandidateService();
  Timer? _searchDebounce;
  List<CandidateModel> _candidates = [];
  bool _loading = false;
  String _message = '';
  String? _selectedCountry;
  String? _selectedJob;
  String? _selectedAvailability;

  @override
  void initState() {
    super.initState();
    _loadCandidates();
  }

  Future<void> _loadCandidates() async {
    setState(() => _loading = true);
    try {
      await _candidateService.fetchCandidates(
        searchQuery: _searchController.text,
        country: _selectedCountry,
        position: _selectedJob,
        status: _selectedAvailability,
        refresh: true,
      );
      if (!mounted) return;
      setState(() {
        _candidates = List<CandidateModel>.from(_candidateService.candidates);
        _message = _candidateService.lastError ?? '';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _message = 'Unable to load candidates right now.');
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _bookmarkCandidate(CandidateModel candidate) async {
    if (candidate.candidateCode.trim().isEmpty) {
      setState(() => _message = 'This candidate cannot be shortlisted yet.');
      return;
    }
    final ok = await _candidateService.saveCandidateAsFavorite(
      candidate.candidateCode,
    );
    if (!mounted) return;
    setState(() => _message = ok
        ? '${candidate.name.trim().isEmpty ? 'Candidate' : candidate.name} added to your shortlist'
        : 'Unable to save candidate right now.');
  }

  Future<void> _requestInterview(CandidateModel candidate) async {
    final candidateId = candidate.id.trim().isNotEmpty
        ? candidate.id.trim()
        : candidate.candidateCode.trim();
    if (candidateId.isEmpty) {
      setState(() => _message = 'This candidate is not ready for interviews.');
      return;
    }
    if (!await EmployerKycGuard.ensureApproved(context)) return;
    if (!mounted) return;
    setState(() => _message =
        'Preparing interview for ${candidate.name.trim().isEmpty ? 'candidate' : candidate.name}');
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => UnifiedDeploymentScreen(
          employerId: widget.employerId,
          candidateId: candidateId,
          candidateName: candidate.name,
          jobPosition: candidate.preferredJobPosition,
          jobLocation: candidate.preferredCountry,
          salary: candidate.expectedSalary,
          country: candidate.preferredCountry,
          isInternational: candidate.preferredCountry.trim().isNotEmpty &&
              candidate.preferredCountry.trim().toLowerCase() != 'kenya',
        ),
      ),
    );
  }

  List<CandidateModel> _filteredCandidates() {
    final search = _searchController.text.toLowerCase();
    return _candidates.where((candidate) {
      final name = candidate.name.toLowerCase();
      final job = candidate.preferredJobPosition.toLowerCase();
      final country = candidate.preferredCountry.toLowerCase();
      final availability = candidate.availabilityStatus.toLowerCase();
      final matchesSearch = search.isEmpty ||
          name.contains(search) ||
          job.contains(search) ||
          country.contains(search);
      final matchesCountry = _selectedCountry == null ||
          _selectedCountry!.isEmpty ||
          country.contains(_selectedCountry!.toLowerCase());
      final matchesJob = _selectedJob == null ||
          _selectedJob!.isEmpty ||
          job.contains(_selectedJob!.toLowerCase());
      final matchesAvailability = _selectedAvailability == null ||
          _selectedAvailability!.isEmpty ||
          availability.contains(_selectedAvailability!.toLowerCase());
      return matchesSearch &&
          matchesCountry &&
          matchesJob &&
          matchesAvailability;
    }).toList();
  }

  CandidateMarketplaceItem _toMarketplaceCandidate(CandidateModel candidate) {
    return CandidateMarketplaceItem(
      id: candidate.id,
      candidateCode: candidate.candidateCode,
      fullName: candidate.name.trim().isEmpty ? 'Candidate' : candidate.name,
      photoUrl: candidate.passportPhoto,
      preferredJobPosition:
          _capitalizeDisplayText(candidate.preferredJobPosition),
      preferredCountry: _capitalizeDisplayText(candidate.preferredCountry),
      nationality: _capitalizeDisplayText(candidate.nationality),
      religion: _capitalizeDisplayText(candidate.religion),
      expectedSalary: candidate.expectedSalary > 0
          ? 'AED ${NumberFormat(candidate.expectedSalary % 1 == 0 ? '#,##0' : '#,##0.##', 'en_US').format(candidate.expectedSalary)} / month'
          : '',
      availabilityStatus: candidate.availabilityStatus,
      verificationBadge: candidate.isVerified ? 'Verified' : 'Pending',
      matchScore: 0,
      age: candidate.age,
      experienceYears: candidate.yearsOfExperience,
      educationLevel: _capitalizeDisplayText(candidate.educationLevel),
      maritalStatus: _capitalizeDisplayText(candidate.maritalStatus),
      children: candidate.children.trim(),
      skills: candidate.skills,
      language: candidate.languages,
      introductionVideoUrl: candidate.introductionVideo,
      professionalSummary: candidate.professionalSummary,
      verified: candidate.isVerified,
    );
  }

  String _capitalizeDisplayText(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty || trimmed.toLowerCase() == 'n/a') return '';
    return trimmed.split(RegExp(r'\s+')).map((word) {
      final letters = word.replaceAll(RegExp(r'[^A-Za-z]'), '');
      if (letters.isNotEmpty && letters == letters.toUpperCase()) return word;
      return word.isEmpty
          ? word
          : '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}';
    }).join(' ');
  }

  void _onSearchChanged(String value) {
    setState(() {});
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      if (mounted) _loadCandidates();
    });
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredCandidates();
    return Scaffold(
      backgroundColor: BlissBrand.lightGray,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: BlissBrand.primaryGreen,
        flexibleSpace:
            Container(decoration: BlissBrand.premiumHeaderDecoration),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('BLISS CONNECT',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.4)),
            Text('Candidate Marketplace',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700)),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                decoration: BlissBrand.premiumCardDecoration,
                padding: const EdgeInsets.all(BlissBrand.spacingLG),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.people_alt_rounded,
                            color: BlissBrand.primaryGreen, size: 28),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Browse verified candidates',
                                  style: BlissBrand.heading4Premium.copyWith(
                                      color: BlissBrand.primaryGreen)),
                              Text(
                                'Find trusted talent ready for your opportunities.',
                                style: BlissBrand.bodySmallPremium,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: BlissBrand.spacingLG),
                    TextField(
                      controller: _searchController,
                      decoration: const InputDecoration(
                        labelText: 'Search by name, role, or country',
                        prefixIcon: Icon(Icons.search),
                        border: OutlineInputBorder(),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      onChanged: _onSearchChanged,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        SizedBox(
                          width: 145,
                          child: DropdownButtonFormField<String>(
                            initialValue: _selectedCountry,
                            isExpanded: true,
                            decoration:
                                const InputDecoration(labelText: 'Country'),
                            items: [
                              'Kenya',
                              'Saudi Arabia',
                              'UAE',
                              'Qatar',
                              'Oman'
                            ]
                                .map((value) => DropdownMenuItem(
                                    value: value, child: Text(value)))
                                .toList(),
                            onChanged: (value) {
                              setState(() => _selectedCountry = value);
                              _loadCandidates();
                            },
                          ),
                        ),
                        SizedBox(
                          width: 145,
                          child: DropdownButtonFormField<String>(
                            initialValue: _selectedJob,
                            isExpanded: true,
                            decoration: const InputDecoration(labelText: 'Job'),
                            items: [
                              'Cleaning',
                              'Driving',
                              'Forklift',
                              'Nursing',
                              'Construction',
                              'Hospitality'
                            ]
                                .map((value) => DropdownMenuItem(
                                    value: value, child: Text(value)))
                                .toList(),
                            onChanged: (value) {
                              setState(() => _selectedJob = value);
                              _loadCandidates();
                            },
                          ),
                        ),
                        SizedBox(
                          width: 145,
                          child: DropdownButtonFormField<String>(
                            initialValue: _selectedAvailability,
                            isExpanded: true,
                            decoration: const InputDecoration(
                                labelText: 'Availability'),
                            items: [
                              'Available immediately',
                              'Available in 30 days',
                              'Currently employed'
                            ]
                                .map((value) => DropdownMenuItem(
                                    value: value, child: Text(value)))
                                .toList(),
                            onChanged: (value) {
                              setState(() => _selectedAvailability = value);
                              _loadCandidates();
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (_message.isNotEmpty) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(_message),
                ),
                const SizedBox(height: 16),
              ],
              if (_loading)
                const Center(child: CircularProgressIndicator())
              else if (filtered.isEmpty)
                const Center(
                    child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text('No matching candidates')))
              else
                LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth >= 700 ? 2 : 1;
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        mainAxisExtent: 350,
                        crossAxisSpacing: BlissBrand.spacingLG,
                        mainAxisSpacing: BlissBrand.spacingLG,
                      ),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final candidate = filtered[index];
                        final candidateCode =
                            candidate.candidateCode.trim().isNotEmpty
                                ? candidate.candidateCode
                                : candidate.id;
                        return marketplace.CandidateCard(
                          candidate: _toMarketplaceCandidate(candidate),
                          onBookmark: () => _bookmarkCandidate(candidate),
                          onView: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  marketplace_profile.CandidateProfileScreen(
                                candidateCode: candidateCode,
                                service: widget.profileService,
                                onInterview: () => _requestInterview(candidate),
                              ),
                            ),
                          ),
                          onInterview: () => _requestInterview(candidate),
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

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }
}
