import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bliss_mobile/services/api_client.dart';
import 'package:bliss_mobile/services/payment_service.dart';
import 'package:bliss_mobile/theme.dart';
import '../models/candidate_model.dart';
import 'apply_job_theme.dart';
import 'candidate_form_screen.dart';
import 'job_application_payments_screen.dart';
import 'payment_success_screen.dart';

class JobApplicationFormScreen extends StatefulWidget {
  final String jobId;
  final bool isInternational;
  final Map<String, dynamic>? jobData;

  const JobApplicationFormScreen({
    super.key,
    required this.jobId,
    required this.isInternational,
    this.jobData,
  });

  @override
  State<JobApplicationFormScreen> createState() =>
      _JobApplicationFormScreenState();
}

class _JobApplicationFormScreenState extends State<JobApplicationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _controllers = {};
  final ApiClient _api = ApiClient();

  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final fields = [
      'fullName',
      'email',
      'phone',
      'country',
      'nationality',
      'religion',
      'education',
      'skills',
      'languages',
      'experience',
      'gender',
      'dateOfBirth',
      'maritalStatus',
      'numberOfChildren',
      'jobPosition',
      'jobType',
      'destinationCountry',
      'expectedSalary',
    ];
    for (final field in fields) {
      _controllers[field] = TextEditingController();
    }

    _controllers['jobType']?.text =
        widget.isInternational ? 'International' : 'Local';
    _controllers['jobPosition']?.text = widget.isInternational
        ? 'International Job Opportunity'
        : 'Local Job Opportunity';

    if (widget.jobData != null) {
      final jobTitle = widget.jobData!['jobTitle']?.toString().trim() ?? '';
      final salary = widget.jobData!['salary']?.toString().trim() ?? '';
      final country = widget.jobData!['country']?.toString().trim() ?? '';
      if (jobTitle.isNotEmpty) {
        _controllers['jobPosition']?.text = jobTitle;
      }
      if (salary.isNotEmpty) {
        _controllers['expectedSalary']?.text =
            salary.replaceAll(RegExp(r'[^0-9.]'), '');
      }
      if (country.isNotEmpty) {
        _controllers['country']?.text = country;
        if (widget.isInternational) {
          _controllers['destinationCountry']?.text = country;
        }
      }
      // Employment type (full-time, contract, etc.) is separate from the
      // application type (local or international).
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  String _generateTempId() {
    return 'TEMP-${DateTime.now().millisecondsSinceEpoch}';
  }

  String? _emailValidator(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) {
      return null;
    }
    if (!text.contains('@') || !text.contains('.')) {
      return 'Please enter a valid email';
    }
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);

    try {
      final body = <String, dynamic>{};
      for (final entry in _controllers.entries) {
        final key = entry.key;
        final value = entry.value.text.trim();

        if (key == 'skills' || key == 'languages') {
          body[key] = value.isEmpty
              ? []
              : value.split(',').map((item) => item.trim()).toList();
        } else if (key == 'numberOfChildren') {
          body[key] = int.tryParse(value) ?? 0;
        } else if (key == 'expectedSalary') {
          body[key] = double.tryParse(value) ?? 0.0;
        } else if (key == 'experience') {
          final parsedExperience = int.tryParse(value);
          body[key] = parsedExperience ?? value;
        } else {
          body[key] = value;
        }
      }

      final applicationType =
          widget.isInternational ? 'International' : 'Local';
      body['jobType'] = applicationType;
      body['isInternational'] = widget.isInternational;
      body['applicationType'] = applicationType;

      final normalizedJobPosition = body['jobPosition'].toString().trim();
      body['jobPosition'] = normalizedJobPosition.isEmpty
          ? (widget.isInternational
              ? 'International Job Opportunity'
              : 'Local Job Opportunity')
          : normalizedJobPosition;

      if (widget.jobData != null) {
        body['jobData'] = widget.jobData;
      }

      // First save the applicant data to the backend (MongoDB)
      final createResp = await _api.applyCandidate(body);
      if (createResp['success'] != true || createResp['data'] == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Unable to save application: ${createResp['error'] ?? 'unknown'}'),
          ),
        );
        return;
      }

      final candidate = createResp['data'];
      final candidateId =
          (candidate['candidateId'] ?? candidate['_id'] ?? candidate['id'])
              ?.toString();

      final candidateModel = Candidate(
        id: candidateId ??
            (body['phone'] ?? body['email'] ?? _generateTempId()).toString(),
        fullName: candidate['fullName'] ??
            candidate['name'] ??
            body['fullName'] ??
            '',
        age: 25,
        gender: candidate['gender'] ?? body['gender'] ?? 'Not specified',
        country: candidate['country'] ?? body['country'] ?? '',
        expectedSalary: double.tryParse(
                (candidate['expectedSalary'] ?? body['expectedSalary'] ?? '')
                    .toString()) ??
            0,
        hireCost: 1300.0,
        skills: List<String>.from(candidate['skills'] ?? body['skills'] ?? []),
        experienceYears: int.tryParse(
                (candidate['experience'] ?? body['experience'] ?? '')
                    .toString()) ??
            0,
        photoUrl: candidate['photoUrl'] ?? body['photoUrl'] ?? '',
        passportStatus: candidate['passportUrl'] ?? body['passportUrl'] ?? '',
        visaOption: applicationType,
        currency: 'KES',
        phone:
            candidate['phone']?.toString() ?? body['phone']?.toString() ?? '',
        email:
            candidate['email']?.toString() ?? body['email']?.toString() ?? '',
        feePaid: false,
        medicalBooked: false,
        jobApplied: candidate['jobPosition'] ?? body['jobPosition'] ?? '',
      );

      final preferences = await SharedPreferences.getInstance();
      await preferences.setString('pending_candidate_id', candidateModel.id);
      await preferences.setBool(
          'pending_candidate_is_international', widget.isInternational);

      // Proceed to payment screen after data is saved
      final paymentResult = await Navigator.push<bool?>(
        context,
        MaterialPageRoute(
          builder: (_) => JobApplicationPaymentsScreen(
            candidate: candidateModel,
            employerId: 'OPEN_MARKET',
            employerName: 'Bliss Connect',
            visaOption: candidateModel.visaOption,
            amount: 1300.0,
            title: widget.isInternational
                ? 'International Job Application Fee'
                : 'Local Job Application Fee',
            isInternational: widget.isInternational,
          ),
        ),
      );

      if (paymentResult == true) {
        // Show success screen and let its Continue button attach application and navigate
        if (!mounted) return;
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PaymentSuccessScreen(
              title: 'Payment Submitted',
              message:
                  'Your payment has been submitted and is pending approval. Once approved, continue to upload documents.',
              candidateId: candidateModel.id,
              paymentStatus: 'pending',
              isInternational: widget.isInternational,
              onContinue: () async {
                final paymentSvc = PaymentService();

                // Show a modal while verifying
                showDialog<void>(
                  context: context,
                  barrierDismissible: false,
                  builder: (context) => AlertDialog(
                    title: const Text('Verifying payment'),
                    content: Row(
                      children: const [
                        SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                            child: Text(
                                'Please wait while we verify your payment.')),
                      ],
                    ),
                  ),
                );

                try {
                  final result = await paymentSvc.verifyPaymentStatus(
                    candidateId: candidateModel.id,
                  );
                  Navigator.of(context).pop(); // dismiss verifying dialog

                  if (result['success'] == true && result['payment'] != null) {
                    final payment = result['payment'];
                    if (payment['status'] == 'paid') {
                      // attach to job and continue
                      try {
                        if (candidateId != null && widget.jobId.isNotEmpty) {
                          await _api.applyToJob(widget.jobId, {
                            'candidateId': candidateId,
                            'candidateName': candidateModel.fullName,
                            'candidateEmail': candidateModel.email,
                            'jobType': applicationType,
                            'applicationType': applicationType,
                            'isInternational': widget.isInternational,
                          });
                        }
                        if (!mounted) return;
                        // Only navigate if payment is actually paid
                        if (payment['status'] == 'paid') {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => CandidateFormScreen(
                                candidateId:
                                    result['candidateId']?.toString() ??
                                        candidateModel.id,
                                phone: candidateModel.phone,
                                isInternational: widget.isInternational,
                              ),
                            ),
                          );
                        } else {
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                  'Payment has not been approved yet. Please wait for admin verification.'),
                            ),
                          );
                        }
                      } catch (e) {
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                              content: Text(
                                  'Failed to attach application to job: $e')),
                        );
                      }
                    } else {
                      // payment exists but not yet paid
                      if (!mounted) return;
                      final retry = await showDialog<bool>(
                        context: context,
                        builder: (context) {
                          return AlertDialog(
                            title: const Text('Payment pending'),
                            content: const Text(
                                'Your payment is still pending verification by the admin. You can retry verification now or continue later.'),
                            actions: [
                              TextButton(
                                onPressed: () =>
                                    Navigator.of(context).pop(false),
                                child: const Text('Continue later'),
                              ),
                              TextButton(
                                onPressed: () =>
                                    Navigator.of(context).pop(true),
                                child: const Text('Retry'),
                              ),
                            ],
                          );
                        },
                      );

                      if (retry == true) {
                        // re-run verification
                        if (!mounted) return;
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PaymentSuccessScreen(
                              title: 'Payment Submitted',
                              message:
                                  'Your payment has been submitted and is pending approval. Once approved, continue to upload documents.',
                              candidateId: candidateModel.id,
                              paymentStatus: 'pending',
                              isInternational: widget.isInternational,
                              onContinue: () async {},
                            ),
                          ),
                        );
                      }
                    }
                  } else {
                    // not verified yet: give the user an option to retry later
                    if (!mounted) return;
                    final retry = await showDialog<bool>(
                      context: context,
                      builder: (context) {
                        return AlertDialog(
                          title: const Text('Payment pending'),
                          content: const Text(
                              'Your payment is still pending verification by the admin. You can retry verification now or continue later.'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(false),
                              child: const Text('Continue later'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(true),
                              child: const Text('Retry'),
                            ),
                          ],
                        );
                      },
                    );

                    if (retry == true) {
                      // re-run verification by re-invoking the PaymentSuccessScreen flow
                      if (!mounted) return;
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PaymentSuccessScreen(
                            title: 'Payment Submitted',
                            message:
                                'Your payment has been submitted and is pending approval. Once approved, continue to upload documents.',
                            candidateId: candidateModel.id,
                            paymentStatus: 'pending',
                            isInternational: widget.isInternational,
                            onContinue: () async {},
                          ),
                        ),
                      );
                    }
                  }
                } catch (e) {
                  Navigator.of(context).pop();
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Payment verification failed: $e')),
                  );
                }
              },
            ),
          ),
        );
        return;
      }
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  Widget _buildTextField({
    required String field,
    required String label,
    String? hint,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    bool required = false,
    String? Function(String?)? validator,
    bool readOnly = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: _controllers[field],
        maxLines: maxLines,
        keyboardType: keyboardType,
        readOnly: readOnly,
        style: Theme.of(context).textTheme.bodyMedium,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          labelStyle: Theme.of(context).textTheme.labelMedium,
          floatingLabelBehavior: FloatingLabelBehavior.auto,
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
        validator: validator ??
            (required
                ? (value) {
                    if ((value ?? '').trim().isEmpty) {
                      return 'Please enter $label';
                    }
                    return null;
                  }
                : null),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.isInternational
        ? 'International Job Application'
        : 'Local Job Application';
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    return Theme(
      data: ApplyJobTheme.theme(context),
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: AppBar(
          title: Text(title),
          centerTitle: true,
          elevation: 0,
        ),
        body: SafeArea(
          child: Builder(
            builder: (innerContext) {
              final bottomInset = MediaQuery.of(innerContext).viewInsets.bottom;
              return Padding(
                padding: EdgeInsets.only(bottom: bottomInset + 16),
                child: Form(
                  key: _formKey,
                  child: ListView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 20,
                    ),
                    children: [
                      // Header Section
                      Container(
                        margin: const EdgeInsets.only(bottom: 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Application Details',
                              style: Theme.of(innerContext)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              widget.isInternational
                                  ? 'Complete the details below to continue with your international application.'
                                  : 'Complete the details below to continue with your local application.',
                              style: Theme.of(innerContext)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: isDark
                                        ? Colors.grey[300]
                                        : Colors.grey[600],
                                  ),
                            ),
                          ],
                        ),
                      ),

                      // Personal Information Section
                      _buildFormSection(
                        context: innerContext,
                        title: 'Personal Information',
                        icon: Icons.person_rounded,
                        children: [
                          _buildTextField(
                            field: 'fullName',
                            label: 'Full name',
                            hint: 'As shown on your passport or ID',
                            required: true,
                          ),
                          _buildTextField(
                            field: 'dateOfBirth',
                            label: 'Date of birth',
                          ),
                          _buildTextField(field: 'gender', label: 'Gender'),
                          _buildTextField(
                            field: 'maritalStatus',
                            label: 'Marital status',
                          ),
                          _buildTextField(
                            field: 'numberOfChildren',
                            label: 'Number of children',
                            keyboardType: TextInputType.number,
                          ),
                        ],
                      ),

                      // Contact Information Section
                      _buildFormSection(
                        context: innerContext,
                        title: 'Contact Information',
                        icon: Icons.phone_rounded,
                        children: [
                          _buildTextField(
                            field: 'email',
                            label: 'Email',
                            hint: 'Use a valid email address',
                            required: true,
                            validator: _emailValidator,
                            keyboardType: TextInputType.emailAddress,
                          ),
                          _buildTextField(
                            field: 'phone',
                            label: 'Phone number',
                            hint: 'Include country code if possible',
                            required: true,
                            keyboardType: TextInputType.phone,
                          ),
                        ],
                      ),

                      // Location Information Section
                      _buildFormSection(
                        context: innerContext,
                        title: 'Location',
                        icon: Icons.location_on_rounded,
                        children: [
                          _buildTextField(
                            field: 'country',
                            label: 'Current country',
                          ),
                          _buildTextField(
                            field: 'nationality',
                            label: 'Nationality',
                          ),
                          if (widget.isInternational)
                            _buildTextField(
                              field: 'destinationCountry',
                              label: 'Destination country',
                              hint: 'The country you want to work in',
                            ),
                        ],
                      ),

                      // Professional Information Section
                      _buildFormSection(
                        context: innerContext,
                        title: 'Professional Information',
                        icon: Icons.business,
                        children: [
                          _buildTextField(
                            field: 'jobPosition',
                            label: 'Job position',
                          ),
                          _buildTextField(
                            field: 'jobType',
                            label: 'Job type',
                          ),
                          _buildTextField(
                            field: 'experience',
                            label: 'Years of experience',
                            keyboardType: TextInputType.number,
                          ),
                          _buildTextField(
                            field: 'expectedSalary',
                            label: 'Expected salary',
                            hint: 'Enter a numeric amount',
                            keyboardType: TextInputType.number,
                          ),
                          _buildTextField(
                            field: 'education',
                            label: 'Education',
                          ),
                          _buildTextField(
                            field: 'skills',
                            label: 'Skills (comma separated)',
                            hint:
                                'e.g. Cooking, Cleaning, Ironing, Taking care of babies',
                            maxLines: 2,
                          ),
                        ],
                      ),

                      // Additional Information Section
                      _buildFormSection(
                        context: innerContext,
                        title: 'Additional Information',
                        icon: Icons.info_rounded,
                        children: [
                          _buildTextField(
                            field: 'languages',
                            label: 'Languages (comma separated)',
                            hint: 'e.g. English, Arabic',
                            maxLines: 2,
                          ),
                          _buildTextField(
                            field: 'religion',
                            label: 'Religion',
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _submitting ? null : _submit,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: _submitting
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white),
                                  ),
                                )
                              : const Text(
                                  'Proceed to Payment',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildFormSection({
    required BuildContext context,
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: BrandColors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: BrandColors.green,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: isDark
                        ? const Color(0xFFEAF8EE)
                        : const Color(0xFF163128),
                  ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Section Fields
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: BrandColors.green.withOpacity(0.04),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: BrandColors.green.withOpacity(0.1),
              width: 1,
            ),
          ),
          child: Column(
            children: children,
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
