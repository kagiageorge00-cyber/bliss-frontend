import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bliss_mobile/theme.dart';
import 'package:bliss_mobile/services/api_client.dart';
import '../widgets/page_card_scaffold.dart';
import 'apply_job_theme.dart';
import 'candidate_form_screen.dart';
import 'job_application_page_screen.dart';

class ApplyScreen extends StatefulWidget {
  const ApplyScreen({super.key});

  @override
  State<ApplyScreen> createState() => _ApplyScreenState();
}

class _ApplyScreenState extends State<ApplyScreen> {
  bool _termsAccepted = false;
  String? _pendingCandidateId;
  bool _pendingIsInternational = false;

  @override
  void initState() {
    super.initState();
    _loadPendingApplication();
  }

  Future<void> _loadPendingApplication() async {
    final preferences = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _pendingCandidateId = preferences.getString('pending_candidate_id');
      _pendingIsInternational =
          preferences.getBool('pending_candidate_is_international') ?? false;
    });
  }

  Future<void> _continueToDocumentsByDetails() async {
    final details = await showDialog<Map<String, String>>(
      context: context,
      builder: (dialogContext) {
        final phoneController = TextEditingController();
        String? errorMessage;

        return StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: const Text('Continue to Documents'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                    'Enter the mobile number used for the application to check the payment status.'),
                const SizedBox(height: 16),
                TextField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Mobile number',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                ),
                if (errorMessage != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    errorMessage!,
                    style:
                        TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  final phone = phoneController.text.trim();
                  if (phone.isEmpty) {
                    setDialogState(() => errorMessage =
                        'Please enter the mobile number used for payment.');
                    return;
                  }
                  Navigator.of(dialogContext).pop({'phone': phone});
                },
                child: const Text('Check Payment'),
              ),
            ],
          ),
        );
      },
    );

    if (details == null || !mounted) return;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const AlertDialog(
        content: Row(
          children: [
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 12),
            Expanded(child: Text('Checking your application...')),
          ],
        ),
      ),
    );

    try {
      final response = await ApiClient().getCandidateFormData(
        phone: details['phone'],
      );
      if (!mounted) return;
      Navigator.of(context).pop();

      final data = response['data'] is Map<String, dynamic>
          ? response['data'] as Map<String, dynamic>
          : <String, dynamic>{};
      final candidateId = response['candidateId']?.toString() ??
          data['candidateId']?.toString() ??
          data['_id']?.toString() ??
          data['id']?.toString();
      if (!CandidateFormScreen.hasApprovedPayment(response)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response['message']?.toString() ??
                'No approved payment was found for these details.'),
          ),
        );
        return;
      }

      var isInternational = CandidateFormScreen.applicationTypeFromRequest(
        widgetFlag: null,
        data: data,
      );
      if (isInternational == null) {
        isInternational = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Which application did you pay for?'),
            content: const Text(
              'We could not determine the application type from your saved details. Choose the type you paid for to open the correct document uploads.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('Local job'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: const Text('International job'),
              ),
            ],
          ),
        );
        if (isInternational == null || !mounted) return;
      }

      final preferences = await SharedPreferences.getInstance();
      if (candidateId != null && candidateId.isNotEmpty) {
        await preferences.setString('pending_candidate_id', candidateId);
      } else {
        await preferences.remove('pending_candidate_id');
      }
      await preferences.setBool(
          'pending_candidate_is_international', isInternational);

      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => CandidateFormScreen(
            candidateId: candidateId,
            phone: details['phone'],
            isInternational: isInternational,
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to check the application: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ApplyJobTheme.theme(context),
      child: PageCardScaffold(
        title: 'Apply For Jobs',
        body: Builder(builder: (context) {
          final bottomInset = MediaQuery.of(context).viewInsets.bottom;
          final isDark = Theme.of(context).brightness == Brightness.dark;

          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(0, 0, 0, bottomInset + 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Start Your Career Journey',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: BrandColors.green,
                      ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Join thousands of professionals who found their dream jobs through Bliss Connect. Fill in your details to get started.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        height: 1.6,
                      ),
                ),
                const SizedBox(height: 30),

                // Terms & Policies Info Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        BrandColors.green.withOpacity(0.1),
                        BrandColors.green.withOpacity(0.05),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: BrandColors.green.withOpacity(0.2),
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
                              Icons.shield_rounded,
                              color: BrandColors.green,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Important Terms & Conditions',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: BrandColors.green,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'By proceeding with your application, you agree to:',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      const SizedBox(height: 8),
                      _buildBulletPoint(
                          'Provide accurate and truthful information'),
                      _buildBulletPoint(
                          'Comply with all local and international laws'),
                      _buildBulletPoint(
                          'Share your data for recruitment and visa processing'),
                      _buildBulletPoint(
                          'Respond to communication within 7 days'),
                      _buildBulletPoint(
                          'Pay required processing fees (if applicable)'),
                      const SizedBox(height: 12),
                      Text(
                        'Please review our full Terms & Policies before applying.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontStyle: FontStyle.italic,
                              color: isDark
                                  ? Colors.grey[400]
                                  : Colors.grey.shade700,
                            ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Checkbox for Terms Acceptance
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _termsAccepted = !_termsAccepted;
                      });
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            margin: const EdgeInsets.only(top: 2),
                            child: Checkbox(
                              value: _termsAccepted,
                              onChanged: (value) {
                                setState(() {
                                  _termsAccepted = value ?? false;
                                });
                              },
                              activeColor: BrandColors.green,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text.rich(
                              TextSpan(
                                text: 'I have read and agree to the ',
                                style: Theme.of(context).textTheme.bodyMedium,
                                children: [
                                  TextSpan(
                                    text: 'Terms & Policies',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: BrandColors.green,
                                          fontWeight: FontWeight.bold,
                                          decoration: TextDecoration.underline,
                                        ),
                                  ),
                                  const TextSpan(
                                    text:
                                        ' and confirm that all information I provide is accurate and truthful.',
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                // Start Application Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: _termsAccepted
                          ? BrandColors.green
                          : Colors.grey.shade400,
                      disabledBackgroundColor: Colors.grey.shade400,
                    ),
                    onPressed: _termsAccepted
                        ? () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text(
                                  '✓ Terms accepted. Starting your application...',
                                  style: TextStyle(color: Colors.white),
                                ),
                                backgroundColor: BrandColors.green,
                                duration: const Duration(seconds: 2),
                              ),
                            );
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    const JobApplicationPageScreen(),
                              ),
                            );
                          }
                        : null,
                    child: Text(
                      _termsAccepted
                          ? 'Apply for Job'
                          : 'Accept Terms to Continue',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 10),
                Center(
                  child: TextButton.icon(
                    onPressed: _continueToDocumentsByDetails,
                    icon: const Icon(Icons.folder_open_outlined),
                    label: const Text('Already paid? Continue to Documents'),
                  ),
                ),

                const SizedBox(height: 16),

                // View Full Terms Link
                Center(
                  child: TextButton(
                    onPressed: () => _showFullTermsAndPolicies(context),
                    child: Text(
                      'View Full Terms & Policies',
                      style: TextStyle(
                        color: BrandColors.green,
                        fontWeight: FontWeight.w600,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildBulletPoint(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 6, right: 10),
            child: Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: BrandColors.green,
              ),
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    height: 1.5,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  void _showFullTermsAndPolicies(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Bliss Connect - Full Terms & Policies'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView(
              shrinkWrap: true,
              children: [
                _buildTermsSection(
                  context,
                  '1. Application Authenticity & Accuracy',
                  'You certify that all information provided in your application is true, complete, and accurate. You understand that providing false, misleading, or fraudulent information may result in immediate disqualification, legal action, and blacklisting from our platform.',
                ),
                const SizedBox(height: 12),
                _buildTermsSection(
                  context,
                  '2. Data Privacy & Information Protection',
                  'Bliss Connect collects and processes your personal information in compliance with GDPR, CCPA, and applicable international data protection laws. Your data is encrypted and not shared with third parties without your consent.',
                ),
                const SizedBox(height: 12),
                _buildTermsSection(
                  context,
                  '3. Application Processing & Communication',
                  'You authorize Bliss Connect and partner employers to contact you via email, phone, SMS, or video call. Processing times vary (5-30 business days). Failure to respond within 7 days may result in application cancellation.',
                ),
                const SizedBox(height: 12),
                _buildTermsSection(
                  context,
                  '4. Visa & Travel Requirements',
                  'For international positions, you confirm eligibility and will provide all required documentation. Bliss Connect provides guidance but does not guarantee visa approval. Visa denial is not grounds for fee refund.',
                ),
                const SizedBox(height: 12),
                _buildTermsSection(
                  context,
                  '5. Processing Fees & Payments',
                  'Processing fees (10-15% of first month salary) are non-refundable unless the employer cancels. Payment accepted via M-Pesa, bank transfer, or credit card.',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTermsSection(
      BuildContext context, String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: BrandColors.green,
              ),
        ),
        const SizedBox(height: 6),
        Text(
          content,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                height: 1.5,
              ),
          textAlign: TextAlign.justify,
        ),
      ],
    );
  }
}
