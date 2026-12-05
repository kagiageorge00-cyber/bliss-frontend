import 'package:flutter/material.dart';

import '../models/candidate_marketplace_models.dart';

class CandidateCard extends StatelessWidget {
  const CandidateCard({
    super.key,
    required this.candidate,
    required this.onView,
    required this.onInterview,
    required this.onBookmark,
  });

  final CandidateMarketplaceItem candidate;
  final VoidCallback onView;
  final VoidCallback onInterview;
  final VoidCallback onBookmark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final photoWidth = constraints.maxWidth < 350 ? 112.0 : 158.0;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: photoWidth,
                      child: _photo(theme),
                    ),
                    Expanded(
                      child: _details(theme),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        key: const ValueKey('candidate_view_button'),
                        onPressed: onView,
                        child: const Text('View Candidate'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        key: const ValueKey('candidate_interview_button'),
                        onPressed: onInterview,
                        child: const Text('Interview Candidate'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _details(ThemeData theme) {
    final candidateCode = candidate.candidateCode.trim().isNotEmpty
        ? candidate.candidateCode
        : candidate.id;
    final age = candidate.age > 0 ? '${candidate.age} Years' : '';
    final experience = candidate.experienceYears > 0
        ? '${candidate.experienceYears} Years'
        : '';

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Candidate Code: $candidateCode',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      candidate.fullName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Save candidate',
                onPressed: onBookmark,
                icon: const Icon(Icons.bookmark_border),
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.zero,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _detailRow('Job Position', candidate.preferredJobPosition),
                  _detailRow('Destination', candidate.preferredCountry),
                  _detailRow('Nationality', candidate.nationality),
                  _detailRow('Religion', candidate.religion),
                  _detailRow('Age', age),
                  _detailRow('Education', candidate.educationLevel),
                  _detailRow('Marital status', candidate.maritalStatus),
                  _detailRow('Children', candidate.children),
                  _detailRow('Experience', experience),
                  _detailRow('Expected Salary', candidate.expectedSalary),
                ],
              ),
            ),
          ),
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerRight,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  candidate.verified
                      ? Icons.check_circle
                      : Icons.pending_outlined,
                  size: 16,
                  color: candidate.verified ? Colors.green : Colors.orange,
                ),
                const SizedBox(width: 5),
                Text(
                  candidate.verified ? 'Verified' : 'Pending',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: candidate.verified ? Colors.green : Colors.orange,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    final normalized = value.trim().toLowerCase();
    if (normalized.isEmpty ||
        normalized == 'n/a' ||
        normalized == 'na' ||
        normalized == 'null') {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 112,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _photo(ThemeData theme) {
    return Stack(
      fit: StackFit.expand,
      children: [
        candidate.photoUrl?.isNotEmpty == true
            ? Image.network(
                candidate.photoUrl!,
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                errorBuilder: (_, __, ___) => _photoPlaceholder(theme),
              )
            : _photoPlaceholder(theme),
        Positioned(
          top: 8,
          left: 8,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Text(
              'FULL BODY PHOTO',
              style: TextStyle(
                color: Colors.white,
                fontSize: 9,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _photoPlaceholder(ThemeData theme) {
    return Container(
      color: theme.colorScheme.primaryContainer,
      child: Center(
        child: Icon(
          Icons.person,
          size: 72,
          color: theme.colorScheme.onPrimaryContainer.withValues(alpha: 0.55),
        ),
      ),
    );
  }
}
