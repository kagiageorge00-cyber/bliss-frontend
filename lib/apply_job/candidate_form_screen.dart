import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:bliss_mobile/services/api_client.dart';
import 'package:bliss_mobile/screens/widgets/document_preview.dart';
import 'apply_job_theme.dart';

class CandidateFormScreen extends StatefulWidget {
  final String? candidateId;
  final String? phone;
  final bool? isInternational;

  const CandidateFormScreen({
    super.key,
    this.candidateId,
    this.phone,
    this.isInternational,
  });

  static bool isInternationalFromRequest({
    required bool? widgetFlag,
    Map<String, dynamic>? data,
  }) =>
      applicationTypeFromRequest(widgetFlag: widgetFlag, data: data) ?? false;

  static bool? applicationTypeFromRequest({
    required bool? widgetFlag,
    Map<String, dynamic>? data,
  }) {
    if (widgetFlag != null) return widgetFlag;

    final payload = data ?? const <String, dynamic>{};
    final jobType = payload['jobType']?.toString().trim().toLowerCase() ?? '';
    final applicationType =
        payload['applicationType']?.toString().trim().toLowerCase() ?? '';
    final visaOption =
        payload['visaOption']?.toString().trim().toLowerCase() ?? '';
    final destinationCountry =
        payload['destinationCountry']?.toString().trim() ?? '';
    final jobPosition =
        payload['jobPosition']?.toString().trim().toLowerCase() ?? '';

    final storedInternational = payload['isInternational'];
    if (storedInternational == true ||
        storedInternational?.toString().toLowerCase() == 'true') {
      return true;
    }

    if (jobType.contains('international') ||
        applicationType.contains('international') ||
        visaOption.contains('international') ||
        jobPosition.contains('international') ||
        destinationCountry.isNotEmpty ||
        payload['countryOfDestination']?.toString().trim().isNotEmpty == true) {
      return true;
    }

    if (jobType.contains('local') ||
        applicationType.contains('local') ||
        jobPosition.contains('local')) {
      return false;
    }

    return null;
  }

  static bool hasApprovedPayment(Map<String, dynamic> response) {
    if (response['paymentValid'] == true) return true;

    final paymentStatus = response['payment'] is Map
        ? (response['payment'] as Map)['status']
        : response['paymentStatus'];
    return const {'approved', 'paid', 'completed'}
        .contains(paymentStatus?.toString().trim().toLowerCase());
  }

  @override
  State<CandidateFormScreen> createState() => _CandidateFormScreenState();
}

class _CandidateFormScreenState extends State<CandidateFormScreen> {
  final ApiClient _api = ApiClient();
  final Map<String, TextEditingController> _controllers = {};
  Map<String, dynamic> _candidateData = const {};
  bool _loading = true;
  bool _registering = false;
  String? _paymentError;
  String? _verifiedCandidateId;
  String? _photoUrl;
  String? _resumeUrl;
  String? _passportUrl;
  String? _medicalUrl;
  String? _goodConductUrl;
  String? _introductionVideoUrl;
  String? _otherDocumentUrl;
  String? _nationalIdFrontUrl;
  String? _nationalIdBackUrl;
  String? _candidateId;
  String? _uniqueCode;
  String? _portalPassword;
  String? _uploadingField;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final urlPhone = Uri.base.queryParameters['phone']?.trim();
    final resolvedPhone =
        (urlPhone?.isNotEmpty == true ? urlPhone : widget.phone)?.trim();

    final response = await _api.getCandidateFormData(
      candidateId: widget.candidateId,
      phone: resolvedPhone,
    );

    if (mounted) {
      setState(() {
        _loading = false;
        _paymentError = null;
      });
    }

    final data = response['data'] is Map<String, dynamic>
        ? response['data'] as Map<String, dynamic>
        : <String, dynamic>{};
    final candidateFound = response['success'] == true && data.isNotEmpty;
    final paymentValid = CandidateFormScreen.hasApprovedPayment(response);
    final paymentError = response['message']?.toString() ??
        'No valid payment found. Please complete your payment first.';

    if (!paymentValid) {
      if (mounted) {
        setState(() {
          _paymentError = paymentError;
          _loading = false;
        });
      }
      return;
    }

    if (!candidateFound) {
      if (mounted) {
        setState(() {
          _paymentError =
              'Payment was found, but the saved application could not be loaded. Please contact support before registering documents.';
        });
      }
      return;
    }

    _candidateData = data;
    final fields = [
      'fullName',
      'email',
      'phone',
      'country',
      'nationality',
      'dateOfBirth',
      'education',
      'experience',
      'skills',
      'languages',
      'passportUrl',
      'medicalUrl',
      'resumeUrl',
    ];
    for (final field in fields) {
      final value = data[field];
      _controllers[field] = TextEditingController(
          text: value is List ? value.join(', ') : value?.toString() ?? '');
    }
    _photoUrl = data['photoUrl']?.toString();
    _resumeUrl = data['resumeUrl']?.toString();
    _passportUrl = data['passportUrl']?.toString();
    _medicalUrl = data['medicalUrl']?.toString();
    _goodConductUrl = data['goodConductUrl']?.toString();
    _introductionVideoUrl = data['introductionVideoUrl']?.toString() ??
        data['videoUrl']?.toString();
    _otherDocumentUrl = data['otherDocumentUrl']?.toString();
    _nationalIdFrontUrl = data['nationalIdFrontUrl']?.toString();
    _nationalIdBackUrl = data['nationalIdBackUrl']?.toString();
    _candidateId = response['candidateId']?.toString() ??
        data['candidateId']?.toString() ??
        data['_id']?.toString() ??
        data['id']?.toString();
    _uniqueCode =
        data['uniqueCode']?.toString() ?? response['uniqueCode']?.toString();
    _verifiedCandidateId = response['candidateId']?.toString() ??
        data['candidateId']?.toString() ??
        data['_id']?.toString() ??
        data['id']?.toString();

    if (mounted) {
      setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _pickAndUpload(String field) async {
    final result = await FilePicker.platform.pickFiles(
      type: field == 'introVideo' ? FileType.video : FileType.any,
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;

    final pickedFile = result.files.single;
    final bytes = pickedFile.bytes;
    final path = pickedFile.path;
    if (bytes == null && path == null) {
      _showMessage('Could not read the selected file. Please try again.');
      return;
    }

    final candidateLookup = _verifiedCandidateId?.trim().isNotEmpty == true
        ? _verifiedCandidateId!
        : widget.candidateId?.trim().isNotEmpty == true
            ? widget.candidateId!
            : (_candidateId ?? _controllers['phone']?.text.trim() ?? '');
    setState(() => _uploadingField = field);
    try {
      final uploaded = bytes != null
          ? await _api.uploadFileBytes(
              bytes,
              pickedFile.name,
              field: field,
              candidateId: candidateLookup.isNotEmpty ? candidateLookup : null,
            )
          : await _api.uploadFile(
              path!,
              field: field,
              candidateId: candidateLookup.isNotEmpty ? candidateLookup : null,
            );
      if (uploaded['success'] == true && uploaded['url'] != null) {
        setState(() {
          if (field == 'photo') _photoUrl = uploaded['url'].toString();
          if (field == 'resume') _resumeUrl = uploaded['url'].toString();
          if (field == 'passport') _passportUrl = uploaded['url'].toString();
          if (field == 'medical') _medicalUrl = uploaded['url'].toString();
          if (field == 'goodConduct') {
            _goodConductUrl = uploaded['url'].toString();
          }
          if (field == 'introVideo') {
            _introductionVideoUrl = uploaded['url'].toString();
          }
          if (field == 'otherDocument') {
            _otherDocumentUrl = uploaded['url'].toString();
          }
          if (field == 'nationalIdFront') {
            _nationalIdFrontUrl = uploaded['url'].toString();
          }
          if (field == 'nationalIdBack') {
            _nationalIdBackUrl = uploaded['url'].toString();
          }
        });
        _showMessage('${_documentLabel(field)} uploaded successfully.');
      } else {
        _showMessage('Upload failed: ${uploaded['error'] ?? 'unknown'}');
      }
    } catch (error) {
      _showMessage('Upload failed: $error');
    } finally {
      if (mounted) setState(() => _uploadingField = null);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  String _documentLabel(String field) {
    const labels = {
      'passport': 'Passport',
      'goodConduct': 'Good conduct document',
      'medical': 'Medical document',
      'photo': 'Photo',
      'introVideo': 'Introduction video',
      'resume': 'CV',
      'otherDocument': 'Other document',
      'nationalIdFront': 'National ID front',
      'nationalIdBack': 'National ID back',
    };
    return labels[field] ?? 'Document';
  }

  List<Widget> _uploadedPreviews(bool isInternational) {
    final previews = <Widget>[];
    void addPreview(String label, String? url, String type) {
      if (url?.trim().isNotEmpty == true) {
        previews.add(DocumentPreview(label: label, url: url, type: type));
      }
    }

    addPreview(isInternational ? 'Passport PDF' : 'Passport / ID', _passportUrl,
        'document');
    addPreview('Good conduct document', _goodConductUrl, 'document');
    addPreview('Medical document', _medicalUrl, 'document');
    addPreview('Full photo', _photoUrl, 'image');
    addPreview('Introduction video', _introductionVideoUrl, 'video');
    addPreview('CV', _resumeUrl, 'document');
    addPreview('Other document', _otherDocumentUrl, 'document');
    addPreview('National ID front', _nationalIdFrontUrl, 'image');
    addPreview('National ID back', _nationalIdBackUrl, 'image');
    return previews;
  }

  Future<void> _registerCandidate() async {
    final isInternational = CandidateFormScreen.isInternationalFromRequest(
      widgetFlag: widget.isInternational,
      data: _candidateData,
    );
    String savedValue(String field, [String? fallbackField]) {
      final enteredValue = _controllers[field]?.text.trim() ?? '';
      if (enteredValue.isNotEmpty) return enteredValue;
      return _candidateData[field]?.toString().trim() ??
          (fallbackField == null
              ? ''
              : _candidateData[fallbackField]?.toString().trim() ?? '');
    }

    final email = savedValue('email');
    final fullName = savedValue('fullName', 'name');
    final savedPhone = savedValue('phone');
    final phone =
        savedPhone.isNotEmpty ? savedPhone : widget.phone?.trim() ?? '';
    final candidateId =
        _verifiedCandidateId ?? widget.candidateId ?? _candidateId;

    if (fullName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'The saved application name is missing. Please contact support before registering documents.'),
        ),
      );
      return;
    }

    if (phone.isEmpty && (candidateId == null || candidateId.trim().isEmpty)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text(
                'Unable to identify your application. Please reopen the document link and try again.')),
      );
      return;
    }

    setState(() => _registering = true);

    try {
      final createResponse = await _api.registerCandidate({
        'candidateId': candidateId,
        'jobType': isInternational ? 'International' : 'Local',
        'applicationType': isInternational ? 'International' : 'Local',
        'isInternational': isInternational,
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'country': _controllers['country']?.text.trim() ?? '',
        'nationality': _controllers['nationality']?.text.trim() ?? '',
        'dateOfBirth': _controllers['dateOfBirth']?.text.trim() ?? '',
        'education': _controllers['education']?.text.trim() ?? '',
        'experience': _controllers['experience']?.text.trim() ?? '',
        'skills': (_controllers['skills']?.text.trim() ?? '')
            .split(',')
            .map((item) => item.trim())
            .where((item) => item.isNotEmpty)
            .toList(),
        'languages': (_controllers['languages']?.text.trim() ?? '')
            .split(',')
            .map((item) => item.trim())
            .where((item) => item.isNotEmpty)
            .toList(),
        'photoUrl': _photoUrl,
        'videoUrl': _introductionVideoUrl,
        'passportUrl': _passportUrl,
        'medicalUrl': _medicalUrl,
        'conductUrl': _goodConductUrl,
        'resumeUrl': _resumeUrl,
        'additionalUrl': _otherDocumentUrl,
        'nationalIdFrontUrl': _nationalIdFrontUrl,
        'nationalIdBackUrl': _nationalIdBackUrl,
      });

      if (createResponse['success'] == true && createResponse['data'] != null) {
        final created = createResponse['data'] as Map<String, dynamic>;
        _candidateId = created['candidateId']?.toString() ??
            _candidateId ??
            widget.candidateId ??
            created['id']?.toString();
        _uniqueCode = createResponse['uniqueCode']?.toString() ??
            createResponse['candidateId']?.toString() ??
            created['uniqueCode']?.toString();
        _portalPassword = createResponse['password']?.toString() ??
            created['password']?.toString();
        if (!mounted) return;
        await _showRegistrationSuccessDialog(
          portalLink: createResponse['candidatePortalLink']?.toString(),
        );
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  'Registration failed: ${createResponse['error'] ?? 'unknown'}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _registering = false);
      }
    }
  }

  Future<void> _showRegistrationSuccessDialog({String? portalLink}) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.celebration_outlined),
            SizedBox(width: 10),
            Expanded(child: Text('Welcome to Bliss Connect')),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Your candidate portal account is ready. Keep these details safe:',
              ),
              const SizedBox(height: 20),
              SelectableText(
                'Candidate code\n${_uniqueCode ?? 'Not available'}',
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              SelectableText(
                'Password\n${_portalPassword ?? 'Your existing password was kept'}',
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (portalLink != null && portalLink.isNotEmpty) ...[
                const SizedBox(height: 16),
                SelectableText('Portal: $portalLink'),
              ],
              const SizedBox(height: 16),
              const Text(
                'A welcome message with your portal details has also been sent to your contact information.',
              ),
            ],
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Continue'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_paymentError != null && _paymentError!.isNotEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Payment Required')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  _paymentError!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 18),
                ),
              ),
            ),
          ),
        ),
      );
    }

    final isInternational = CandidateFormScreen.isInternationalFromRequest(
      widgetFlag: widget.isInternational,
      data: _candidateData,
    );
    final title = isInternational
        ? 'International Application Documents'
        : 'Local Application Documents';
    final description = isInternational
        ? 'Application type: International. Upload the required documents for your international application.'
        : 'Application type: Local. Upload the required documents for your local application.';

    final uploadButtons = isInternational
        ? <Widget>[
            ElevatedButton.icon(
              onPressed: () => _pickAndUpload('passport'),
              icon: const Icon(Icons.badge_outlined),
              label: const Text('Upload Passport PDF'),
            ),
            ElevatedButton.icon(
              onPressed: () => _pickAndUpload('goodConduct'),
              icon: const Icon(Icons.verified_user_outlined),
              label: const Text('Upload Good Conduct PDF'),
            ),
            ElevatedButton.icon(
              onPressed: () => _pickAndUpload('medical'),
              icon: const Icon(Icons.medical_services_outlined),
              label: const Text('Upload Medical PDF'),
            ),
            ElevatedButton.icon(
              onPressed: () => _pickAndUpload('photo'),
              icon: const Icon(Icons.photo_camera),
              label: const Text('Upload Full Photo'),
            ),
            ElevatedButton.icon(
              onPressed: () => _pickAndUpload('introVideo'),
              icon: const Icon(Icons.videocam),
              label: const Text('Upload Intro Video'),
            ),
            ElevatedButton.icon(
              onPressed: () => _pickAndUpload('resume'),
              icon: const Icon(Icons.description_outlined),
              label: const Text('Upload CV'),
            ),
            ElevatedButton.icon(
              onPressed: () => _pickAndUpload('otherDocument'),
              icon: const Icon(Icons.attach_file),
              label: const Text('Upload Other Document'),
            ),
          ]
        : <Widget>[
            ElevatedButton.icon(
              onPressed: () => _pickAndUpload('nationalIdFront'),
              icon: const Icon(Icons.credit_card_outlined),
              label: const Text('Upload ID Front'),
            ),
            ElevatedButton.icon(
              onPressed: () => _pickAndUpload('nationalIdBack'),
              icon: const Icon(Icons.credit_card_outlined),
              label: const Text('Upload ID Back'),
            ),
            ElevatedButton.icon(
              onPressed: () => _pickAndUpload('passport'),
              icon: const Icon(Icons.badge_outlined),
              label: const Text('Upload Passport/ID'),
            ),
            ElevatedButton.icon(
              onPressed: () => _pickAndUpload('medical'),
              icon: const Icon(Icons.medical_services_outlined),
              label: const Text('Upload Medical Document'),
            ),
            ElevatedButton.icon(
              onPressed: () => _pickAndUpload('photo'),
              icon: const Icon(Icons.photo_camera),
              label: const Text('Upload Full Photo'),
            ),
            ElevatedButton.icon(
              onPressed: () => _pickAndUpload('resume'),
              icon: const Icon(Icons.description_outlined),
              label: const Text('Upload CV'),
            ),
            ElevatedButton.icon(
              onPressed: () => _pickAndUpload('otherDocument'),
              icon: const Icon(Icons.attach_file),
              label: const Text('Upload Other Document'),
            ),
          ];

    final uploadedSummary = <String>[];
    if (_passportUrl != null) {
      uploadedSummary.add(
          isInternational ? 'Passport PDF uploaded' : 'Passport/ID uploaded');
    }
    if (_goodConductUrl != null) uploadedSummary.add('Good conduct uploaded');
    if (_medicalUrl != null) uploadedSummary.add('Medical document uploaded');
    if (_photoUrl != null) uploadedSummary.add('Photo uploaded');
    if (_introductionVideoUrl != null) {
      uploadedSummary.add('Introduction video uploaded');
    }
    if (_resumeUrl != null) uploadedSummary.add('CV uploaded');
    if (_otherDocumentUrl != null) {
      uploadedSummary.add('Other document uploaded');
    }
    if (_nationalIdFrontUrl != null) {
      uploadedSummary.add('National ID front uploaded');
    }
    if (_nationalIdBackUrl != null) {
      uploadedSummary.add('National ID back uploaded');
    }

    return Theme(
      data: ApplyJobTheme.theme(context),
      child: Scaffold(
        appBar: AppBar(title: Text(title)),
        body: Builder(builder: (context) {
          final bottomInset = MediaQuery.of(context).viewInsets.bottom;
          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomInset),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (_uniqueCode != null)
                  Text(
                    'Candidate ID: ${_candidateId ?? widget.candidateId}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                const SizedBox(height: 12),
                Text(description),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Required documents',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        const Text(
                            'Select each document to upload it securely.'),
                        const SizedBox(height: 16),
                        ...uploadButtons.map((button) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: SizedBox(
                                width: double.infinity,
                                child: button,
                              ),
                            )),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (uploadedSummary.isNotEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Uploaded Documents',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          ...uploadedSummary.map((item) => Text('• $item')),
                        ],
                      ),
                    ),
                  ),
                ..._uploadedPreviews(isInternational),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _registering || _uploadingField != null
                        ? null
                        : _registerCandidate,
                    icon: _registering
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.person_add_outlined),
                    label: Text(
                      _registering ? 'Registering...' : 'Register',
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
}
