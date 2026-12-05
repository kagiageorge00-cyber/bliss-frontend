import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/candidate_model.dart';
import '../services/payment_service.dart';
import 'apply_job_theme.dart';
import 'payment_failed_screen.dart';
import 'payment_success_screen.dart';

class PaymentsScreen extends StatefulWidget {
  static const routeName = '/payments';

  final Candidate candidate;
  final String employerId;
  final String employerName;
  final String visaOption;
  final double amount;
  final String title;

  const PaymentsScreen({
    required this.candidate,
    required this.employerId,
    required this.employerName,
    required this.visaOption,
    required this.amount,
    required this.title,
    super.key,
  });

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {
  String paymentMethod = 'mpesa';
  bool paymentConfirmed = false;
  bool isLoading = false;
  String? errorMessage;
  String? checkoutUrl;

  final PaymentService _paymentService = PaymentService();
  final TextEditingController _phoneController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pay() async {
    if (paymentMethod == 'mpesa' && _phoneController.text.trim().isEmpty) {
      setState(() =>
          errorMessage = 'Please enter your phone number for M-PESA STK.');
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final paymentResult = await _paymentService.createCheckoutSession(
        candidateId: widget.candidate.id,
        amount: widget.amount,
        paymentMethod: paymentMethod,
        title: widget.title,
        email: widget.candidate.email,
        fullName: widget.candidate.fullName,
        phoneNumber: _phoneController.text.trim(),
      );

      if (!mounted) return;

      if (paymentResult['success'] == true &&
          paymentResult['payment'] != null) {
        final payment = paymentResult['payment'];
        final url = payment['checkoutUrl']?.toString();
        if (url != null && url.isNotEmpty) {
          setState(() {
            checkoutUrl = url;
            paymentConfirmed = false;
          });

          final scaffoldMessenger = ScaffoldMessenger.of(context);

          await launchUrl(
            Uri.parse(url),
            mode: LaunchMode.externalApplication,
          );

          if (!mounted) return;
          scaffoldMessenger.showSnackBar(
            const SnackBar(
                content:
                    Text('Checkout opened. Complete payment and return here.')),
          );
          return;
        }
      }

      setState(() => errorMessage = paymentResult['error']?.toString() ??
          'Unable to start payment right now.');
      if (mounted) {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PaymentFailedScreen(
              title: 'Payment could not be started',
              message: errorMessage ?? 'Please try again.',
              onRetry: () {
                Navigator.pop(context);
                _pay();
              },
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => errorMessage = 'Payment error: $e');
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> _verifyPayment() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await _paymentService.verifyPaymentStatus(
          candidateId: widget.candidate.id);
      if (!mounted) return;

      if (result['success'] == true && result['payment'] != null) {
        final payment = result['payment'];
        if (payment['status'] == 'paid') {
          setState(() => paymentConfirmed = true);
          if (!mounted) return;
          await Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => PaymentSuccessScreen(
                title: 'Payment successful',
                message:
                    'Your application fee was received. Waiting for admin approval to continue.',
                candidateId:
                    result['candidateId']?.toString() ?? widget.candidate.id,
                paymentStatus: payment['status']?.toString(),
                isInternational: widget.visaOption
                    .trim()
                    .toLowerCase()
                    .contains('international'),
                onContinue: () async {
                  Navigator.pop(context, true);
                },
              ),
            ),
          );
          return;
        }
      }

      setState(() => errorMessage =
          'The payment is still pending. Please try again after completing the checkout.');
      if (mounted) {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PaymentFailedScreen(
              title: 'Payment not confirmed yet',
              message:
                  errorMessage ?? 'Please complete the checkout and try again.',
              onRetry: () {
                Navigator.pop(context);
                _verifyPayment();
              },
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => errorMessage = 'Unable to verify payment: $e');
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Widget _buildPaymentOption({
    required String label,
    required String subtitle,
    required String value,
  }) {
    final selected = paymentMethod == value;
    return InkWell(
      onTap: () => setState(() => paymentMethod = value),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Radio<String>(
              value: value,
              groupValue: paymentMethod,
              onChanged: (selectedValue) {
                if (selectedValue != null) {
                  setState(() => paymentMethod = selectedValue);
                }
              },
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w600)),
                  if (subtitle.isNotEmpty)
                    Text(subtitle,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: Colors.grey.shade700)),
                ],
              ),
            ),
            if (selected)
              Icon(Icons.check_circle,
                  color: Theme.of(context).colorScheme.primary),
          ],
        ),
      ),
    );
  }

  void _proceedNextStep() {
    if (!paymentConfirmed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please complete payment first.')),
      );
      return;
    }

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ApplyJobTheme.theme(context),
      child: Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Application fee',
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'KES ${widget.amount.toInt()}',
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Choose how you would like to pay the application fee.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              Column(
                children: [
                  _buildPaymentOption(
                    label: 'M-PESA STK Push',
                    subtitle: 'Receive an STK prompt on your phone.',
                    value: 'mpesa',
                  ),
                  _buildPaymentOption(
                    label: 'Visa',
                    subtitle: 'Pay securely with Visa card.',
                    value: 'visa',
                  ),
                  _buildPaymentOption(
                    label: 'Mastercard',
                    subtitle: 'Pay securely with Mastercard.',
                    value: 'mastercard',
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (paymentMethod == 'mpesa') ...[
                TextField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Enter your mobile number',
                    hintText: '07XXXXXXXX',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              if (errorMessage != null) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Text(errorMessage!,
                      style: TextStyle(color: Colors.red.shade700)),
                ),
              ],
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: isLoading ? null : _pay,
                  icon: isLoading
                      ? const SizedBox.shrink()
                      : const Icon(Icons.payment),
                  label: isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : Text(paymentMethod == 'mpesa'
                          ? 'Pay with M-PESA'
                          : 'Pay with ${paymentMethod.toUpperCase()}'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: isLoading ? null : _verifyPayment,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Verify Payment Status'),
                ),
              ),
              const SizedBox(height: 24),
              if (checkoutUrl != null) ...[
                Text('Checkout link',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                SelectableText(checkoutUrl!),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _proceedNextStep,
                  child: const Text('Continue to Next Step'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
