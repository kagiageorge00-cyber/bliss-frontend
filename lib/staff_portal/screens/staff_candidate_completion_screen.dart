import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:bliss_mobile/services/api_client.dart';
import 'package:bliss_mobile/theme.dart';
import 'package:bliss_mobile/staff_portal/services/staff_api_service.dart';
import 'package:bliss_mobile/screens/widgets/document_preview.dart';

class StaffCandidateCompletionScreen extends StatefulWidget {
  const StaffCandidateCompletionScreen({super.key});

  @override
  State<StaffCandidateCompletionScreen> createState() =>
      _StaffCandidateCompletionScreenState();
}

class _StaffCandidateCompletionScreenState
    extends State<StaffCandidateCompletionScreen> {
  late Future<List<Map<String, dynamic>>> _pendingCandidatesFuture;
  List<Map<String, dynamic>> _pendingCandidates = [];
  bool _isProcessing = false;

  final TextEditingController _candidateCodeController =
      TextEditingController();
  final TextEditingController _candidateNameController =
      TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _nationalityController = TextEditingController();
  final TextEditingController _genderController = TextEditingController();
  final TextEditingController _photoUrlController = TextEditingController();
  final TextEditingController _passportUrlController = TextEditingController();
  final TextEditingController _passportPhotoUrlController =
      TextEditingController();
  final TextEditingController _medicalUrlController = TextEditingController();
  final TextEditingController _videoUrlController = TextEditingController();
  final TextEditingController _goodConductUrlController =
      TextEditingController();
  final TextEditingController _cvUrlController = TextEditingController();
  final TextEditingController _certificatesController = TextEditingController();
  String? _uploadStatus;

  @override
  void initState() {
    super.initState();
    _pendingCandidatesFuture = StaffApiService.fetchPendingCandidates();
  }

  Future<Map<String, dynamic>> _filterMarketplaceEmptyFields(
      String candidateId, Map<String, dynamic> updates) async {
    try {
      final results = await StaffApiService.searchMarketplaceCandidates(
        query: '',
        candidateCode: candidateId,
      );
      if (results.isEmpty) return updates;
      final existing = results.first;
      final Map<String, dynamic> filtered = {};
      updates.forEach((key, value) {
        if (value == null) return;
        final existingValue = existing[key];
        bool empty = false;
        if (existingValue == null) {
          empty = true;
        } else if (existingValue is String && existingValue.trim().isEmpty) {
          empty = true;
        } else if (existingValue is List && existingValue.isEmpty) {
          empty = true;
        } else if (existingValue is Map && existingValue.isEmpty) {
          empty = true;
        }
        if (empty) filtered[key] = value;
      });
      // Also handle nested documents (e.g., documents.certificates)
      if (updates.containsKey('documents')) {
        final docs = updates['documents'] as Map<String, dynamic>;
        final existingDocs = existing['documents'] as Map<String, dynamic>?;
        final Map<String, dynamic> docsToSet = {};
        docs.forEach((k, v) {
          final ev = existingDocs?[k];
          if (ev == null ||
              (ev is String && ev.trim().isEmpty) ||
              (ev is List && ev.isEmpty) ||
              (ev is Map && ev.isEmpty)) {
            docsToSet[k] = v;
          }
        });
        if (docsToSet.isNotEmpty) filtered['documents'] = docsToSet;
      }
      return filtered;
    } catch (_) {
      return updates;
    }
  }

  @override
  void dispose() {
    _candidateCodeController.dispose();
    _candidateNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _nationalityController.dispose();
    _genderController.dispose();
    _photoUrlController.dispose();
    _passportUrlController.dispose();
    _medicalUrlController.dispose();
    _videoUrlController.dispose();
    _goodConductUrlController.dispose();
    _cvUrlController.dispose();
    _certificatesController.dispose();
    super.dispose();
  }

  Future<void> _pickAndUpload(String field, String candidateId) async {
    setState(() {
      _uploadStatus = 'Uploading $field...';
    });

    final result = await FilePicker.platform.pickFiles(withData: true);
    if (result == null || result.files.isEmpty) {
      setState(() {
        _uploadStatus = null;
      });
      return;
    }

    final pickedFile = result.files.single;
    final bytes = pickedFile.bytes;
    final path = pickedFile.path;
    if (bytes == null && path == null) {
      setState(() {
        _uploadStatus = null;
      });
      return;
    }

    try {
      final uploaded = bytes != null
          ? await ApiClient().uploadFileBytes(
              bytes,
              pickedFile.name,
              field: field,
              candidateId: candidateId.isNotEmpty ? candidateId : null,
            )
          : await ApiClient().uploadFile(
              path!,
              field: field,
              candidateId: candidateId.isNotEmpty ? candidateId : null,
            );

      if (uploaded['success'] == true && uploaded['url'] != null) {
        setState(() {
          if (field == 'photo') {
            _photoUrlController.text = uploaded['url'].toString();
          } else if (field == 'medical') {
            _medicalUrlController.text = uploaded['url'].toString();
          } else if (field == 'video' || field == 'introVideo') {
            _videoUrlController.text = uploaded['url'].toString();
          } else if (field == 'passport' || field == 'passportPhoto') {
            if (field == 'passportPhoto') {
              _passportPhotoUrlController.text = uploaded['url'].toString();
            } else {
              _passportUrlController.text = uploaded['url'].toString();
            }
          } else if (field == 'goodConduct') {
            _goodConductUrlController.text = uploaded['url'].toString();
          } else if (field == 'cv' || field == 'resume') {
            _cvUrlController.text = uploaded['url'].toString();
          }
          _uploadStatus = '$field uploaded successfully';
        });
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$field uploaded successfully')),
        );
      } else {
        setState(() {
          _uploadStatus = 'Upload failed';
        });
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  Text('Upload failed: ${uploaded['error'] ?? 'unknown'}')),
        );
      }
    } catch (error) {
      setState(() {
        _uploadStatus = 'Upload failed';
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Upload failed: $error')),
      );
    }
  }

  Future<void> _completeCandidate(
      String candidateId, Map<String, dynamic> updates) async {
    setState(() => _isProcessing = true);
    try {
      // First, update the pending candidate completion endpoint
      final updated = await StaffApiService.completeCandidate(
        candidateId: candidateId,
        updates: updates,
      );
      // Also attempt to update the marketplace candidate record if present,
      // but only fill empty fields to avoid overwriting existing marketplace data.
      try {
        final safe = await _filterMarketplaceEmptyFields(candidateId, updates);
        if (safe.isNotEmpty) {
          await StaffApiService.updateMarketplaceCandidate(
            candidateId: candidateId,
            updates: safe,
          );
        }
      } catch (e) {
        // non-fatal: marketplace update failed
      }
      if (!mounted) return;
      setState(() {
        _pendingCandidates = _pendingCandidates
            .map((item) => item['candidateId'] == candidateId ? updated : item)
            .toList();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Candidate details saved')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to complete candidate: $error')),
      );
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  void _openCompletionDialog(Map<String, dynamic> candidate) {
    final candidateId = candidate['candidateId']?.toString() ?? '';
    final candidateName = candidate['name']?.toString() ?? '';

    _candidateCodeController.text =
        candidate['candidateCode']?.toString() ?? candidateId;
    _candidateNameController.text = candidateName;
    _emailController.text = candidate['email']?.toString() ?? '';
    _phoneController.text = candidate['phone']?.toString() ?? '';
    _nationalityController.text = candidate['nationality']?.toString() ?? '';
    _genderController.text = candidate['gender']?.toString() ?? '';
    _photoUrlController.text = candidate['photoUrl']?.toString() ?? '';
    _passportUrlController.text = candidate['passportUrl']?.toString() ?? '';
    _passportPhotoUrlController.text =
        candidate['documents']?['passportPhoto']?.toString() ?? '';
    _medicalUrlController.text = candidate['medicalUrl']?.toString() ?? '';
    _videoUrlController.text = candidate['videoUrl']?.toString() ??
        candidate['introductionVideoUrl']?.toString() ??
        '';
    _goodConductUrlController.text =
        candidate['goodConductUrl']?.toString() ?? '';
    _cvUrlController.text = candidate['resumeUrl']?.toString() ?? '';
    _certificatesController.text =
        (candidate['documents']?['certificates'] ?? []).join(', ');

    Future<void> loadFromMarketplace() async {
      final code = _candidateCodeController.text.trim();
      if (code.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Enter candidate ID or name first')));
        return;
      }
      try {
        final results = await StaffApiService.searchMarketplaceCandidates(
          query: '',
          candidateCode: code,
        );
        if (results.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('No marketplace record found')));
          return;
        }
        final mp = results.first;
        // populate fields from marketplace record
        setState(() {
          _candidateNameController.text =
              mp['fullName']?.toString() ?? _candidateNameController.text;
          _emailController.text =
              mp['email']?.toString() ?? _emailController.text;
          _phoneController.text =
              mp['phone']?.toString() ?? _phoneController.text;
          _nationalityController.text =
              mp['nationality']?.toString() ?? _nationalityController.text;
          _genderController.text =
              mp['gender']?.toString() ?? _genderController.text;
          _photoUrlController.text =
              mp['photoUrl']?.toString() ?? _photoUrlController.text;
          _passportUrlController.text =
              mp['passportUrl']?.toString() ?? _passportUrlController.text;
          _passportPhotoUrlController.text = mp['passportPhoto']?.toString() ??
              mp['documents']?['passportPhoto']?.toString() ??
              _passportPhotoUrlController.text;
          _medicalUrlController.text =
              mp['medicalUrl']?.toString() ?? _medicalUrlController.text;
          _videoUrlController.text = mp['videoUrl']?.toString() ??
              mp['introductionVideoUrl']?.toString() ??
              _videoUrlController.text;
          _goodConductUrlController.text = mp['goodConductUrl']?.toString() ??
              mp['documents']?['policeClearance']?.toString() ??
              _goodConductUrlController.text;
          _cvUrlController.text =
              mp['resumeUrl']?.toString() ?? _cvUrlController.text;
          _certificatesController.text =
              (mp['certificates'] ?? mp['documents']?['certificates'] ?? [])
                  .join(', ');
        });
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Loaded marketplace data')));
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to load marketplace: $e')));
      }
    }

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Complete missing candidate data'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: loadFromMarketplace,
                        child: const Text('Load from Marketplace'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => _pickAndUpload('photo', candidateId),
                        child: const Text('Upload profile photo'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _candidateCodeController,
                  decoration: const InputDecoration(labelText: 'Candidate ID'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _candidateNameController,
                  decoration:
                      const InputDecoration(labelText: 'Candidate name'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _emailController,
                  decoration: const InputDecoration(labelText: 'Email'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _phoneController,
                  decoration: const InputDecoration(labelText: 'Phone'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _nationalityController,
                  decoration: const InputDecoration(labelText: 'Nationality'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _genderController,
                  decoration: const InputDecoration(labelText: 'Gender'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _photoUrlController,
                  decoration:
                      const InputDecoration(labelText: 'Profile photo URL'),
                ),
                DocumentPreview(
                  label: 'Profile photo preview',
                  url: _photoUrlController.text,
                  type: 'image',
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _passportUrlController,
                  decoration: const InputDecoration(labelText: 'Passport URL'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _passportPhotoUrlController,
                  decoration:
                      const InputDecoration(labelText: 'Passport picture URL'),
                ),
                const SizedBox(height: 8),
                DocumentPreview(
                  label: 'Passport picture preview',
                  url: _passportPhotoUrlController.text,
                  type: 'image',
                ),
                DocumentPreview(
                  label: 'Passport document preview',
                  url: _passportUrlController.text,
                  type: 'document',
                ),
                DocumentPreview(
                  label: 'Medical document preview',
                  url: _medicalUrlController.text,
                  type: 'document',
                ),
                DocumentPreview(
                  label: 'Introduction video preview',
                  url: _videoUrlController.text,
                  type: 'video',
                ),
                DocumentPreview(
                  label: 'Good conduct document preview',
                  url: _goodConductUrlController.text,
                  type: 'document',
                ),
                DocumentPreview(
                  label: 'CV preview',
                  url: _cvUrlController.text,
                  type: 'document',
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () =>
                            _pickAndUpload('passportPhoto', candidateId),
                        icon: const Icon(Icons.photo_camera_outlined),
                        label: const Text('Upload passport picture'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _pickAndUpload('medical', candidateId),
                        icon: const Icon(Icons.medical_services_outlined),
                        label: const Text('Upload medical'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _pickAndUpload('video', candidateId),
                        icon: const Icon(Icons.videocam_outlined),
                        label: const Text('Upload video'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () =>
                            _pickAndUpload('goodConduct', candidateId),
                        icon: const Icon(Icons.verified_outlined),
                        label: const Text('Upload conduct'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (_uploadStatus != null)
                  Text(_uploadStatus!,
                      style: const TextStyle(color: Colors.green)),
                const SizedBox(height: 8),
                TextField(
                  controller: _medicalUrlController,
                  decoration: const InputDecoration(
                      labelText: 'Medical report / medical URL'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _videoUrlController,
                  decoration: const InputDecoration(labelText: 'Video URL'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _goodConductUrlController,
                  decoration: const InputDecoration(
                      labelText: 'Good conduct certificate URL'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _cvUrlController,
                  decoration: const InputDecoration(labelText: 'CV URL'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _certificatesController,
                  decoration: const InputDecoration(
                      labelText: 'Certificates (comma separated)'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final updates = <String, dynamic>{};
                final candidateCode = _candidateCodeController.text.trim();
                final candidateName = _candidateNameController.text.trim();
                final email = _emailController.text.trim();
                final phone = _phoneController.text.trim();
                final nationality = _nationalityController.text.trim();
                final gender = _genderController.text.trim();
                final photoUrl = _photoUrlController.text.trim();
                final passportUrl = _passportUrlController.text.trim();
                final medicalUrl = _medicalUrlController.text.trim();
                final videoUrl = _videoUrlController.text.trim();
                final goodConductUrl = _goodConductUrlController.text.trim();
                final cvUrl = _cvUrlController.text.trim();
                final certificates = _certificatesController.text
                    .split(',')
                    .map((item) => item.trim())
                    .where((item) => item.isNotEmpty)
                    .toList();

                if (candidateCode.isNotEmpty) {
                  updates['candidateCode'] = candidateCode;
                }
                if (candidateName.isNotEmpty) {
                  updates['candidateName'] = candidateName;
                }
                if (email.isNotEmpty) {
                  updates['email'] = email;
                }
                if (phone.isNotEmpty) {
                  updates['phone'] = phone;
                }
                if (nationality.isNotEmpty) {
                  updates['nationality'] = nationality;
                }
                if (gender.isNotEmpty) {
                  updates['gender'] = gender;
                }
                if (photoUrl.isNotEmpty) {
                  updates['photoUrl'] = photoUrl;
                }
                if (passportUrl.isNotEmpty) {
                  updates['passportUrl'] = passportUrl;
                }
                if (medicalUrl.isNotEmpty) {
                  updates['medicalUrl'] = medicalUrl;
                }
                if (videoUrl.isNotEmpty) {
                  updates['videoUrl'] = videoUrl;
                  updates['introductionVideoUrl'] = videoUrl;
                }
                if (_passportPhotoUrlController.text.trim().isNotEmpty) {
                  updates['documents'] ??= {};
                  updates['documents']['passportPhoto'] =
                      _passportPhotoUrlController.text.trim();
                }
                if (goodConductUrl.isNotEmpty) {
                  updates['goodConductUrl'] = goodConductUrl;
                }
                if (cvUrl.isNotEmpty) {
                  updates['resumeUrl'] = cvUrl;
                }
                if (certificates.isNotEmpty) {
                  updates['documents'] = {'certificates': certificates};
                }

                Navigator.pop(dialogContext);
                _completeCandidate(candidateId, updates);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Candidate Completion')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _pendingCandidatesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          _pendingCandidates = snapshot.data ?? [];
          if (_pendingCandidates.isEmpty) {
            return const Center(
                child: Text('No pending candidate items found.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: _pendingCandidates.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final candidate = _pendingCandidates[index];
              final outstanding =
                  List<String>.from(candidate['outstanding'] ?? []);
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ListTile(
                        leading: const Icon(Icons.fact_check_outlined,
                            color: BrandColors.green),
                        title:
                            Text(candidate['name']?.toString() ?? 'Candidate'),
                        subtitle: Text(candidate['country']?.toString() ?? ''),
                        trailing: ElevatedButton(
                          onPressed: _isProcessing
                              ? null
                              : () => _openCompletionDialog(candidate),
                          child: const Text('Fill details'),
                        ),
                      ),
                      const Divider(),
                      const Text('Outstanding items',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      ...outstanding.map((item) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              children: [
                                const Icon(Icons.arrow_right, size: 18),
                                const SizedBox(width: 8),
                                Expanded(child: Text(item)),
                              ],
                            ),
                          )),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
