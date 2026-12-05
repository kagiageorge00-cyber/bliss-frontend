import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../../branding/bliss_brand.dart';
import '../services/ticket_service.dart';

class DeploymentDocumentsScreen extends StatefulWidget {
  final String deploymentId;
  final String candidateName;
  final String jobPosition;
  final String destinationCountry;

  const DeploymentDocumentsScreen({
    super.key,
    required this.deploymentId,
    required this.candidateName,
    required this.jobPosition,
    required this.destinationCountry,
  });

  @override
  State<DeploymentDocumentsScreen> createState() =>
      _DeploymentDocumentsScreenState();
}

class _DeploymentDocumentsScreenState extends State<DeploymentDocumentsScreen> {
  late PageController _pageController;
  int _currentStep = 0;

  final List<String> _requiredDocuments = [
    'Passport Copy (clear, legible)',
    'Medical Certificate',
    'Police Clearance Certificate',
    'Educational Certificates',
    'Professional Licenses (if applicable)',
  ];

  final Map<String, bool> _uploadedDocuments = {
    'Passport Copy (clear, legible)': false,
    'Medical Certificate': false,
    'Police Clearance Certificate': false,
    'Educational Certificates': false,
    'Professional Licenses (if applicable)': false,
  };

  final bool _candidateNotified = false;
  bool _processing = false;
  final TicketService _ticketService = TicketService();
  final Map<String, String> _documentPaths = {};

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

  Future<void> _submitDocuments() async {
    if (_uploadedDocuments.values.where((v) => v).length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please upload at least 3 required documents'),
        ),
      );
      return;
    }

    setState(() => _processing = true);

    try {
      // TODO: Call backend API to submit documents
      // await paymentService.uploadVisaDocuments(deploymentId, documents)

      await Future.delayed(const Duration(seconds: 2));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Documents uploaded successfully!'),
            backgroundColor: Colors.green,
          ),
        );

        // Return to previous screen
        Navigator.of(context).pop({
          'success': true,
          'documentsUploaded': _uploadedDocuments,
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error uploading documents: $e')),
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
                  'Visa Documents Upload',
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
          _buildDocumentsOverviewStep(),
          _buildDocumentsUploadStep(),
          _buildConfirmationStep(),
        ],
      ),
    );
  }

  Widget _buildDocumentsOverviewStep() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(BlissBrand.spacingLG),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: BlissBrand.spacingLG),
            Center(
              child: Text(
                'Visa Documents Required',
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
                    Text(
                      'Candidate Information',
                      style: BlissBrand.heading4Premium.copyWith(
                        color: BlissBrand.primaryGreen,
                      ),
                    ),
                    const SizedBox(height: BlissBrand.spacingLG),
                    _buildInfoRow('Candidate:', widget.candidateName),
                    const Divider(height: 16),
                    _buildInfoRow('Position:', widget.jobPosition),
                    const Divider(height: 16),
                    _buildInfoRow(
                      'Destination:',
                      widget.destinationCountry,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: BlissBrand.spacingXXL),
            buildPremiumSectionHeader(
              title: 'Required Documents',
              subtitle: 'Upload all documents below for visa processing',
            ),
            const SizedBox(height: BlissBrand.spacingLG),
            Container(
              decoration: BlissBrand.premiumCardDecoration,
              child: Padding(
                padding: const EdgeInsets.all(BlissBrand.spacingLG),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Please upload the following documents:',
                      style: BlissBrand.bodyLargePremium.copyWith(
                        fontWeight: BlissBrand.fontWeightSemiBold,
                      ),
                    ),
                    const SizedBox(height: BlissBrand.spacingMD),
                    ..._requiredDocuments.asMap().entries.map((entry) {
                      int index = entry.key;
                      String doc = entry.value;
                      return Padding(
                        padding: const EdgeInsets.only(
                          bottom: BlissBrand.spacingMD,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                gradient: BlissBrand.premiumGradient,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  '${index + 1}',
                                  style: const TextStyle(
                                    color: BlissBrand.whiteColor,
                                    fontSize: 12,
                                    fontWeight: BlissBrand.fontWeightBold,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: BlissBrand.spacingMD),
                            Expanded(
                              child: Text(
                                doc,
                                style: BlissBrand.bodyMediumPremium,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
            const SizedBox(height: BlissBrand.spacingLG),
            Container(
              padding: const EdgeInsets.all(BlissBrand.spacingMD),
              decoration: BoxDecoration(
                color: BlissBrand.warningColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(BlissBrand.radiusMD),
                border: Border.all(
                  color: BlissBrand.warningColor.withValues(alpha: 0.3),
                  width: 1.5,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_rounded,
                    color: BlissBrand.warningColor,
                    size: 20,
                  ),
                  const SizedBox(width: BlissBrand.spacingMD),
                  Expanded(
                    child: Text(
                      'All documents must be clear, legible, and valid. Blurry or invalid documents may delay visa processing.',
                      style: BlissBrand.bodySmallPremium.copyWith(
                        color: BlissBrand.warningColor,
                        fontWeight: BlissBrand.fontWeightMedium,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: BlissBrand.spacingXXL),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  _pageController.nextPage(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                  setState(() => _currentStep = 1);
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
                  'Continue to Upload',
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

  Widget _buildDocumentsUploadStep() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            Center(
              child: Text(
                'Upload Documents',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
            const SizedBox(height: 30),
            ..._requiredDocuments.asMap().entries.map((entry) {
              String docName = entry.value;
              return _buildDocumentUploadCard(docName);
            }),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  _pageController.nextPage(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                  setState(() => _currentStep = 2);
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  backgroundColor: Colors.blue[700],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Review & Confirm',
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
                onPressed: () {
                  _pageController.previousPage(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                  setState(() => _currentStep = 0);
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

  Widget _buildDocumentUploadCard(String documentName) {
    bool isUploaded = _uploadedDocuments[documentName] ?? false;

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isUploaded ? Colors.green : Colors.grey[300]!,
          width: isUploaded ? 2 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        documentName,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isUploaded ? '✓ Uploaded' : 'Not uploaded',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color:
                                  isUploaded ? Colors.green : Colors.grey[600],
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  isUploaded ? Icons.check_circle : Icons.upload_file,
                  color: isUploaded ? Colors.green : Colors.grey[400],
                  size: 24,
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (!isUploaded)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.cloud_upload),
                  label: const Text('Select File'),
                  onPressed: () => _selectDocument(documentName),
                ),
              )
            else
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.check),
                  label: const Text('Uploaded - Click to replace'),
                  onPressed: () => _selectDocument(documentName),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectDocument(String documentName) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'png', 'jpg', 'jpeg'],
    );
    final path = result?.files.single.path;
    if (path == null || path.isEmpty) return;

    setState(() => _processing = true);
    final response = await _ticketService.uploadDeploymentDocument(
      deploymentId: widget.deploymentId,
      documentType: documentName,
      filePath: path,
    );
    if (!mounted) return;
    if (response['success'] == true) {
      setState(() {
        _documentPaths[documentName] = path;
        _uploadedDocuments[documentName] = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$documentName uploaded successfully')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(response['error'] ?? 'Document upload failed')),
      );
    }
    setState(() => _processing = false);
  }

  Widget _buildConfirmationStep() {
    int uploadedCount = _uploadedDocuments.values.where((v) => v).length;

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            Center(
              child: Text(
                'Review Documents',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
            const SizedBox(height: 30),
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Upload Summary',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 16),
                    _buildInfoRow('Candidate:', widget.candidateName),
                    const Divider(height: 16),
                    _buildInfoRow('Job Position:', widget.jobPosition),
                    const Divider(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Documents Uploaded:',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: uploadedCount >= 3
                                ? Colors.green[100]
                                : Colors.orange[100],
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '$uploadedCount / ${_requiredDocuments.length}',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: uploadedCount >= 3
                                      ? Colors.green[700]
                                      : Colors.orange[700],
                                ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Documents List
            Text(
              'Uploaded Documents',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            ..._uploadedDocuments.entries.where((e) => e.value).map((entry) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green[700]),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        entry.key,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 20),
            // Process Explanation
            Card(
              elevation: 1,
              color: Colors.blue[50],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'What Happens Next',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 12),
                    _buildProcessStep(
                      '1',
                      'Candidate Confirms',
                      'Candidate will review and confirm these documents are correct',
                      Colors.blue,
                    ),
                    const SizedBox(height: 12),
                    _buildProcessStep(
                      '2',
                      'Staff Review',
                      'Our staff will review all documents for completeness and validity',
                      Colors.purple,
                    ),
                    const SizedBox(height: 12),
                    _buildProcessStep(
                      '3',
                      'Visa Application',
                      'Documents will be submitted for visa application processing',
                      Colors.orange,
                    ),
                    const SizedBox(height: 12),
                    _buildProcessStep(
                      '4',
                      'Flight Ticket',
                      'Upon approval, staff will upload flight ticket',
                      Colors.red,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            // All Parties Notified
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green[200]!, width: 1),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.notifications_active,
                      color: Colors.green[700], size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Notifications Sent',
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Candidate and staff will be notified when documents are uploaded.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _processing ? null : _submitDocuments,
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
                        'Submit Documents',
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
                        setState(() => _currentStep = 1);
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

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }

  Widget _buildProcessStep(
      String number, String title, String description, Color color) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 28,
          height: 28,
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
              const SizedBox(height: 2),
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
}
