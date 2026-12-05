import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../branding/bliss_brand.dart';
import '../../employers_portal/screens/registration_type_screen.dart';
import '../models/candidate_marketplace_models.dart';
import '../services/candidate_marketplace_service.dart';
import '../widgets/candidate_card.dart';
import '../widgets/interview_request_modal.dart';
import 'candidate_profile_screen.dart';

class CandidateMarketplaceScreen extends StatefulWidget {
  const CandidateMarketplaceScreen({
    super.key,
    CandidateMarketplaceService? service,
    FlutterSecureStorage? secureStorage,
  })  : _service = service,
        _secureStorage = secureStorage ?? const FlutterSecureStorage();

  final CandidateMarketplaceService? _service;
  final FlutterSecureStorage _secureStorage;

  @override
  State<CandidateMarketplaceScreen> createState() =>
      _CandidateMarketplaceScreenState();
}

class _CandidateMarketplaceScreenState
    extends State<CandidateMarketplaceScreen> {
  late final CandidateMarketplaceService _service =
      widget._service ?? CandidateMarketplaceService();
  final TextEditingController _searchController = TextEditingController();

  List<CandidateMarketplaceItem> _candidates = [];
  List<CandidateMarketplaceItem> _recommended = [];
  bool _loading = false;
  FlutterSecureStorage get _secureStorage => widget._secureStorage;
  String _message = '';

  Future<bool> get _isEmployerSignedIn async {
    final token = await _secureStorage.read(key: 'bliss_auth_token');
    return token != null && token.trim().isNotEmpty;
  }

  String? _country;
  String? _job;
  String? _availability;
  final String _sort = 'Best Match';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      final candidates = await _service.getCandidates();
      final recommended = await _service.getRecommendedCandidates();
      if (!mounted) return;
      setState(() {
        _candidates = candidates;
        _recommended = recommended;
      });
    } catch (_) {
      setState(() => _message = 'Unable to load the marketplace right now.');
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _openCandidateProfile(CandidateMarketplaceItem candidate) async {
    if (candidate.candidateCode.trim().isEmpty) {
      setState(() =>
          _message = 'This candidate is not available in the marketplace.');
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CandidateProfileScreen(
          candidateCode: candidate.candidateCode,
          service: _service,
        ),
      ),
    );
  }

  Future<void> _requestInterview(CandidateMarketplaceItem candidate) async {
    if (candidate.candidateCode.trim().isEmpty) {
      setState(
          () => _message = 'This candidate is not available for interviews.');
      return;
    }
    final currentContext = context;
    if (!(await _isEmployerSignedIn)) {
      await _promptEmployerAuth();
      return;
    }

    final opened = await showDialog<bool>(
      // ignore: use_build_context_synchronously
      context: currentContext,
      builder: (_) =>
          InterviewRequestModal(candidate: candidate, service: _service),
    );

    if (opened == true) {
      setState(() => _message = 'Interview request sent.');
    }
  }

  Future<void> _bookmarkCandidate(CandidateMarketplaceItem candidate) async {
    if (!(await _isEmployerSignedIn)) {
      await _promptEmployerAuth();
      return;
    }

    try {
      final success = await _service.bookmarkCandidate(BookmarkPayload(
        candidateId: candidate.id,
        candidateCode: candidate.candidateCode,
        fullName: candidate.fullName,
        photoUrl: candidate.photoUrl,
      ));
      if (!mounted) return;
      setState(() => _message = success
          ? 'Candidate saved successfully.'
          : 'Unable to save candidate right now. Please try again.');
    } catch (_) {
      if (!mounted) return;
      setState(() =>
          _message = 'Unable to save candidate right now. Please try again.');
    }
  }

  Future<void> _promptEmployerAuth() async {
    final dialogContext = context;
    final navigator = Navigator.of(dialogContext);
    final result = await showDialog<String>(
      context: dialogContext,
      builder: (context) {
        return AlertDialog(
          title: const Text('Employer Sign In Required'),
          content: const Text(
            'Please sign in or register for the employer portal to schedule interviews.',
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

    if (result == 'signIn') {
      await navigator.pushNamed('/employer-login');
    } else if (result == 'register') {
      await navigator.push(
        MaterialPageRoute(builder: (_) => const RegistrationTypeScreen()),
      );
    } else {
      setState(() =>
          _message = 'Please sign in or register to schedule an interview.');
    }
  }

  List<CandidateMarketplaceItem> _filteredCandidates() {
    final query = _searchController.text.toLowerCase();
    final filtered = _candidates.where((candidate) {
      final name = candidate.fullName.toLowerCase();
      final job = candidate.preferredJobPosition.toLowerCase();
      final country = candidate.preferredCountry.toLowerCase();
      final skills = candidate.skills.join(' ').toLowerCase();
      final match = query.isEmpty ||
          name.contains(query) ||
          job.contains(query) ||
          country.contains(query) ||
          skills.contains(query);
      final countryMatch = _country == null ||
          _country!.isEmpty ||
          candidate.preferredCountry
              .toLowerCase()
              .contains(_country!.toLowerCase());
      final jobMatch = _job == null ||
          _job!.isEmpty ||
          candidate.preferredJobPosition
              .toLowerCase()
              .contains(_job!.toLowerCase());
      final availabilityMatch = _availability == null ||
          _availability!.isEmpty ||
          candidate.availabilityStatus
              .toLowerCase()
              .contains(_availability!.toLowerCase());
      return match && countryMatch && jobMatch && availabilityMatch;
    }).toList();

    filtered.sort((a, b) {
      switch (_sort) {
        case 'Newest':
          return b.matchScore.compareTo(a.matchScore);
        case 'Lowest Salary':
          return a.expectedSalary.compareTo(b.expectedSalary);
        case 'Highest Salary':
          return b.expectedSalary.compareTo(a.expectedSalary);
        case 'Alphabetical':
          return a.fullName.compareTo(b.fullName);
        case 'Best Match':
        default:
          return b.matchScore.compareTo(a.matchScore);
      }
    });

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredCandidates();
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: _buildPremiumAppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(BlissBrand.spacingLG),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Premium Welcome Card
              _buildPremiumWelcomeCard(),
              const SizedBox(height: BlissBrand.spacingXL),

              if (_loading)
                _buildLoadingState()
              else if (filtered.isEmpty)
                _buildEmptyResultsState()
              else
                _buildCandidatesGrid(filtered, context),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildPremiumAppBar() {
    return AppBar(
      elevation: 0,
      backgroundColor: BlissBrand.primaryGreen,
      flexibleSpace: Container(
        decoration: BlissBrand.premiumHeaderDecoration,
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: BlissBrand.spacingLG),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'BLISS CONNECT',
                      style: TextStyle(
                        color: BlissBrand.whiteColor,
                        fontSize: 12,
                        fontWeight: BlissBrand.fontWeightBold,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const Text(
                      'Candidate Marketplace',
                      style: TextStyle(
                        color: BlissBrand.whiteColor,
                        fontSize: 20,
                        fontWeight: BlissBrand.fontWeightBold,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: BlissBrand.spacingLG),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: BlissBrand.whiteColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(BlissBrand.radiusMD),
                  ),
                  child: Icon(
                    BlissBrand.shieldIcon,
                    color: BlissBrand.whiteColor,
                    size: 24,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPremiumWelcomeCard() {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(BlissBrand.radiusLG),
        boxShadow: [BlissBrand.elevatedShadow],
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(BlissBrand.spacingLG),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: BlissBrand.premiumGradient,
                    borderRadius: BorderRadius.circular(BlissBrand.radiusMD),
                  ),
                  child: const Icon(
                    Icons.people_rounded,
                    color: BlissBrand.whiteColor,
                    size: 28,
                  ),
                ),
                const SizedBox(width: BlissBrand.spacingLG),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome Back, Employer',
                        style: BlissBrand.heading4Premium.copyWith(
                          color: BlissBrand.primaryGreen,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Browse paid candidate profiles and see verification status clearly',
                        style: BlissBrand.bodyMediumPremium.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: BlissBrand.spacingLG),
            Wrap(
              spacing: BlissBrand.spacingMD,
              runSpacing: BlissBrand.spacingMD,
              children: [
                _buildTrustStatChip(Icons.payments_rounded, 'Paid profiles'),
                _buildTrustStatChip(
                    Icons.verified_user_rounded, 'Verification status'),
                _buildTrustStatChip(Icons.timelapse_rounded, 'Fast shortlists'),
              ],
            ),
            const SizedBox(height: BlissBrand.spacingLG),
            Container(
              padding: const EdgeInsets.all(BlissBrand.spacingMD),
              decoration: BoxDecoration(
                color: BlissBrand.successColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(BlissBrand.radiusSM),
                border: Border.all(
                  color: BlissBrand.successColor.withOpacity(0.3),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    BlissBrand.checkCircleIcon,
                    color: BlissBrand.successColor,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Candidate profiles are paid and registered. Their verification status is shown on each card.',
                      style: BlissBrand.bodySmallPremium.copyWith(
                        color: BlissBrand.successColor,
                        fontWeight: BlissBrand.fontWeightMedium,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (_message.isNotEmpty) ...[
              const SizedBox(height: BlissBrand.spacingMD),
              Container(
                padding: const EdgeInsets.all(BlissBrand.spacingMD),
                decoration: BoxDecoration(
                  color: BlissBrand.infoColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(BlissBrand.radiusSM),
                  border: Border.all(
                    color: BlissBrand.infoColor.withOpacity(0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_rounded,
                      color: BlissBrand.infoColor,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _message,
                        style: BlissBrand.bodySmallPremium.copyWith(
                          color: BlissBrand.infoColor,
                          fontWeight: BlissBrand.fontWeightMedium,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTrustStatChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: BlissBrand.spacingMD,
        vertical: BlissBrand.spacingSM,
      ),
      decoration: BoxDecoration(
        color: BlissBrand.primaryGreen.withOpacity(0.08),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: BlissBrand.primaryGreen.withOpacity(0.18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: BlissBrand.primaryGreen),
          const SizedBox(width: 6),
          Text(
            label,
            style: BlissBrand.bodySmallPremium.copyWith(
              color: BlissBrand.primaryGreen,
              fontWeight: BlissBrand.fontWeightSemiBold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(BlissBrand.spacingXL),
        child: Column(
          children: [
            SizedBox(
              width: 60,
              height: 60,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation(BlissBrand.primaryGreen),
              ),
            ),
            const SizedBox(height: BlissBrand.spacingLG),
            Text(
              'Loading verified candidates...',
              style: BlissBrand.bodyMediumPremium.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyResultsState() {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(BlissBrand.radiusLG),
        boxShadow: [BlissBrand.elevatedShadow],
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      padding: const EdgeInsets.all(BlissBrand.spacingXXL),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 64,
              color: colorScheme.onSurfaceVariant.withOpacity(0.5),
            ),
            const SizedBox(height: BlissBrand.spacingLG),
            Text(
              'No candidates found',
              style: BlissBrand.heading4Premium.copyWith(
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: BlissBrand.spacingSM),
            Text(
              'Try adjusting your filters or search criteria',
              style: BlissBrand.bodyMediumPremium.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCandidatesGrid(
    List<CandidateMarketplaceItem> filtered,
    BuildContext context,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth >= 600 ? 2 : 1;
        return GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisExtent: 380,
            crossAxisSpacing: BlissBrand.spacingLG,
            mainAxisSpacing: BlissBrand.spacingLG,
          ),
          itemCount: filtered.length,
          itemBuilder: (context, index) {
            final candidate = filtered[index];
            return _buildPremiumCandidateCard(candidate, context);
          },
        );
      },
    );
  }

  Widget _buildPremiumCandidateCard(
    CandidateMarketplaceItem candidate,
    BuildContext context,
  ) {
    return CandidateCard(
      candidate: candidate,
      onView: () => _openCandidateProfile(candidate),
      onInterview: () => _requestInterview(candidate),
      onBookmark: () => _bookmarkCandidate(candidate),
    );
  }
}
