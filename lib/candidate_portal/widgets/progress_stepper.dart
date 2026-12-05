import 'package:flutter/material.dart';

class ProgressStepperWidget extends StatelessWidget {
  final List<String> steps;
  final int currentStep;

  const ProgressStepperWidget({
    super.key,
    required this.steps,
    required this.currentStep,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      children: List.generate(steps.length, (index) {
        final isActive = index <= currentStep;
        final isCurrent = index == currentStep;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              CircleAvatar(
                radius: 12,
                backgroundColor: isActive
                    ? Theme.of(context).colorScheme.primary
                    : colors.surfaceContainerHighest,
                child: isActive
                    ? const Icon(Icons.check, size: 14, color: Colors.white)
                    : Text('${index + 1}',
                        style: const TextStyle(fontSize: 12)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: isCurrent
                    ? colors.primaryContainer
                        : colors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: isCurrent ? colors.primary : colors.outlineVariant),
                  ),
                  child: Text(
                    steps[index],
                    style: TextStyle(
                      fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                      color: isCurrent
                          ? colors.primary
                          : null,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
