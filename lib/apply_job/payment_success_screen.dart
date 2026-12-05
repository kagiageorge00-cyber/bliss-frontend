import 'package:flutter/material.dart';
import 'package:bliss_mobile/theme.dart';
import 'apply_job_theme.dart';
import 'candidate_form_screen.dart';

class PaymentSuccessScreen extends StatelessWidget {
  final String title;
  final String message;
  final Future<void> Function()? onContinue;
  final String? candidateId;
  final String? paymentStatus;
  final bool isInternational;

  const PaymentSuccessScreen({
    super.key,
    required this.title,
    required this.message,
    this.onContinue,
    this.candidateId,
    this.paymentStatus,
    this.isInternational = false,
  });

  @override
  Widget build(BuildContext context) {
    final isPaid = paymentStatus == 'paid';
    final isPending = paymentStatus == 'pending';
    final statusColor = isPending ? Colors.amber.shade800 : BrandColors.green;
    return Theme(
      data: ApplyJobTheme.theme(context),
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Success Icon
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: BrandColors.green.withOpacity(0.1),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: BrandColors.green.withOpacity(0.2),
                    ),
                    child: Icon(
                      isPending
                          ? Icons.hourglass_top_rounded
                          : Icons.check_circle_rounded,
                      size: 64,
                      color: statusColor,
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // Title
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: statusColor,
                      ),
                ),
                const SizedBox(height: 16),

                // Message
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        height: 1.5,
                      ),
                ),
                const SizedBox(height: 40),

                // Success Checkmarks
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: BrandColors.green.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: BrandColors.green.withOpacity(0.2),
                    ),
                  ),
                  child: Column(
                    children: [
                      _buildCheckItem(
                        isPaid
                            ? 'Payment confirmed'
                            : isPending
                                ? 'Payment submitted; verification is pending'
                                : 'Payment status is not confirmed',
                        isActive: isPaid,
                      ),
                      const SizedBox(height: 12),
                      _buildCheckItem('Check your account for status updates.'),
                      const SizedBox(height: 12),
                      if (isPaid)
                        _buildCheckItem('Payment approved by admin ✓')
                      else
                        _buildCheckItem('Awaiting admin approval...',
                            isActive: false),
                    ],
                  ),
                ),
                const Spacer(),

                // Continue Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: (candidateId != null && candidateId!.isNotEmpty)
                        ? () async {
                            if (paymentStatus != 'paid' && onContinue != null) {
                              await onContinue!();
                              return;
                            }
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) => CandidateFormScreen(
                                  candidateId: candidateId,
                                  isInternational: isInternational,
                                ),
                              ),
                            );
                          }
                        : null,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: (paymentStatus == 'paid')
                          ? BrandColors.green
                          : Colors.grey,
                    ),
                    child: Text(
                      paymentStatus == 'paid'
                          ? 'Continue to Documents'
                          : 'Check Approval & Continue',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: (paymentStatus == 'paid')
                            ? Colors.white
                            : Colors.grey[600],
                      ),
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

  Widget _buildCheckItem(String text, {bool isActive = true}) {
    return Row(
      children: [
        Icon(
          isActive ? Icons.check_circle_rounded : Icons.schedule_rounded,
          color: isActive ? BrandColors.green : Colors.amber,
          size: 20,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: isActive ? null : Colors.grey,
            ),
          ),
        ),
      ],
    );
  }
}
