import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
import 'package:bliss_mobile/constants/marketplace_currency_options.dart';
import 'package:bliss_mobile/staff_portal/services/staff_api_service.dart';
import 'package:url_launcher/url_launcher.dart';

class StaffMarketplaceScreen extends StatefulWidget {
  const StaffMarketplaceScreen({super.key});

  @override
  State<StaffMarketplaceScreen> createState() => _StaffMarketplaceScreenState();
}

class _CandidateVideoPreview extends StatefulWidget {
  const _CandidateVideoPreview({
    super.key,
    required this.url,
    this.bytes,
    this.filename,
  });

  final String url;
  final Uint8List? bytes;
  final String? filename;

  @override
  State<_CandidateVideoPreview> createState() => _CandidateVideoPreviewState();
}

class _CandidateVideoPreviewState extends State<_CandidateVideoPreview> {
  VideoPlayerController? _controller;
  Future<void>? _initializeFuture;

  @override
  void initState() {
    super.initState();
    _loadVideo();
  }

  @override
  void didUpdateWidget(covariant _CandidateVideoPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) _loadVideo();
  }

  void _loadVideo() {
    final previousController = _controller;
    final videoUri = widget.bytes != null
        ? Uri.dataFromBytes(
            widget.bytes!,
            mimeType: _videoMimeType(widget.filename),
          )
        : Uri.parse(widget.url);
    _controller = VideoPlayerController.networkUrl(videoUri);
    _initializeFuture = _controller!.initialize();
    previousController?.dispose();
    if (mounted) setState(() {});
  }

  String _videoMimeType(String? filename) {
    final extension = filename?.split('.').last.toLowerCase();
    switch (extension) {
      case 'webm':
        return 'video/webm';
      case 'ogg':
      case 'ogv':
        return 'video/ogg';
      case 'm4v':
        return 'video/x-m4v';
      case 'mov':
        return 'video/quicktime';
      default:
        return 'video/mp4';
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final initializeFuture = _initializeFuture;
    if (controller == null || initializeFuture == null) {
      return const Text('No introduction video');
    }

    return FutureBuilder<void>(
      future: initializeFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Video preview unavailable'),
              if (widget.url.isNotEmpty)
                TextButton.icon(
                  onPressed: () => launchUrl(
                    Uri.parse(widget.url),
                    mode: LaunchMode.externalApplication,
                  ),
                  icon: const Icon(Icons.open_in_new),
                  label: const Text('Open video'),
                ),
            ],
          );
        }
        if (snapshot.connectionState != ConnectionState.done) {
          return const SizedBox(
            width: 220,
            height: 124,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        return SizedBox(
          width: 220,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: controller.value.aspectRatio,
                child: VideoPlayer(controller),
              ),
              VideoProgressIndicator(controller, allowScrubbing: true),
              IconButton(
                tooltip:
                    controller.value.isPlaying ? 'Pause video' : 'Play video',
                icon: Icon(controller.value.isPlaying
                    ? Icons.pause
                    : Icons.play_arrow),
                onPressed: () {
                  setState(() {
                    controller.value.isPlaying
                        ? controller.pause()
                        : controller.play();
                  });
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StaffMarketplaceScreenState extends State<StaffMarketplaceScreen> {
  // Basic Job Information
  final _titleController = TextEditingController();
  final _jobTitleController = TextEditingController();
  final _jobCategoryController = TextEditingController();
  final _industryController = TextEditingController();
  final _positionController = TextEditingController();

  // Location Information
  final _locationController = TextEditingController();
  final _cityController = TextEditingController();
  final _countryController = TextEditingController();
  final _workLocationController = TextEditingController();

  // Employment Details
  final _employmentTypeController = TextEditingController();
  final _contractTypeController = TextEditingController();
  final _durationController = TextEditingController();
  final _numberOfVacanciesController = TextEditingController();

  // Compensation
  final _salaryController = TextEditingController();
  final _salaryTypeController = TextEditingController();
  String _selectedCurrency = 'USD';
  final _otherBenefitsController = TextEditingController();

  // Dates
  final _applicationDeadlineController = TextEditingController();
  final _expectedStartDateController = TextEditingController();

  // Job Description
  final _jobSummaryController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _keyResponsibilitiesController = TextEditingController();
  final _dailyDutiesController = TextEditingController();

  // Requirements & Qualifications
  final _requirementsController = TextEditingController();
  final _qualificationsController = TextEditingController();
  final _requiredSkillsController = TextEditingController();
  final _yearsOfExperienceController = TextEditingController();
  final _languagesRequiredController = TextEditingController();
  final _preferredNationalitiesController = TextEditingController();
  final _preferredGenderController = TextEditingController();

  // Age Range
  final _ageMinController = TextEditingController();
  final _ageMaxController = TextEditingController();

  // One banner image is used as both the job cover and gallery image.
  Uint8List? _bannerBytes;
  String? _bannerName;

  // Additional Info
  final _shareController = TextEditingController();

  Future<void> _pickBanner() async {
    final picker = ImagePicker();
    final XFile? picked =
        await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked == null) return;

    final bytes = await picked.readAsBytes();
    setState(() {
      _bannerBytes = bytes;
      _bannerName = picked.name;
    });
  }

  final _searchController = TextEditingController();
  final _searchJobController = TextEditingController();

  // Edit Job Controllers
  final _editJobTitleController = TextEditingController();
  final _editJobJobTitleController = TextEditingController();
  final _editJobCategoryController = TextEditingController();
  final _editJobIndustryController = TextEditingController();
  final _editJobPositionController = TextEditingController();

  final _editJobLocationController = TextEditingController();
  final _editJobCityController = TextEditingController();
  final _editJobCountryController = TextEditingController();
  final _editJobWorkLocationController = TextEditingController();

  final _editJobEmploymentTypeController = TextEditingController();
  final _editJobContractTypeController = TextEditingController();
  final _editJobDurationController = TextEditingController();
  final _editJobNumberOfVacanciesController = TextEditingController();

  final _editJobSalaryController = TextEditingController();
  final _editJobSalaryTypeController = TextEditingController();
  final _editJobCurrencyController = TextEditingController();
  final _editJobOtherBenefitsController = TextEditingController();

  final _editJobApplicationDeadlineController = TextEditingController();
  final _editJobExpectedStartDateController = TextEditingController();

  final _editJobSummaryController = TextEditingController();
  final _editJobDescriptionController = TextEditingController();
  final _editJobKeyResponsibilitiesController = TextEditingController();
  final _editJobDailyDutiesController = TextEditingController();

  final _editJobRequirementsController = TextEditingController();
  final _editJobQualificationsController = TextEditingController();
  final _editJobRequiredSkillsController = TextEditingController();
  final _editJobYearsOfExperienceController = TextEditingController();
  final _editJobLanguagesRequiredController = TextEditingController();
  final _editJobPreferredNationalitiesController = TextEditingController();
  final _editJobPreferredGenderController = TextEditingController();

  final _editJobAgeMinController = TextEditingController();
  final _editJobAgeMaxController = TextEditingController();

  final _editDestinationCountryController = TextEditingController();
  final _editExpectedSalaryController = TextEditingController();
  final _editAvailabilityStatusController = TextEditingController();
  final _editVerificationBadgeController = TextEditingController();
  final _editIntroductionVideoUrlController = TextEditingController();
  // Additional candidate fields
  final _editFullNameController = TextEditingController();
  final _editEmailController = TextEditingController();
  final _editPhoneController = TextEditingController();
  final _editCountryController = TextEditingController();
  final _editNationalityController = TextEditingController();
  final _editReligionController = TextEditingController();
  final List<String> _educationLevels = const [
    'No Formal Education',
    'Primary',
    'Lower Secondary',
    'High School',
    'Certificate',
    'Vocational / Trade Training',
    'Diploma',
    'Associate Degree',
    'University',
    "Bachelor's Degree",
    'Postgraduate Diploma',
    "Master's Degree",
    'Doctorate / PhD',
    'Professional Certification',
  ];
  final Set<String> _editEducationLevels = <String>{};
  final _editSkillsController = TextEditingController();
  final _editLanguagesController = TextEditingController();
  final _editYearsExperienceController = TextEditingController();
  final _editExperienceController = TextEditingController();
  final _editJobTypeController = TextEditingController();
  final _editGenderController = TextEditingController();
  final _editDobController = TextEditingController();
  final _editMaritalStatusController = TextEditingController();
  final _editChildrenController = TextEditingController();
  final _editPhotoUrlController = TextEditingController();
  final _editPassportPhotoUrlController = TextEditingController();
  final _editGoodConductUrlController = TextEditingController();
  final _editMedicalUrlController = TextEditingController();
  final _editCvUrlController = TextEditingController();
  final _editOtherDocumentUrlController = TextEditingController();
  final _editNationalIdFrontUrlController = TextEditingController();
  final _editNationalIdBackUrlController = TextEditingController();
  final _editCertificatesController = TextEditingController();
  final Map<String, Uint8List> _candidateUploadBytes = {};
  final Map<String, String> _candidateUploadNames = {};

  bool _posting = false;
  bool _searchingCandidates = false;
  bool _searchingJobs = false;
  bool _savingCandidate = false;
  bool _savingJob = false;
  bool _approvingJob = false;
  bool _deletingJob = false;
  String? _searchError;
  String? _jobSearchError;
  List<Map<String, dynamic>> _searchResults = [];
  List<Map<String, dynamic>> _jobSearchResults = [];
  Map<String, dynamic>? _editingCandidate;
  Map<String, dynamic>? _editingJob;
  String _editStatus = '';
  String _editJobStatus = '';
  bool _editIsVerified = false;
  bool _editPassportReady = false;
  bool _editMedicalVerified = false;
  bool _editReadyToRelocate = false;
  bool _editJobBenefitAccommodation = false;
  bool _editJobBenefitTransport = false;
  bool _editJobBenefitMedicalInsurance = false;
  bool _editJobBenefitMeals = false;
  bool _editJobBenefitAirTicket = false;
  bool _editJobBenefitVisaSponsorship = false;
  bool _editJobRequirementPassport = false;
  bool _editJobRequirementMedical = false;
  bool _editJobRequirementDrivingLicense = false;
  bool _editJobRequirementPoliceClearance = false;
  bool _editJobRequirementAvailableImmediately = false;
  bool _editJobFeatured = false;

  static String _normalizeWorkLocation(String value) {
    final normalized = value.trim().toLowerCase();
    if (normalized == 'remote') return 'Remote';
    if (normalized == 'hybrid') return 'Hybrid';
    if (normalized == 'on-site' ||
        normalized == 'onsite' ||
        normalized == 'on site') {
      return 'On-site';
    }
    return value.trim();
  }

  static String _normalizePreferredGender(String value) {
    final normalized = value.trim().toLowerCase();
    if (normalized == 'male' || normalized == 'm') return 'Male';
    if (normalized == 'female' || normalized == 'f') return 'Female';
    return value.trim();
  }

  static String _normalizeEmploymentType(String value) {
    final normalized = value.trim().toLowerCase();
    if (normalized == 'full time' ||
        normalized == 'full-time' ||
        normalized == 'fulltime') {
      return 'Full Time';
    }
    if (normalized == 'part time' ||
        normalized == 'part-time' ||
        normalized == 'parttime') {
      return 'Part Time';
    }
    if (normalized == 'contract') return 'Contract';
    if (normalized == 'temporary') return 'Temporary';
    if (normalized == 'internship') return 'Internship';
    return value.trim();
  }

  static String _normalizeSalaryType(String value) {
    return value.trim();
  }

  static String _candidateField(
    Map<String, dynamic> candidate,
    Map<String, dynamic> documents,
    List<String> keys,
  ) {
    for (final key in keys) {
      final value = candidate[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString();
      }
    }
    for (final key in keys) {
      final value = documents[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString();
      }
    }
    return '';
  }

  Map<String, dynamic>? _lastPostedJob;

  @override
  void dispose() {
    // Basic job information
    _titleController.dispose();
    _jobTitleController.dispose();
    _jobCategoryController.dispose();
    _industryController.dispose();
    _positionController.dispose();

    // Location
    _locationController.dispose();
    _cityController.dispose();
    _countryController.dispose();
    _workLocationController.dispose();

    // Employment details
    _employmentTypeController.dispose();
    _contractTypeController.dispose();
    _durationController.dispose();
    _numberOfVacanciesController.dispose();

    // Compensation
    _salaryController.dispose();
    _salaryTypeController.dispose();
    _otherBenefitsController.dispose();

    // Dates
    _applicationDeadlineController.dispose();
    _expectedStartDateController.dispose();

    // Job Description
    _jobSummaryController.dispose();
    _descriptionController.dispose();
    _keyResponsibilitiesController.dispose();
    _dailyDutiesController.dispose();

    // Requirements & Qualifications
    _requirementsController.dispose();
    _qualificationsController.dispose();
    _requiredSkillsController.dispose();
    _yearsOfExperienceController.dispose();
    _languagesRequiredController.dispose();
    _preferredNationalitiesController.dispose();
    _preferredGenderController.dispose();

    // Age
    _ageMinController.dispose();
    _ageMaxController.dispose();

    // Banner image
    _bannerBytes = null;
    _bannerName = null;

    // Additional
    _shareController.dispose();
    _searchController.dispose();
    _searchJobController.dispose();

    // Edit Job Controllers
    _editJobTitleController.dispose();
    _editJobJobTitleController.dispose();
    _editJobCategoryController.dispose();
    _editJobIndustryController.dispose();
    _editJobPositionController.dispose();
    _editJobLocationController.dispose();
    _editJobCityController.dispose();
    _editJobCountryController.dispose();
    _editJobWorkLocationController.dispose();
    _editJobEmploymentTypeController.dispose();
    _editJobContractTypeController.dispose();
    _editJobDurationController.dispose();
    _editJobNumberOfVacanciesController.dispose();
    _editJobSalaryController.dispose();
    _editJobSalaryTypeController.dispose();
    _editJobCurrencyController.dispose();
    _editJobOtherBenefitsController.dispose();
    _editJobApplicationDeadlineController.dispose();
    _editJobExpectedStartDateController.dispose();
    _editJobSummaryController.dispose();
    _editJobDescriptionController.dispose();
    _editJobKeyResponsibilitiesController.dispose();
    _editJobDailyDutiesController.dispose();
    _editJobRequirementsController.dispose();
    _editJobQualificationsController.dispose();
    _editJobRequiredSkillsController.dispose();
    _editJobYearsOfExperienceController.dispose();
    _editJobLanguagesRequiredController.dispose();
    _editJobPreferredNationalitiesController.dispose();
    _editJobPreferredGenderController.dispose();
    _editJobAgeMinController.dispose();
    _editJobAgeMaxController.dispose();

    // Edit Candidate Controllers (existing)
    _editDestinationCountryController.dispose();
    _editExpectedSalaryController.dispose();
    _editAvailabilityStatusController.dispose();
    _editVerificationBadgeController.dispose();
    _editIntroductionVideoUrlController.dispose();
    _editFullNameController.dispose();
    _editEmailController.dispose();
    _editPhoneController.dispose();
    _editCountryController.dispose();
    _editNationalityController.dispose();
    _editReligionController.dispose();
    _editSkillsController.dispose();
    _editLanguagesController.dispose();
    _editYearsExperienceController.dispose();
    _editExperienceController.dispose();
    _editJobTypeController.dispose();
    _editGenderController.dispose();
    _editDobController.dispose();
    _editMaritalStatusController.dispose();
    _editChildrenController.dispose();
    _editPhotoUrlController.dispose();
    _editPassportPhotoUrlController.dispose();
    _editGoodConductUrlController.dispose();
    _editMedicalUrlController.dispose();
    _editCvUrlController.dispose();
    _editOtherDocumentUrlController.dispose();
    _editNationalIdFrontUrlController.dispose();
    _editNationalIdBackUrlController.dispose();
    _editCertificatesController.dispose();
    super.dispose();
  }

  Future<void> _postJob() async {
    if (_titleController.text.trim().isEmpty ||
        _countryController.text.trim().isEmpty ||
        _employmentTypeController.text.trim().isEmpty ||
        _descriptionController.text.trim().isEmpty ||
        _bannerBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text(
                'Please enter a job title, location, employment type, description, and banner.')),
      );
      return;
    }

    setState(() => _posting = true);
    try {
      final bannerUrl = await StaffApiService.uploadMarketplaceImageFromBytes(
        _bannerBytes!,
        _bannerName ?? 'job_banner.png',
      );

      final requiredSkills = _requiredSkillsController.text
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();

      final title = _titleController.text.trim();
      final location = _countryController.text.trim();
      final description = _descriptionController.text.trim();

      final job = await StaffApiService.postMarketplaceJob(jobData: {
        'title': title,
        'jobTitle': title,
        'position': title,
        'jobCategory': _jobCategoryController.text.trim(),
        'industry': _industryController.text.trim(),
        'location': location,
        'country': location,
        'employmentType': _normalizeEmploymentType(
          _employmentTypeController.text,
        ),
        'salary': int.tryParse(_salaryController.text),
        'currency': _selectedCurrency,
        'jobSummary': description,
        'description': description,
        'requiredSkills': requiredSkills,
        'yearsOfExperience': int.tryParse(_yearsOfExperienceController.text),
        'images': [bannerUrl],
        'coverImage': bannerUrl,
        'featured': false,
      });

      if (!mounted) return;
      setState(() {
        _lastPostedJob = job;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                'Job posted successfully: ${job['jobId'] ?? job['title']}')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to post job: $error')),
      );
    } finally {
      if (mounted) setState(() => _posting = false);
    }
  }

  Widget _buildSelectedImagePreview({
    Uint8List? bytes,
    required String label,
  }) {
    if (bytes != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.memory(bytes, fit: BoxFit.cover),
      );
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.upload_file_outlined),
        const SizedBox(height: 8),
        Text(label),
      ],
    );
  }

  Future<void> _searchCandidates() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) {
      setState(() {
        _searchError = 'Enter a candidate name, ID, email or phone to search.';
        _searchResults = [];
      });
      return;
    }

    setState(() {
      _searchingCandidates = true;
      _searchError = null;
      _searchResults = [];
    });

    try {
      final isCandidateCode = RegExp(
        r'^[A-Za-z]{1,12}(?:-[A-Za-z0-9]+)+$|^[A-Za-z]{1,12}\d{2,}$',
        caseSensitive: false,
      ).hasMatch(query);
      final results = await StaffApiService.searchMarketplaceCandidates(
        query: isCandidateCode ? '' : query,
        candidateCode: isCandidateCode ? query : '',
      );
      if (!mounted) return;
      setState(() {
        _searchResults = results;
        if (results.isEmpty) {
          _searchError = 'No marketplace candidates matched that search.';
        }
      });
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _searchError = 'Search failed: $err';
      });
    } finally {
      if (mounted) {
        setState(() {
          _searchingCandidates = false;
        });
      }
    }
  }

  Future<void> _uploadCandidateDocument({
    required String field,
    required TextEditingController controller,
    required void Function(void Function()) dialogSetState,
  }) async {
    final result = await FilePicker.platform.pickFiles(
      type: field == 'introVideo' ? FileType.video : FileType.any,
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;
    final selectedFile = result.files.single;

    if (selectedFile.bytes != null) {
      dialogSetState(() {
        _candidateUploadBytes[field] = selectedFile.bytes!;
        _candidateUploadNames[field] = selectedFile.name;
      });
    } else {
      dialogSetState(() {
        _candidateUploadBytes.remove(field);
        _candidateUploadNames[field] = selectedFile.name;
      });
    }

    final candidate = _editingCandidate;
    final candidateId = candidate?['_id']?.toString() ??
        candidate?['uniqueCode']?.toString() ??
        candidate?['candidateId']?.toString() ??
        '';
    if (candidateId.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Candidate identifier is missing.')),
        );
      }
      return;
    }

    try {
      final bytes = selectedFile.bytes;
      final url = bytes != null
          ? await StaffApiService.uploadMarketplaceCandidateDocumentFromBytes(
              bytes,
              selectedFile.name,
              field: field,
              candidateId: candidateId,
            )
          : selectedFile.path != null
              ? await StaffApiService.uploadMarketplaceCandidateDocument(
                  File(selectedFile.path!),
                  field: field,
                  candidateId: candidateId,
                )
              : null;
      if (url == null) {
        throw Exception('Selected file could not be read');
      }
      dialogSetState(() => controller.text = url);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$field uploaded successfully')),
        );
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Upload failed: $error')),
      );
    }
  }

  Widget _candidateUploadPreview(
      TextEditingController controller, String emptyLabel,
      {String? field, bool imageExpected = false}) {
    final url = controller.text.trim();
    final selectedBytes = field == null ? null : _candidateUploadBytes[field];
    final selectedName = field == null ? null : _candidateUploadNames[field];

    if (selectedBytes != null) {
      if (imageExpected) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 180, maxHeight: 130),
              child: Image.memory(
                selectedBytes,
                width: 140,
                height: 100,
                fit: BoxFit.cover,
              ),
            ),
            if (url.isNotEmpty) SelectableText(url, maxLines: 2),
          ],
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _selectedFilePreview(selectedName ?? 'Selected file'),
          if (url.isNotEmpty) SelectableText(url, maxLines: 2),
        ],
      );
    }

    if (url.isEmpty) {
      return Text(selectedName ?? emptyLabel);
    }

    final isImage = RegExp(
                r'/image/upload/|\.(jpg|jpeg|png|gif|webp|bmp)(\?|$)',
                caseSensitive: false)
            .hasMatch(url) ||
        imageExpected;
    if (isImage) {
      return ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 180, maxHeight: 130),
        child: Image.network(
          url,
          width: 140,
          height: 100,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return const SizedBox(
              width: 140,
              height: 100,
              child: Center(child: CircularProgressIndicator()),
            );
          },
          errorBuilder: (context, error, stackTrace) =>
              _cloudinaryFileLinkPreview(url, label: 'Image uploaded'),
        ),
      );
    }

    return _cloudinaryFileLinkPreview(url);
  }

  Widget _selectedFilePreview(String filename) {
    return Container(
      width: 180,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(Icons.insert_drive_file_outlined, size: 20),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              filename,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _cloudinaryFileLinkPreview(String url,
      {String label = 'File uploaded'}) {
    return Container(
      width: 180,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.insert_drive_file_outlined, size: 20),
              const SizedBox(width: 6),
              Expanded(child: Text(label)),
            ],
          ),
          SelectableText(url, maxLines: 2),
          TextButton.icon(
            onPressed: () => launchUrl(
              Uri.parse(url),
              mode: LaunchMode.externalApplication,
            ),
            icon: const Icon(Icons.open_in_new),
            label: const Text('Open file'),
          ),
        ],
      ),
    );
  }

  Widget _candidateVideoPreview(String url) {
    final trimmedUrl = url.trim();
    final selectedBytes = _candidateUploadBytes['introVideo'];
    final selectedName = _candidateUploadNames['introVideo'];
    if (trimmedUrl.isEmpty && selectedBytes == null) {
      return const Text('No introduction video');
    }
    return _CandidateVideoPreview(
      key: ValueKey('$trimmedUrl:${selectedName ?? ''}'),
      url: trimmedUrl,
      bytes: selectedBytes,
      filename: selectedName,
    );
  }

  void _openEditCandidateDialog(Map<String, dynamic> candidate) {
    _editingCandidate = candidate;
    _candidateUploadBytes.clear();
    _candidateUploadNames.clear();
    final documents = candidate['documents'] is Map
        ? Map<String, dynamic>.from(candidate['documents'] as Map)
        : <String, dynamic>{};
    _editStatus = candidate['status']?.toString() ?? '';
    _editJobPositionController.text =
        candidate['jobPosition']?.toString() ?? '';
    _editDestinationCountryController.text =
        candidate['destinationCountry']?.toString() ?? '';
    _editExpectedSalaryController.text =
        candidate['expectedSalary']?.toString() ?? '';
    _editAvailabilityStatusController.text =
        candidate['availabilityStatus']?.toString() ?? '';
    _editVerificationBadgeController.text =
        candidate['verificationBadge']?.toString() ?? '';
    _editIntroductionVideoUrlController.text =
        candidate['introductionVideoUrl']?.toString() ??
            candidate['videoUrl']?.toString() ??
            '';
    _editFullNameController.text = candidate['fullName']?.toString() ??
        candidate['name']?.toString() ??
        '';
    _editEmailController.text =
        _candidateField(candidate, documents, ['email']);
    _editPhoneController.text =
        _candidateField(candidate, documents, ['phone']);
    _editCountryController.text = candidate['country']?.toString() ?? '';
    _editNationalityController.text =
        candidate['nationality']?.toString() ?? '';
    _editReligionController.text = candidate['religion']?.toString() ?? '';
    final education = candidate['education'];
    _editEducationLevels
      ..clear()
      ..addAll(education is List
          ? education
              .map((value) => value.toString())
              .where(_educationLevels.contains)
          : education is String
              ? education
                  .split(',')
                  .map((value) => value.trim())
                  .where(_educationLevels.contains)
              : <String>[]);
    _editSkillsController.text = (candidate['skills'] is List)
        ? (candidate['skills'] as List).join(', ')
        : (candidate['skills']?.toString() ?? '');
    _editLanguagesController.text = (candidate['languages'] is List)
        ? (candidate['languages'] as List).join(', ')
        : (candidate['languages']?.toString() ?? '');
    _editYearsExperienceController.text =
        candidate['yearsOfExperience']?.toString() ??
            candidate['experience']?.toString() ??
            '';
    _editExperienceController.text = candidate['experience']?.toString() ??
        candidate['yearsOfExperience']?.toString() ??
        '';
    _editJobTypeController.text =
        _candidateField(candidate, documents, ['jobType', 'job_type']);
    _editGenderController.text =
        _candidateField(candidate, documents, ['gender']);
    _editDobController.text = _candidateField(
        candidate, documents, ['dateOfBirth', 'dob', 'date_of_birth']);
    _editMaritalStatusController.text = _candidateField(
        candidate, documents, ['maritalStatus', 'marital_status']);
    _editChildrenController.text = _candidateField(candidate, documents,
        ['numberOfChildren', 'children', 'number_of_children']);
    _editPhotoUrlController.text = _candidateField(candidate, documents,
        ['photoUrl', 'profilePhotoUrl', 'photo', 'profilePhoto']);
    _editPassportPhotoUrlController.text =
        candidate['passportUrl']?.toString() ??
            documents['passportPhoto']?.toString() ??
            '';
    _editGoodConductUrlController.text = _candidateField(candidate, documents, [
      'goodConductUrl',
      'conductUrl',
      'policeClearanceUrl',
      'goodConduct',
      'policeClearance'
    ]);
    _editMedicalUrlController.text = _candidateField(
        candidate, documents, ['medicalUrl', 'medicalDocumentUrl', 'medical']);
    _editCvUrlController.text = candidate['resumeUrl']?.toString() ?? '';
    _editOtherDocumentUrlController.text =
        candidate['otherDocumentUrl']?.toString() ??
            documents['otherDocument']?.toString() ??
            '';
    _editNationalIdFrontUrlController.text =
        candidate['nationalIdFrontUrl']?.toString() ??
            documents['nationalIdFront']?.toString() ??
            '';
    _editNationalIdBackUrlController.text =
        candidate['nationalIdBackUrl']?.toString() ??
            documents['nationalIdBack']?.toString() ??
            '';
    _editCertificatesController.text = (candidate['certificates'] is List)
        ? (candidate['certificates'] as List).join(', ')
        : (documents['certificates'] is List)
            ? (documents['certificates'] as List).join(', ')
            : (candidate['certificates']?.toString() ??
                documents['certificates']?.toString() ??
                '');
    _editIsVerified = candidate['isVerified'] == true ||
        '${candidate['isVerified']}' == 'true';
    _editPassportReady = candidate['passportReady'] == true ||
        '${candidate['passportReady']}' == 'true';
    _editMedicalVerified = candidate['medicalVerified'] == true ||
        '${candidate['medicalVerified']}' == 'true';
    _editReadyToRelocate = candidate['readyToRelocate'] == true ||
        '${candidate['readyToRelocate']}' == 'true';

    showDialog<void>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, dialogSetState) {
            return AlertDialog(
              title: const Text('Edit Marketplace Candidate'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _editFullNameController,
                      decoration: const InputDecoration(
                        labelText: 'Full name',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _editEmailController,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _editPhoneController,
                      decoration: const InputDecoration(
                        labelText: 'Phone',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _editCountryController,
                      decoration: const InputDecoration(
                        labelText: 'Country',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _editNationalityController,
                      decoration: const InputDecoration(
                        labelText: 'Nationality',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _editReligionController,
                      decoration: const InputDecoration(
                        labelText: 'Religion',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Education level',
                        border: OutlineInputBorder(),
                      ),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: _educationLevels.map((level) {
                          return FilterChip(
                            label: Text(level),
                            selected: _editEducationLevels.contains(level),
                            onSelected: (selected) {
                              dialogSetState(() {
                                if (selected) {
                                  _editEducationLevels.add(level);
                                } else {
                                  _editEducationLevels.remove(level);
                                }
                              });
                            },
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _editSkillsController,
                      decoration: const InputDecoration(
                        labelText: 'Skills (comma separated)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _editLanguagesController,
                      decoration: const InputDecoration(
                        labelText: 'Languages (comma separated)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _editYearsExperienceController,
                      decoration: const InputDecoration(
                        labelText: 'Years of experience',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _editExperienceController,
                      decoration: const InputDecoration(
                        labelText: 'Experience (application value)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _editJobTypeController,
                      decoration: const InputDecoration(
                        labelText: 'Job type',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _editGenderController,
                      decoration: const InputDecoration(
                        labelText: 'Gender',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _editDobController,
                      decoration: const InputDecoration(
                        labelText: 'Date of birth',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _editMaritalStatusController,
                      decoration: const InputDecoration(
                        labelText: 'Marital status',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _editChildrenController,
                      decoration: const InputDecoration(
                        labelText: 'Number of children',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Uploads: photo, passport, good conduct, medical, CV
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Profile photo'),
                              const SizedBox(height: 6),
                              _candidateUploadPreview(
                                _editPhotoUrlController,
                                'No photo',
                                field: 'photo',
                                imageExpected: true,
                              ),
                              TextButton(
                                onPressed: () => _uploadCandidateDocument(
                                  field: 'photo',
                                  controller: _editPhotoUrlController,
                                  dialogSetState: dialogSetState,
                                ),
                                child: const Text('Upload'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Passport photo'),
                              const SizedBox(height: 6),
                              _candidateUploadPreview(
                                _editPassportPhotoUrlController,
                                'No passport photo',
                                field: 'passport',
                                imageExpected: true,
                              ),
                              TextButton(
                                onPressed: () => _uploadCandidateDocument(
                                  field: 'passport',
                                  controller: _editPassportPhotoUrlController,
                                  dialogSetState: dialogSetState,
                                ),
                                child: const Text('Upload'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Good conduct / police clearance'),
                              const SizedBox(height: 6),
                              _candidateUploadPreview(
                                  _editGoodConductUrlController, 'No document',
                                  field: 'goodConduct'),
                              TextButton(
                                onPressed: () => _uploadCandidateDocument(
                                  field: 'goodConduct',
                                  controller: _editGoodConductUrlController,
                                  dialogSetState: dialogSetState,
                                ),
                                child: const Text('Upload'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Medical document'),
                              const SizedBox(height: 6),
                              _candidateUploadPreview(
                                  _editMedicalUrlController, 'No document',
                                  field: 'medical'),
                              TextButton(
                                onPressed: () => _uploadCandidateDocument(
                                  field: 'medical',
                                  controller: _editMedicalUrlController,
                                  dialogSetState: dialogSetState,
                                ),
                                child: const Text('Upload'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('CV / Resume'),
                        const SizedBox(height: 6),
                        _candidateUploadPreview(_editCvUrlController, 'No CV',
                            field: 'resume'),
                        TextButton(
                          onPressed: () => _uploadCandidateDocument(
                            field: 'resume',
                            controller: _editCvUrlController,
                            dialogSetState: dialogSetState,
                          ),
                          child: const Text('Upload CV'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _editOtherDocumentUrlController,
                      decoration: const InputDecoration(
                        labelText: 'Other document URL',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    TextButton(
                      onPressed: () => _uploadCandidateDocument(
                        field: 'otherDocument',
                        controller: _editOtherDocumentUrlController,
                        dialogSetState: dialogSetState,
                      ),
                      child: const Text('Upload other document'),
                    ),
                    _candidateUploadPreview(
                        _editOtherDocumentUrlController, 'No document',
                        field: 'otherDocument'),
                    TextField(
                      controller: _editNationalIdFrontUrlController,
                      decoration: const InputDecoration(
                        labelText: 'National ID front URL',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    TextButton(
                      onPressed: () => _uploadCandidateDocument(
                        field: 'nationalIdFront',
                        controller: _editNationalIdFrontUrlController,
                        dialogSetState: dialogSetState,
                      ),
                      child: const Text('Upload national ID front'),
                    ),
                    _candidateUploadPreview(
                      _editNationalIdFrontUrlController,
                      'No document',
                      field: 'nationalIdFront',
                      imageExpected: true,
                    ),
                    TextField(
                      controller: _editNationalIdBackUrlController,
                      decoration: const InputDecoration(
                        labelText: 'National ID back URL',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    TextButton(
                      onPressed: () => _uploadCandidateDocument(
                        field: 'nationalIdBack',
                        controller: _editNationalIdBackUrlController,
                        dialogSetState: dialogSetState,
                      ),
                      child: const Text('Upload national ID back'),
                    ),
                    _candidateUploadPreview(
                      _editNationalIdBackUrlController,
                      'No document',
                      field: 'nationalIdBack',
                      imageExpected: true,
                    ),
                    TextField(
                      controller: _editCertificatesController,
                      decoration: const InputDecoration(
                        labelText: 'Certificates (comma separated)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    TextFormField(
                      initialValue: _editStatus,
                      decoration: const InputDecoration(
                        labelText: 'Status',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) {
                        dialogSetState(() {
                          _editStatus = value;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _editJobPositionController,
                      decoration: const InputDecoration(
                        labelText: 'Job position',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _editDestinationCountryController,
                      decoration: const InputDecoration(
                        labelText: 'Destination country',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _editExpectedSalaryController,
                      decoration: const InputDecoration(
                        labelText: 'Expected salary',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _editAvailabilityStatusController,
                      decoration: const InputDecoration(
                        labelText: 'Availability status',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _editVerificationBadgeController,
                      decoration: const InputDecoration(
                        labelText: 'Verification badge',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _editIntroductionVideoUrlController,
                      decoration: const InputDecoration(
                        labelText: 'Introduction video URL',
                        hintText: 'https://...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    TextButton(
                      onPressed: () => _uploadCandidateDocument(
                        field: 'introVideo',
                        controller: _editIntroductionVideoUrlController,
                        dialogSetState: dialogSetState,
                      ),
                      child: const Text('Upload introduction video'),
                    ),
                    _candidateVideoPreview(
                        _editIntroductionVideoUrlController.text),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      title: const Text('Is verified'),
                      value: _editIsVerified,
                      onChanged: (value) {
                        dialogSetState(() {
                          _editIsVerified = value;
                        });
                      },
                    ),
                    SwitchListTile(
                      title: const Text('Passport ready'),
                      value: _editPassportReady,
                      onChanged: (value) {
                        dialogSetState(() {
                          _editPassportReady = value;
                        });
                      },
                    ),
                    SwitchListTile(
                      title: const Text('Medical verified'),
                      value: _editMedicalVerified,
                      onChanged: (value) {
                        dialogSetState(() {
                          _editMedicalVerified = value;
                        });
                      },
                    ),
                    SwitchListTile(
                      title: const Text('Ready to relocate'),
                      value: _editReadyToRelocate,
                      onChanged: (value) {
                        dialogSetState(() {
                          _editReadyToRelocate = value;
                        });
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: _savingCandidate
                      ? null
                      : () async {
                          Navigator.pop(context);
                          await _saveCandidateEdits();
                        },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _saveCandidateEdits() async {
    if (_editingCandidate == null) return;

    final candidateId = _editingCandidate!['_id']?.toString() ??
        _editingCandidate!['uniqueCode']?.toString() ??
        _editingCandidate!['candidateId']?.toString();
    if (candidateId == null || candidateId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Candidate identifier is missing.')),
      );
      return;
    }

    setState(() {
      _savingCandidate = true;
    });

    try {
      final education = _editEducationLevels.isEmpty
          ? null
          : _editEducationLevels.first == 'High School'
              ? 'Secondary'
              : _editEducationLevels.first;
      final documents = <String, dynamic>{
        'photo': _editPhotoUrlController.text.trim(),
        'passportPhoto': _editPassportPhotoUrlController.text.trim(),
        'medical': _editMedicalUrlController.text.trim(),
        'goodConduct': _editGoodConductUrlController.text.trim(),
        'policeClearance': _editGoodConductUrlController.text.trim(),
        'otherDocument': _editOtherDocumentUrlController.text.trim(),
        'nationalIdFront': _editNationalIdFrontUrlController.text.trim(),
        'nationalIdBack': _editNationalIdBackUrlController.text.trim(),
        'certificates': _editCertificatesController.text
            .split(',')
            .map((value) => value.trim())
            .where((value) => value.isNotEmpty)
            .toList(),
      }..removeWhere((key, value) =>
          (value is String && value.isEmpty) ||
          (value is List && value.isEmpty));

      final body = {
        'status': _editStatus,
        'jobPosition': _editJobPositionController.text.trim(),
        'destinationCountry': _editDestinationCountryController.text.trim(),
        'expectedSalary': _editExpectedSalaryController.text.trim(),
        'availabilityStatus': _editAvailabilityStatusController.text.trim(),
        'verificationBadge': _editVerificationBadgeController.text.trim(),
        'introductionVideoUrl': _editIntroductionVideoUrlController.text.trim(),
        'videoUrl': _editIntroductionVideoUrlController.text.trim(),
        'isVerified': _editIsVerified,
        'passportReady': _editPassportReady,
        'medicalVerified': _editMedicalVerified,
        'readyToRelocate': _editReadyToRelocate,
        // extended fields
        'fullName': _editFullNameController.text.trim(),
        'email': _editEmailController.text.trim(),
        'phone': _editPhoneController.text.trim(),
        'country': _editCountryController.text.trim(),
        'nationality': _editNationalityController.text.trim(),
        'religion': _editReligionController.text.trim(),
        if (education != null) 'education': education,
        'skills': _editSkillsController.text
            .trim()
            .split(',')
            .map((s) => s.trim())
            .toList(),
        'languages': _editLanguagesController.text
            .trim()
            .split(',')
            .map((s) => s.trim())
            .toList(),
        'experience': _editExperienceController.text.trim(),
        'yearsOfExperience': _editYearsExperienceController.text.trim(),
        'jobType': _editJobTypeController.text.trim(),
        'job_type': _editJobTypeController.text.trim(),
        'gender': _editGenderController.text.trim(),
        'dateOfBirth': _editDobController.text.trim(),
        'dob': _editDobController.text.trim(),
        'date_of_birth': _editDobController.text.trim(),
        'maritalStatus': _editMaritalStatusController.text.trim(),
        'marital_status': _editMaritalStatusController.text.trim(),
        'numberOfChildren': _editChildrenController.text.trim(),
        'children': _editChildrenController.text.trim(),
        'number_of_children': _editChildrenController.text.trim(),
        'photoUrl': _editPhotoUrlController.text.trim(),
        'profilePhotoUrl': _editPhotoUrlController.text.trim(),
        'profilePhoto': _editPhotoUrlController.text.trim(),
        'photo': _editPhotoUrlController.text.trim(),
        'passportUrl': _editPassportPhotoUrlController.text.trim(),
        'goodConductUrl': _editGoodConductUrlController.text.trim(),
        'conductUrl': _editGoodConductUrlController.text.trim(),
        'goodConduct': _editGoodConductUrlController.text.trim(),
        'medicalUrl': _editMedicalUrlController.text.trim(),
        'medicalDocumentUrl': _editMedicalUrlController.text.trim(),
        'medical': _editMedicalUrlController.text.trim(),
        'resumeUrl': _editCvUrlController.text.trim(),
        'otherDocumentUrl': _editOtherDocumentUrlController.text.trim(),
        'nationalIdFrontUrl': _editNationalIdFrontUrlController.text.trim(),
        'nationalIdBackUrl': _editNationalIdBackUrlController.text.trim(),
        'documents': documents,
      }..removeWhere((key, value) =>
          (value is String && value.isEmpty) ||
          (value is List && value.isEmpty) ||
          (value is Map && value.isEmpty));

      final response = await StaffApiService.updateMarketplaceCandidate(
        candidateId: candidateId,
        updates: body,
      );
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                'Candidate marketplace updated successfully: ${response['message'] ?? 'Done'}')),
      );
      await _searchCandidates();
    } catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to update candidate: $err')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _savingCandidate = false;
        });
      }
    }
  }

  // ========== JOB SEARCH AND EDIT METHODS ==========

  Future<void> _searchJobs() async {
    final query = _searchJobController.text.trim();
    if (query.isEmpty) {
      setState(() {
        _jobSearchError =
            'Enter a job title, position, country, or job ID to search.';
        _jobSearchResults = [];
      });
      return;
    }

    setState(() {
      _searchingJobs = true;
      _jobSearchError = null;
      _jobSearchResults = [];
    });

    try {
      final allJobs = await StaffApiService.fetchMarketplaceJobs(status: 'all');
      final lower = query.toLowerCase();
      final filtered = allJobs.where((job) {
        final title =
            (job['title'] ?? job['jobTitle'] ?? '').toString().toLowerCase();
        final position = (job['position'] ?? '').toString().toLowerCase();
        final country = (job['country'] ?? '').toString().toLowerCase();
        final jobId =
            (job['jobId'] ?? job['_id'] ?? '').toString().toLowerCase();
        return title.contains(lower) ||
            position.contains(lower) ||
            country.contains(lower) ||
            jobId.contains(lower);
      }).toList();

      if (!mounted) return;
      setState(() {
        _jobSearchResults = filtered;
        if (filtered.isEmpty) {
          _jobSearchError = 'No marketplace jobs matched that search.';
        }
      });
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _jobSearchError = 'Search failed: $err';
      });
    } finally {
      if (mounted) {
        setState(() {
          _searchingJobs = false;
        });
      }
    }
  }

  Future<void> _approveJobWithBanner(Map<String, dynamic> job) async {
    final jobId = job['jobId']?.toString().trim() ?? '';
    if (jobId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Job identifier is missing.')),
      );
      return;
    }

    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (picked == null) return;

    setState(() => _approvingJob = true);
    try {
      final bannerUrl = await StaffApiService.uploadMarketplaceImageFromBytes(
        await picked.readAsBytes(),
        picked.name,
      );
      await StaffApiService.updateMarketplaceJob(
        jobId: jobId,
        updates: {
          'status': 'Active',
          'images': [bannerUrl],
          'coverImage': bannerUrl,
        },
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Job banner added and job approved for publication.'),
        ),
      );
      await _searchJobs();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to approve job: $error')),
      );
    } finally {
      if (mounted) setState(() => _approvingJob = false);
    }
  }

  void _openEditJobDialog(Map<String, dynamic> job) {
    _editingJob = job;
    _editJobStatus = job['status']?.toString() ?? '';

    // Basic Information
    _editJobTitleController.text = job['title']?.toString() ?? '';
    _editJobJobTitleController.text = job['jobTitle']?.toString() ?? '';
    _editJobCategoryController.text = job['jobCategory']?.toString() ?? '';
    _editJobIndustryController.text = job['industry']?.toString() ?? '';
    _editJobPositionController.text = job['position']?.toString() ?? '';

    // Location
    _editJobLocationController.text = job['location']?.toString() ?? '';
    _editJobCityController.text = job['city']?.toString() ?? '';
    _editJobCountryController.text = job['country']?.toString() ?? '';
    _editJobWorkLocationController.text = job['workLocation']?.toString() ?? '';

    // Employment
    _editJobEmploymentTypeController.text =
        job['employmentType']?.toString() ?? '';
    _editJobContractTypeController.text = job['contractType']?.toString() ?? '';
    _editJobDurationController.text = job['duration']?.toString() ?? '';
    _editJobNumberOfVacanciesController.text =
        job['numberOfVacancies']?.toString() ?? '';

    // Compensation
    _editJobSalaryController.text = job['salary']?.toString() ?? '';
    _editJobSalaryTypeController.text = job['salaryType']?.toString() ?? '';
    _editJobCurrencyController.text = job['currency']?.toString() ?? '';
    _editJobOtherBenefitsController.text = (job['otherBenefits'] is List)
        ? (job['otherBenefits'] as List).join(', ')
        : (job['otherBenefits']?.toString() ?? '');

    // Dates
    _editJobApplicationDeadlineController.text =
        job['applicationDeadline']?.toString() ?? '';
    _editJobExpectedStartDateController.text =
        job['expectedStartDate']?.toString() ?? '';

    // Job Description
    _editJobSummaryController.text = job['jobSummary']?.toString() ?? '';
    _editJobDescriptionController.text = job['description']?.toString() ?? '';
    _editJobKeyResponsibilitiesController.text =
        (job['keyResponsibilities'] is List)
            ? (job['keyResponsibilities'] as List).join(', ')
            : (job['keyResponsibilities']?.toString() ?? '');
    _editJobDailyDutiesController.text = (job['dailyDuties'] is List)
        ? (job['dailyDuties'] as List).join(', ')
        : (job['dailyDuties']?.toString() ?? '');

    // Requirements
    _editJobRequirementsController.text =
        job['requirementsText']?.toString() ?? '';
    _editJobQualificationsController.text =
        job['qualifications']?.toString() ?? '';
    _editJobRequiredSkillsController.text = (job['requiredSkills'] is List)
        ? (job['requiredSkills'] as List).join(', ')
        : (job['requiredSkills']?.toString() ?? '');
    _editJobYearsOfExperienceController.text =
        job['yearsOfExperience']?.toString() ?? '';
    _editJobLanguagesRequiredController.text =
        (job['languagesRequired'] is List)
            ? (job['languagesRequired'] as List).join(', ')
            : (job['languagesRequired']?.toString() ?? '');
    _editJobPreferredNationalitiesController.text =
        (job['preferredNationalities'] is List)
            ? (job['preferredNationalities'] as List).join(', ')
            : (job['preferredNationalities']?.toString() ?? '');
    _editJobPreferredGenderController.text =
        _normalizePreferredGender(job['preferredGender']?.toString() ?? '');

    // Age Range
    final ageRange = job['ageRange'];
    if (ageRange is Map) {
      _editJobAgeMinController.text = ageRange['min']?.toString() ?? '';
      _editJobAgeMaxController.text = ageRange['max']?.toString() ?? '';
    } else {
      _editJobAgeMinController.clear();
      _editJobAgeMaxController.clear();
    }

    // Benefits
    final benefits = job['benefits'];
    if (benefits is Map) {
      _editJobBenefitAccommodation = benefits['accommodation'] == true ||
          benefits['accommodation'] == 'true';
      _editJobBenefitTransport =
          benefits['transport'] == true || benefits['transport'] == 'true';
      _editJobBenefitMedicalInsurance = benefits['medicalInsurance'] == true ||
          benefits['medicalInsurance'] == 'true';
      _editJobBenefitMeals =
          benefits['meals'] == true || benefits['meals'] == 'true';
      _editJobBenefitAirTicket =
          benefits['airTicket'] == true || benefits['airTicket'] == 'true';
      _editJobBenefitVisaSponsorship = benefits['visaSponsorship'] == true ||
          benefits['visaSponsorship'] == 'true';
    }

    // Requirements
    final requirements = job['requirements'];
    if (requirements is Map) {
      _editJobRequirementPassport = requirements['passportRequired'] == true ||
          requirements['passportRequired'] == 'true';
      _editJobRequirementMedical = requirements['medicalRequired'] == true ||
          requirements['medicalRequired'] == 'true';
      _editJobRequirementDrivingLicense =
          requirements['drivingLicenceRequired'] == true ||
              requirements['drivingLicenceRequired'] == 'true';
      _editJobRequirementPoliceClearance =
          requirements['policeClearanceRequired'] == true ||
              requirements['policeClearanceRequired'] == 'true';
      _editJobRequirementAvailableImmediately =
          requirements['availableImmediately'] == true ||
              requirements['availableImmediately'] == 'true';
    }

    _editJobFeatured = job['featured'] == true || job['featured'] == 'true';

    showDialog<void>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, dialogSetState) {
            return AlertDialog(
              title: const Text('Edit Marketplace Job'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Basic Information Section
                    const Text('Basic Information',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    TextField(
                        controller: _editJobTitleController,
                        decoration: const InputDecoration(
                            labelText: 'Title', border: OutlineInputBorder())),
                    const SizedBox(height: 8),
                    TextField(
                        controller: _editJobJobTitleController,
                        decoration: const InputDecoration(
                            labelText: 'Job Title',
                            border: OutlineInputBorder())),
                    const SizedBox(height: 8),
                    TextField(
                        controller: _editJobCategoryController,
                        decoration: const InputDecoration(
                            labelText: 'Category',
                            border: OutlineInputBorder())),
                    const SizedBox(height: 8),
                    TextField(
                        controller: _editJobIndustryController,
                        decoration: const InputDecoration(
                            labelText: 'Industry',
                            border: OutlineInputBorder())),
                    const SizedBox(height: 8),
                    TextField(
                        controller: _editJobPositionController,
                        decoration: const InputDecoration(
                            labelText: 'Position',
                            border: OutlineInputBorder())),
                    const SizedBox(height: 12),
                    TextFormField(
                      initialValue: _editJobStatus,
                      decoration: const InputDecoration(
                        labelText: 'Job Status',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) {
                        dialogSetState(() {
                          _editJobStatus = value;
                        });
                      },
                    ),

                    const SizedBox(height: 16),
                    const Text('Location',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    TextField(
                        controller: _editJobLocationController,
                        decoration: const InputDecoration(
                            labelText: 'Location',
                            border: OutlineInputBorder())),
                    const SizedBox(height: 8),
                    TextField(
                        controller: _editJobCityController,
                        decoration: const InputDecoration(
                            labelText: 'City', border: OutlineInputBorder())),
                    const SizedBox(height: 8),
                    TextField(
                        controller: _editJobCountryController,
                        decoration: const InputDecoration(
                            labelText: 'Country',
                            border: OutlineInputBorder())),
                    const SizedBox(height: 8),
                    TextField(
                        controller: _editJobWorkLocationController,
                        decoration: const InputDecoration(
                          labelText: 'Work Location',
                          border: OutlineInputBorder(),
                        )),

                    const SizedBox(height: 16),
                    const Text('Employment Details',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    TextField(
                        controller: _editJobEmploymentTypeController,
                        decoration: const InputDecoration(
                            labelText: 'Employment Type',
                            border: OutlineInputBorder())),
                    const SizedBox(height: 8),
                    TextField(
                        controller: _editJobContractTypeController,
                        decoration: const InputDecoration(
                            labelText: 'Contract Type',
                            border: OutlineInputBorder())),
                    const SizedBox(height: 8),
                    TextField(
                        controller: _editJobDurationController,
                        decoration: const InputDecoration(
                            labelText: 'Duration',
                            border: OutlineInputBorder())),
                    const SizedBox(height: 8),
                    TextField(
                        controller: _editJobNumberOfVacanciesController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                            labelText: 'Number of Vacancies',
                            border: OutlineInputBorder())),

                    const SizedBox(height: 16),
                    const Text('Compensation',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    TextField(
                        controller: _editJobSalaryController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                            labelText: 'Salary', border: OutlineInputBorder())),
                    const SizedBox(height: 8),
                    TextField(
                        controller: _editJobSalaryTypeController,
                        decoration: const InputDecoration(
                            labelText: 'Salary Type',
                            border: OutlineInputBorder())),
                    const SizedBox(height: 8),
                    TextField(
                        controller: _editJobCurrencyController,
                        decoration: const InputDecoration(
                            labelText: 'Currency',
                            border: OutlineInputBorder())),
                    const SizedBox(height: 8),
                    TextField(
                        controller: _editJobOtherBenefitsController,
                        maxLines: 2,
                        decoration: const InputDecoration(
                            labelText: 'Other Benefits',
                            border: OutlineInputBorder())),

                    const SizedBox(height: 16),
                    const Text('Dates',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    TextField(
                        controller: _editJobApplicationDeadlineController,
                        decoration: const InputDecoration(
                            labelText: 'Application Deadline',
                            border: OutlineInputBorder())),
                    const SizedBox(height: 8),
                    TextField(
                        controller: _editJobExpectedStartDateController,
                        decoration: const InputDecoration(
                            labelText: 'Expected Start Date',
                            border: OutlineInputBorder())),

                    const SizedBox(height: 16),
                    const Text('Job Description',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    TextField(
                        controller: _editJobSummaryController,
                        maxLines: 2,
                        decoration: const InputDecoration(
                            labelText: 'Job Summary',
                            border: OutlineInputBorder())),
                    const SizedBox(height: 8),
                    TextField(
                        controller: _editJobDescriptionController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                            labelText: 'Description',
                            border: OutlineInputBorder())),
                    const SizedBox(height: 8),
                    TextField(
                        controller: _editJobKeyResponsibilitiesController,
                        maxLines: 2,
                        decoration: const InputDecoration(
                            labelText: 'Key Responsibilities',
                            border: OutlineInputBorder())),
                    const SizedBox(height: 8),
                    TextField(
                        controller: _editJobDailyDutiesController,
                        maxLines: 2,
                        decoration: const InputDecoration(
                            labelText: 'Daily Duties',
                            border: OutlineInputBorder())),

                    const SizedBox(height: 16),
                    const Text('Requirements & Qualifications',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    TextField(
                        controller: _editJobRequirementsController,
                        maxLines: 2,
                        decoration: const InputDecoration(
                            labelText: 'Requirements',
                            border: OutlineInputBorder())),
                    const SizedBox(height: 8),
                    TextField(
                        controller: _editJobQualificationsController,
                        decoration: const InputDecoration(
                            labelText: 'Qualifications',
                            border: OutlineInputBorder())),
                    const SizedBox(height: 8),
                    TextField(
                        controller: _editJobRequiredSkillsController,
                        maxLines: 2,
                        decoration: const InputDecoration(
                            labelText: 'Required Skills',
                            border: OutlineInputBorder())),
                    const SizedBox(height: 8),
                    TextField(
                        controller: _editJobYearsOfExperienceController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                            labelText: 'Years of Experience',
                            border: OutlineInputBorder())),
                    const SizedBox(height: 8),
                    TextField(
                        controller: _editJobLanguagesRequiredController,
                        maxLines: 2,
                        decoration: const InputDecoration(
                            labelText: 'Languages Required',
                            border: OutlineInputBorder())),
                    const SizedBox(height: 8),
                    TextField(
                        controller: _editJobPreferredNationalitiesController,
                        maxLines: 2,
                        decoration: const InputDecoration(
                            labelText: 'Preferred Nationalities',
                            border: OutlineInputBorder())),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _editJobPreferredGenderController,
                      decoration: const InputDecoration(
                        labelText: 'Preferred Gender',
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 16),
                    const Text('Age Range',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                            child: TextField(
                                controller: _editJobAgeMinController,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                    labelText: 'Min Age',
                                    border: OutlineInputBorder()))),
                        const SizedBox(width: 8),
                        Expanded(
                            child: TextField(
                                controller: _editJobAgeMaxController,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                    labelText: 'Max Age',
                                    border: OutlineInputBorder()))),
                      ],
                    ),

                    const SizedBox(height: 16),
                    const Text('Benefits',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    CheckboxListTile(
                        title: const Text('Accommodation'),
                        value: _editJobBenefitAccommodation,
                        onChanged: (v) => dialogSetState(
                            () => _editJobBenefitAccommodation = v ?? false)),
                    CheckboxListTile(
                        title: const Text('Transport'),
                        value: _editJobBenefitTransport,
                        onChanged: (v) => dialogSetState(
                            () => _editJobBenefitTransport = v ?? false)),
                    CheckboxListTile(
                        title: const Text('Medical Insurance'),
                        value: _editJobBenefitMedicalInsurance,
                        onChanged: (v) => dialogSetState(() =>
                            _editJobBenefitMedicalInsurance = v ?? false)),
                    CheckboxListTile(
                        title: const Text('Meals'),
                        value: _editJobBenefitMeals,
                        onChanged: (v) => dialogSetState(
                            () => _editJobBenefitMeals = v ?? false)),
                    CheckboxListTile(
                        title: const Text('Air Ticket'),
                        value: _editJobBenefitAirTicket,
                        onChanged: (v) => dialogSetState(
                            () => _editJobBenefitAirTicket = v ?? false)),
                    CheckboxListTile(
                        title: const Text('Visa Sponsorship'),
                        value: _editJobBenefitVisaSponsorship,
                        onChanged: (v) => dialogSetState(
                            () => _editJobBenefitVisaSponsorship = v ?? false)),

                    const SizedBox(height: 16),
                    const Text('Requirements',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    CheckboxListTile(
                        title: const Text('Passport Required'),
                        value: _editJobRequirementPassport,
                        onChanged: (v) => dialogSetState(
                            () => _editJobRequirementPassport = v ?? false)),
                    CheckboxListTile(
                        title: const Text('Medical Required'),
                        value: _editJobRequirementMedical,
                        onChanged: (v) => dialogSetState(
                            () => _editJobRequirementMedical = v ?? false)),
                    CheckboxListTile(
                        title: const Text('Driving License Required'),
                        value: _editJobRequirementDrivingLicense,
                        onChanged: (v) => dialogSetState(() =>
                            _editJobRequirementDrivingLicense = v ?? false)),
                    CheckboxListTile(
                        title: const Text('Police Clearance Required'),
                        value: _editJobRequirementPoliceClearance,
                        onChanged: (v) => dialogSetState(() =>
                            _editJobRequirementPoliceClearance = v ?? false)),
                    CheckboxListTile(
                        title: const Text('Available Immediately'),
                        value: _editJobRequirementAvailableImmediately,
                        onChanged: (v) => dialogSetState(() =>
                            _editJobRequirementAvailableImmediately =
                                v ?? false)),

                    const SizedBox(height: 16),
                    CheckboxListTile(
                        title: const Text('Featured Job'),
                        value: _editJobFeatured,
                        onChanged: (v) => dialogSetState(
                            () => _editJobFeatured = v ?? false)),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: _savingJob
                      ? null
                      : () async {
                          Navigator.pop(context);
                          await _saveJobEdits();
                        },
                  child: const Text('Save Job'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _saveJobEdits() async {
    if (_editingJob == null) return;

    final jobId = _editingJob!['_id']?.toString() ??
        _editingJob!['jobId']?.toString() ??
        _editingJob!['id']?.toString();
    if (jobId == null || jobId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Job identifier is missing.')),
      );
      return;
    }

    setState(() {
      _savingJob = true;
    });

    try {
      final body = {
        'title': _editJobTitleController.text.trim(),
        'jobTitle': _editJobJobTitleController.text.trim(),
        'jobCategory': _editJobCategoryController.text.trim(),
        'industry': _editJobIndustryController.text.trim(),
        'position': _editJobPositionController.text.trim(),
        'location': _editJobLocationController.text.trim(),
        'city': _editJobCityController.text.trim(),
        'country': _editJobCountryController.text.trim(),
        'workLocation':
            _normalizeWorkLocation(_editJobWorkLocationController.text),
        'employmentType':
            _normalizeEmploymentType(_editJobEmploymentTypeController.text),
        'contractType':
            _normalizeEmploymentType(_editJobContractTypeController.text),
        'duration': _editJobDurationController.text.trim(),
        'numberOfVacancies':
            int.tryParse(_editJobNumberOfVacanciesController.text),
        'salary': int.tryParse(_editJobSalaryController.text),
        'salaryType': _normalizeSalaryType(_editJobSalaryTypeController.text),
        'currency': _editJobCurrencyController.text.trim(),
        'otherBenefits': _editJobOtherBenefitsController.text
            .split(',')
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toList(),
        'applicationDeadline':
            _editJobApplicationDeadlineController.text.trim().isEmpty
                ? null
                : _editJobApplicationDeadlineController.text.trim(),
        'expectedStartDate':
            _editJobExpectedStartDateController.text.trim().isEmpty
                ? null
                : _editJobExpectedStartDateController.text.trim(),
        if (_editJobStatus.trim().isNotEmpty) 'status': _editJobStatus,
        'jobSummary': _editJobSummaryController.text.trim(),
        'description': _editJobDescriptionController.text.trim(),
        'keyResponsibilities': _editJobKeyResponsibilitiesController.text
            .split(',')
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toList(),
        'dailyDuties': _editJobDailyDutiesController.text
            .split(',')
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toList(),
        'requirementsText': _editJobRequirementsController.text.trim(),
        'qualifications': _editJobQualificationsController.text.trim(),
        'requiredSkills': _editJobRequiredSkillsController.text
            .split(',')
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toList(),
        'yearsOfExperience':
            int.tryParse(_editJobYearsOfExperienceController.text),
        'languagesRequired': _editJobLanguagesRequiredController.text
            .split(',')
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toList(),
        'preferredNationalities': _editJobPreferredNationalitiesController.text
            .split(',')
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toList(),
        'preferredGender':
            _normalizePreferredGender(_editJobPreferredGenderController.text),
        'ageRange': {
          if (int.tryParse(_editJobAgeMinController.text) case final minAge?)
            'min': minAge,
          if (int.tryParse(_editJobAgeMaxController.text) case final maxAge?)
            'max': maxAge,
        },
        'benefits': {
          'accommodation': _editJobBenefitAccommodation,
          'transport': _editJobBenefitTransport,
          'medicalInsurance': _editJobBenefitMedicalInsurance,
          'meals': _editJobBenefitMeals,
          'airTicket': _editJobBenefitAirTicket,
          'visaSponsorship': _editJobBenefitVisaSponsorship,
        },
        'requirements': {
          'passportRequired': _editJobRequirementPassport,
          'medicalRequired': _editJobRequirementMedical,
          'drivingLicenceRequired': _editJobRequirementDrivingLicense,
          'policeClearanceRequired': _editJobRequirementPoliceClearance,
          'availableImmediately': _editJobRequirementAvailableImmediately,
        },
        'featured': _editJobFeatured,
      }..removeWhere((key, value) =>
          (value is String && value.isEmpty) ||
          (value is List && value.isEmpty));

      // Call API to update job
      await StaffApiService.updateMarketplaceJob(
        jobId: jobId,
        updates: body,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Job updated successfully!')),
      );
      // Refresh job search results
      await _searchJobs();
    } catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to update job: $err')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _savingJob = false;
        });
      }
    }
  }

  Future<void> _confirmDeleteJob(Map<String, dynamic> job) async {
    final jobId = job['_id']?.toString() ??
        job['jobId']?.toString() ??
        job['id']?.toString() ??
        '';
    if (jobId.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to identify job to delete.')),
        );
      }
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete job'),
          content: const Text(
              'Are you sure you want to delete this marketplace job? This cannot be undone.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;
    await _deleteJob(jobId);
  }

  Future<void> _deleteJob(String jobId) async {
    setState(() {
      _deletingJob = true;
    });

    try {
      await StaffApiService.deleteMarketplaceJob(jobId: jobId);
      if (!mounted) return;

      setState(() {
        _jobSearchResults.removeWhere((job) {
          final id = job['_id']?.toString() ??
              job['jobId']?.toString() ??
              job['id']?.toString() ??
              '';
          return id == jobId;
        });
        if ((_lastPostedJob?['_id']?.toString() ??
                _lastPostedJob?['jobId']?.toString() ??
                _lastPostedJob?['id']?.toString() ??
                '') ==
            jobId) {
          _lastPostedJob = null;
        }
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Job deleted successfully.')),
        );
      }
    } catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to delete job: $err')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _deletingJob = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Candidate marketplace administration',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text(
                  'Staff can search candidate marketplace records, update marketplace fields, and publish shared listings to employers.'),
              const SizedBox(height: 16),
              TextField(
                controller: _searchController,
                decoration: const InputDecoration(
                  labelText: 'Search candidate marketplace',
                  hintText: 'Candidate ID, name, email or phone',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed:
                          _searchingCandidates ? null : _searchCandidates,
                      child: _searchingCandidates
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Search candidates'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_searchError != null)
                Text(_searchError!, style: const TextStyle(color: Colors.red)),
              if (_searchResults.isEmpty && _searchError == null)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'Search for an exact candidate marketplace record and edit marketplace fields directly.',
                  ),
                ),
              ..._searchResults.map((candidate) {
                final name = candidate['fullName']?.toString() ??
                    candidate['name']?.toString() ??
                    'Unknown candidate';
                final code = candidate['uniqueCode']?.toString() ??
                    candidate['candidateId']?.toString() ??
                    '';
                final hasVideo =
                    (candidate['introductionVideoUrl']?.toString().isNotEmpty ==
                            true) ||
                        (candidate['videoUrl']?.toString().isNotEmpty == true);
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    title: Text(name),
                    subtitle: Text(
                        'Code: $code • Status: ${candidate['status'] ?? 'N/A'} • Video: ${hasVideo ? 'present' : 'missing'}'),
                    trailing: TextButton(
                      onPressed: () => _openEditCandidateDialog(candidate),
                      child: const Text('Edit'),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 16),

              // ========== JOB SEARCH & EDIT ==========
              const Text('Search / Edit Marketplace Jobs',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextField(
                controller: _searchJobController,
                decoration: const InputDecoration(
                  labelText: 'Search marketplace jobs',
                  hintText: 'Job title, position, country, or job ID',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _searchingJobs ? null : _searchJobs,
                      child: _searchingJobs
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2))
                          : const Text('Search jobs'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (_jobSearchError != null)
                Text(_jobSearchError!,
                    style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 8),
              ..._jobSearchResults.map((job) {
                final title = job['title']?.toString() ??
                    job['jobTitle']?.toString() ??
                    'Untitled job';
                final jid =
                    job['jobId']?.toString() ?? job['_id']?.toString() ?? '';
                final status = job['status']?.toString() ?? 'Unknown';
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(title),
                    subtitle: Text(
                        'ID: $jid • ${job['position'] ?? ''} • ${job['country'] ?? ''} • $status'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (status.toLowerCase() == 'pendingreview')
                          IconButton(
                            icon: const Icon(Icons.check_circle_outline),
                            tooltip: 'Add banner and approve',
                            onPressed: _approvingJob
                                ? null
                                : () => _approveJobWithBanner(job),
                          ),
                        TextButton(
                          onPressed: () => _openEditJobDialog(job),
                          child: const Text('Edit'),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline),
                          tooltip: 'Delete job',
                          onPressed: _deletingJob
                              ? null
                              : () => _confirmDeleteJob(job),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),
              const Text('Post to global marketplace',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(
                'Share the essential details candidates need to find this opportunity.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),

              TextField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                      labelText: 'Job title *', border: OutlineInputBorder())),
              const SizedBox(height: 12),
              TextField(
                  controller: _jobCategoryController,
                  decoration: const InputDecoration(
                      labelText: 'Job category (optional)',
                      border: OutlineInputBorder())),
              const SizedBox(height: 12),

              TextField(
                  controller: _countryController,
                  decoration: const InputDecoration(
                      labelText: 'Target location / country *',
                      border: OutlineInputBorder())),
              const SizedBox(height: 12),

              TextField(
                  controller: _employmentTypeController,
                  decoration: const InputDecoration(
                      labelText: 'Employment type *',
                      border: OutlineInputBorder())),
              const SizedBox(height: 12),

              TextField(
                  controller: _salaryController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                      labelText: 'Salary (optional)',
                      border: OutlineInputBorder())),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                key: const ValueKey('marketplace-salary-currency'),
                initialValue: _selectedCurrency,
                decoration: const InputDecoration(
                  labelText: 'Salary currency',
                  border: OutlineInputBorder(),
                ),
                items: marketplaceCurrencyOptions.entries
                    .map(
                      (currency) => DropdownMenuItem<String>(
                        value: currency.key,
                        child: Text('${currency.key} - ${currency.value}'),
                      ),
                    )
                    .toList(),
                onChanged: (currency) {
                  if (currency == null) return;
                  setState(() => _selectedCurrency = currency);
                },
              ),
              const SizedBox(height: 12),

              TextField(
                  controller: _requiredSkillsController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                      labelText: 'Key skills (comma separated)',
                      border: OutlineInputBorder())),
              const SizedBox(height: 12),
              TextField(
                  controller: _yearsOfExperienceController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                      labelText: 'Years of experience (optional)',
                      border: OutlineInputBorder())),
              const SizedBox(height: 12),
              TextField(
                  controller: _descriptionController,
                  maxLines: 4,
                  decoration: const InputDecoration(
                      labelText: 'Short job description *',
                      border: OutlineInputBorder())),
              const SizedBox(height: 12),

              const Text('Job Banner',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: _pickBanner,
                child: Container(
                  width: double.infinity,
                  height: 190,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: _buildSelectedImagePreview(
                    bytes: _bannerBytes,
                    label: _bannerBytes == null
                        ? 'Upload one job banner'
                        : 'Tap to replace banner',
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // ========== SUBMIT BUTTON ==========
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _posting ? null : _postJob,
                  icon: const Icon(Icons.public_outlined),
                  label: Text(_posting
                      ? 'Posting...'
                      : 'Publish to Global Marketplace'),
                ),
              ),
              if (_lastPostedJob != null) ...[
                const SizedBox(height: 24),
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 1,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Latest posted job',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text(_lastPostedJob!['title'] ?? 'Job posted',
                            style: Theme.of(context)
                                .textTheme
                                .bodyLarge
                                ?.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 6),
                        Text(
                            '${_lastPostedJob!['position'] ?? ''} • ${_lastPostedJob!['country'] ?? ''}',
                            style: Theme.of(context).textTheme.bodyMedium),
                        const SizedBox(height: 12),
                        if ((_lastPostedJob!['shareUrl'] ?? '')
                            .toString()
                            .isNotEmpty)
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _lastPostedJob!['shareUrl'] ?? '',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primary),
                                ),
                              ),
                              IconButton(
                                onPressed: () async {
                                  await Clipboard.setData(ClipboardData(
                                      text: _lastPostedJob!['shareUrl'] ?? ''));
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                          content: Text(
                                              'Share link copied to clipboard.')),
                                    );
                                  }
                                },
                                icon: const Icon(Icons.share_outlined),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline),
                                color: Theme.of(context).colorScheme.error,
                                tooltip: 'Delete latest posted job',
                                onPressed: _lastPostedJob == null
                                    ? null
                                    : () => _confirmDeleteJob(_lastPostedJob!),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              TextField(
                  controller: _shareController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                      labelText: 'Share message',
                      border: OutlineInputBorder())),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content:
                            Text('Marketplace links shared with employers')));
                  },
                  icon: const Icon(Icons.share_outlined),
                  label: const Text('Share Candidate & Global Marketplaces'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
