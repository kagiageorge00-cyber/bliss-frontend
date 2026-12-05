import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../branding/bliss_brand.dart';
import '../services/payment_service.dart';
import '../models/payment_model.dart';
import '../models/bank_account_model.dart';

class DeploymentPaymentScreen extends StatefulWidget {
  final String employerId;
  final String candidateId;
  final String candidateName;
  final String jobPosition;
  final bool isInternational;
  final double? salary;
  final String jobLocation; // Country or city

  const DeploymentPaymentScreen({
    super.key,
    required this.employerId,
    required this.candidateId,
    required this.candidateName,
    required this.jobPosition,
    this.isInternational = false,
    this.salary,
    this.jobLocation = '',
  });

  @override
  State<DeploymentPaymentScreen> createState() =>
      _DeploymentPaymentScreenState();
}

class _DeploymentPaymentScreenState extends State<DeploymentPaymentScreen> {
  final _paymentService = PaymentService();
  late PageController _pageController;

  static const String currency = 'USD';
  static const String paymentDescription =
      'Deployment Fee - Employee Recruitment';

  String _selectedPaymentMethod = 'bank'; // bank, mobile
  bool _termsAccepted = false;
  bool _processing = false;

  double get _deploymentFee {
    if (widget.isInternational) {
      return PaymentConstants.INTERNATIONAL_DEPLOYMENT_FEE_USD;
    }
    final salary = widget.salary ?? 0.0;
    return salary > 0
        ? salary * PaymentConstants.LOCAL_DEPLOYMENT_FEE_PERCENTAGE
        : 0.0;
  }

  String get _deploymentType =>
      widget.isInternational ? 'international' : 'local';

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _processPayment() async {
    if (!_termsAccepted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please accept the terms and conditions')),
      );
      return;
    }

    setState(() => _processing = true);

    try {
      final payment = PaymentModel(
        id: '',
        employerId: widget.employerId,
        candidateId: widget.candidateId,
        amount: _deploymentFee,
        currency: currency,
        paymentMethod: _selectedPaymentMethod,
        description: paymentDescription,
        status: 'pending',
        gatewayReference: '',
        receipt: '',
        createdAt: DateTime.now(),
        deploymentType: _deploymentType,
        jobLocation: widget.jobLocation,
        candidateSalary: widget.salary,
        candidateName: widget.candidateName,
        jobPosition: widget.jobPosition,
      );

      final result = await _paymentService.processPayment(payment);

      if (result['success'] == true) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                  'Payment recorded! Proceeding to contract generation...'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.of(context)
              .pop({'success': true, 'paymentId': result['paymentId']});
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(result['error'] ?? 'Payment failed')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Payment error: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _processing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BlissBrand.lightGray,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: BlissBrand.primaryGreen,
        flexibleSpace: Container(
          decoration: BlissBrand.premiumHeaderDecoration,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'BLISS CONNECT',
                  style: TextStyle(
                    color: BlissBrand.whiteColor,
                    fontSize: 12,
                    fontWeight: BlissBrand.fontWeightBold,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Deployment Payment',
                  style: TextStyle(
                    color: BlissBrand.whiteColor,
                    fontSize: 18,
                    fontWeight: BlissBrand.fontWeightBold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          _buildInvoiceStep(),
          _buildPaymentMethodStep(),
          _buildConfirmationStep(),
        ],
      ),
    );
  }

  Widget _buildInvoiceStep() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(BlissBrand.spacingLG),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: BlissBrand.spacingLG),
            Center(
              child: Text(
                'Invoice Summary',
                style: BlissBrand.heading2Premium.copyWith(
                  color: BlissBrand.primaryGreen,
                ),
              ),
            ),
            const SizedBox(height: BlissBrand.spacingXXL),
            Container(
              decoration: BlissBrand.premiumCardDecoration,
              child: Padding(
                padding: const EdgeInsets.all(BlissBrand.spacingLG),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildInvoiceRow('Candidate Name:', widget.candidateName),
                    const Divider(height: 16),
                    _buildInvoiceRow('Job Position:', widget.jobPosition),
                    const Divider(height: 16),
                    _buildInvoiceRow('Service Type:', 'Employee Deployment'),
                    const Divider(height: 16),
                    Container(
                      padding: const EdgeInsets.all(BlissBrand.spacingMD),
                      decoration: BoxDecoration(
                        gradient: BlissBrand.premiumGradient,
                        borderRadius:
                            BorderRadius.circular(BlissBrand.radiusMD),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Deployment Fee:',
                            style: BlissBrand.heading4Premium.copyWith(
                              color: BlissBrand.whiteColor,
                            ),
                          ),
                          Text(
                            '$currency ${_deploymentFee.toStringAsFixed(2)}',
                            style: BlissBrand.heading4Premium.copyWith(
                              color: BlissBrand.accentGold,
                              fontWeight: BlissBrand.fontWeightExtraBold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: BlissBrand.spacingLG),
                    Text(
                      'This one-time deployment fee covers:',
                      style: BlissBrand.bodyLargePremium.copyWith(
                        fontWeight: BlissBrand.fontWeightSemiBold,
                      ),
                    ),
                    const SizedBox(height: BlissBrand.spacingMD),
                    _buildBenefit('✓ Contract generation and management'),
                    _buildBenefit('✓ Visa processing assistance'),
                    _buildBenefit('✓ Flight ticket coordination'),
                    _buildBenefit('✓ Travel documentation support'),
                    _buildBenefit('✓ Deployment monitoring'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: BlissBrand.spacingXXL),
            // What Happens Next Section
            buildPremiumSectionHeader(
              title: 'What Happens After Payment',
              subtitle: 'Automatic processing through all deployment stages',
            ),
            const SizedBox(height: BlissBrand.spacingLG),
            _buildDeploymentTimeline(),
            const SizedBox(height: BlissBrand.spacingXXL),
            // Trust & Security Section
            _buildTrustSection(),
            const SizedBox(height: BlissBrand.spacingXXL),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  _pageController.nextPage(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    vertical: BlissBrand.spacingLG,
                  ),
                  backgroundColor: BlissBrand.primaryGreen,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(BlissBrand.radiusMD),
                  ),
                  elevation: 8,
                ),
                child: Text(
                  'Continue to Payment',
                  style: BlissBrand.labelLargePremium.copyWith(
                    color: BlissBrand.whiteColor,
                    fontWeight: BlissBrand.fontWeightBold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeploymentTimeline() {
    return Container(
      decoration: BlissBrand.premiumCardDecoration,
      child: Padding(
        padding: const EdgeInsets.all(BlissBrand.spacingLG),
        child: Column(
          children: [
            _buildTimelineStep(
              '1',
              'Payment Received',
              'Instant',
              'Your payment is recorded and processing begins immediately',
              BlissBrand.primaryGreen,
            ),
            _buildTimelineDivider(),
            _buildTimelineStep(
              '2',
              'Contract Generated',
              'Automatic',
              'Employment contract is automatically created and signed by all parties',
              BlissBrand.secondaryBlue,
            ),
            _buildTimelineDivider(),
            _buildTimelineStep(
              '3',
              'Contract Witnessed',
              'Automatic',
              'Contract is automatically witnessed and approved for deployment',
              BlissBrand.accentGold,
            ),
            _buildTimelineDivider(),
            _buildTimelineStep(
              '4',
              'Documents Unlocked',
              'Automatic',
              'Candidate documents automatically become available for visa processing',
              BlissBrand.primaryGreenDark,
            ),
            _buildTimelineDivider(),
            _buildTimelineStep(
              '5',
              'Visa Documents Ready',
              'Automatic',
              'Visa application documents are automatically prepared and verified',
              BlissBrand.secondaryBlueDark,
            ),
            _buildTimelineDivider(),
            _buildTimelineStep(
              '6',
              'Ticket Generated',
              'Automatic',
              'Flight ticket is automatically issued. Deployment complete! ✈️',
              BlissBrand.successColor,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineStep(String step, String title, String duration,
      String description, Color color) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                boxShadow: [BlissBrand.subtleShadow],
              ),
              child: Center(
                child: Text(
                  step,
                  style: const TextStyle(
                    color: BlissBrand.whiteColor,
                    fontWeight: BlissBrand.fontWeightBold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(width: BlissBrand.spacingLG),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    title,
                    style: BlissBrand.heading4Premium.copyWith(fontSize: 16),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: BlissBrand.spacingMD,
                      vertical: BlissBrand.spacingSM,
                    ),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(BlissBrand.radiusSM),
                    ),
                    child: Text(
                      duration,
                      style: BlissBrand.labelMediumPremium.copyWith(
                        color: color,
                        fontWeight: BlissBrand.fontWeightSemiBold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: BlissBrand.spacingSM),
              Text(
                description,
                style: BlissBrand.bodySmallPremium.copyWith(
                  color: BlissBrand.mediumGray,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTimelineDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: BlissBrand.spacingMD,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 48,
            child: Center(
              child: Container(
                width: 2,
                height: 20,
                color: BlissBrand.lightGray,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrustSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildPremiumSectionHeader(
          title: 'Why Trust Bliss Connect',
          subtitle: 'Secure, transparent, and compliant deployment process',
        ),
        const SizedBox(height: BlissBrand.spacingLG),
        Container(
          decoration: BlissBrand.premiumCardDecoration,
          child: Padding(
            padding: const EdgeInsets.all(BlissBrand.spacingLG),
            child: Column(
              children: [
                _buildTrustItem(
                  BlissBrand.checkCircleIcon,
                  'Secure Payment',
                  'Your payment is protected by industry-standard encryption',
                  BlissBrand.successColor,
                ),
                const SizedBox(height: BlissBrand.spacingLG),
                _buildTrustItem(
                  Icons.support_agent,
                  '24/7 Support',
                  'Dedicated support team available throughout the deployment process',
                  BlissBrand.secondaryBlue,
                ),
                const SizedBox(height: BlissBrand.spacingLG),
                _buildTrustItem(
                  Icons.assignment_rounded,
                  'Transparent Process',
                  'Clear communication and regular updates at every stage',
                  BlissBrand.primaryGreen,
                ),
                const SizedBox(height: BlissBrand.spacingLG),
                _buildTrustItem(
                  BlissBrand.shieldIcon,
                  'Legal Compliance',
                  'All contracts and processes comply with international labor laws',
                  BlissBrand.accentGold,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: BlissBrand.spacingLG),
        Container(
          padding: const EdgeInsets.all(BlissBrand.spacingMD),
          decoration: BoxDecoration(
            color: BlissBrand.secondaryBlue.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(BlissBrand.radiusMD),
            border: Border.all(
              color: BlissBrand.secondaryBlue.withValues(alpha: 0.3),
              width: 1.5,
            ),
            boxShadow: [BlissBrand.subtleShadow],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: BlissBrand.secondaryBlue.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(BlissBrand.radiusSM),
                ),
                child: Icon(
                  Icons.phone_rounded,
                  color: BlissBrand.secondaryBlue,
                  size: 20,
                ),
              ),
              const SizedBox(width: BlissBrand.spacingMD),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Need Help?',
                      style: BlissBrand.bodyLargePremium.copyWith(
                        fontWeight: BlissBrand.fontWeightBold,
                        color: BlissBrand.secondaryBlue,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Contact our support team: support@blissconnect.com',
                      style: BlissBrand.bodySmallPremium.copyWith(
                        color: BlissBrand.mediumGray,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTrustItem(
      IconData icon, String title, String description, Color color) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(BlissBrand.spacingSM),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        const SizedBox(width: BlissBrand.spacingMD),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: BlissBrand.bodyLargePremium.copyWith(
                  fontWeight: BlissBrand.fontWeightSemiBold,
                  color: color,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: BlissBrand.bodySmallPremium.copyWith(
                  color: BlissBrand.mediumGray,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInvoiceRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: BlissBrand.spacingSM),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: BlissBrand.bodyMediumPremium,
          ),
          Text(
            value,
            style: BlissBrand.bodyMediumPremium.copyWith(
              fontWeight: BlissBrand.fontWeightSemiBold,
              color: BlissBrand.primaryGreen,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBenefit(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: BlissBrand.spacingSM),
      child: Row(
        children: [
          Icon(
            BlissBrand.checkCircleIcon,
            color: BlissBrand.successColor,
            size: 18,
          ),
          const SizedBox(width: BlissBrand.spacingMD),
          Expanded(
            child: Text(
              text.replaceFirst('✓ ', ''),
              style: BlissBrand.bodyMediumPremium.copyWith(
                color: BlissBrand.darkGray,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodStep() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(BlissBrand.spacingLG),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: BlissBrand.spacingLG),
            Center(
              child: Text(
                'Select Payment Method',
                style: BlissBrand.heading2Premium.copyWith(
                  color: BlissBrand.primaryGreen,
                ),
              ),
            ),
            const SizedBox(height: BlissBrand.spacingXXL),
            Text(
              'Available payment methods:',
              style: BlissBrand.heading4Premium.copyWith(
                fontSize: 16,
              ),
            ),
            const SizedBox(height: BlissBrand.spacingLG),
            _buildPaymentMethodOption(
              'bank',
              'Bank Transfer',
              'Direct bank account transfer',
            ),
            _buildPaymentMethodOption(
              'mobile',
              'Mobile Money (M-PESA)',
              'Pay via M-PESA Paybill',
            ),
            const SizedBox(height: BlissBrand.spacingXL),
            if (_selectedPaymentMethod == 'bank')
              _buildBankTransferDetails()
            else if (_selectedPaymentMethod == 'mobile')
              _buildMpesaPaymentDetails(),
            const SizedBox(height: BlissBrand.spacingXL),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  _pageController.nextPage(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    vertical: BlissBrand.spacingLG,
                  ),
                  backgroundColor: BlissBrand.primaryGreen,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(BlissBrand.radiusMD),
                  ),
                  elevation: 8,
                ),
                child: Text(
                  'Review & Confirm',
                  style: BlissBrand.labelLargePremium.copyWith(
                    color: BlissBrand.whiteColor,
                    fontWeight: BlissBrand.fontWeightBold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBankTransferDetails() {
    return Card(
      elevation: 2,
      color: Colors.blue[50],
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.account_balance, color: Colors.blue[700]),
                const SizedBox(width: 12),
                Text(
                  'Bank Transfer Details',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue[900],
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildBankDetailRow(
                'Account Name:', PaymentConstants.blissAccount.accountName),
            _buildBankDetailRow(
                'Account Number:', PaymentConstants.blissAccount.accountNumber),
            _buildBankDetailRow(
                'Bank:', PaymentConstants.blissAccount.bankName),
            _buildBankDetailRow(
                'SWIFT/BIC:', PaymentConstants.blissAccount.swiftBic),
            _buildBankDetailRow(
                'Branch:', PaymentConstants.blissAccount.bankAddress),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.yellow[100],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.yellow[700]!, width: 1),
              ),
              child: Row(
                children: [
                  Icon(Icons.warning, color: Colors.orange[700], size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Please use the exact account name and number when making the transfer.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.orange[900],
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.copy),
                label: const Text('Copy Account Details'),
                onPressed: () {
                  final details =
                      PaymentConstants.blissAccount.getFormattedBankDetails();
                  Clipboard.setData(ClipboardData(text: details));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Account details copied to clipboard'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMpesaPaymentDetails() {
    return Card(
      elevation: 2,
      color: Colors.green[50],
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.payment, color: Colors.green[700]),
                const SizedBox(width: 12),
                Text(
                  'M-PESA Payment',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.green[900],
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'On your phone, go to M-Pesa Menu and follow these steps:',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
            ),
            const SizedBox(height: 12),
            _buildMpesaStep('1', 'Select "Lipa na M-Pesa Online"'),
            _buildMpesaStep('2',
                'Enter Paybill: ${PaymentConstants.blissAccount.mpesaPaybill}'),
            _buildMpesaStep('3',
                'Enter Account: ${PaymentConstants.blissAccount.mpesaAccountNumber}'),
            _buildMpesaStep(
                '4', 'Enter Amount: \$${_deploymentFee.toStringAsFixed(2)}'),
            _buildMpesaStep('5', 'Enter your M-Pesa PIN and confirm'),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue[300]!, width: 1),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.blue[700]),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'You will receive an M-Pesa confirmation after payment.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.copy),
                label: const Text('Copy M-PESA Details'),
                onPressed: () {
                  final details =
                      PaymentConstants.blissAccount.getFormattedMpesaDetails();
                  Clipboard.setData(ClipboardData(text: details));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('M-PESA details copied to clipboard'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMpesaStep(String step, String instruction) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: Colors.green[700],
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                step,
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
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                instruction,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBankDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[900],
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodOption(
      String value, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        elevation: _selectedPaymentMethod == value ? 4 : 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(
            color: _selectedPaymentMethod == value
                ? Colors.blue[700]!
                : Colors.grey[300]!,
            width: _selectedPaymentMethod == value ? 2 : 1,
          ),
        ),
        child: ListTile(
          onTap: () => setState(() => _selectedPaymentMethod = value),
          leading: Radio<String>(
            value: value,
            groupValue: _selectedPaymentMethod,
            onChanged: (val) => setState(() => _selectedPaymentMethod = val!),
          ),
          title: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          subtitle: Text(subtitle),
        ),
      ),
    );
  }

  Widget _buildConfirmationStep() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            Center(
              child: Text(
                'Final Confirmation',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
            const SizedBox(height: 30),
            // Deployment Summary
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Deployment Summary',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 16),
                    _buildConfirmationRow('Candidate:', widget.candidateName),
                    const Divider(height: 16),
                    _buildConfirmationRow('Position:', widget.jobPosition),
                    const Divider(height: 16),
                    _buildConfirmationRow(
                      'Deployment Type:',
                      _deploymentType.toUpperCase(),
                    ),
                    const Divider(height: 16),
                    _buildConfirmationRow(
                      'Amount:',
                      '$currency ${_deploymentFee.toStringAsFixed(2)}',
                      isAmount: true,
                    ),
                    const Divider(height: 16),
                    _buildConfirmationRow(
                      'Payment Method:',
                      _getPaymentMethodLabel(_selectedPaymentMethod),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Payment Instructions
            if (_selectedPaymentMethod == 'bank')
              _buildPaymentInstructions('Bank Transfer')
            else if (_selectedPaymentMethod == 'mobile')
              _buildPaymentInstructions('M-PESA'),
            const SizedBox(height: 20),
            // What Happens Next After Payment
            Text(
              'What Happens Automatically',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            Card(
              elevation: 1,
              color: Colors.green[50],
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildNextStepItem(
                      '✓',
                      'Instant Processing',
                      'Payment is recorded and all processes begin immediately',
                      Colors.green,
                    ),
                    const SizedBox(height: 16),
                    _buildNextStepItem(
                      '✓',
                      'Auto Contract Generation',
                      'Employment contract is generated and witnessed automatically within minutes',
                      Colors.green,
                    ),
                    const SizedBox(height: 16),
                    _buildNextStepItem(
                      '✓',
                      'Documents Unlock',
                      'Candidate documents are automatically unlocked and prepared for visa processing',
                      Colors.green,
                    ),
                    const SizedBox(height: 16),
                    _buildNextStepItem(
                      '✓',
                      'Visa Documents Prepared',
                      'Visa application documents are automatically prepared and verified',
                      Colors.green,
                    ),
                    const SizedBox(height: 16),
                    _buildNextStepItem(
                      '✓',
                      'Automatic Notifications',
                      'You, the candidate, and our staff receive real-time notifications at each stage',
                      Colors.green,
                    ),
                    const SizedBox(height: 16),
                    _buildNextStepItem(
                      '✓',
                      'Deployment Ready',
                      'Within hours, flight ticket is generated and deployment is complete!',
                      Colors.green,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Important Information
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue[200]!, width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.bolt, color: Colors.blue[700], size: 20),
                      const SizedBox(width: 12),
                      Text(
                        'Fully Automated Process',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.blue[900],
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '• Everything happens automatically after payment\n'
                    '• No manual approvals needed from you\n'
                    '• Real-time notifications keep you updated\n'
                    '• Deployment typically completes within 24 hours\n'
                    '• Support team available 24/7 if needed',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.blue[900],
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            CheckboxListTile(
              value: _termsAccepted,
              onChanged: (val) => setState(() => _termsAccepted = val ?? false),
              title: const Text(
                'I understand the deployment process and accept the terms',
              ),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _processing ? null : _processPayment,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  backgroundColor: Colors.green[700],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: _processing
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
                        'Confirm Payment',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: _processing
                    ? null
                    : () {
                        _pageController.previousPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      },
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text('Back'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNextStepItem(
      String number, String title, String description, Color color) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey[700],
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentInstructions(String method) {
    if (method == 'Bank Transfer') {
      return Card(
        elevation: 1,
        color: Colors.blue[50],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.account_balance, color: Colors.blue[700]),
                  const SizedBox(width: 8),
                  Text(
                    'Bank Transfer Instructions',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.blue[900],
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                PaymentConstants.blissAccount.getFormattedBankDetails(),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontFamily: 'monospace',
                    ),
              ),
            ],
          ),
        ),
      );
    } else if (method == 'M-PESA') {
      return Card(
        elevation: 1,
        color: Colors.green[50],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.payment, color: Colors.green[700]),
                  const SizedBox(width: 8),
                  Text(
                    'M-PESA Instructions',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.green[900],
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                PaymentConstants.blissAccount.getFormattedMpesaDetails(),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontFamily: 'monospace',
                    ),
              ),
            ],
          ),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildConfirmationRow(String label, String value,
      {bool isAmount = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: isAmount ? FontWeight.bold : FontWeight.w600,
                  color: isAmount ? Colors.blue[700] : null,
                ),
          ),
        ],
      ),
    );
  }

  String _getPaymentMethodLabel(String method) {
    switch (method) {
      case 'bank':
        return 'Bank Transfer';
      case 'mobile':
        return 'Mobile Money (M-PESA)';
      default:
        return method;
    }
  }
}
