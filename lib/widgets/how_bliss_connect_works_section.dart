import 'dart:async';

import 'package:flutter/material.dart';
import 'timeline_step_card.dart';

class HowBlissConnectWorksSection extends StatefulWidget {
  final bool isVisible;
  final bool isMobile;

  const HowBlissConnectWorksSection({
    super.key,
    required this.isVisible,
    required this.isMobile,
  });

  @override
  State<HowBlissConnectWorksSection> createState() =>
      _HowBlissConnectWorksSectionState();
}

class _HowBlissConnectWorksSectionState
    extends State<HowBlissConnectWorksSection> {
  final List<bool> _revealedSteps = List<bool>.filled(10, false);
  Timer? _revealTimer;

  static const _steps = [
    {
      'title': 'Create Your Candidate Account',
      'description':
          'Complete the online registration form. Once your application is verified, you\'ll receive your unique Candidate ID and secure password to access your Candidate Portal.',
      'icon': Icons.person_add,
    },
    {
      'title': 'Profile Published to Employer Marketplace',
      'description':
          'Your verified candidate profile becomes available to employers searching for suitable candidates.',
      'icon': Icons.public,
    },
    {
      'title': 'Employer Selection',
      'description':
          'Employers review candidate profiles and shortlist applicants based on their job requirements.',
      'icon': Icons.business_center,
    },
    {
      'title': 'Interview',
      'description':
          'Shortlisted candidates attend interviews through the Candidate Portal or another confirmed interview method arranged during the recruitment process.',
      'icon': Icons.videocam,
    },
    {
      'title': 'Job Offer & Deployment Approval',
      'description':
          'Successful candidates receive confirmation and proceed with the recruitment process.',
      'icon': Icons.assignment_turned_in,
    },
    {
      'title': 'Employment Contract',
      'description':
          'Review and sign your employment contract before visa processing begins.',
      'icon': Icons.description,
    },
    {
      'title': 'Visa Processing',
      'description':
          'Required documents are processed for your employment visa application.',
      'icon': Icons.badge,
    },
    {
      'title': 'Flight Booking',
      'description':
          'Travel arrangements are finalized once your visa has been approved.',
      'icon': Icons.flight_takeoff,
    },
    {
      'title': 'Travel',
      'description':
          'Depart for your destination country and begin your international journey.',
      'icon': Icons.travel_explore,
    },
    {
      'title': 'Successfully Employed',
      'description': 'Meet your employer and officially begin your new career.',
      'icon': Icons.workspace_premium,
    },
  ];

  @override
  void initState() {
    super.initState();
    if (widget.isVisible) {
      _revealTimelineSteps();
    }
  }

  @override
  void didUpdateWidget(covariant HowBlissConnectWorksSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isVisible && widget.isVisible) {
      _revealTimelineSteps();
    }
  }

  @override
  void dispose() {
    _revealTimer?.cancel();
    super.dispose();
  }

  void _revealTimelineSteps() {
    if (_revealedSteps.every((isVisible) => isVisible)) return;

    int index = 0;
    _revealTimer?.cancel();
    _revealTimer = Timer.periodic(const Duration(milliseconds: 120), (timer) {
      if (index >= _revealedSteps.length) {
        timer.cancel();
        return;
      }
      setState(() {
        _revealedSteps[index] = true;
      });
      index += 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 24,
            offset: const Offset(0, 14),
          ),
        ],
        border: Border.all(color: colorScheme.onSurface.withOpacity(0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'How Bliss Connect Works',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Your journey from application to international employment.',
            style: theme.textTheme.titleMedium?.copyWith(
              color: colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Bliss Connect provides a structured recruitment process designed to keep candidates informed throughout every stage of their journey.',
            style: theme.textTheme.bodyLarge?.copyWith(
              height: 1.6,
              color: colorScheme.onSurface.withOpacity(0.82),
            ),
          ),
          const SizedBox(height: 28),
          LayoutBuilder(
            builder: (context, constraints) {
              final isDesktop = constraints.maxWidth >= 900;
              Widget timelineWidget;
              if (isDesktop) {
                timelineWidget = _buildVerticalTimeline(context);
              } else {
                timelineWidget = _buildZigzagTimeline(context);
              }
              return timelineWidget;
            },
          ),
          const SizedBox(height: 28),
          _buildSuccessBadge(context),
          const SizedBox(height: 20),
          _buildCallToAction(context),
        ],
      ),
    );
  }

  Widget _buildVerticalTimeline(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      children: List.generate(_steps.length, (index) {
        final stepData = _steps[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 24),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: colorScheme.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  if (index < _steps.length - 1)
                    Container(
                      width: 2,
                      height: 96,
                      margin: const EdgeInsets.only(top: 4),
                      color: colorScheme.primary.withOpacity(0.24),
                    ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TimelineStepCard(
                  stepNumber: index + 1,
                  title: stepData['title'] as String,
                  description: stepData['description'] as String,
                  icon: stepData['icon'] as IconData,
                  isRevealed: _revealedSteps[index] && widget.isVisible,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildZigzagTimeline(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      children: List.generate(_steps.length, (index) {
        final stepData = _steps[index];
        final isLeft = index.isOdd;
        return Padding(
          padding: const EdgeInsets.only(bottom: 24),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isLeft)
                Expanded(child: _buildTimelineCard(context, stepData, index)),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    const SizedBox(height: 10),
                    _buildTimelineNode(colorScheme),
                    if (index < _steps.length - 1)
                      Container(
                        width: 2,
                        height: 96,
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        color: colorScheme.primary.withOpacity(0.24),
                      ),
                  ],
                ),
              ),
              if (!isLeft)
                Expanded(child: _buildTimelineCard(context, stepData, index)),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildTimelineCard(
      BuildContext context, Map<String, Object> stepData, int index) {
    return Align(
      alignment: index.isOdd ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: TimelineStepCard(
          stepNumber: index + 1,
          title: stepData['title'] as String,
          description: stepData['description'] as String,
          icon: stepData['icon'] as IconData,
          isRevealed: _revealedSteps[index] && widget.isVisible,
        ),
      ),
    );
  }

  Widget _buildTimelineNode(ColorScheme colorScheme) {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: colorScheme.primary,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: colorScheme.primary.withOpacity(0.28),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessBadge(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: colorScheme.primary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colorScheme.primary.withOpacity(0.16)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: colorScheme.primary,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.check, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              'Congratulations! Welcome to your new career.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colorScheme.primary,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCallToAction(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: [theme.colorScheme.primary, theme.colorScheme.secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.primary.withOpacity(0.16),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ready to begin your journey?',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Create your Candidate Account today and take the first step toward international employment through Bliss Connect.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: Colors.white.withOpacity(0.92),
              height: 1.6,
            ),
          ),
          const SizedBox(height: 22),
          Align(
            alignment: Alignment.centerLeft,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: theme.colorScheme.primary,
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                textStyle: theme.textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              onPressed: () => Navigator.pushNamed(context, '/apply'),
              child: const Text('Apply Now'),
            ),
          ),
        ],
      ),
    );
  }
}
