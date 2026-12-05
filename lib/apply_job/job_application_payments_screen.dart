import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:bliss_mobile/services/payment_service.dart';
import 'package:bliss_mobile/theme.dart';
import '../models/candidate_model.dart';
import 'apply_job_theme.dart';
import 'candidate_form_screen.dart';

class JobApplicationPaymentsScreen extends StatefulWidget {
  final Candidate candidate;
  final String employerId;
  final String employerName;
  final String visaOption;
  final double amount;
  final String title;
  final bool isInternational;

  const JobApplicationPaymentsScreen({
    super.key,
    required this.candidate,
    required this.employerId,
    required this.employerName,
    required this.visaOption,
    required this.amount,
    required this.title,
    this.isInternational = false,
  });

  @override
  State<JobApplicationPaymentsScreen> createState() =>
      _JobApplicationPaymentsScreenState();
}

class _JobApplicationPaymentsScreenState
    extends State<JobApplicationPaymentsScreen> {
  final PaymentService _paymentService = PaymentService();
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _transactionController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  String _paymentMethod = 'mpesa';
  bool _isSubmitting = false;
  String? _errorMessage;
  static final Uri _paypalPaymentUri = Uri.parse(
    'https://www.paypal.com/ncp/payment/TNBUKBAHX5SAJ',
  );

  Future<void> _openPayPal() async {
    try {
      final opened = await launchUrl(
        _paypalPaymentUri,
        mode: LaunchMode.externalApplication,
      );
      if (!opened && mounted) {
        setState(
            () => _errorMessage = 'Unable to open PayPal. Please try again.');
      }
    } catch (error) {
      if (mounted) {
        setState(() => _errorMessage = 'Unable to open PayPal: $error');
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _fullNameController.text = widget.candidate.fullName;
    _phoneController.text = widget.candidate.phone;
    _emailController.text = widget.candidate.email;
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    _transactionController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submitPayment() async {
    final fullName = _fullNameController.text.trim();
    final phone = _phoneController.text.trim();
    final reference = _transactionController.text.trim();

    if (fullName.isEmpty || phone.isEmpty || reference.isEmpty) {
      setState(() {
        _errorMessage =
            'Please provide your full name, phone number and payment reference.';
      });
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final result = await _paymentService.submitApplicationPayment(
        candidateId: widget.candidate.id,
        amount: widget.amount,
        paymentMethod: _paymentMethod,
        title: widget.title,
        fullName: fullName,
        phoneNumber: phone,
        transactionReference: reference,
        email: _emailController.text.trim().isEmpty
            ? null
            : _emailController.text.trim(),
        description: 'Job application payment for ${widget.candidate.fullName}',
      );

      if (result['success'] == true) {
        // Return success to caller; caller will show success screen and continue
        if (!mounted) return;
        Navigator.of(context).pop(true);
        return;
      }

      setState(() {
        _errorMessage = result['error']?.toString() ??
            'Unable to submit payment. Please try again.';
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Payment submission failed: $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  Future<void> _handleContinueAfterPayment() async {
    try {
      final verified = await _paymentService.verifyPaymentStatus(
        candidateId: widget.candidate.id,
      );
      if (!mounted) return;
      if (verified['success'] == true &&
          verified['payment']?['status'] == 'paid') {
        await Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => CandidateFormScreen(
              candidateId: widget.candidate.id,
              phone: widget.candidate.phone,
              isInternational: widget.isInternational,
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Payment verification is still pending.'),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Verification failed: $e')),
      );
    }
  }

  Widget _buildPaymentOption(
      String value, String title, String subtitle, IconData icon) {
    final isSelected = _paymentMethod == value;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        border: Border.all(
          color: isSelected ? BrandColors.green : Colors.grey.shade300,
          width: isSelected ? 2 : 1,
        ),
        borderRadius: BorderRadius.circular(12),
        color: isSelected
            ? BrandColors.green.withOpacity(0.05)
            : Colors.transparent,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            setState(() => _paymentMethod = value);
          },
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? BrandColors.green.withOpacity(0.1)
                        : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    icon,
                    color:
                        isSelected ? BrandColors.green : Colors.grey.shade600,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: isSelected ? BrandColors.green : null,
                                ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey.shade600,
                            ),
                      ),
                    ],
                  ),
                ),
                Radio<String>(
                  value: value,
                  groupValue: _paymentMethod,
                  onChanged: (newValue) {
                    if (newValue != null) {
                      setState(() => _paymentMethod = newValue);
                    }
                  },
                  activeColor: BrandColors.green,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    String? hint,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        style: Theme.of(context).textTheme.bodyMedium,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          labelStyle: Theme.of(context).textTheme.labelMedium,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: BrandColors.green.withOpacity(0.3)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: BrandColors.green.withOpacity(0.3)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: BrandColors.green, width: 2),
          ),
          filled: true,
          fillColor: BrandColors.green.withOpacity(0.04),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    return Theme(
      data: ApplyJobTheme.theme(context),
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.title),
          centerTitle: true,
          elevation: 0,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Section
              Container(
                margin: const EdgeInsets.only(bottom: 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Payment Details',
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Amount Due: KES ${widget.amount.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: BrandColors.green,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
              ),

              // Payment Method Section
              Text(
                'Select Payment Method',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 12),
              _buildPaymentOption(
                'mpesa',
                'Lipa na M-PESA',
                'PayBill 542542 • Account 933168 • KES 1,300',
                Icons.phone_android_rounded,
              ),
              _buildPaymentOption(
                'paypal',
                'PayPal',
                'Pay securely using PayPal.',
                Icons.account_balance_wallet_outlined,
              ),
              if (_paymentMethod == 'paypal') ...[
                const SizedBox(height: 4),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _isSubmitting ? null : _openPayPal,
                    icon: const Icon(Icons.open_in_new),
                    label: const Text('Continue to PayPal'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF003087),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'After completing payment, enter your PayPal transaction reference below and submit it for verification.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey.shade600,
                      ),
                ),
              ],
              _buildPaymentOption(
                'mastercard',
                'Mastercard',
                'Pay with your Mastercard',
                Icons.credit_card_rounded,
              ),
              _buildPaymentOption(
                'visa',
                'Visa / Debit Card',
                'Pay with Visa or debit card',
                Icons.credit_card_rounded,
              ),

              const SizedBox(height: 20),

              // M-PESA Instructions Card
              if (_paymentMethod == 'mpesa')
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: BrandColors.green.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: BrandColors.green.withOpacity(0.3),
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: BrandColors.green.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.info_rounded,
                              color: BrandColors.green,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'M-PESA Instructions',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: BrandColors.green,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildInstructionStep(
                              '1', 'Open M-PESA and select Lipa na M-PESA'),
                          _buildInstructionStep('2',
                              'Select PayBill and enter business no. 542542'),
                          _buildInstructionStep('3',
                              'Enter account no. 933168 and amount KES 1,300'),
                          _buildInstructionStep('4',
                              'Paste it into the Payment reference field below'),
                        ],
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 24),

              // Payment Details Section
              Text(
                'Your Details',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 12),
              _buildInputField(
                controller: _fullNameController,
                label: 'Full name',
              ),
              _buildInputField(
                controller: _phoneController,
                label: 'Mobile number',
                hint: '07XXXXXXXX',
                keyboardType: TextInputType.phone,
              ),
              _buildInputField(
                controller: _emailController,
                label: 'Email (optional)',
                keyboardType: TextInputType.emailAddress,
              ),
              _buildInputField(
                controller: _transactionController,
                label: 'Payment reference',
                hint: 'M-PESA reference or card transaction ID',
              ),

              const SizedBox(height: 16),

              // Error Message
              if (_errorMessage != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline,
                          color: Colors.red.shade700, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: TextStyle(
                              color: Colors.red.shade700, fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                ),

              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitPayment,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Text(
                          'Submit Payment',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 16),

              // Info Message
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: BrandColors.blue.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: BrandColors.blue.withOpacity(0.2),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.schedule_rounded,
                      color: BrandColors.blue,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'After you submit payment, the admin will verify it. Once approved, you can continue with document uploads.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color:
                                  isDark ? Colors.grey[300] : Colors.grey[700],
                            ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Important Notes Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.grey.shade200,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.warning_rounded,
                          color: Colors.amber.shade700,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Important Notes',
                          style:
                              Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildNoteItem('Lipa na M-PESA PayBill: 542542'),
                    _buildNoteItem('Account number: 933168'),
                    _buildNoteItem('Amount: KES 1,300'),
                    _buildNoteItem(
                        'For online payments, use Mastercard, Visa or PayPal'),
                    _buildNoteItem(
                        'Enter the exact reference from your payment'),
                    _buildNoteItem(
                        'After approval, upload your documents and continue'),
                  ],
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInstructionStep(String number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: BrandColors.green,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Center(
              child: Text(
                number,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    height: 1.4,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoteItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: BrandColors.green,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}
