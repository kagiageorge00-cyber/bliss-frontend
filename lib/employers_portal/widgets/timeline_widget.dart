import 'package:flutter/material.dart';
import '../models/timeline_event_model.dart';

class TimelineWidget extends StatelessWidget {
  final List<TimelineEventModel> events;
  final String? currentStage;

  const TimelineWidget({
    super.key,
    required this.events,
    this.currentStage,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recruitment Timeline',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 16),
        if (events.isEmpty)
          Center(
            child: Text(
              'No timeline events yet',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: events.length,
            itemBuilder: (context, index) {
              final event = events[index];
              final isCurrentStage = currentStage == event.stage;
              final isCompleted = _isStageCompleted(
                event.stage,
                currentStage ?? '',
              );

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isCurrentStage
                              ? Colors.blue[700]
                              : isCompleted
                                  ? Colors.green
                                  : Colors.grey[300],
                        ),
                        child: Center(
                          child: Icon(
                            _getStageIcon(event.stage),
                            color: isCurrentStage || isCompleted
                                ? Colors.white
                                : Colors.grey,
                            size: 20,
                          ),
                        ),
                      ),
                      if (index < events.length - 1)
                        Container(
                          width: 2,
                          height: 30,
                          color: isCompleted ? Colors.green : Colors.grey[300],
                        ),
                    ],
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            event.stageLabel,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          if (event.eventDate !=
                                  DateTime.fromMillisecondsSinceEpoch(0) ||
                              event.eventTime.isNotEmpty)
                            Text(
                              '${event.eventDate.toLocal().toString().split(' ')[0]} ${event.eventTime}'
                                  .trim(),
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: Colors.grey[600],
                                  ),
                            ),
                          if (event.remarks.isNotEmpty)
                            Text(
                              event.remarks,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
      ],
    );
  }

  IconData _getStageIcon(String stage) {
    switch (stage) {
      case 'registered':
        return Icons.check_circle;
      case 'interview_requested':
        return Icons.calendar_today;
      case 'interview_accepted':
        return Icons.check;
      case 'interview_scheduled':
        return Icons.schedule;
      case 'interview_completed':
        return Icons.done_all;
      case 'interview_passed':
        return Icons.thumb_up;
      case 'deployment_payment':
        return Icons.payment;
      case 'contract_generated':
        return Icons.description;
      case 'contract_sent':
        return Icons.send;
      case 'contract_signed':
        return Icons.edit_note;
      case 'documents_released':
        return Icons.file_download;
      case 'visa_uploaded':
        return Icons.card_membership;
      case 'visa_approved':
        return Icons.verified;
      case 'ticket_uploaded':
        return Icons.flight_takeoff;
      case 'travelling':
        return Icons.flight;
      case 'arrived':
        return Icons.location_on;
      case 'contract_active':
        return Icons.work;
      case 'completed':
        return Icons.check_circle;
      default:
        return Icons.info;
    }
  }

  bool _isStageCompleted(String stage, String currentStage) {
    final stageOrder = [
      'registered',
      'interview_requested',
      'interview_accepted',
      'interview_scheduled',
      'interview_completed',
      'interview_passed',
      'deployment_payment',
      'contract_generated',
      'contract_sent',
      'contract_signed',
      'documents_released',
      'visa_uploaded',
      'visa_approved',
      'ticket_uploaded',
      'travelling',
      'arrived',
      'contract_active',
      'completed',
    ];

    final currentIndex = stageOrder.indexOf(currentStage);
    final stageIndex = stageOrder.indexOf(stage);

    return stageIndex < currentIndex;
  }
}
