import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:bliss_mobile/theme.dart';
import '../models/global_marketplace_models.dart';

class GlobalJobCard extends StatelessWidget {
  const GlobalJobCard({
    super.key,
    required this.job,
    required this.onTap,
    required this.onView,
    required this.onApply,
    required this.onSave,
    required this.onShortlist,
    required this.isSaved,
    required this.isShortlisted,
  });

  final GlobalJob job;
  final VoidCallback onTap;
  final VoidCallback onView;
  final VoidCallback onApply;
  final VoidCallback onSave;
  final VoidCallback onShortlist;
  final bool isSaved;
  final bool isShortlisted;

  Color _badgeColor(ThemeData theme) {
    if (job.isBlissConnectTalentPool) return BrandColors.blue;
    if (job.isIndependentRecruiter) return theme.colorScheme.secondary;
    return theme.colorScheme.primary;
  }

  String get _sourceLabel {
    if (job.isBlissConnectTalentPool) return 'Bliss talent pool';
    if (job.isIndependentRecruiter) return 'Independent recruiter';
    return job.employerVerified ? 'Verified employer' : 'Employer';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final location =
        [job.city, job.country].where((value) => value.trim().isNotEmpty).join(', ');

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      color: colors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Hero(
                    tag: 'job-banner-${job.id}',
                    child: CachedNetworkImage(
                      imageUrl: job.firstImage,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => _buildPlaceholder(location),
                      errorWidget: (context, url, error) =>
                          _buildPlaceholder(location),
                    ),
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: Row(
                    children: [
                      _iconButton(
                        context,
                        icon: isSaved ? Icons.favorite : Icons.favorite_border,
                        label: isSaved ? 'Saved' : 'Save job',
                        onPressed: onSave,
                      ),
                      const SizedBox(width: 6),
                      _iconButton(
                        context,
                        icon: isShortlisted ? Icons.star : Icons.star_border,
                        label: isShortlisted ? 'Shortlisted' : 'Shortlist job',
                        onPressed: onShortlist,
                      ),
                      const SizedBox(width: 6),
                      _iconButton(
                        context,
                        icon: Icons.share_outlined,
                        label: 'Copy share link',
                        onPressed: () async {
                          await Clipboard.setData(ClipboardData(text: job.shareUrl));
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Share link copied.')),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
                if (job.isUrgent)
                  Positioned(
                    left: 10,
                    top: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: colors.error,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'URGENT',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.onError,
                          fontWeight: FontWeight.w800,
                          letterSpacing: .4,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final chipTextWidth = (constraints.maxWidth * .54).clamp(90.0, 220.0);
                  final details = <Widget>[];
                  void addDetail(IconData icon, String value) {
                    if (value.trim().isNotEmpty) {
                      details.add(_detailChip(icon, value, theme, chipTextWidth));
                    }
                  }

                  addDetail(Icons.location_on_outlined, location);
                  addDetail(Icons.work_outline, job.employmentType);
                  addDetail(Icons.payments_outlined, job.salaryLabel);
                  if (job.vacancies > 0) {
                    addDetail(Icons.people_outline, '${job.vacancies} openings');
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 19,
                            backgroundColor: colors.primaryContainer,
                            backgroundImage: job.companyLogoUrl.isNotEmpty
                                ? NetworkImage(job.companyLogoUrl)
                                : (job.recruiterProfileImageUrl.isNotEmpty
                                    ? NetworkImage(job.recruiterProfileImageUrl)
                                    : null),
                            child: job.companyLogoUrl.isEmpty &&
                                    job.recruiterProfileImageUrl.isEmpty
                                ? Text(
                                    job.employer.isNotEmpty
                                        ? job.employer[0].toUpperCase()
                                        : 'B',
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      color: colors.onPrimaryContainer,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  )
                                : null,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        job.employer.isEmpty ? 'Employer' : job.employer,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.titleSmall?.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    if (job.employerVerified) ...[
                                      const SizedBox(width: 4),
                                      Icon(Icons.verified, size: 16, color: colors.primary),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  _sourceLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: _badgeColor(theme),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        job.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: onView,
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(0, 44),
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: const Text('View details', maxLines: 1),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: FilledButton(
                              onPressed: onApply,
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(0, 44),
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: const Text('Apply now', maxLines: 1),
                            ),
                          ),
                        ],
                      ),
                      if (job.jobSummary.trim().isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          job.jobSummary.trim(),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                            height: 1.35,
                          ),
                        ),
                      ],
                      if (details.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Wrap(spacing: 6, runSpacing: 6, children: details),
                      ],
                      if (job.benefits.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(
                          'Benefits: ${job.benefits.take(2).join(' · ')}${job.benefits.length > 2 ? ' +' : ''}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.visibility_outlined,
                              size: 15, color: colors.onSurfaceVariant),
                          const SizedBox(width: 4),
                          Text('${job.viewsCount} views', style: theme.textTheme.labelSmall),
                          const Spacer(),
                          Icon(Icons.star_rounded, size: 15, color: colors.tertiary),
                          const SizedBox(width: 4),
                          Text(
                            job.employerRating > 0
                                ? job.employerRating.toStringAsFixed(1)
                                : 'New employer',
                            style: theme.textTheme.labelSmall,
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailChip(
    IconData icon,
    String text,
    ThemeData theme,
    double maxTextWidth,
  ) =>
      Container(
        constraints: BoxConstraints(maxWidth: maxTextWidth + 42),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall,
              ),
            ),
          ],
        ),
      );

  Widget _iconButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) =>
      Material(
        color: Theme.of(context).colorScheme.surface.withValues(alpha: .9),
        shape: const CircleBorder(),
        child: IconButton(
          tooltip: label,
          onPressed: onPressed,
          visualDensity: VisualDensity.compact,
          icon: Icon(icon, size: 18),
        ),
      );

  Widget _buildPlaceholder(String location) => Container(
        color: BrandColors.blue.withValues(alpha: .08),
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.work_outline, size: 36, color: BrandColors.blue),
            const SizedBox(height: 6),
            Text(
              location.isEmpty ? 'Global opportunity' : location,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      );
}
