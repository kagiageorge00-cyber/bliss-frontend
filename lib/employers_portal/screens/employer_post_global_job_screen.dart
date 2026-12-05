import 'package:flutter/material.dart';
import '../../branding/bliss_brand.dart';
import '../services/api_client.dart';

class EmployerPostGlobalJobScreen extends StatefulWidget {
  const EmployerPostGlobalJobScreen({super.key});

  @override
  State<EmployerPostGlobalJobScreen> createState() =>
      _EmployerPostGlobalJobScreenState();
}

class _EmployerPostGlobalJobScreenState
    extends State<EmployerPostGlobalJobScreen> {
  final _titleController = TextEditingController();
  final _jobTitleController = TextEditingController();
  final _positionController = TextEditingController();
  final _jobCategoryController = TextEditingController();
  final _industryController = TextEditingController();
  final _locationController = TextEditingController();
  final _cityController = TextEditingController();
  final _countryController = TextEditingController();
  final _workLocationController = TextEditingController();
  final _employmentTypeController = TextEditingController();
  final _numberOfVacanciesController = TextEditingController();
  final _salaryController = TextEditingController();
  final _salaryTypeController = TextEditingController();
  final _currencyController = TextEditingController();
  final _otherBenefitsController = TextEditingController();
  final _applicationDeadlineController = TextEditingController();
  final _expectedStartDateController = TextEditingController();
  final _durationController = TextEditingController();
  final _contractTypeController = TextEditingController();
  final _requirementsController = TextEditingController();
  final _qualificationsController = TextEditingController();
  final _requiredSkillsController = TextEditingController();
  final _yearsOfExperienceController = TextEditingController();
  final _languagesRequiredController = TextEditingController();
  final _preferredNationalitiesController = TextEditingController();
  final _preferredGenderController = TextEditingController();
  final _ageMinController = TextEditingController();
  final _ageMaxController = TextEditingController();
  final _jobSummaryController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _keyResponsibilitiesController = TextEditingController();
  final _dailyDutiesController = TextEditingController();
  bool _benefitAccommodation = false;
  bool _benefitTransport = false;
  bool _benefitMedicalInsurance = false;
  bool _benefitMeals = false;
  bool _requirementPassport = false;
  bool _requirementMedical = false;
  bool _requirementDrivingLicense = false;
  bool _requirementPoliceClearance = false;
  bool _requirementAvailableImmediately = false;
  bool _posting = false;
  bool _isInternational = true;
  bool _submittedForReview = false;
  final ApiClient _apiClient = ApiClient();

  @override
  void dispose() {
    _titleController.dispose();
    _jobTitleController.dispose();
    _positionController.dispose();
    _jobCategoryController.dispose();
    _industryController.dispose();
    _locationController.dispose();
    _cityController.dispose();
    _countryController.dispose();
    _workLocationController.dispose();
    _employmentTypeController.dispose();
    _numberOfVacanciesController.dispose();
    _salaryController.dispose();
    _salaryTypeController.dispose();
    _currencyController.dispose();
    _otherBenefitsController.dispose();
    _applicationDeadlineController.dispose();
    _expectedStartDateController.dispose();
    _durationController.dispose();
    _contractTypeController.dispose();
    _requirementsController.dispose();
    _qualificationsController.dispose();
    _requiredSkillsController.dispose();
    _yearsOfExperienceController.dispose();
    _languagesRequiredController.dispose();
    _preferredNationalitiesController.dispose();
    _preferredGenderController.dispose();
    _ageMinController.dispose();
    _ageMaxController.dispose();
    _jobSummaryController.dispose();
    _descriptionController.dispose();
    _keyResponsibilitiesController.dispose();
    _dailyDutiesController.dispose();
    super.dispose();
  }

  List<String> _commaSeparatedValues(String value) => value
      .split(',')
      .map((item) => item.trim())
      .where((item) => item.isNotEmpty)
      .toList();

  Future<void> _postJob() async {
    // Comprehensive validation
    if (_titleController.text.trim().isEmpty) {
      _showErrorSnackBar('Job title is required');
      return;
    }
    if (_jobTitleController.text.trim().isEmpty) {
      _showErrorSnackBar('Official job title is required');
      return;
    }
    if (_positionController.text.trim().isEmpty) {
      _showErrorSnackBar('Job position is required');
      return;
    }
    if (_locationController.text.trim().isEmpty) {
      _showErrorSnackBar('Location is required');
      return;
    }
    if (_countryController.text.trim().isEmpty) {
      _showErrorSnackBar('Country is required');
      return;
    }
    if (_salaryController.text.trim().isEmpty) {
      _showErrorSnackBar('Salary is required');
      return;
    }
    final salary = num.tryParse(_salaryController.text.trim());
    if (salary == null || !salary.isFinite) {
      _showErrorSnackBar('Enter salary as a number');
      return;
    }
    if (salary < 0) {
      _showErrorSnackBar('Salary must be a positive number');
      return;
    }
    if (_employmentTypeController.text.trim().isEmpty) {
      _showErrorSnackBar('Employment type is required');
      return;
    }
    if (_descriptionController.text.trim().isEmpty) {
      _showErrorSnackBar('Job description is required');
      return;
    }
    final minAge = int.tryParse(_ageMinController.text.trim());
    final maxAge = int.tryParse(_ageMaxController.text.trim());
    for (final field in [
      (_numberOfVacanciesController, 'Number of vacancies'),
      (_yearsOfExperienceController, 'Years of experience'),
      (_ageMinController, 'Minimum age'),
      (_ageMaxController, 'Maximum age'),
    ]) {
      if (field.$1.text.trim().isNotEmpty &&
          int.tryParse(field.$1.text.trim()) == null) {
        _showErrorSnackBar('${field.$2} must be a whole number');
        return;
      }
    }
    for (final field in [
      (_applicationDeadlineController, 'Application deadline'),
      (_expectedStartDateController, 'Expected start date'),
    ]) {
      final date = field.$1.text.trim();
      if (date.isNotEmpty && DateTime.tryParse(date) == null) {
        _showErrorSnackBar('${field.$2} must be a valid date (YYYY-MM-DD)');
        return;
      }
    }
    if (minAge != null && maxAge != null && minAge > maxAge) {
      _showErrorSnackBar('Minimum age cannot exceed maximum age');
      return;
    }
    final vacancies = int.tryParse(_numberOfVacanciesController.text.trim());
    if (vacancies != null && vacancies < 1) {
      _showErrorSnackBar('Number of vacancies must be at least 1');
      return;
    }

    setState(() => _posting = true);
    try {
      final response = await _apiClient.submitJobForReview({
        'title': _titleController.text.trim(),
        'jobTitle': _jobTitleController.text.trim(),
        'position': _positionController.text.trim(),
        'jobCategory': _jobCategoryController.text.trim(),
        'industry': _industryController.text.trim(),
        'location': _locationController.text.trim(),
        'city': _cityController.text.trim(),
        'country': _countryController.text.trim(),
        'workLocation': _workLocationController.text.trim(),
        'salary': salary,
        'employmentType': _employmentTypeController.text.trim(),
        'numberOfVacancies':
            int.tryParse(_numberOfVacanciesController.text.trim()),
        'salaryType': _salaryTypeController.text.trim(),
        'currency': _currencyController.text.trim(),
        'otherBenefits': _commaSeparatedValues(_otherBenefitsController.text),
        'applicationDeadline': _applicationDeadlineController.text.trim(),
        'expectedStartDate': _expectedStartDateController.text.trim(),
        'duration': _durationController.text.trim(),
        'contractType': _contractTypeController.text.trim(),
        'requirements': _requirementsController.text.trim(),
        'qualifications': _qualificationsController.text.trim(),
        'requiredSkills': _commaSeparatedValues(_requiredSkillsController.text),
        'yearsOfExperience':
            int.tryParse(_yearsOfExperienceController.text.trim()),
        'languagesRequired':
            _commaSeparatedValues(_languagesRequiredController.text),
        'preferredNationalities':
            _commaSeparatedValues(_preferredNationalitiesController.text),
        'preferredGender': _preferredGenderController.text.trim(),
        'ageRange': {
          if (minAge != null) 'min': minAge,
          if (maxAge != null) 'max': maxAge,
        },
        'jobSummary': _jobSummaryController.text.trim(),
        'description': _descriptionController.text.trim(),
        'keyResponsibilities':
            _commaSeparatedValues(_keyResponsibilitiesController.text),
        'dailyDuties': _commaSeparatedValues(_dailyDutiesController.text),
        'images': <String>[],
        'benefits': {
          'accommodation': _benefitAccommodation,
          'transport': _benefitTransport,
          'medicalInsurance': _benefitMedicalInsurance,
          'meals': _benefitMeals,
          'airTicket': false,
          'visaSponsorship': false,
        },
        'requirementsFlags': {
          'passportRequired': _requirementPassport,
          'medicalRequired': _requirementMedical,
          'drivingLicenceRequired': _requirementDrivingLicense,
          'policeClearanceRequired': _requirementPoliceClearance,
          'availableImmediately': _requirementAvailableImmediately,
        },
        'jobType': _isInternational ? 'International' : 'Local',
      });

      if (response['success'] != true) {
        throw Exception(response['error'] ?? 'Unable to submit job for review');
      }

      if (!mounted) return;
      setState(() {
        _submittedForReview = true;
      });

      _showSuccessSnackBar(
        'Job submitted to staff for review. It will be published after approval.',
      );

      // Scroll to success message
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                  'Awaiting staff approval before marketplace publication'),
              backgroundColor: BlissBrand.successColor,
              duration: Duration(seconds: 3),
            ),
          );
        }
      });
    } catch (error) {
      if (!mounted) return;
      _showErrorSnackBar('Failed to post job: $error');
    } finally {
      if (mounted) setState(() => _posting = false);
    }
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: BlissBrand.whiteColor),
            const SizedBox(width: BlissBrand.spacingMD),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: BlissBrand.whiteColor,
                  fontWeight: BlissBrand.fontWeightSemiBold,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: BlissBrand.successColor,
        duration: const Duration(seconds: 4),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(BlissBrand.spacingLG),
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: BlissBrand.whiteColor),
            const SizedBox(width: BlissBrand.spacingMD),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: BlissBrand.whiteColor,
                  fontWeight: BlissBrand.fontWeightSemiBold,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: BlissBrand.errorColor,
        duration: const Duration(seconds: 4),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(BlissBrand.spacingLG),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 900;

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 2,
        shadowColor: Colors.black.withOpacity(0.1),
        title: Text(
          'Submit Job for Review',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: BlissBrand.fontWeightBold,
              ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(
            isMobile ? BlissBrand.spacingLG : BlissBrand.spacingXL,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Section
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: BlissBrand.premiumGradient,
                  borderRadius: BorderRadius.circular(BlissBrand.radiusXL),
                  border: Border.all(
                    color: BlissBrand.primaryGreen.withOpacity(0.2),
                    width: 1.5,
                  ),
                  boxShadow: [BlissBrand.premiumShadow],
                ),
                padding: const EdgeInsets.all(BlissBrand.spacingXL),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(BlissBrand.spacingMD),
                          decoration: BoxDecoration(
                            color: BlissBrand.whiteColor.withOpacity(0.15),
                            borderRadius:
                                BorderRadius.circular(BlissBrand.radiusMD),
                          ),
                          child: const Icon(
                            Icons.public,
                            color: BlissBrand.whiteColor,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: BlissBrand.spacingLG),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Submit for Staff Review',
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(
                                      fontWeight: BlissBrand.fontWeightBold,
                                      color: BlissBrand.whiteColor,
                                      letterSpacing: -0.3,
                                    ),
                              ),
                              const SizedBox(height: BlissBrand.spacingSM),
                              Text(
                                'Send your job details to the Bliss Connect staff team for review. Approved jobs are then published to the global marketplace.',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      color: BlissBrand.whiteColor
                                          .withOpacity(0.88),
                                      height: 1.5,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: BlissBrand.spacingXXL),

              // Job Type Selection
              Text(
                'Job Type',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: BlissBrand.fontWeightBold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
              ),
              const SizedBox(height: BlissBrand.spacingMD),
              Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(BlissBrand.radiusMD),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outline,
                    width: 1.5,
                  ),
                  boxShadow: [BlissBrand.subtleShadow],
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: BlissBrand.spacingMD,
                  vertical: BlissBrand.spacingSM,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            _isInternational = true;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: BlissBrand.spacingMD,
                          ),
                          decoration: BoxDecoration(
                            color: _isInternational
                                ? BlissBrand.primaryGreen.withOpacity(0.1)
                                : Colors.transparent,
                            borderRadius:
                                BorderRadius.circular(BlissBrand.radiusSM),
                            border: Border.all(
                              color: _isInternational
                                  ? BlissBrand.primaryGreen
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Text(
                            'International',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: _isInternational
                                  ? BlissBrand.primaryGreen
                                  : BlissBrand.mediumGray,
                              fontWeight: _isInternational
                                  ? BlissBrand.fontWeightSemiBold
                                  : BlissBrand.fontWeightRegular,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: BlissBrand.spacingSM),
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            _isInternational = false;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: BlissBrand.spacingMD,
                          ),
                          decoration: BoxDecoration(
                            color: !_isInternational
                                ? BlissBrand.secondaryBlue.withOpacity(0.1)
                                : Colors.transparent,
                            borderRadius:
                                BorderRadius.circular(BlissBrand.radiusSM),
                            border: Border.all(
                              color: !_isInternational
                                  ? BlissBrand.secondaryBlue
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Text(
                            'Local',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: !_isInternational
                                  ? BlissBrand.secondaryBlue
                                  : BlissBrand.mediumGray,
                              fontWeight: !_isInternational
                                  ? BlissBrand.fontWeightSemiBold
                                  : BlissBrand.fontWeightRegular,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: BlissBrand.spacingXXL),

              // Form Section
              Text(
                'Job Details for Review',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: BlissBrand.fontWeightBold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
              ),
              const SizedBox(height: BlissBrand.spacingLG),

              _buildPremiumTextField(
                controller: _titleController,
                label: 'Job Title',
                hint: 'e.g., Senior Software Engineer',
                required: true,
              ),
              _buildPremiumTextField(
                controller: _jobTitleController,
                label: 'Official Job Title',
                hint: 'e.g., Registered Nurse',
                required: true,
              ),
              _buildPremiumTextField(
                controller: _positionController,
                label: 'Job Position',
                hint: 'e.g., Engineer, Manager, Specialist',
                required: true,
              ),
              _buildPremiumTextField(
                controller: _jobCategoryController,
                label: 'Job Category',
                hint: 'e.g., Healthcare, Engineering',
              ),
              _buildPremiumTextField(
                controller: _industryController,
                label: 'Industry',
                hint: 'e.g., Technology, Hospitality',
              ),
              _buildPremiumTextField(
                controller: _locationController,
                label: 'Location / Region',
                hint: 'e.g., Dubai, London, Singapore',
                required: true,
              ),
              _buildPremiumTextField(
                controller: _cityController,
                label: 'City',
                hint: 'e.g., Dubai',
              ),
              _buildPremiumTextField(
                controller: _countryController,
                label: 'Country',
                hint: 'e.g., United Arab Emirates, UK',
                required: true,
              ),
              _buildPremiumTextField(
                controller: _workLocationController,
                label: 'Work Location',
                hint: 'e.g., On-site, Remote, Hybrid',
              ),
              _buildPremiumTextField(
                controller: _salaryController,
                label: 'Salary (numeric)',
                hint: 'e.g., 50000',
                required: true,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
              _buildPremiumTextField(
                controller: _employmentTypeController,
                label: 'Employment Type',
                hint: 'e.g., Full Time, Part Time, Contract',
                required: true,
              ),
              _buildPremiumTextField(
                controller: _numberOfVacanciesController,
                label: 'Number of Vacancies',
                hint: 'e.g., 1',
                keyboardType: TextInputType.number,
              ),
              _buildPremiumTextField(
                controller: _salaryTypeController,
                label: 'Salary Type',
                hint: 'e.g., Monthly, Annual',
              ),
              _buildPremiumTextField(
                controller: _currencyController,
                label: 'Currency',
                hint: 'e.g., USD, AED',
              ),
              _buildPremiumTextField(
                controller: _otherBenefitsController,
                label: 'Other Benefits',
                hint: 'Separate multiple benefits with commas',
                maxLines: 2,
              ),
              _buildPremiumTextField(
                controller: _applicationDeadlineController,
                label: 'Application Deadline',
                hint: 'YYYY-MM-DD',
              ),
              _buildPremiumTextField(
                controller: _expectedStartDateController,
                label: 'Expected Start Date',
                hint: 'YYYY-MM-DD',
              ),
              _buildPremiumTextField(
                controller: _durationController,
                label: 'Contract Duration',
                hint: 'e.g., 2 years, 3 months, Permanent',
              ),
              _buildPremiumTextField(
                controller: _contractTypeController,
                label: 'Contract Type',
                hint: 'e.g., Full-time, Part-time, Contract',
              ),
              _buildPremiumTextField(
                controller: _jobSummaryController,
                label: 'Job Summary',
                maxLines: 2,
              ),
              _buildPremiumTextField(
                controller: _keyResponsibilitiesController,
                label: 'Key Responsibilities',
                hint: 'Separate items with commas',
                maxLines: 3,
              ),
              _buildPremiumTextField(
                controller: _dailyDutiesController,
                label: 'Daily Duties',
                hint: 'Separate items with commas',
                maxLines: 3,
              ),
              _buildPremiumTextField(
                controller: _requirementsController,
                label: 'Job Requirements',
                hint: 'List key qualifications and experience needed',
                maxLines: 4,
              ),
              _buildPremiumTextField(
                controller: _qualificationsController,
                label: 'Qualifications',
                maxLines: 2,
              ),
              _buildPremiumTextField(
                controller: _requiredSkillsController,
                label: 'Required Skills',
                hint: 'Separate skills with commas',
                maxLines: 2,
              ),
              _buildPremiumTextField(
                controller: _yearsOfExperienceController,
                label: 'Years of Experience',
                hint: 'Enter a number',
                keyboardType: TextInputType.number,
              ),
              _buildPremiumTextField(
                controller: _languagesRequiredController,
                label: 'Languages Required',
                hint: 'Separate languages with commas',
                maxLines: 2,
              ),
              _buildPremiumTextField(
                controller: _preferredNationalitiesController,
                label: 'Preferred Nationalities',
                hint: 'Separate nationalities with commas',
                maxLines: 2,
              ),
              _buildPremiumTextField(
                controller: _preferredGenderController,
                label: 'Preferred Gender',
                hint: 'e.g., Any',
              ),
              Row(
                children: [
                  Expanded(
                    child: _buildPremiumTextField(
                      controller: _ageMinController,
                      label: 'Minimum Age',
                      hint: 'Optional',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: BlissBrand.spacingMD),
                  Expanded(
                    child: _buildPremiumTextField(
                      controller: _ageMaxController,
                      label: 'Maximum Age',
                      hint: 'Optional',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: BlissBrand.spacingLG),
              Text(
                'Benefits',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: BlissBrand.fontWeightBold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Accommodation'),
                value: _benefitAccommodation,
                onChanged: (value) =>
                    setState(() => _benefitAccommodation = value ?? false),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Transport'),
                value: _benefitTransport,
                onChanged: (value) =>
                    setState(() => _benefitTransport = value ?? false),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Medical Insurance'),
                value: _benefitMedicalInsurance,
                onChanged: (value) =>
                    setState(() => _benefitMedicalInsurance = value ?? false),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Meals'),
                value: _benefitMeals,
                onChanged: (value) =>
                    setState(() => _benefitMeals = value ?? false),
              ),
              Text(
                'Job Requirements',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: BlissBrand.fontWeightBold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Passport Required'),
                value: _requirementPassport,
                onChanged: (value) =>
                    setState(() => _requirementPassport = value ?? false),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Medical Required'),
                value: _requirementMedical,
                onChanged: (value) =>
                    setState(() => _requirementMedical = value ?? false),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Driving License Required'),
                value: _requirementDrivingLicense,
                onChanged: (value) =>
                    setState(() => _requirementDrivingLicense = value ?? false),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Police Clearance Required'),
                value: _requirementPoliceClearance,
                onChanged: (value) => setState(
                    () => _requirementPoliceClearance = value ?? false),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Available Immediately'),
                value: _requirementAvailableImmediately,
                onChanged: (value) => setState(
                    () => _requirementAvailableImmediately = value ?? false),
              ),
              const SizedBox(height: BlissBrand.spacingXL),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(BlissBrand.spacingMD),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(BlissBrand.radiusMD),
                ),
                child: Text(
                  'Bliss staff will create and add the job banner during review.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ),
              const SizedBox(height: BlissBrand.spacingXL),

              // Description Section
              Text(
                'Complete Description',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: BlissBrand.fontWeightBold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
              ),
              const SizedBox(height: BlissBrand.spacingLG),
              _buildPremiumTextField(
                controller: _descriptionController,
                label: 'Job Description',
                hint:
                    'Provide a detailed description of the job position, responsibilities, and benefits',
                maxLines: 5,
                required: true,
              ),
              const SizedBox(height: BlissBrand.spacingXXL),

              // Post Button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: _posting ? null : _postJob,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: BlissBrand.primaryGreen,
                    foregroundColor: BlissBrand.whiteColor,
                    elevation: 4,
                    shadowColor: BlissBrand.primaryGreen.withOpacity(0.4),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(BlissBrand.radiusLG),
                    ),
                    disabledBackgroundColor: BlissBrand.lightGray,
                  ),
                  icon: Icon(
                    _posting ? Icons.hourglass_empty : Icons.public_outlined,
                    size: 22,
                  ),
                  label: Text(
                    _posting
                        ? 'Submitting for Review...'
                        : 'Submit to Staff for Review',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: BlissBrand.fontWeightBold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),

              // Submission Message
              if (_submittedForReview) ...[
                const SizedBox(height: BlissBrand.spacingXXL),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        BlissBrand.successColor.withOpacity(0.08),
                        BlissBrand.successColor.withOpacity(0.04),
                      ],
                    ),
                    border: Border.all(
                      color: BlissBrand.successColor.withOpacity(0.3),
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(BlissBrand.radiusXL),
                    boxShadow: [
                      BoxShadow(
                        color: BlissBrand.successColor.withOpacity(0.1),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(BlissBrand.spacingXL),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(BlissBrand.spacingSM),
                            decoration: BoxDecoration(
                              color: BlissBrand.successColor.withOpacity(0.15),
                              borderRadius:
                                  BorderRadius.circular(BlissBrand.radiusMD),
                            ),
                            child: const Icon(
                              Icons.check_circle,
                              color: BlissBrand.successColor,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: BlissBrand.spacingLG),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Awaiting Staff Approval',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        fontWeight: BlissBrand.fontWeightBold,
                                        color: BlissBrand.successColor,
                                      ),
                                ),
                                const SizedBox(height: BlissBrand.spacingSM),
                                Text(
                                  'The staff team will review the details. Once approved, the job will be published to candidates in the global marketplace.',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: BlissBrand.mediumGray,
                                        height: 1.5,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: BlissBrand.spacingXL),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: BlissBrand.spacingXXL),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPremiumTextField({
    required TextEditingController controller,
    required String label,
    String hint = '',
    int maxLines = 1,
    bool required = false,
    TextInputType? keyboardType,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final outline = OutlineInputBorder(
      borderRadius: BorderRadius.circular(BlissBrand.radiusMD),
      borderSide: BorderSide(color: colors.outline, width: 1.5),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: BlissBrand.spacingLG),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                label,
                style: TextStyle(
                  color: colors.onSurface,
                  fontWeight: BlissBrand.fontWeightSemiBold,
                  fontSize: 14,
                  letterSpacing: 0.3,
                ),
              ),
              if (required)
                const Text(
                  ' *',
                  style: TextStyle(
                    color: BlissBrand.errorColor,
                    fontWeight: BlissBrand.fontWeightBold,
                  ),
                ),
            ],
          ),
          const SizedBox(height: BlissBrand.spacingSM),
          TextField(
            controller: controller,
            maxLines: maxLines,
            keyboardType: keyboardType,
            style: TextStyle(color: colors.onSurface, fontSize: 15),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: colors.onSurfaceVariant),
              border: outline,
              enabledBorder: outline,
              focusedBorder: outline.copyWith(
                borderSide: BorderSide(color: colors.primary, width: 2),
              ),
              filled: true,
              fillColor: theme.inputDecorationTheme.fillColor ??
                  colors.surfaceContainerHighest,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: BlissBrand.spacingMD,
                vertical: BlissBrand.spacingMD,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
