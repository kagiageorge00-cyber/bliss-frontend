import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../services/api_client.dart';

class EmployerKycScreen extends StatefulWidget {
  const EmployerKycScreen({super.key});

  @override
  State<EmployerKycScreen> createState() => _EmployerKycScreenState();
}

class _EmployerKycScreenState extends State<EmployerKycScreen> {
  final _formKey = GlobalKey<FormState>();
  final ApiClient _apiClient = ApiClient();

  final _companyNameController = TextEditingController();
  final _businessTypeController = TextEditingController();
  final _registrationNumberController = TextEditingController();
  final _fullNameController = TextEditingController();
  final _nationalityController = TextEditingController();
  final _nationalIdController = TextEditingController();
  final _occupationController = TextEditingController();
  final _contactPersonController = TextEditingController();
  final _positionController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _countryController = TextEditingController();
  final _cityController = TextEditingController();
  final _addressController = TextEditingController();
  final _websiteController = TextEditingController();

  String _employerType = 'company';
  String _identityDocumentType = 'national_id';
  PlatformFile? _companyRegistrationFile;
  PlatformFile? _tradeLicenseFile;
  PlatformFile? _nationalIdFrontFile;
  PlatformFile? _nationalIdBackFile;
  PlatformFile? _passportDocumentFile;
  PlatformFile? _passportPhotoFile;
  PlatformFile? _utilityBillFile;
  bool _submitting = false;

  @override
  void dispose() {
    _companyNameController.dispose();
    _businessTypeController.dispose();
    _registrationNumberController.dispose();
    _fullNameController.dispose();
    _nationalityController.dispose();
    _nationalIdController.dispose();
    _occupationController.dispose();
    _contactPersonController.dispose();
    _positionController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _countryController.dispose();
    _cityController.dispose();
    _addressController.dispose();
    _websiteController.dispose();
    super.dispose();
  }

  Future<void> _pickDocument(void Function(PlatformFile?) onPicked) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'png', 'jpg', 'jpeg'],
      allowMultiple: false,
      withData: kIsWeb,
    );

    if (!mounted || result == null) {
      return;
    }

    final file = result.files.single;
    if (file.path == null && file.bytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to read the selected file.')),
      );
      return;
    }

    onPicked(file);
  }

  Future<void> _submitKyc() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please complete all required fields.')),
      );
      return;
    }

    final missingIdentityDocument = _employerType == 'individual' &&
        (_identityDocumentType == 'passport'
            ? _passportDocumentFile == null
            : _nationalIdFrontFile == null || _nationalIdBackFile == null);
    if (missingIdentityDocument) {
      final message = _identityDocumentType == 'passport'
          ? 'Please upload your passport.'
          : 'Please upload both the front and back of your National ID.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
      return;
    }

    setState(() => _submitting = true);

    try {
      final documentMap = <Map<String, dynamic>>[
        if (_companyRegistrationFile != null)
          {
            'type': 'company_registration',
            'file': _companyRegistrationFile,
            'label': 'Company Registration Document',
          },
        if (_tradeLicenseFile != null)
          {
            'type': 'trade_license',
            'file': _tradeLicenseFile,
            'label': 'Trade License',
          },
        if (_identityDocumentType == 'national_id' &&
            _nationalIdFrontFile != null)
          {
            'type': 'national_id_front',
            'file': _nationalIdFrontFile,
            'label': 'National ID Front',
          },
        if (_identityDocumentType == 'national_id' &&
            _nationalIdBackFile != null)
          {
            'type': 'national_id_back',
            'file': _nationalIdBackFile,
            'label': 'National ID Back',
          },
        if (_identityDocumentType == 'passport' &&
            _passportDocumentFile != null)
          {
            'type': 'passport',
            'file': _passportDocumentFile,
            'label': 'Passport',
          },
        if (_employerType == 'company' && _passportPhotoFile != null)
          {
            'type': 'passport_photo',
            'file': _passportPhotoFile,
            'label': 'Passport Photo',
          },
        if (_utilityBillFile != null)
          {
            'type': 'utility_bill',
            'file': _utilityBillFile,
            'label': 'Address Proof',
          },
      ];

      final uploadedDocuments = <Map<String, dynamic>>[];
      for (final document in documentMap) {
        final file = document['file'] as PlatformFile?;
        final documentType = document['type'] as String;
        final label = document['label'] as String;

        if (file == null) {
          continue;
        }

        final uploadResponse = await _apiClient.uploadEmployerKycDocument(
          filePath: file.path,
          fileBytes: file.bytes,
          fileName: file.name,
          documentType: documentType,
        );

        if (uploadResponse['success'] != true) {
          throw Exception(uploadResponse['error'] ?? 'Document upload failed');
        }

        final uploadedUrl =
            uploadResponse['url'] ?? uploadResponse['previewUrl'];
        if (uploadedUrl is String && uploadedUrl.isNotEmpty) {
          uploadedDocuments.add({
            'type': documentType,
            'label': label,
            'url': uploadedUrl,
            'status': 'Uploaded',
          });
        }
      }

      final payload = {
        'employerType': _employerType,
        'companyName': _companyNameController.text.trim(),
        'businessType': _businessTypeController.text.trim(),
        'companyRegistrationNumber': _registrationNumberController.text.trim(),
        'fullName': _fullNameController.text.trim(),
        'nationality': _nationalityController.text.trim(),
        'nationalIdPassport': _nationalIdController.text.trim(),
        'occupation': _occupationController.text.trim(),
        'contactPerson': _contactPersonController.text.trim(),
        'position': _positionController.text.trim(),
        'email': _emailController.text.trim(),
        'phone': _phoneController.text.trim(),
        'country': _countryController.text.trim(),
        'city': _cityController.text.trim(),
        'address': _addressController.text.trim(),
        'website': _websiteController.text.trim(),
        'documents': uploadedDocuments,
      };

      final result = await _apiClient.submitEmployerKyc(payload);

      if (!mounted) return;

      if (result['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('KYC submitted successfully.')),
        );
        Navigator.of(context).pop(true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                result['error'] ?? 'Unable to submit KYC. Please try again.'),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unexpected error: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Employer KYC Checkup'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Complete your verification before scheduling an interview',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Upload the documents below so the team can verify your identity and business legitimacy.',
                ),
                const SizedBox(height: 20),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment<String>(
                        value: 'company', label: Text('Company')),
                    ButtonSegment<String>(
                        value: 'individual', label: Text('Individual')),
                  ],
                  selected: {_employerType},
                  onSelectionChanged: (selection) {
                    setState(() => _employerType = selection.first);
                  },
                ),
                const SizedBox(height: 20),
                if (_employerType == 'company') ...[
                  _buildSectionTitle('Company details'),
                  TextFormField(
                    controller: _companyNameController,
                    decoration:
                        const InputDecoration(labelText: 'Company Name'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _businessTypeController,
                    decoration:
                        const InputDecoration(labelText: 'Business Type'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _registrationNumberController,
                    decoration: const InputDecoration(
                        labelText: 'Company Registration Number'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _contactPersonController,
                    decoration:
                        const InputDecoration(labelText: 'Contact Person'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _positionController,
                    decoration: const InputDecoration(labelText: 'Position'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                ] else ...[
                  _buildSectionTitle('Personal details'),
                  TextFormField(
                    controller: _fullNameController,
                    decoration: const InputDecoration(labelText: 'Full Name'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _nationalityController,
                    decoration: const InputDecoration(labelText: 'Nationality'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _nationalIdController,
                    decoration: const InputDecoration(
                      labelText: 'National ID / Passport Number',
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _occupationController,
                    decoration: const InputDecoration(labelText: 'Occupation'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                ],
                const SizedBox(height: 20),
                _buildSectionTitle('Contact and address'),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Email Address'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Phone Number'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _countryController,
                  decoration: const InputDecoration(labelText: 'Country'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _cityController,
                  decoration: const InputDecoration(labelText: 'City'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _addressController,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Full Address'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _websiteController,
                  decoration:
                      const InputDecoration(labelText: 'Website (optional)'),
                ),
                const SizedBox(height: 20),
                _buildSectionTitle('KYC documents'),
                if (_employerType == 'company') ...[
                  _buildDocumentPicker(
                    title: 'Company Registration Certificate',
                    selectedFileName: _companyRegistrationFile?.name,
                    onTap: () => _pickDocument((path) =>
                        setState(() => _companyRegistrationFile = path)),
                  ),
                  _buildDocumentPicker(
                    title: 'Trade License / Business License',
                    selectedFileName: _tradeLicenseFile?.name,
                    onTap: () => _pickDocument(
                        (path) => setState(() => _tradeLicenseFile = path)),
                  ),
                ] else ...[
                  _buildSectionTitle('Identity document'),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment<String>(
                        value: 'national_id',
                        label: Text('National ID'),
                      ),
                      ButtonSegment<String>(
                        value: 'passport',
                        label: Text('Passport'),
                      ),
                    ],
                    selected: {_identityDocumentType},
                    onSelectionChanged: (selection) {
                      setState(() {
                        _identityDocumentType = selection.first;
                        _nationalIdFrontFile = null;
                        _nationalIdBackFile = null;
                        _passportDocumentFile = null;
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  if (_identityDocumentType == 'passport')
                    _buildDocumentPicker(
                      title: 'Passport (upload one file)',
                      selectedFileName: _passportDocumentFile?.name,
                      onTap: () => _pickDocument(
                        (file) => setState(() => _passportDocumentFile = file),
                      ),
                    )
                  else ...[
                    _buildDocumentPicker(
                      title: 'National ID - Front',
                      selectedFileName: _nationalIdFrontFile?.name,
                      onTap: () => _pickDocument(
                        (file) => setState(() => _nationalIdFrontFile = file),
                      ),
                    ),
                    _buildDocumentPicker(
                      title: 'National ID - Back',
                      selectedFileName: _nationalIdBackFile?.name,
                      onTap: () => _pickDocument(
                        (file) => setState(() => _nationalIdBackFile = file),
                      ),
                    ),
                  ],
                ],
                if (_employerType == 'company')
                  _buildDocumentPicker(
                    title: 'Passport Photo',
                    selectedFileName: _passportPhotoFile?.name,
                    onTap: () => _pickDocument(
                      (file) => setState(() => _passportPhotoFile = file),
                    ),
                  ),
                _buildDocumentPicker(
                  title: 'Address Proof / Utility Bill',
                  selectedFileName: _utilityBillFile?.name,
                  onTap: () => _pickDocument(
                      (path) => setState(() => _utilityBillFile = path)),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _submitting ? null : _submitKyc,
                    icon: const Icon(Icons.verified_user_outlined),
                    label:
                        Text(_submitting ? 'Submitting KYC...' : 'Submit KYC'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }

  Widget _buildDocumentPicker({
    required String title,
    required String? selectedFileName,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                if (selectedFileName != null && selectedFileName.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      selectedFileName,
                      style: const TextStyle(fontSize: 12, color: Colors.green),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
            ),
          ),
          TextButton.icon(
            onPressed: onTap,
            icon: const Icon(Icons.upload_file_outlined),
            label: const Text('Upload'),
          ),
        ],
      ),
    );
  }
}
