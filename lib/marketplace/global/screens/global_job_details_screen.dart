import 'package:bliss_mobile/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/global_marketplace_models.dart';
import '../services/global_marketplace_service.dart';
import '../../../config/app_config.dart';

class GlobalJobDetailsScreen extends StatefulWidget {
  const GlobalJobDetailsScreen(
      {super.key,
      required this.jobId,
      this.initialJob,
      this.canDelete = false});

  final String jobId;
  final GlobalJob? initialJob;
  final bool canDelete;

  @override
  State<GlobalJobDetailsScreen> createState() => _GlobalJobDetailsScreenState();
}

class _GlobalJobDetailsScreenState extends State<GlobalJobDetailsScreen> {
  final GlobalMarketplaceService _service = GlobalMarketplaceService();
  GlobalJob? _job;
  bool _loading = false;
  bool _refreshing = false;
  String? _loadError;
  bool _isSaved = false;
  bool _isShortlisted = false;

  @visibleForTesting
  static bool shouldUseFetchedJob(
      GlobalJob? initialJob, GlobalJob? fetchedJob) {
    if (fetchedJob == null) return false;
    if (initialJob == null) return true;

    final fetchedLooksComplete = fetchedJob.title.trim().isNotEmpty &&
        fetchedJob.employer.trim().isNotEmpty &&
        (fetchedJob.description.trim().isNotEmpty ||
            fetchedJob.jobSummary.trim().isNotEmpty ||
            fetchedJob.jobCategory.trim().isNotEmpty);

    final initialLooksComplete = initialJob.title.trim().isNotEmpty &&
        initialJob.employer.trim().isNotEmpty &&
        (initialJob.description.trim().isNotEmpty ||
            initialJob.jobSummary.trim().isNotEmpty ||
            initialJob.jobCategory.trim().isNotEmpty);

    return fetchedLooksComplete || !initialLooksComplete;
  }

  @override
  void initState() {
    super.initState();
    _loadSavedState();
    _loadJob();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _loadJob() async {
    final initialJob = widget.initialJob;
    setState(() {
      _job ??= initialJob;
      _loading = _job == null;
      _refreshing = true;
      _loadError = null;
    });

    try {
      final job = await _service.getJob(widget.jobId);
      if (!mounted) return;
      setState(() {
        final fallbackJob = initialJob ?? _job;
        _job = (job != null && shouldUseFetchedJob(fallbackJob, job))
            ? job
            : fallbackJob ?? job;
        if (job == null) {
          _loadError = 'Could not load the latest job details.';
        }
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = 'Could not load the latest job details: $error';
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
          _refreshing = false;
        });
      }
    }
  }

  Future<void> _loadSavedState() async {
    final preferences = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _isSaved = (preferences.getStringList('global_saved_job_ids') ?? [])
          .contains(widget.jobId);
      _isShortlisted =
          (preferences.getStringList('global_shortlisted_job_ids') ?? [])
              .contains(widget.jobId);
    });
  }

  Future<void> _toggleSavedState() async {
    final preferences = await SharedPreferences.getInstance();
    final ids = <String>{
      ...(preferences.getStringList('global_saved_job_ids') ?? <String>[]),
    };
    if (_isSaved) {
      ids.remove(widget.jobId);
    } else {
      ids.add(widget.jobId);
    }
    await preferences.setStringList('global_saved_job_ids', ids.toList());
    await _service.setJobSaved(widget.jobId, !_isSaved);
    if (!mounted) return;
    setState(() => _isSaved = !_isSaved);
  }

  Future<void> _toggleShortlistState() async {
    final preferences = await SharedPreferences.getInstance();
    final ids = <String>{
      ...(preferences.getStringList('global_shortlisted_job_ids') ??
          <String>[]),
    };
    if (_isShortlisted) {
      ids.remove(widget.jobId);
    } else {
      ids.add(widget.jobId);
    }
    await preferences.setStringList('global_shortlisted_job_ids', ids.toList());
    await _service.setJobShortlisted(widget.jobId, !_isShortlisted);
    if (!mounted) return;
    setState(() => _isShortlisted = !_isShortlisted);
  }

  Future<void> _confirmDelete() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete job'),
          content: const Text(
              'Are you sure you want to delete this job? This cannot be undone.'),
          actions: [
            TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancel')),
            TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Delete')),
          ],
        );
      },
    );

    if (result == true && _job != null) {
      await _deleteJob(_job!.id);
    }
  }

  Future<void> _deleteJob(String jobId) async {
    setState(() => _loading = true);
    try {
      final success = await _service.deleteJob(jobId);
      if (success) {
        if (!mounted) return;
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Job deleted')));
        Navigator.of(context).maybePop();
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Unable to delete job')));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final job = _job;
    if (job == null) {
      return Scaffold(
          appBar: AppBar(title: const Text('Job Details')),
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_loadError ?? 'No job found.'),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _loadJob,
                  child: const Text('Try again'),
                ),
              ],
            ),
          ));
    }

    final location = [job.city, job.country]
        .where((value) => value.trim().isNotEmpty)
        .join(', ');

    return Scaffold(
      appBar: AppBar(
        title: Text(job.title),
        elevation: 0,
        backgroundColor: Theme.of(context).colorScheme.surface,
        foregroundColor: Theme.of(context).colorScheme.onSurface,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_refreshing) const LinearProgressIndicator(),
              if (_loadError != null) ...[
                MaterialBanner(
                  content: Text(
                    'Showing available marketplace information. $_loadError',
                  ),
                  actions: [
                    TextButton(
                      onPressed: _refreshing ? null : _loadJob,
                      child: const Text('RETRY'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Stack(
                  children: [
                    // Banner background (first image) - use Image.network with error fallback
                    SizedBox(
                      height: 260,
                      child: job.firstImage.isEmpty
                          ? _buildPlaceholder(
                              job.country.isNotEmpty
                                  ? 'Work in ${job.country}'
                                  : 'Build Your Career Abroad',
                            )
                          : Image.network(
                              _toFetchUrl(job.firstImage),
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: 260,
                              errorBuilder: (context, error, stackTrace) {
                                return _buildPlaceholder(
                                  job.country.isNotEmpty
                                      ? 'Work in ${job.country}'
                                      : 'Build Your Career Abroad',
                                );
                              },
                            ),
                    ),
                    Container(
                      height: 260,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            Colors.black.withAlpha(107),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 20,
                      right: 20,
                      bottom: 20,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            job.title,
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  height: 1.1,
                                ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            location,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      top: 20,
                      right: 20,
                      child: _buildBadge(
                          context,
                          job.posterType.isNotEmpty
                              ? job.posterType
                              : job.postedByLabel),
                    ),
                  ],
                ),
              ),
              // Images carousel: show all images (if any)
              if (job.images.isNotEmpty) ...[
                const SizedBox(height: 8),
                SizedBox(
                  height: 72,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: job.images.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) => ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        _toFetchUrl(job.images[index]),
                        width: 96,
                        height: 72,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => SizedBox(
                          width: 96,
                          child: _buildPlaceholder(job.country.isNotEmpty
                              ? 'Work in ${job.country}'
                              : 'Job image'),
                        ),
                      ),
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: Theme.of(context)
                              .colorScheme
                              .primary
                              .withAlpha(41),
                          backgroundImage: _toImageProvider(
                              job.companyLogoUrl, job.recruiterProfileImageUrl),
                          child: job.companyLogoUrl.isEmpty &&
                                  job.recruiterProfileImageUrl.isEmpty
                              ? Text(
                                  job.employer.isNotEmpty
                                      ? job.employer[0].toUpperCase()
                                      : 'B',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primary,
                                        fontWeight: FontWeight.w800,
                                      ),
                                )
                              : null,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                job.employer,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                job.postedByLabel,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  _buildBadge(context, job.postedByLabel),
                                  const SizedBox(width: 10),
                                  _buildBadge(context, job.posterType),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final metricWidth = (constraints.maxWidth - 24) / 4;
                        return Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            _buildMetric(context, 'Salary', job.salaryLabel,
                                metricWidth),
                            _buildMetric(context, 'Type', job.employmentType,
                                metricWidth),
                            _buildMetric(context, 'Vacancies',
                                '${job.vacancies}', metricWidth),
                            _buildMetric(
                                context, 'Deadline', job.deadline, metricWidth),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              _buildDetailsGrid(context, job),
              const SizedBox(height: 8),
              _buildSection('Overview', job.description),
              _buildSection('Requirements',
                  'Experience: ${job.experience}\nEducation: ${job.education}\nSkills: ${job.skills.join(', ')}\nLanguages: ${job.languages.join(', ')}'),
              if (job.benefits.isNotEmpty) ...[
                _buildSection('Benefits', job.benefits.join(', ')),
              ],
              if (job.requiredDocuments.isNotEmpty) ...[
                _buildSection(
                    'Required Documents', job.requiredDocuments.join('\n')),
              ],
              _buildSection('Employer Information',
                  '${job.employer}\n${job.location}\n${job.jobCategory}'),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pushNamed(
                          context,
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
                      style: ElevatedButton.styleFrom(
                        backgroundColor: BrandColors.blue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      child: const Text('APPLY JOB'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton(
                    onPressed: () async {
                      await Clipboard.setData(
                          ClipboardData(text: job.shareUrl));
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content:
                                  Text('Job share link copied to clipboard.')),
                        );
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.primary,
                      side: BorderSide(
                          color: Theme.of(context).colorScheme.primary),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: const Text('SHARE JOB'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _toggleSavedState,
                      icon: Icon(
                          _isSaved ? Icons.bookmark : Icons.bookmark_border),
                      label: Text(_isSaved ? 'Saved' : 'Save Job'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _toggleShortlistState,
                      icon:
                          Icon(_isShortlisted ? Icons.star : Icons.star_border),
                      label: Text(_isShortlisted ? 'Shortlisted' : 'Shortlist'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (widget.canDelete)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          await _confirmDelete();
                        },
                        icon: const Icon(Icons.delete_outline),
                        label: const Text('Delete Job'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.redAccent,
                          side: BorderSide(
                              color: Colors.redAccent.withAlpha(102)),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'Similar Jobs You May Like',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              Text(
                'Explore more opportunities curated for you in the global marketplace.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String title, String value) {
    if (value.trim().isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
        const SizedBox(height: 3),
        Text(value, style: const TextStyle(height: 1.3)),
      ]),
    );
  }

  Widget _buildPlaceholder(String text) {
    return Container(
      color: BrandColors.surfaceAlt,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF2E5878),
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBadge(BuildContext context, String label) {
    return Chip(
      backgroundColor: Theme.of(context).colorScheme.primary.withAlpha(31),
      label: Text(label,
          style: Theme.of(context)
              .textTheme
              .bodySmall
              ?.copyWith(fontWeight: FontWeight.w700)),
    );
  }

  Widget _buildMetric(
      BuildContext context, String label, String value, double width) {
    return SizedBox(
      width: width,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label.toUpperCase(),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    )),
            const SizedBox(height: 2),
            Text(value,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    )),
          ],
        ),
      ),
    );
  }

  ImageProvider<Object>? _toImageProvider(
      String primaryUrl, String fallbackUrl) {
    String? chosen;
    if (primaryUrl.trim().isNotEmpty) {
      chosen = primaryUrl.trim();
    } else if (fallbackUrl.trim().isNotEmpty) {
      chosen = fallbackUrl.trim();
    }
    if (chosen == null) return null;
    final trimmed = chosen.replaceAll(' ', '%20');
    final isCloud = trimmed.contains('res.cloudinary.com') ||
        trimmed.contains('cloudinary.com');
    if (isCloud) return NetworkImage(trimmed);
    if (AppConfig.cloudinaryCloudName.isNotEmpty) {
      final encoded = Uri.encodeComponent(trimmed);
      final fetchUrl =
          'https://res.cloudinary.com/${AppConfig.cloudinaryCloudName}/image/fetch/$encoded';
      return NetworkImage(fetchUrl);
    }
    return NetworkImage(trimmed);
  }

  String _toFetchUrl(String url) {
    if (url.trim().isEmpty) return url;
    final trimmed = url.trim().replaceAll(' ', '%20');
    final isCloud = trimmed.contains('res.cloudinary.com') ||
        trimmed.contains('cloudinary.com');
    if (isCloud) return trimmed;
    if (AppConfig.cloudinaryCloudName.isNotEmpty) {
      final encoded = Uri.encodeComponent(trimmed);
      return 'https://res.cloudinary.com/${AppConfig.cloudinaryCloudName}/image/fetch/$encoded';
    }
    return trimmed;
  }

  Widget _buildDetailsGrid(BuildContext context, GlobalJob job) {
    String val(Object? v) {
      if (v == null) return '-';
      if (v is String) return v.trim().isEmpty ? '-' : v;
      if (v is bool) return v ? 'Yes' : 'No';
      if (v is List) return v.isEmpty ? '-' : v.join(', ');
      if (v is Map) {
        return v.entries.map((e) => '${e.key}:${e.value}').join(', ');
      }
      return v.toString();
    }

    final entries = <MapEntry<String, String>>[
      MapEntry('Category', val(job.jobCategory)),
      MapEntry('Work location', val(job.workLocation)),
      MapEntry('Expected start', val(job.expectedStartDate)),
      MapEntry('Salary frequency', val(job.salaryType)),
      MapEntry('Qualifications', val(job.qualifications)),
      MapEntry('Preferred nationality', val(job.preferredNationalities)),
      MapEntry('Preferred gender', val(job.preferredGender)),
      if (job.ageRangeMin > 0 || job.ageRangeMax > 0)
        MapEntry('Age range', '${job.ageRangeMin} - ${job.ageRangeMax}'),
    ].where((entry) => entry.value != '-').toList();

    if (entries.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: 16,
      runSpacing: 6,
      children: entries
          .map(
            (entry) => Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '${entry.key}: ',
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(
                    text: entry.value,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}
