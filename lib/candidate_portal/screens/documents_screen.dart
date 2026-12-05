import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:bliss_mobile/candidate_portal/auth/candidate_auth_service.dart';
import 'package:bliss_mobile/candidate_portal/models/candidate_model.dart';
import 'package:bliss_mobile/candidate_portal/services/api_service.dart';
import 'package:bliss_mobile/theme.dart';
import 'package:bliss_mobile/screens/widgets/document_preview.dart';

class DocumentsScreen extends StatefulWidget {
  const DocumentsScreen({super.key});

  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> {
  List<DocumentItem> _docs = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final documents = await ApiService.getDocuments(
        candidateCode: CandidateAuthService.instance.currentCandidateId,
      );
      if (!mounted) return;
      setState(() => _docs = documents);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _upload() async {
    final result = await FilePicker.platform.pickFiles();
    if (result == null || result.files.single.path == null) {
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final file = File(result.files.single.path!);
      final uploaded = await ApiService.uploadDocument(file);
      if (!mounted) return;
      setState(() => _docs.insert(0, uploaded));
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Get icon based on document type
  IconData _getIconForType(String type) {
    switch (type.toLowerCase()) {
      case 'photo':
        return Icons.photo_camera;
      case 'passport':
        return Icons.credit_card;
      case 'medical':
        return Icons.health_and_safety;
      case 'video':
        return Icons.videocam;
      case 'resume':
        return Icons.description;
      default:
        return Icons.attachment;
    }
  }

  /// Get display name for document type
  String _getDisplayName(String type) {
    switch (type.toLowerCase()) {
      case 'photo':
        return 'Profile Photo';
      case 'passport':
        return 'Passport';
      case 'medical':
        return 'Medical Certificate';
      case 'video':
        return 'Introduction Video';
      case 'resume':
        return 'Resume';
      default:
        return type;
    }
  }

  /// Format date string
  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day}/${date.month}/${date.year}';
    } catch (_) {
      return dateStr;
    }
  }

  void _previewDocument(DocumentItem document) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(_getDisplayName(document.name)),
        content: SingleChildScrollView(
          child: document.url.trim().isEmpty
              ? const Text('A preview link is not available for this document.')
              : DocumentPreview(
                  label: _getDisplayName(document.name),
                  url: document.url,
                  type: document.previewType,
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Documents'),
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _upload,
        tooltip: 'Upload document',
        backgroundColor: BrandColors.green,
        child: const Icon(Icons.upload_file),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _docs.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.folder_open,
                        size: 64,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'No documents available',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w500),
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 12),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            _error!,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                              fontSize: 12,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _docs.length,
                  itemBuilder: (_, i) {
                    final document = _docs[i];
                    final isProfileDoc =
                        document.id.toString().contains('PROFILE-');

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        onTap: () => _previewDocument(document),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        leading: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: isProfileDoc
                                ? BrandColors.green.withOpacity(0.1)
                                : BrandColors.blue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            _getIconForType(document.type),
                            color: isProfileDoc
                                ? BrandColors.green
                                : BrandColors.blue,
                          ),
                        ),
                        title: Text(
                          _getDisplayName(document.name),
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 14),
                        ),
                        subtitle: Text(
                          'Uploaded: ${_formatDate(document.uploadedAt)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                        trailing: isProfileDoc
                            ? Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: BrandColors.green.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'Profile',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: BrandColors.green,
                                  ),
                                ),
                              )
                            : const Icon(Icons.visibility_outlined, size: 20),
                      ),
                    );
                  },
                ),
    );
  }
}
