import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:bliss_mobile/support/video_call_screen.dart';
import '../services/interview_service.dart';
import '../services/contract_service.dart';
import '../services/payment_service.dart';
import '../models/interview_model.dart';
import '../models/contract_model.dart';
import '../models/bank_account_model.dart';
import '../services/auth_service.dart';
import '../services/deployment_resume_service.dart';
import 'employer_chat_screen.dart';
import 'released_candidate_documents_screen.dart';

class UnifiedDeploymentScreen extends StatefulWidget {
  final String employerId;
  final String candidateId;
  final String candidateName;
  final String jobPosition;
  final String jobLocation;
  final double salary;
  final String country;
  final String companyName;
  final bool isInternational;
  final String? initialDeploymentId;
  final int initialStep;

  const UnifiedDeploymentScreen({
    super.key,
    required this.employerId,
    required this.candidateId,
    required this.candidateName,
    required this.jobPosition,
    required this.jobLocation,
    required this.salary,
    required this.country,
    this.companyName = '',
    this.isInternational = false,
    this.initialDeploymentId,
    this.initialStep = 0,
  });

  @override
  State<UnifiedDeploymentScreen> createState() =>
      _UnifiedDeploymentScreenState();
}

class _UnifiedDeploymentScreenState extends State<UnifiedDeploymentScreen> {
  static final Uri _internationalHousemaidPayPalUri = Uri.parse(
    'https://www.paypal.com/ncp/payment/ZUJ9SSYPCUP9S',
  );
  static final Uri _localDeploymentPayPalUri = Uri.parse(
    'https://www.paypal.com/ncp/payment/SB878SWMB22GL',
  );
  final _interviewService = InterviewService();
  final _contractService = ContractService();
  final _paymentService = PaymentService();
  final _authService = AuthService();
  final _resumeService = DeploymentResumeService();
  final _imagePicker = ImagePicker();

  // Step tracking
  int _currentStep = 0;
  bool _isLoading = false;
  bool _isExiting = false;
  bool _allowPop = false;
  String _statusMessage = '';
  String _deploymentId = '';
  late bool _isInternational;

  // Interview data
  String _selectedInterviewType = 'video_call';
  DateTime _interviewDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _interviewTime = TimeOfDay.now();
  String _interviewMessage = '';
  final String _interviewLocation = '';
  InterviewModel? _currentInterview;
  bool _interviewPassed = false;
  bool _interviewStarted = false;
  String _paymentReference = '';
  String? _paymentReceiptPath;
  Uint8List? _paymentReceiptBytes;
  String _paymentReceiptName = '';

  // Contract data
  String _workingHours = '';
  String _contractDuration = '2 years';
  bool _accommodation = false;
  bool _food = false;
  bool _medicalCover = false;
  bool _transportation = false;
  String _airTicketResponsibility = 'One ticket annually';
  String _overtimePolicy = '';
  int _leaveDays = 0;
  String _probationPeriod = '';
  DateTime _contractStartDate = DateTime.now();
  final String _specialTerms = '';
  ContractModel? _currentContract;

  // Payment data
  bool _paymentTermsAccepted = false;
  bool _paymentApproved = false;
  String _selectedPaymentMethod = 'bank';
  String? _paymentId;

  bool get _isInternationalHousemaid {
    final position = widget.jobPosition.toLowerCase();
    return _isInternational &&
        (RegExp(r'house\s*maid').hasMatch(position) ||
            position.contains('domestic worker') ||
            position.contains('domestic helper'));
  }

  double get _deploymentFee => _isInternational
      ? PaymentConstants.INTERNATIONAL_DEPLOYMENT_FEE_USD
      : widget.salary * PaymentConstants.LOCAL_DEPLOYMENT_FEE_PERCENTAGE;

  bool get _canPayWithPayPal => !_isInternational || _isInternationalHousemaid;

  bool get _requiresPaymentReceipt =>
      _selectedPaymentMethod == 'bank' ||
      _selectedPaymentMethod == 'bank_transfer' ||
      _selectedPaymentMethod == 'paypal';

  Future<void> _openPayPal() async {
    try {
      final amount = _deploymentFee.toStringAsFixed(2);
      await Clipboard.setData(ClipboardData(text: amount));
      final opened = await launchUrl(
        _isInternational
            ? _internationalHousemaidPayPalUri
            : _localDeploymentPayPalUri,
        mode: LaunchMode.externalApplication,
      );
      if (!opened && mounted) {
        setState(
            () => _statusMessage = 'Unable to open PayPal. Please try again.');
      } else if (mounted) {
        setState(() => _statusMessage =
            'PayPal opened. The fee amount $amount was copied; paste it into the PayPal amount field.');
      }
    } catch (error) {
      if (mounted)
        setState(() => _statusMessage = 'Unable to open PayPal: $error');
    }
  }

  // Meeting proof photos
  XFile? _employerPhoto;
  XFile? _candidatePhoto;

  // Step definitions
  List<String> get _steps => [
        'Schedule Interview',
        'Conduct Interview',
        'Review Contract Details',
        'Process Payment',
        'Generate Contract',
      ];

  @override
  void initState() {
    super.initState();
    _isInternational = widget.isInternational;
    final candidateName = widget.candidateName.trim().isEmpty
        ? 'Candidate'
        : widget.candidateName.trim();
    final jobPosition = widget.jobPosition.trim().isEmpty
        ? 'available'
        : widget.jobPosition.trim();
    _interviewMessage =
        "Hi $candidateName, I'm a family in Dubai and I'd like to interview you for a $jobPosition position. Looking forward to speaking with you.";
    _contractStartDate = DateTime.now().add(const Duration(days: 30));
    _deploymentId = widget.initialDeploymentId ?? '';
    _currentStep = widget.initialStep.clamp(0, 4).toInt();
    if (_deploymentId.isNotEmpty) _restoreDeploymentProgress();
  }

  String get _progressEmployerId {
    final employerId = widget.employerId.trim();
    return employerId.isNotEmpty
        ? employerId
        : (_authService.currentEmployer?.employerCode ?? '');
  }

  Future<void> _restoreDeploymentProgress() async {
    try {
      final saved = await _resumeService.load(_progressEmployerId);
      if (mounted && saved != null && saved.deploymentId == _deploymentId) {
        _applySavedProgress(saved);
        final interviewId = saved.formState['interviewId']?.toString() ?? '';
        if (interviewId.isNotEmpty) {
          final interviewResponse =
              await _interviewService.getInterviewDetails(interviewId);
          if (mounted && interviewResponse['success'] == true) {
            _currentInterview =
                interviewResponse['interview'] as InterviewModel?;
          }
        }
      }

      final response =
          await _interviewService.getDeploymentDetails(_deploymentId);
      final deployment = response['data'];
      if (!mounted || deployment is! Map) return;
      final isInternational = deployment['isInternational'] == true;
      setState(() {
        _isInternational = isInternational;
        if (saved == null || saved.deploymentId != _deploymentId) {
          _currentStep =
              (_deploymentStepFromResponse(deployment) ?? widget.initialStep)
                  .clamp(0, 4)
                  .toInt();
        }
      });
    } catch (error) {
      if (mounted) {
        setState(() => _statusMessage =
            'Could not refresh deployment details. Your saved progress is still available: $error');
      }
    }
  }

  int? _deploymentStepFromResponse(Map deployment) {
    final value = deployment['currentStep'] ??
        deployment['step'] ??
        deployment['deploymentStep'];
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '');
  }

  void _applySavedProgress(DeploymentProgress progress) {
    final form = progress.formState;
    final savedDate = DateTime.tryParse(
      form['interviewDate']?.toString() ?? '',
    );
    final savedTime = form['interviewTime']?.toString().split(':') ?? [];
    final hours = savedTime.isNotEmpty ? int.tryParse(savedTime[0]) : null;
    final minutes = savedTime.length > 1 ? int.tryParse(savedTime[1]) : null;
    final interviewType = form['selectedInterviewType']?.toString();
    final paymentMethod = form['selectedPaymentMethod']?.toString();

    setState(() {
      _isInternational = progress.isInternational;
      _currentStep = progress.currentStep.clamp(0, 4).toInt();
      if (savedDate != null) _interviewDate = savedDate;
      if (hours != null && minutes != null) {
        _interviewTime = TimeOfDay(hour: hours, minute: minutes);
      }
      if (['video_call', 'voice_call', 'chat_message']
          .contains(interviewType)) {
        _selectedInterviewType = interviewType!;
      }
      if (['bank', 'mobile', 'card', 'paypal'].contains(paymentMethod)) {
        _selectedPaymentMethod = paymentMethod!;
      }
      _interviewMessage =
          form['interviewMessage']?.toString() ?? _interviewMessage;
      _workingHours = form['workingHours']?.toString() ?? _workingHours;
      _accommodation = form['accommodation'] == true;
      _food = form['food'] == true;
      _medicalCover = form['medicalCover'] == true;
      _transportation = form['transportation'] == true;
      _overtimePolicy = form['overtimePolicy']?.toString() ?? _overtimePolicy;
      _leaveDays =
          int.tryParse(form['leaveDays']?.toString() ?? '') ?? _leaveDays;
      _probationPeriod =
          form['probationPeriod']?.toString() ?? _probationPeriod;
      _paymentReference =
          form['paymentReference']?.toString() ?? _paymentReference;
      _paymentReceiptName =
          form['paymentReceiptName']?.toString() ?? _paymentReceiptName;
      _paymentTermsAccepted = form['paymentTermsAccepted'] == true;
      _paymentId = form['paymentId']?.toString();
      _paymentApproved = form['paymentApproved'] == true;
      _interviewPassed = form['interviewPassed'] == true;
      _interviewStarted = form['interviewStarted'] == true;
    });
  }

  DeploymentProgress _currentProgress() => DeploymentProgress(
        employerId: _progressEmployerId,
        deploymentId: _deploymentId,
        candidateId: widget.candidateId,
        candidateName: widget.candidateName,
        jobPosition: widget.jobPosition,
        jobLocation: widget.jobLocation,
        country: widget.country,
        salary: widget.salary,
        companyName: widget.companyName,
        isInternational: _isInternational,
        currentStep: _currentStep,
        formState: {
          'selectedInterviewType': _selectedInterviewType,
          'interviewDate': _interviewDate.toIso8601String(),
          'interviewTime':
              '${_interviewTime.hour.toString().padLeft(2, '0')}:${_interviewTime.minute.toString().padLeft(2, '0')}',
          'interviewMessage': _interviewMessage,
          'workingHours': _workingHours,
          'contractDuration': _contractDuration,
          'accommodation': _accommodation,
          'food': _food,
          'medicalCover': _medicalCover,
          'transportation': _transportation,
          'airTicketResponsibility': _airTicketResponsibility,
          'overtimePolicy': _overtimePolicy,
          'leaveDays': _leaveDays,
          'probationPeriod': _probationPeriod,
          'paymentReference': _paymentReference,
          'paymentReceiptName': _paymentReceiptName,
          'selectedPaymentMethod': _selectedPaymentMethod,
          'paymentTermsAccepted': _paymentTermsAccepted,
          'paymentId': _paymentId,
          'paymentApproved': _paymentApproved,
          'interviewPassed': _interviewPassed,
          'interviewStarted': _interviewStarted,
          'interviewId': _currentInterview?.id,
        },
      );

  Future<void> _persistProgress() async {
    if (_deploymentId.isEmpty || _progressEmployerId.isEmpty) return;
    await _resumeService.save(_currentProgress());
  }

  void _queueProgressSave() {
    if (_deploymentId.isEmpty || _progressEmployerId.isEmpty) return;
    unawaited(_persistProgress().catchError((Object error) {
      if (mounted) {
        setState(() =>
            _statusMessage = 'Unable to save deployment progress: $error');
      }
    }));
  }

  Future<bool> _handleWillPop() async {
    if (_allowPop) return true;
    if (_isExiting) return false;
    await _saveAndExit();
    return false;
  }

  Future<void> _saveAndExit() async {
    if (_isExiting) return;
    _isExiting = true;
    var reminderSent = false;
    String? reminderError;

    if (_deploymentId.isNotEmpty) {
      try {
        await _persistProgress();
        await _authService.initializeAuth();
        await _resumeService.sendWhatsAppResumeReminder(
          phoneNumber: _authService.currentEmployer?.phone ?? '',
          progress: _currentProgress(),
        );
        reminderSent = true;
      } catch (error) {
        reminderError = error.toString().replaceFirst('Exception: ', '');
      }
    }

    if (!mounted) return;
    _allowPop = true;
    Navigator.of(context).pop({
      'resumable': _deploymentId.isNotEmpty,
      'resumeNotificationSent': reminderSent,
      if (reminderError != null) 'resumeNotificationError': reminderError,
    });
  }

  void _nextStep() {
    if (_currentStep < _steps.length - 1) {
      setState(() {
        _currentStep++;
        _statusMessage = '';
      });
      _queueProgressSave();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
              'Contract sent to the candidate. Bliss staff will handle any required travel documents.'),
          backgroundColor: Colors.green,
        ),
      );
      _isExiting = true;
      unawaited(_resumeService.clear(_progressEmployerId).then((_) {
        if (mounted) {
          _allowPop = true;
          Navigator.pop(context, {'completed': true});
        }
      }).catchError((Object error) {
        if (mounted) {
          setState(() => _statusMessage =
              'Deployment completed, but saved progress could not be cleared: $error');
        }
      }));
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
        _statusMessage = '';
      });
      _queueProgressSave();
    }
  }

  // STEP 0: Schedule Interview
  Future<void> _scheduleInterview() async {
    if (_interviewMessage.isEmpty) {
      setState(
          () => _statusMessage = 'Please enter a message for the interview');
      return;
    }

    setState(() => _isLoading = true);
    try {
      if (_deploymentId.isEmpty) {
        final deploymentResult = await _interviewService.createDeployment(
          candidateId: widget.candidateId,
          candidateName: widget.candidateName,
          candidateCountry: widget.country,
          jobPosition: widget.jobPosition,
          isInternational: _isInternational,
        );
        if (deploymentResult['success'] != true) {
          setState(() => _statusMessage = deploymentResult['error'] ??
              'Unable to create the deployment record');
          return;
        }
        final deployment = deploymentResult['data'];
        _deploymentId = deployment?['deploymentId']?.toString() ?? '';
        if (_deploymentId.isEmpty) {
          setState(() => _statusMessage =
              'The server did not return a deployment identifier');
          return;
        }
        await _persistProgress();
      }
      final result = await _interviewService.requestInterview(
        candidateId: widget.candidateId,
        deploymentId: _deploymentId,
        interviewType: _selectedInterviewType,
        interviewDate: _interviewDate.toIso8601String().split('T')[0],
        interviewTime:
            '${_interviewTime.hour.toString().padLeft(2, '0')}:${_interviewTime.minute.toString().padLeft(2, '0')}',
        message: _interviewMessage,
        location: null,
      );

      if (result['success'] == true) {
        setState(() {
          _currentInterview = result['interview'];
          _statusMessage = 'Interview scheduled successfully!';
        });
        await Future.delayed(const Duration(seconds: 1));
        _nextStep();
      } else {
        setState(() =>
            _statusMessage = result['error'] ?? 'Failed to schedule interview');
      }
    } catch (e) {
      setState(() => _statusMessage = 'Error: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // STEP 1: Start the scheduled interview, then record its result.
  Future<void> _startInterview() async {
    if (_currentInterview == null) {
      setState(() => _statusMessage = 'Schedule the interview first');
      return;
    }

    final startResult =
        await _interviewService.startInterview(_currentInterview!.id);
    if (!mounted) return;
    if (startResult['success'] != true) {
      setState(() => _statusMessage =
          startResult['error'] ?? 'Unable to start the interview');
      return;
    }
    final startedInterview = startResult['interview'] as InterviewModel?;
    if (startedInterview != null) _currentInterview = startedInterview;
    final channelName = _currentInterview!.channelName;
    final token = _currentInterview!.agoraToken ?? '';
    if ((_selectedInterviewType == 'video_call' ||
            _selectedInterviewType == 'voice_call') &&
        channelName != null &&
        channelName.isNotEmpty) {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => VideoCallScreen(
            channelName: channelName,
            token: token,
            appId: _currentInterview!.rtcAppId,
            videoEnabled: isVideoInterviewType(_selectedInterviewType),
          ),
        ),
      );
    } else if (_selectedInterviewType == 'chat_message') {
      if (_currentInterview!.chatChannelId?.trim().isNotEmpty != true) {
        setState(() => _statusMessage =
            'This interview does not have a chat conversation yet. Please try again or contact support.');
        return;
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Interview room is not ready yet.')),
      );
      return;
    }

    if (!mounted) return;
    setState(() => _interviewStarted = true);
    _queueProgressSave();
  }

  void _recordInterviewResult(bool passed) async {
    if (!_interviewStarted) {
      setState(() =>
          _statusMessage = 'Start the interview before recording a result');
      return;
    }
    if (_currentInterview == null) {
      setState(() => _statusMessage = 'No interview found');
      return;
    }

    setState(() => _isLoading = true);
    try {
      final result = await _interviewService.recordInterviewResult(
        interviewId: _currentInterview!.id,
        result: passed ? 'pass' : 'fail',
        remarks: passed
            ? 'Candidate qualified'
            : 'Candidate did not meet requirements',
      );

      if (result['success'] == true) {
        setState(() {
          _interviewPassed = passed;
          _statusMessage = result['message'];
        });
        _queueProgressSave();
        await Future.delayed(const Duration(seconds: 1));
        if (passed) {
          _nextStep();
        } else {
          // Interview failed - show message and allow rescheduling
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Interview Failed'),
              content: const Text(
                  'The candidate did not pass this interview. You can schedule another interview or end this process.'),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    setState(() => _currentStep = 0);
                    _queueProgressSave();
                  },
                  child: const Text('Schedule Another'),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pop(context);
                  },
                  child: const Text('End Process'),
                ),
              ],
            ),
          );
        }
      } else {
        setState(() =>
            _statusMessage = result['error'] ?? 'Failed to record result');
      }
    } catch (e) {
      setState(() => _statusMessage = 'Error: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // STEP 2: Confirm deployment start (info screen)
  void _confirmDeploymentStart() {
    _nextStep();
  }

  // STEP 3: Review & Adjust Contract Details
  void _proceedToPayment() {
    if (_workingHours.isEmpty ||
        _contractDuration.isEmpty ||
        _airTicketResponsibility.isEmpty ||
        _overtimePolicy.isEmpty ||
        _probationPeriod.isEmpty) {
      setState(() => _statusMessage = 'Please fill in all contract details');
      return;
    }
    _nextStep();
  }

  // STEP 4: Process Payment
  Future<void> _pickPaymentReceipt() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      withData: true,
    );
    final file = result?.files.single;
    if (file == null ||
        (file.bytes == null &&
            (file.path == null || file.path!.trim().isEmpty))) {
      if (result != null && mounted) {
        setState(() => _statusMessage = 'Please select a receipt file');
      }
      return;
    }
    setState(() {
      _paymentReceiptPath = file.path;
      _paymentReceiptBytes = file.bytes;
      _paymentReceiptName = file.name;
      _statusMessage = '';
    });
    _queueProgressSave();
  }

  Future<void> _processPayment() async {
    if (_paymentReference.trim().isEmpty) {
      setState(() => _statusMessage = _selectedPaymentMethod == 'mobile'
          ? 'Enter the M-Pesa transaction reference code'
          : 'Enter the payment reference');
      return;
    }
    if (_requiresPaymentReceipt &&
        _paymentReceiptBytes == null &&
        (_paymentReceiptPath == null || _paymentReceiptPath!.trim().isEmpty)) {
      setState(() => _statusMessage =
          'Upload the payment receipt and enter the payment reference');
      return;
    }
    if (!_paymentTermsAccepted) {
      setState(
          () => _statusMessage = 'Please accept payment terms and conditions');
      return;
    }

    setState(() => _isLoading = true);
    try {
      String? receiptUrl;
      if (_requiresPaymentReceipt) {
        final receiptUpload = await _paymentService.uploadDeploymentReceipt(
          filePath: _paymentReceiptPath,
          fileBytes: _paymentReceiptBytes,
          fileName: _paymentReceiptName,
        );
        if (receiptUpload['success'] != true) {
          setState(() => _statusMessage =
              receiptUpload['error'] ?? 'Failed to upload payment receipt');
          return;
        }
        final receiptData = receiptUpload['data'];
        receiptUrl = (receiptUpload['url'] ??
                receiptUpload['previewUrl'] ??
                (receiptData is Map<String, dynamic>
                    ? receiptData['url']
                    : null))
            ?.toString();
        if (receiptUrl == null || receiptUrl.isEmpty) {
          setState(() =>
              _statusMessage = 'Receipt upload did not return a file URL');
          return;
        }
      }

      final result = await _paymentService.processDeploymentPayment(
        deploymentId: _deploymentId,
        amount: _deploymentFee,
        paymentMethod: _selectedPaymentMethod == 'paypal'
            ? 'paypal'
            : _selectedPaymentMethod,
        grossSalary: widget.salary,
        candidateName: widget.candidateName,
        referenceNumber: _paymentReference.trim(),
        receiptUrl: receiptUrl,
        isInternational: _isInternational,
      );

      if (result['success'] == true) {
        final payment = result['payment'];
        final deployment = result['deployment'];
        final paymentStatusValue = (payment is Map<String, dynamic>
                ? payment['paymentStatus'] ?? payment['status']
                : null) ??
            (deployment is Map<String, dynamic>
                ? deployment['paymentStatus']
                : null) ??
            result['paymentStatus'] ??
            result['status'];
        final paymentStatus = paymentStatusValue?.toString().toLowerCase();
        final paymentApproved = paymentStatus == 'approved' ||
            paymentStatus == 'verified' ||
            paymentStatus == 'completed';

        final submittedPaymentId = result['paymentId'] ??
            (payment is Map<String, dynamic>
                ? (payment['paymentId'] ?? payment['id'] ?? payment['_id'])
                : null);
        if (submittedPaymentId != null) {
          _paymentId = submittedPaymentId.toString();
        }

        if (!paymentApproved) {
          setState(() => _statusMessage =
              'Payment submitted and awaiting approval. Candidate documents remain locked until payment is approved.');
          _queueProgressSave();
          return;
        }

        setState(() {
          _paymentId = result['paymentId'];
          _paymentApproved = true;
          _statusMessage = 'Payment processed successfully!';
        });
        final releasedDocuments =
            await _paymentService.getReleasedCandidateDocuments(_deploymentId);
        if (releasedDocuments['success'] != true) {
          setState(() => _statusMessage = releasedDocuments['error'] ??
              'Payment approved, but candidate documents could not be released');
          return;
        }
        if (!mounted) return;
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ReleasedCandidateDocumentsScreen(
              candidateName: widget.candidateName,
              data: Map<String, dynamic>.from(releasedDocuments['data'] as Map),
            ),
          ),
        );
        if (!mounted) return;
        await Future.delayed(const Duration(seconds: 1));
        _nextStep();
      } else {
        setState(() =>
            _statusMessage = result['error'] ?? 'Payment processing failed');
      }
    } catch (e) {
      setState(() => _statusMessage = 'Error: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _refreshPaymentApproval() async {
    if (_deploymentId.isEmpty) {
      setState(
          () => _statusMessage = 'No deployment was found to refresh');
      return;
    }
    setState(() => _isLoading = true);
    try {
      final paymentApproved =
          await _paymentService.isDeploymentPaymentApproved(_deploymentId);
      if (paymentApproved) {
        _paymentApproved = true;
        setState(() => _statusMessage =
            'Payment approved. Candidate documents are now available.');
        final releasedDocuments =
            await _paymentService.getReleasedCandidateDocuments(_deploymentId);
        if (releasedDocuments['success'] != true) {
          setState(() => _statusMessage = releasedDocuments['error'] ??
              'Payment approved, but candidate documents could not be released');
          return;
        }
        if (!mounted) return;
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ReleasedCandidateDocumentsScreen(
              candidateName: widget.candidateName,
              data: Map<String, dynamic>.from(releasedDocuments['data'] as Map),
            ),
          ),
        );
        if (mounted) _nextStep();
      } else {
        setState(
            () => _statusMessage = 'Payment is still awaiting staff approval.');
      }
    } catch (e) {
      setState(() => _statusMessage = 'Unable to refresh payment approval: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // STEP 5: Generate Contract
  Future<void> _generateContract() async {
    setState(() => _isLoading = true);
    try {
      final result = await _contractService.generateContract(
        deploymentId: _deploymentId,
        companyName: widget.companyName,
        jobDescription: widget.jobPosition,
        candidateId: widget.candidateId,
        jobPosition: widget.jobPosition,
        country: widget.country,
        salary: widget.salary,
        currency: _isInternational ? 'USD' : 'KES',
        workingHours: _workingHours,
        contractDuration: _contractDuration,
        accommodation: _accommodation,
        food: _food,
        medicalCover: _medicalCover,
        transportation: _transportation,
        airTicketResponsibility: _airTicketResponsibility,
        overtimePolicy: _overtimePolicy,
        leaveDays: _leaveDays,
        probationPeriod: _probationPeriod,
        contractStartDate: _contractStartDate.toIso8601String().split('T')[0],
        specialTerms: _specialTerms,
      );

      if (result['success'] == true) {
        final contract = result['contract'];
        final contractId = contract is ContractModel
            ? contract.id
            : contract is Map<String, dynamic>
                ? (contract['id'] ?? contract['_id'] ?? contract['contractId'])
                    .toString()
                : '';
        if (contractId.isNotEmpty) {
          final sendResult =
              await _contractService.sendContractToCandidate(contractId);
          if (sendResult['success'] != true) {
            setState(() => _statusMessage = sendResult['error'] ??
                'Contract generated but could not be sent to candidate');
            return;
          }
        }
        setState(() {
          _currentContract = result['contract'];
          _statusMessage = 'Contract generated and sent to candidate!';
        });
        await Future.delayed(const Duration(seconds: 1));
        _nextStep();
      } else {
        setState(() =>
            _statusMessage = result['error'] ?? 'Failed to generate contract');
      }
    } catch (e) {
      setState(() => _statusMessage = 'Error: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // STEP 8: Upload Meeting Proof Photos
  Future<void> _uploadPhoto(bool isEmployer) async {
    try {
      final pickedFile =
          await _imagePicker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        setState(() {
          if (isEmployer) {
            _employerPhoto = pickedFile;
          } else {
            _candidatePhoto = pickedFile;
          }
          _statusMessage = 'Photo uploaded: ${pickedFile.name}';
        });
      }
    } catch (e) {
      setState(() => _statusMessage = 'Error uploading photo: $e');
    }
  }

  void _proceedToActivation() {
    if (_employerPhoto == null || _candidatePhoto == null) {
      setState(() =>
          _statusMessage = 'Please upload both employer and candidate photos');
      return;
    }
    _nextStep();
  }

  // STEP 9: Activate Contract
  Future<void> _activateContract() async {
    if (_currentContract == null) {
      setState(() => _statusMessage = 'No contract found');
      return;
    }

    setState(() => _isLoading = true);
    try {
      // In a real app, call the API to activate the contract
      // For now, we'll simulate success
      setState(() => _statusMessage =
          'Contract activated successfully! Deployment complete!');
      await Future.delayed(const Duration(seconds: 2));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Deployment process completed successfully!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
        await _resumeService.clear(_progressEmployerId);
        _isExiting = true;
        _allowPop = true;
        Navigator.pop(context, {'success': true});
      }
    } catch (e) {
      setState(() => _statusMessage = 'Error: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _authService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _handleWillPop,
      child: Scaffold(
        backgroundColor: const Color(0xFF041923),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            tooltip: 'Save and exit',
            icon: const Icon(Icons.arrow_back),
            onPressed: _saveAndExit,
          ),
          title: const Text('Unified Deployment Process'),
          centerTitle: true,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildProgressIndicator(),
                const SizedBox(height: 24),
                _buildStepContent(),
                const SizedBox(height: 24),
                _buildNavigationButtons(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProgressIndicator() {
    const stepIcons = [
      Icons.event_available_rounded,
      Icons.video_call_rounded,
      Icons.payments_rounded,
      Icons.description_rounded,
      Icons.assignment_turned_in_rounded,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Deployment roadmap',
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 12,
              ),
            ),
            const Spacer(),
            Text(
              'Step ${_currentStep + 1} of ${_steps.length}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: List.generate(_steps.length, (index) {
              final isCurrent = index == _currentStep;
              final isComplete = index < _currentStep;

              return Row(
                children: [
                  Column(
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: isCurrent || isComplete
                            ? Colors.green
                            : Colors.white.withOpacity(0.12),
                        child: Icon(
                          isComplete ? Icons.check_rounded : stepIcons[index],
                          color: isCurrent || isComplete
                              ? Colors.white
                              : Colors.white54,
                          size: 18,
                        ),
                      ),
                      const SizedBox(height: 6),
                      SizedBox(
                        width: 92,
                        child: Text(
                          _steps[index],
                          textAlign: TextAlign.center,
                          maxLines: 3,
                          softWrap: true,
                          overflow: TextOverflow.visible,
                          style: TextStyle(
                            color: isCurrent || isComplete
                                ? Colors.white
                                : Colors.white60,
                            fontSize: 10,
                            fontWeight:
                                isCurrent ? FontWeight.bold : FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (index < _steps.length - 1)
                    Container(
                      width: 28,
                      height: 2,
                      margin: const EdgeInsets.only(bottom: 28),
                      color:
                          index < _currentStep ? Colors.green : Colors.white24,
                    ),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildStepContent() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_currentStep == 0) _buildScheduleInterviewStep(),
          if (_currentStep == 1) _buildConductInterviewStep(),
          if (_currentStep == 2) _buildContractDetailsStep(),
          if (_currentStep == 3) _buildPaymentStep(),
          if (_currentStep == 4) _buildGenerateContractStep(),
        ],
      ),
    );
  }

  Widget _buildScheduleInterviewStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Schedule Interview with ${widget.candidateName}',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        InputDecorator(
          decoration: InputDecoration(
            labelText: 'Interview Type',
            labelStyle: const TextStyle(color: Colors.white70),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            filled: true,
            fillColor: Colors.white.withOpacity(0.05),
          ),
          child: InkWell(
            onTap: _selectInterviewType,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _interviewTypeLabel(_selectedInterviewType),
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                const Icon(Icons.arrow_drop_down, color: Colors.white70),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        TextFormField(
          readOnly: true,
          controller: TextEditingController(
            text: _interviewTimeLabel(context),
          ),
          decoration: InputDecoration(
            labelText: 'Interview Time',
            labelStyle: const TextStyle(color: Colors.white70),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            filled: true,
            fillColor: Colors.white.withOpacity(0.05),
          ),
          style: const TextStyle(color: Colors.white),
          onTap: () async {
            final time = await showTimePicker(
              context: context,
              initialTime: _interviewTime,
            );
            if (time != null) {
              setState(() => _interviewTime = time);
              _queueProgressSave();
            }
          },
        ),
        const SizedBox(height: 16),
        TextFormField(
          onChanged: (value) => _interviewDate = DateTime(
            _interviewDate.year,
            _interviewDate.month,
            _interviewDate.day,
          ),
          decoration: InputDecoration(
            labelText: 'Interview Date',
            labelStyle: const TextStyle(color: Colors.white70),
            hintText: _interviewDate.toString().split(' ')[0],
            hintStyle: const TextStyle(color: Colors.white70),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            filled: true,
            fillColor: Colors.white.withOpacity(0.05),
          ),
          style: const TextStyle(color: Colors.white),
          readOnly: true,
          onTap: () async {
            final date = await showDatePicker(
              context: context,
              initialDate: _interviewDate,
              firstDate: DateTime.now(),
              lastDate: DateTime.now().add(const Duration(days: 90)),
            );
            if (date != null) {
              setState(() => _interviewDate = date);
              _queueProgressSave();
            }
          },
        ),
        const SizedBox(height: 16),
        TextFormField(
          initialValue: _interviewMessage,
          onChanged: (value) {
            _interviewMessage = value;
            _queueProgressSave();
          },
          decoration: InputDecoration(
            labelText: 'Interview Message',
            labelStyle: const TextStyle(color: Colors.white70),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            filled: true,
            fillColor: Colors.white.withOpacity(0.05),
          ),
          style: const TextStyle(color: Colors.white),
          maxLines: 3,
        ),
        if (_selectedInterviewType == 'video_call' ||
            _selectedInterviewType == 'voice_call' ||
            _selectedInterviewType == 'chat_message') ...[
          const SizedBox(height: 16),
          const Text(
            'The interview will be conducted directly inside the Bliss Connect portal.',
            style: TextStyle(color: Colors.white70),
          ),
        ],
        if (_statusMessage.isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _statusMessage.contains('successfully')
                  ? Colors.green.withOpacity(0.2)
                  : Colors.red.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: _statusMessage.contains('successfully')
                    ? Colors.green
                    : Colors.red,
              ),
            ),
            child: Text(
              _statusMessage,
              style: TextStyle(
                color: _statusMessage.contains('successfully')
                    ? Colors.green
                    : Colors.red,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _selectInterviewType() async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.grey[900],
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final type in ['video_call', 'voice_call', 'chat_message'])
              ListTile(
                title: Text(
                  _interviewTypeLabel(type),
                  style: const TextStyle(color: Colors.white),
                ),
                trailing: type == _selectedInterviewType
                    ? const Icon(Icons.check, color: Colors.greenAccent)
                    : null,
                onTap: () => Navigator.of(context).pop(type),
              ),
          ],
        ),
      ),
    );
    if (selected == null || !mounted) return;
    setState(() => _selectedInterviewType = selected);
    _queueProgressSave();
  }

  String _interviewTypeLabel(String value) =>
      value.replaceAll('_', ' ').toUpperCase();

  String _interviewTimeLabel(BuildContext context) {
    final dubaiTime = _interviewTime.format(context);
    final kenyaTime = TimeOfDay(
      hour: (_interviewTime.hour + 23) % 24,
      minute: _interviewTime.minute,
    ).format(context);
    return '$dubaiTime Dubai Time ($kenyaTime Kenya Time)';
  }

  Widget _buildConductInterviewStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Interview Results',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.blue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.blue.withOpacity(0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Candidate: ${widget.candidateName}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Position: ${widget.jobPosition}',
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 8),
              if (_currentInterview != null)
                Text(
                  'Scheduled: ${_currentInterview!.interviewDate.toString().split(' ')[0]} at ${_currentInterview!.interviewTime}',
                  style: const TextStyle(color: Colors.white70),
                ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _isLoading ? null : _startInterview,
            icon: const Icon(Icons.play_arrow),
            label: Text(
                _interviewStarted ? 'Interview Started' : 'Start Interview'),
          ),
        ),
        if (_interviewStarted &&
            _selectedInterviewType == 'chat_message' &&
            _currentInterview?.chatChannelId?.trim().isNotEmpty == true) ...[
          const SizedBox(height: 16),
          Text(
            'Interview chat with ${widget.candidateName}',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 420,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: ColoredBox(
                color: Theme.of(context).colorScheme.surface,
                child: EmployerConversationScreen(
                  embedded: true,
                  conversationId: _currentInterview!.chatChannelId!.trim(),
                  employerId: widget.employerId,
                  candidateId: widget.candidateId,
                  candidateName: widget.candidateName,
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: 24),
        Text(
          'Did the candidate pass the interview?',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed:
                    _isLoading ? null : () => _recordInterviewResult(true),
                icon: const Icon(Icons.check_circle),
                label: const Text('Passed'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed:
                    _isLoading ? null : () => _recordInterviewResult(false),
                icon: const Icon(Icons.cancel),
                label: const Text('Failed'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ),
        if (_statusMessage.isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _statusMessage,
              style: const TextStyle(color: Colors.orange),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildStartDeploymentStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Start Deployment Process',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.green.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.green.withOpacity(0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.check_circle, color: Colors.green, size: 32),
              const SizedBox(height: 12),
              const Text(
                'Candidate has passed the interview!',
                style: TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Ready to proceed with deployment:\n\n✓ Review & adjust contract details\n✓ Process payment\n✓ Generate contract\n\nBliss staff will handle any required travel documents.',
                style: const TextStyle(
                  color: Colors.white70,
                  height: 1.6,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildContractDetailsStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Contract Details for ${widget.candidateName}',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        TextFormField(
          initialValue: _workingHours,
          onChanged: (value) {
            _workingHours = value;
            _queueProgressSave();
          },
          decoration: InputDecoration(
            labelText: 'Working Hours (e.g., 8-5 Monday-Friday)',
            labelStyle: const TextStyle(color: Colors.white70),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            filled: true,
            fillColor: Colors.white.withOpacity(0.05),
          ),
          style: const TextStyle(color: Colors.white),
        ),
        const SizedBox(height: 12),
        TextFormField(
          initialValue: _contractDuration,
          readOnly: true,
          decoration: InputDecoration(
            labelText: 'Contract Duration',
            labelStyle: const TextStyle(color: Colors.white70),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            filled: true,
            fillColor: Colors.white.withOpacity(0.05),
          ),
          style: const TextStyle(color: Colors.white),
        ),
        const SizedBox(height: 12),
        TextFormField(
          initialValue: _airTicketResponsibility,
          readOnly: true,
          decoration: InputDecoration(
            labelText: 'Annual Flight Benefit',
            labelStyle: const TextStyle(color: Colors.white70),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            filled: true,
            fillColor: Colors.white.withOpacity(0.05),
          ),
          style: const TextStyle(color: Colors.white),
        ),
        const SizedBox(height: 12),
        TextFormField(
          initialValue: _overtimePolicy,
          onChanged: (value) {
            _overtimePolicy = value;
            _queueProgressSave();
          },
          decoration: InputDecoration(
            labelText: 'Overtime Policy',
            labelStyle: const TextStyle(color: Colors.white70),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            filled: true,
            fillColor: Colors.white.withOpacity(0.05),
          ),
          style: const TextStyle(color: Colors.white),
        ),
        const SizedBox(height: 12),
        TextFormField(
          initialValue: _leaveDays == 0 ? '' : '$_leaveDays',
          onChanged: (value) {
            setState(() => _leaveDays = int.tryParse(value) ?? 0);
            _queueProgressSave();
          },
          decoration: InputDecoration(
            labelText: 'Leave Days Per Year',
            labelStyle: const TextStyle(color: Colors.white70),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            filled: true,
            fillColor: Colors.white.withOpacity(0.05),
          ),
          style: const TextStyle(color: Colors.white),
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 12),
        TextFormField(
          initialValue: _probationPeriod,
          onChanged: (value) {
            _probationPeriod = value;
            _queueProgressSave();
          },
          decoration: InputDecoration(
            labelText: 'Probation Period (e.g., 3 months)',
            labelStyle: const TextStyle(color: Colors.white70),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            filled: true,
            fillColor: Colors.white.withOpacity(0.05),
          ),
          style: const TextStyle(color: Colors.white),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Checkbox(
              value: _accommodation,
              onChanged: (value) {
                setState(() => _accommodation = value!);
                _queueProgressSave();
              },
              fillColor: WidgetStateProperty.all(Colors.green),
            ),
            const Text('Accommodation Provided',
                style: TextStyle(color: Colors.white70)),
          ],
        ),
        Row(
          children: [
            Checkbox(
              value: _food,
              onChanged: (value) {
                setState(() => _food = value!);
                _queueProgressSave();
              },
              fillColor: WidgetStateProperty.all(Colors.green),
            ),
            const Text('Food Provided',
                style: TextStyle(color: Colors.white70)),
          ],
        ),
        Row(
          children: [
            Checkbox(
              value: _medicalCover,
              onChanged: (value) {
                setState(() => _medicalCover = value!);
                _queueProgressSave();
              },
              fillColor: WidgetStateProperty.all(Colors.green),
            ),
            const Text('Medical Cover',
                style: TextStyle(color: Colors.white70)),
          ],
        ),
        Row(
          children: [
            Checkbox(
              value: _transportation,
              onChanged: (value) {
                setState(() => _transportation = value!);
                _queueProgressSave();
              },
              fillColor: WidgetStateProperty.all(Colors.green),
            ),
            const Text('Transportation',
                style: TextStyle(color: Colors.white70)),
          ],
        ),
        if (_statusMessage.isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _statusMessage,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPaymentStep() {
    final deploymentFee = _deploymentFee;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Process Deployment Payment',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        if (_requiresPaymentReceipt) ...[
          OutlinedButton.icon(
            onPressed: _isLoading ? null : _pickPaymentReceipt,
            icon: const Icon(Icons.upload_file),
            label: Text(_paymentReceiptName.isEmpty
                ? 'Upload Payment Receipt (PDF or image)'
                : 'Receipt: $_paymentReceiptName'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: Colors.white54),
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
            ),
          ),
        ],
        if (_requiresPaymentReceipt &&
            _paymentReceiptPath == null &&
            _paymentReceiptBytes == null &&
            _paymentReceiptName.isNotEmpty) ...[
          const SizedBox(height: 8),
          const Text(
            'Select this receipt again to continue on this device.',
            style: TextStyle(color: Colors.white70),
          ),
        ],
        const SizedBox(height: 16),
        TextFormField(
          initialValue: _paymentReference,
          onChanged: (value) {
            _paymentReference = value;
            _queueProgressSave();
          },
          decoration: InputDecoration(
            labelText: _selectedPaymentMethod == 'mobile'
                ? 'M-Pesa transaction reference code'
                : 'Payment reference',
            hintText: _selectedPaymentMethod == 'mobile'
                ? 'Enter the M-Pesa transaction code'
                : 'Enter the reference from your payment',
            labelStyle: const TextStyle(color: Colors.white70),
            hintStyle: const TextStyle(color: Colors.white54),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            filled: true,
            fillColor: Colors.white.withOpacity(0.05),
          ),
          style: const TextStyle(color: Colors.white),
          maxLines: 2,
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.amber.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.amber.withOpacity(0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Deployment Fee Breakdown',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Salary:',
                      style: TextStyle(color: Colors.white70)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${_isInternational ? PaymentConstants.CURRENCY_USD : PaymentConstants.CURRENCY_KES} ${widget.salary.toStringAsFixed(2)}',
                      textAlign: TextAlign.end,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Fee Rate:',
                      style: TextStyle(color: Colors.white70)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _isInternational
                          ? 'Fixed international deployment fee'
                          : '${(PaymentConstants.LOCAL_DEPLOYMENT_FEE_PERCENTAGE * 100).toStringAsFixed(0)}%',
                      textAlign: TextAlign.end,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
              const Divider(color: Colors.white30, height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Fee:',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${_isInternational ? PaymentConstants.CURRENCY_USD : PaymentConstants.CURRENCY_KES} ${deploymentFee.toStringAsFixed(2)}',
                      textAlign: TextAlign.end,
                      style: const TextStyle(
                        color: Colors.amber,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          initialValue: _selectedPaymentMethod,
          dropdownColor: Colors.grey[900],
          onChanged: (value) {
            setState(() => _selectedPaymentMethod = value!);
            _queueProgressSave();
          },
          items: [
            'bank',
            'mobile',
            'card',
            if (_canPayWithPayPal) 'paypal',
          ]
              .map((e) => DropdownMenuItem(
                    value: e,
                    child: Text(e.toUpperCase()),
                  ))
              .toList(),
          decoration: InputDecoration(
            labelText: 'Payment Method',
            labelStyle: const TextStyle(color: Colors.white70),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            filled: true,
            fillColor: Colors.white.withOpacity(0.05),
          ),
          style: const TextStyle(color: Colors.white),
        ),
        if (_canPayWithPayPal && _selectedPaymentMethod == 'paypal') ...[
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isLoading ? null : _openPayPal,
              icon: const Icon(Icons.open_in_new),
              label: Text(_isInternational
                  ? 'Pay international housemaid fee with PayPal'
                  : 'Pay local deployment fee with PayPal'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF003087),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'PayPal will ask you to enter the amount. The calculated fee (${_isInternational ? PaymentConstants.CURRENCY_USD : PaymentConstants.CURRENCY_KES} ${_deploymentFee.toStringAsFixed(2)}) has been copied so you can paste it at checkout. After paying, upload your receipt and paste the payment reference message above for staff verification.',
            style: TextStyle(color: Colors.white70),
          ),
        ],
        const SizedBox(height: 16),
        Row(
          children: [
            Checkbox(
              value: _paymentTermsAccepted,
              onChanged: (value) {
                setState(() => _paymentTermsAccepted = value!);
                _queueProgressSave();
              },
              fillColor: WidgetStateProperty.all(Colors.green),
            ),
            Expanded(
              child: Text(
                'I agree to the deployment fee terms and conditions',
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ),
          ],
        ),
        if (_paymentId != null && !_paymentApproved) ...[
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _isLoading ? null : _refreshPaymentApproval,
              icon: const Icon(Icons.refresh),
              label: const Text('Refresh Payment Approval'),
            ),
          ),
        ],
        if (_statusMessage.isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _statusMessage.contains('successfully')
                  ? Colors.green.withOpacity(0.2)
                  : Colors.red.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _statusMessage,
              style: TextStyle(
                color: _statusMessage.contains('successfully')
                    ? Colors.green
                    : Colors.red,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildGenerateContractStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Generate Employment Contract',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.blue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.blue.withOpacity(0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.description, color: Colors.blue, size: 32),
              const SizedBox(height: 12),
              const Text(
                'Contract Information',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              _buildContractInfoRow('Candidate', widget.candidateName),
              _buildContractInfoRow('Position', widget.jobPosition),
              _buildContractInfoRow('Location', widget.country),
              _buildContractInfoRow(
                  'Salary', 'USD ${widget.salary.toStringAsFixed(2)}'),
              _buildContractInfoRow('Working Hours',
                  _workingHours.isEmpty ? 'Not set' : _workingHours),
              _buildContractInfoRow('Duration',
                  _contractDuration.isEmpty ? 'Not set' : _contractDuration),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Once generated, the contract will be sent to the candidate for review and signature.',
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
        if (_statusMessage.isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _statusMessage.contains('successfully')
                  ? Colors.green.withOpacity(0.2)
                  : Colors.red.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _statusMessage,
              style: TextStyle(
                color: _statusMessage.contains('successfully')
                    ? Colors.green
                    : Colors.red,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildMeetingProofStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Upload Meeting Proof Photos',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Both employer and candidate must upload a photo showing that they have met in person.',
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Employer Photo',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              if (_employerPhoto == null)
                ElevatedButton.icon(
                  onPressed: () => _uploadPhoto(true),
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Upload Employer Photo'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle, color: Colors.green),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _employerPhoto!.name,
                          style: const TextStyle(color: Colors.white),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Candidate Photo',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              if (_candidatePhoto == null)
                ElevatedButton.icon(
                  onPressed: () => _uploadPhoto(false),
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Upload Candidate Photo'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle, color: Colors.green),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _candidatePhoto!.name,
                          style: const TextStyle(color: Colors.white),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        if (_statusMessage.isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _statusMessage,
              style: const TextStyle(color: Colors.orange),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildActivateContractStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Activate Employment Contract',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.green.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.green.withOpacity(0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.verified, color: Colors.green, size: 32),
              const SizedBox(height: 12),
              const Text(
                'Final Step - Contract Activation',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Interview passed\nPayment processed\nContract generated\n\nBliss staff will handle any required travel documents before activation.',
                style: TextStyle(
                  color: Colors.white70,
                  height: 1.6,
                ),
              ),
            ],
          ),
        ),
        if (_statusMessage.isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _statusMessage.contains('successfully')
                  ? Colors.green.withOpacity(0.2)
                  : Colors.red.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _statusMessage,
              style: TextStyle(
                color: _statusMessage.contains('successfully')
                    ? Colors.green
                    : Colors.red,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildNavigationButtons() {
    return Row(
      children: [
        if (_currentStep > 0)
          Expanded(
            child: OutlinedButton(
              onPressed: _previousStep,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                side: const BorderSide(color: Colors.white30),
              ),
              child: const Text('Back'),
            ),
          ),
        if (_currentStep > 0) const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: _isLoading ? null : _getStepAction(),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            child: _isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Text(_getStepButtonLabel()),
          ),
        ),
      ],
    );
  }

  VoidCallback? _getStepAction() {
    switch (_currentStep) {
      case 0:
        return _scheduleInterview;
      case 1:
        return null; // Handled by pass/fail buttons
      case 2:
        return _proceedToPayment;
      case 3:
        return _processPayment;
      case 4:
        return _generateContract;
      default:
        return null;
    }
  }

  String _getStepButtonLabel() {
    switch (_currentStep) {
      case 0:
        return 'Schedule Interview';
      case 1:
        return 'Review Interview Result Above';
      case 2:
        return 'Review Contract & Proceed';
      case 3:
        return 'Submit Payment for Review';
      case 4:
        return 'Generate Contract';
      default:
        return 'Next';
    }
  }

  Widget _buildContractInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white70),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
