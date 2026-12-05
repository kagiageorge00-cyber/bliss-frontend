import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bliss_mobile/theme.dart';
import 'package:bliss_mobile/widgets/logo.dart';
import '../models/global_marketplace_models.dart';
import '../services/global_marketplace_service.dart';
import '../widgets/global_job_card.dart';
import 'global_job_details_screen.dart';

class GlobalMarketplaceHomeScreen extends StatefulWidget {
  const GlobalMarketplaceHomeScreen({super.key});

  @override
  State<GlobalMarketplaceHomeScreen> createState() =>
      _GlobalMarketplaceHomeScreenState();
}

class _GlobalMarketplaceHomeScreenState
    extends State<GlobalMarketplaceHomeScreen> {
  final GlobalMarketplaceService _service = GlobalMarketplaceService();
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final Set<String> _savedJobIds = {};
  final Set<String> _shortlistedJobIds = {};
  List<GlobalJob> _jobs = [];
  bool _loading = false;
  String? _country;
  int _bannerPageIndex = 0;
  late final PageController _bannerPageController;
  Timer? _bannerTimer;
  Timer? _marketplaceRefreshTimer;
  final List<String> _fallbackBannerImages = [
    'assets/images/global1.png',
    'assets/images/global2.png',
    'assets/images/global3.png',
  ];

  List<MarketplaceBanner> get _bannerSlides {
    final slides = <MarketplaceBanner>[];
    final seenImages = <String>{};
    for (final job in _jobs) {
      final image = job.firstImage.trim();
      if (image.isNotEmpty && seenImages.add(image)) {
        slides.add(MarketplaceBanner(imageUrl: image, job: job));
      }
    }
    for (final image in _fallbackBannerImages) {
      if (seenImages.add(image)) {
        slides.add(MarketplaceBanner(imageUrl: image));
      }
    }
    return slides;
  }

  List<String> get _bannerImages =>
      _bannerSlides.map((slide) => slide.imageUrl).toList(growable: false);

  String? _activeFilter;
  String? _errorMessage;
  int _requestGeneration = 0;
  int _currentPage = 1;
  bool _hasMoreJobs = true;
  bool _loadingMore = false;
  SharedPreferences? _preferences;

  List<GlobalJob> get _featuredJobs =>
      _jobs.where((job) => job.isFeatured).toList(growable: false);

  List<GlobalJob> get _urgentJobs =>
      _jobs.where((job) => job.isUrgent).toList(growable: false);

  List<GlobalJob> get _internationalJobs =>
      _jobs.where((job) => job.isInternational).toList(growable: false);

  List<GlobalJob> get _remoteJobs => _jobs
      .where((job) => job.workLocation.toLowerCase().contains('remote'))
      .toList(growable: false);

  List<GlobalJob> get _localJobs =>
      _jobs.where((job) => !job.isInternational).toList(growable: false);

  List<String> get _jobCategoryFilters => _jobs
      .map((job) => job.jobCategory.trim())
      .where((category) => category.isNotEmpty)
      .toSet()
      .toList(growable: false);

  List<String> get _filterOptions {
    final options = <String>[];
    if (_featuredJobs.isNotEmpty) options.add('Featured Jobs');
    if (_urgentJobs.isNotEmpty) options.add('Urgent Jobs');
    if (_internationalJobs.isNotEmpty) options.add('International Jobs');
    if (_remoteJobs.isNotEmpty) options.add('Remote Jobs');
    if (_localJobs.isNotEmpty) options.add('Local Jobs');
    for (final category in _jobCategoryFilters) {
      if (!options.contains(category)) options.add(category);
    }
    return options;
  }

  List<GlobalJob> get _filteredJobs {
    if (_activeFilter == null) return _jobs;
    switch (_activeFilter) {
      case 'Featured Jobs':
        return _featuredJobs;
      case 'Urgent Jobs':
        return _urgentJobs;
      case 'International Jobs':
        return _internationalJobs;
      case 'Remote Jobs':
        return _remoteJobs;
      case 'Local Jobs':
        return _localJobs;
      default:
        return _jobs
            .where((job) => job.jobCategory == _activeFilter)
            .toList(growable: false);
    }
  }

  @override
  void initState() {
    super.initState();
    _bannerPageController = PageController();
    _loadSavedState();
    _loadData();
    _marketplaceRefreshTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => _refreshMarketplaceSilently(),
    );
    _scrollController.addListener(_onScroll);
    if (!mounted) return;
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _marketplaceRefreshTimer?.cancel();
    _bannerPageController.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _startBannerAutoplay() {
    _bannerTimer?.cancel();
    if (_bannerImages.length < 2) return;

    _bannerTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_bannerPageController.hasClients) return;

      final currentPage =
          (_bannerPageController.page ?? _bannerPageIndex).toInt();
      final nextPage = (currentPage + 1) % _bannerImages.length;

      _bannerPageController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
      );
    });
  }

  Future<void> _loadData() async {
    final requestGeneration = ++_requestGeneration;
    setState(() {
      _loading = true;
      _errorMessage = null;
      _currentPage = 1;
      _hasMoreJobs = true;
    });
    try {
      final result = await _service.getJobsPage(
        search: _searchController.text,
        country: _country,
        page: 1,
      );
      if (!mounted || requestGeneration != _requestGeneration) return;
      setState(() {
        _jobs = result.jobs;
        _activeFilter = null;
        _bannerPageIndex = 0;
        _currentPage = result.page;
        _hasMoreJobs = result.hasMore;
      });
      if (_bannerPageController.hasClients) {
        _bannerPageController.jumpToPage(0);
      }
      _startBannerAutoplay();
    } catch (error) {
      if (!mounted || requestGeneration != _requestGeneration) return;
      setState(() {
        _errorMessage = error is MarketplaceApiException
            ? error.message
            : 'Unable to load marketplace jobs. Please check your network and try again.';
      });
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _refreshMarketplaceSilently() async {
    if (!mounted || _loading || _loadingMore) return;
    final requestGeneration = ++_requestGeneration;

    try {
      final result = await _service.getJobsPage(
        search: _searchController.text,
        country: _country,
        page: 1,
      );
      if (!mounted || requestGeneration != _requestGeneration) return;

      final previousBannerCount = _bannerImages.length;
      final currentPage = _bannerPageController.hasClients
          ? (_bannerPageController.page ?? _bannerPageIndex).round()
          : _bannerPageIndex;

      setState(() {
        _jobs = result.jobs;
        _currentPage = result.page;
        _hasMoreJobs = result.hasMore;
      });

      final nextBannerCount = _bannerImages.length;
      if (nextBannerCount != previousBannerCount) {
        final safePage = currentPage.clamp(0, nextBannerCount - 1);
        _bannerPageIndex = safePage;
        if (_bannerPageController.hasClients) {
          _bannerPageController.jumpToPage(safePage);
        }
        _startBannerAutoplay();
      }
    } catch (_) {
      // Keep the currently displayed marketplace when a background refresh fails.
    }
  }

  Future<void> _loadMoreJobs() async {
    if (!mounted || _loading || _loadingMore || !_hasMoreJobs) return;
    final requestGeneration = _requestGeneration;
    setState(() => _loadingMore = true);
    try {
      final result = await _service.getJobsPage(
        search: _searchController.text,
        country: _country,
        page: _currentPage + 1,
      );
      if (!mounted || requestGeneration != _requestGeneration) return;
      final existingIds = _jobs.map((job) => job.id).toSet();
      final newJobs = result.jobs
          .where((job) => existingIds.add(job.id))
          .toList(growable: false);
      setState(() {
        _jobs = [..._jobs, ...newJobs];
        _currentPage = result.page;
        _hasMoreJobs = result.hasMore;
      });
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  Future<void> _loadSavedState() async {
    final preferences = await SharedPreferences.getInstance();
    if (!mounted) return;
    _preferences = preferences;
    setState(() {
      _savedJobIds
        ..clear()
        ..addAll(preferences.getStringList('global_saved_job_ids') ?? const []);
      _shortlistedJobIds
        ..clear()
        ..addAll(preferences.getStringList('global_shortlisted_job_ids') ??
            const []);
    });
  }

  Future<void> _toggleSaveJob(String jobId) async {
    final shouldSave = !_savedJobIds.contains(jobId);
    setState(() {
      if (!shouldSave) {
        _savedJobIds.remove(jobId);
      } else {
        _savedJobIds.add(jobId);
      }
    });
    await _preferences?.setStringList(
        'global_saved_job_ids', _savedJobIds.toList());
    final synced = await _service.setJobSaved(jobId, shouldSave);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(synced
            ? (shouldSave
                ? 'Job saved to your bookmarks.'
                : 'Job removed from saved jobs.')
            : 'Saved locally. Sign in as an employer to sync it.'),
      ),
    );
  }

  Future<void> _toggleShortlistJob(String jobId) async {
    final shouldShortlist = !_shortlistedJobIds.contains(jobId);
    setState(() {
      if (!shouldShortlist) {
        _shortlistedJobIds.remove(jobId);
      } else {
        _shortlistedJobIds.add(jobId);
      }
    });
    await _preferences?.setStringList(
        'global_shortlisted_job_ids', _shortlistedJobIds.toList());
    final synced = await _service.setJobShortlisted(jobId, shouldShortlist);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(synced
            ? (shouldShortlist
                ? 'Job added to shortlist.'
                : 'Job removed from shortlist.')
            : 'Shortlisted locally. Sign in as an employer to sync it.'),
      ),
    );
  }

  Widget _buildSectionHeader(String title, {VoidCallback? onAction}) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (onAction != null)
            TextButton(
              onPressed: onAction,
              child: const Text('View all'),
            ),
        ],
      ),
    );
  }

  Widget _buildLoadingCards(ThemeData theme) {
    return Column(
      children: List.generate(
        3,
        (index) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Container(
            height: 320,
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  height: 180,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 22,
                          width: 180,
                          color: theme.colorScheme.surfaceContainerHighest,
                        ),
                        const SizedBox(height: 12),
                        Container(
                          height: 18,
                          width: 120,
                          color: theme.colorScheme.surfaceContainerHighest,
                        ),
                        const SizedBox(height: 12),
                        Container(
                          height: 16,
                          width: double.infinity,
                          color: theme.colorScheme.surfaceContainerHighest,
                        ),
                        const SizedBox(height: 8),
                        Container(
                          height: 16,
                          width: double.infinity,
                          color: theme.colorScheme.surfaceContainerHighest,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required String title,
    required String message,
    required String buttonLabel,
    required VoidCallback onRetry,
  }) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: onRetry,
              style: FilledButton.styleFrom(
                backgroundColor: BrandColors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              child: Text(buttonLabel),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHorizontalJobSection(String title, List<GlobalJob> jobs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(title),
        LayoutBuilder(
          builder: (context, constraints) {
            final cardWidth =
                constraints.maxWidth < 320 ? constraints.maxWidth : 320.0;
            return SizedBox(
              height: (cardWidth - 16) * 9 / 16 + 390,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                itemCount: jobs.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final job = jobs[index];
                  return SizedBox(
                    width: cardWidth,
                    child: GlobalJobCard(
                      job: job,
                      onTap: () {
                        _openJobDetails(job);
                      },
                      onView: () {
                        _openJobDetails(job);
                      },
                      onApply: () {
                        Navigator.of(context).pushNamed(
                          '/jobApplication',
                          arguments: {
                            'jobId': job.id,
                            'isInternational': job.isInternational,
                            'jobData': {
                              'jobId': job.id,
                              'jobTitle': job.title,
                              'employerName': job.employer,
                              'postedBy': job.postedByLabel,
                              'posterType': job.posterType,
                              'country': job.country,
                              'city': job.city,
                              'salary': job.salaryLabel,
                              'employmentType': job.employmentType,
                              'jobCategory': job.jobCategory,
                              'vacancies': job.vacancies,
                              'deadline': job.deadline,
                            },
                          },
                        );
                      },
                      isSaved: _savedJobIds.contains(job.id),
                      isShortlisted: _shortlistedJobIds.contains(job.id),
                      onSave: () => _toggleSaveJob(job.id),
                      onShortlist: () => _toggleShortlistJob(job.id),
                    ),
                  );
                },
              ),
            );
          },
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final headerGradient = LinearGradient(
      colors: isDark
          ? [
              BrandColors.darkBackground,
              BrandColors.darkSurface.withValues(alpha: 0.88),
              BrandColors.green.withValues(alpha: 0.18),
              BrandColors.blue.withValues(alpha: 0.12),
            ]
          : [
              BrandColors.surface,
              BrandColors.green.withValues(alpha: 0.18),
              BrandColors.blue.withValues(alpha: 0.12),
            ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        title: const Text('Global Talent Marketplace'),
        backgroundColor: theme.colorScheme.surface,
        foregroundColor: theme.colorScheme.onSurface,
        elevation: 0,
        actions: [
          IconButton(icon: const Icon(Icons.work_outline), onPressed: () {}),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          controller: _scrollController,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                decoration: BoxDecoration(
                  gradient: headerGradient,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: isDark
                          ? Colors.black.withValues(alpha: 0.4)
                          : Colors.grey.withValues(alpha: 0.16),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    )
                  ],
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Logo(
                          height: 40,
                          width: 40,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text('Discover Global Talent',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: isDark ? Colors.white : Colors.black)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Search jobs, discover opportunities, and connect with verified employers worldwide.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: isDark ? Colors.white70 : Colors.grey.shade800,
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        labelText: 'Search jobs, country, industry, skills',
                        prefixIcon: const Icon(Icons.search),
                        filled: true,
                        fillColor: isDark
                            ? BrandColors.darkSurfaceAlt
                            : BrandColors.surfaceAlt,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(
                              color: isDark
                                  ? Colors.transparent
                                  : Colors.grey.shade300),
                        ),
                      ),
                      onSubmitted: (_) => _loadData(),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      initialValue: _country,
                      decoration: InputDecoration(
                        labelText: 'Country',
                        filled: true,
                        fillColor: isDark
                            ? BrandColors.darkSurfaceAlt
                            : BrandColors.surfaceAlt,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(
                              color: isDark
                                  ? Colors.transparent
                                  : Colors.grey.shade300),
                        ),
                      ),
                      items: [
                        if (_country != null && _country!.isNotEmpty)
                          DropdownMenuItem(
                              value: _country, child: Text(_country!)),
                        ..._jobs
                            .map((job) => job.country.trim())
                            .where((country) => country.isNotEmpty)
                            .toSet()
                            .map((value) => DropdownMenuItem(
                                value: value, child: Text(value))),
                      ],
                      onChanged: (value) => setState(() => _country = value),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _loadData,
                        icon: const Icon(Icons.explore),
                        label: const Text('Search Marketplace'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (_filterOptions.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: SizedBox(
                    height: 44,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _filterOptions.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (context, index) {
                        final label = _filterOptions[index];
                        final selected = label == _activeFilter;
                        return ChoiceChip(
                          label: Text(label),
                          selected: selected,
                          onSelected: (_) {
                            setState(() {
                              _activeFilter = selected ? null : label;
                            });
                          },
                          selectedColor: BrandColors.blue,
                          backgroundColor:
                              theme.colorScheme.surface.withAlpha(230),
                          labelStyle: theme.textTheme.bodySmall?.copyWith(
                            color: selected
                                ? Colors.white
                                : theme.colorScheme.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 18),
              ],
              AspectRatio(
                aspectRatio: 16 / 9,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: ColoredBox(
                    color: theme.colorScheme.surfaceContainerHighest,
                    child: PageView.builder(
                      controller: _bannerPageController,
                      itemCount: _bannerImages.length,
                      onPageChanged: (index) => setState(() {
                        _bannerPageIndex = index;
                      }),
                      itemBuilder: (context, index) {
                        final slide = _bannerSlides[index];
                        final bannerImage = slide.imageUrl;
                        final fallback = Center(
                          child: Icon(
                            Icons.broken_image_outlined,
                            size: 48,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        );
                        final image = bannerImage.startsWith('http')
                            ? Image.network(
                                bannerImage,
                                fit: BoxFit.contain,
                                width: double.infinity,
                                height: double.infinity,
                                errorBuilder: (context, error, stackTrace) =>
                                    fallback,
                              )
                            : Image.asset(
                                bannerImage,
                                fit: BoxFit.contain,
                                width: double.infinity,
                                height: double.infinity,
                                errorBuilder: (context, error, stackTrace) =>
                                    fallback,
                              );
                        return GestureDetector(
                          onTap: slide.job == null
                              ? null
                              : () => _openJobDetails(slide.job!),
                          child: image,
                        );
                      },
                    ),
                  ),
                ),
              ),
              if (_bannerImages.length > 1) ...[
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    _bannerImages.length,
                    (index) => GestureDetector(
                      onTap: () => _bannerPageController.animateToPage(
                        index,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOut,
                      ),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: _bannerPageIndex == index ? 20 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _bannerPageIndex == index
                              ? BrandColors.green
                              : theme.colorScheme.outlineVariant,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Text('Jobs',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              if (_loading)
                _buildLoadingCards(theme)
              else if (_errorMessage != null)
                _buildInfoCard(
                  title: 'Unable to load jobs',
                  message: _errorMessage!,
                  buttonLabel: 'Retry',
                  onRetry: _loadData,
                )
              else if (_filteredJobs.isEmpty)
                _buildInfoCard(
                  title: 'No jobs available at the moment',
                  message:
                      'New opportunities will appear here as soon as verified employers post them.',
                  buttonLabel: 'Refresh',
                  onRetry: _loadData,
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_activeFilter == null && _featuredJobs.isNotEmpty)
                      _buildHorizontalJobSection(
                          'Featured Jobs', _featuredJobs),
                    if (_activeFilter == null && _urgentJobs.isNotEmpty)
                      _buildHorizontalJobSection('Urgent Jobs', _urgentJobs),
                    const SizedBox(height: 8),
                    Text(
                      _activeFilter == null
                          ? 'Recommended jobs'
                          : 'Filtered by: $_activeFilter',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 12),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final isWide = constraints.maxWidth > 900;
                        final jobsToShow = _filteredJobs;

                        if (isWide) {
                          final cardWidth = (constraints.maxWidth - 24) / 3;
                          final cardHeight = (cardWidth - 16) * 9 / 16 + 390;
                          return GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              childAspectRatio: cardWidth / cardHeight,
                            ),
                            itemCount: jobsToShow.length,
                            itemBuilder: (context, index) {
                              final job = jobsToShow[index];
                              return GlobalJobCard(
                                job: job,
                                onTap: () {
                                  _openJobDetails(job);
                                },
                                onView: () {
                                  _openJobDetails(job);
                                },
                                onApply: () {
                                  Navigator.of(context).pushNamed(
                                    '/jobApplication',
                                    arguments: {
                                      'jobId': job.id,
                                      'isInternational': job.isInternational,
                                      'jobData': {
                                        'jobId': job.id,
                                        'jobTitle': job.title,
                                        'employerName': job.employer,
                                        'postedBy': job.postedByLabel,
                                        'posterType': job.posterType,
                                        'country': job.country,
                                        'city': job.city,
                                        'salary': job.salaryLabel,
                                        'employmentType': job.employmentType,
                                        'jobCategory': job.jobCategory,
                                        'vacancies': job.vacancies,
                                        'deadline': job.deadline,
                                      },
                                    },
                                  );
                                },
                                isSaved: _savedJobIds.contains(job.id),
                                isShortlisted:
                                    _shortlistedJobIds.contains(job.id),
                                onSave: () => _toggleSaveJob(job.id),
                                onShortlist: () => _toggleShortlistJob(job.id),
                              );
                            },
                          );
                        }

                        return ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: jobsToShow.length,
                          itemBuilder: (context, index) {
                            final job = jobsToShow[index];
                            return GlobalJobCard(
                              job: job,
                              onTap: () {
                                _openJobDetails(job);
                              },
                              onView: () {
                                _openJobDetails(job);
                              },
                              onApply: () {
                                Navigator.of(context).pushNamed(
                                  '/jobApplication',
                                  arguments: {
                                    'jobId': job.id,
                                    'isInternational': job.isInternational,
                                    'jobData': {
                                      'jobId': job.id,
                                      'jobTitle': job.title,
                                      'employerName': job.employer,
                                      'postedBy': job.postedByLabel,
                                      'posterType': job.posterType,
                                      'country': job.country,
                                      'city': job.city,
                                      'salary': job.salaryLabel,
                                      'employmentType': job.employmentType,
                                      'jobCategory': job.jobCategory,
                                      'vacancies': job.vacancies,
                                      'deadline': job.deadline,
                                    },
                                  },
                                );
                              },
                              isSaved: _savedJobIds.contains(job.id),
                              isShortlisted:
                                  _shortlistedJobIds.contains(job.id),
                              onSave: () => _toggleSaveJob(job.id),
                              onShortlist: () => _toggleShortlistJob(job.id),
                            );
                          },
                        );
                      },
                    ),
                    if (_loadingMore)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                    const SizedBox(height: 18),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadMoreJobs();
    }
  }

  void _openJobDetails(GlobalJob job) {
    Navigator.of(context).push(
      MaterialPageRoute(
        settings: RouteSettings(
          name: '/jobs/${Uri.encodeComponent(job.id)}',
        ),
        builder: (_) => GlobalJobDetailsScreen(
          jobId: job.id,
          initialJob: job,
        ),
      ),
    );
  }
}
