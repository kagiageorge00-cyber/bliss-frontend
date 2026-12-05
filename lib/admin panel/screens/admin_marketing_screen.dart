import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:bliss_mobile/config/app_config.dart';
import 'package:bliss_mobile/services/admin_service.dart';

import '../widgets/admin_panel_widgets.dart';

class AdminMarketingScreen extends StatefulWidget {
  const AdminMarketingScreen({super.key});

  @override
  State<AdminMarketingScreen> createState() => _AdminMarketingScreenState();
}

class _AdminMarketingScreenState extends State<AdminMarketingScreen> {
  final _captionController = TextEditingController();
  final _adminService = AdminService();
  Uint8List? _imageBytes;
  String? _imageName;
  String? _shareUrl;
  bool _saving = false;
  bool _loadingPosts = true;
  String? _error;
  List<Map<String, dynamic>> _posts = const [];
  List<Map<String, dynamic>> _jobs = const [];
  String? _selectedJobId;

  @override
  void initState() {
    super.initState();
    _loadPosts();
    _loadJobs();
  }

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  Future<void> _loadPosts() async {
    try {
      final posts = await _adminService.getSocialSharePosts();
      if (!mounted) return;
      setState(() {
        _posts = posts;
        _loadingPosts = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingPosts = false);
    }
  }

  Future<void> _loadJobs() async {
    try {
      final jobs = await _adminService.getMarketplaceJobs();
      if (!mounted) return;
      setState(() {
        _jobs = jobs;
        if (_selectedJobId == null && jobs.isNotEmpty) {
          _selectedJobId = jobs.first['jobId']?.toString();
        }
      });
    } catch (_) {
      // Keep the composer usable and let the admin retry by reopening it.
    }
  }

  Future<void> _chooseImage() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;
      final image = result.files.single;
      if (image.bytes == null) {
        _showMessage('Could not read that image. Please choose another file.');
        return;
      }
      if (image.size > 20 * 1024 * 1024) {
        _showMessage('Choose an image smaller than 20 MB.');
        return;
      }
      setState(() {
        _imageBytes = image.bytes;
        _imageName = image.name;
        _shareUrl = null;
        _error = null;
      });
    } catch (error) {
      _showMessage('Image selection failed: $error');
    }
  }

  Future<void> _createShareLink() async {
    final caption = _captionController.text.trim();
    if (_imageBytes == null || _imageName == null) {
      _showMessage('Choose an image first.');
      return;
    }
    if (caption.isEmpty) {
      _showMessage('Write a caption first.');
      return;
    }
    if (_selectedJobId == null ||
        !_jobs.any((job) => job['jobId']?.toString() == _selectedJobId)) {
      _showMessage('Select an active marketplace job for the Apply button.');
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
      _shareUrl = null;
    });

    try {
      final upload = await _adminService.uploadSocialShareImage(
        _imageBytes!,
        _imageName!,
      );
      final imageUrl = (upload['url'] ?? upload['previewUrl'])?.toString();
      if (upload['success'] != true || imageUrl == null || imageUrl.isEmpty) {
        throw Exception(upload['error']?.toString() ?? 'Image upload failed.');
      }

      final created = await _adminService.createSocialSharePost(
        caption: caption,
        imageUrl: imageUrl,
        jobId: _selectedJobId!,
      );
      if (created['success'] != true) {
        final error = created['error']?.toString();
        if (error == 'Endpoint not found') {
          throw Exception(
            'The share-link API is not available on the live server yet. Deploy the latest backend version, then try again.',
          );
        }
        throw Exception(error ?? 'Could not create share link.');
      }

      final data = created['data'];
      final url = data is Map ? _siteShareUrl(data) : null;
      if (url == null || url.isEmpty) {
        throw Exception('The share link was created, but no URL was returned.');
      }

      if (!mounted) return;
      setState(() {
        _shareUrl = url;
        _saving = false;
      });
      _showMessage('Your share link is ready. Copy it into any social inbox.');
      await _loadPosts();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _copyLink(String link) async {
    await Clipboard.setData(ClipboardData(text: link));
    _showMessage('Link copied. Paste it into a Messenger or social inbox.');
  }

  Future<void> _copyCaptionAndLink(String caption, String link) async {
    final text =
        [caption.trim(), link].where((part) => part.isNotEmpty).join('\n\n');
    await Clipboard.setData(ClipboardData(text: text));
    _showMessage('Caption and link copied. Paste them into your social post.');
  }

  String _siteShareUrl(Map post) {
    final slug = post['slug']?.toString() ?? '';
    // Use the current public site host even for posts whose API response was
    // saved or cached with the former Netlify domain.
    return slug.isEmpty ? '' : '${AppConfig.frontendBaseUrl}/share/$slug';
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 980),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AdminSectionCard(
                title: 'Always-on video marketing',
                children: [
                  const Text(
                    'Manage separate candidate and employer playlists for the Bliss Connect website and reception TV.',
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () =>
                        Navigator.pushNamed(context, '/admin/marketing-videos'),
                    icon: const Icon(Icons.video_library_outlined),
                    label: const Text('Manage video playlists'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text('Social Share Link',
                  style: theme.textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(
                'Create a post that opens on Bliss Connect with its image, caption and an Apply button for a selected marketplace job. Share the link directly in social inboxes; clients read the post on your site.',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 20),
              AdminSectionCard(
                title: 'Create a share link',
                children: [
                  OutlinedButton.icon(
                    onPressed: _saving ? null : _chooseImage,
                    icon: const Icon(Icons.add_photo_alternate_outlined),
                    label: Text(_imageName ?? 'Choose image'),
                  ),
                  if (_imageBytes != null) ...[
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.memory(
                        _imageBytes!,
                        height: 240,
                        width: double.infinity,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => const SizedBox(
                          height: 120,
                          child: Center(child: Text('Preview unavailable')),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  TextField(
                    controller: _captionController,
                    minLines: 3,
                    maxLines: 7,
                    maxLength: 2200,
                    decoration: const InputDecoration(
                      labelText: 'Caption',
                      hintText:
                          'Write the caption people should see with your image',
                      alignLabelWithHint: true,
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    value: _jobs.any(
                      (job) => job['jobId']?.toString() == _selectedJobId,
                    )
                        ? _selectedJobId
                        : null,
                    decoration: const InputDecoration(
                      labelText: 'Marketplace job for the Apply button',
                      border: OutlineInputBorder(),
                    ),
                    items: _jobs.map((job) {
                      final id = job['jobId']?.toString() ?? '';
                      final title = job['jobTitle']?.toString() ??
                          job['title']?.toString() ??
                          'Job opportunity';
                      final place = [job['city'], job['country']]
                          .where((part) =>
                              part != null && part.toString().isNotEmpty)
                          .join(', ');
                      return DropdownMenuItem(
                          value: id,
                          child: Text(place.isEmpty ? title : '$title · $place',
                              overflow: TextOverflow.ellipsis));
                    }).toList(),
                    onChanged: _saving
                        ? null
                        : (value) => setState(() => _selectedJobId = value),
                  ),
                  if (_jobs.isEmpty) ...[
                    const SizedBox(height: 8),
                    const Text(
                        'No active marketplace jobs are available. Publish a job first to enable Apply.'),
                  ],
                  if (_error != null) ...[
                    const SizedBox(height: 8),
                    Text(_error!,
                        style: TextStyle(color: theme.colorScheme.error)),
                  ],
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    onPressed:
                        _saving || _jobs.isEmpty ? null : _createShareLink,
                    icon: _saving
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.link),
                    label: Text(_saving
                        ? 'Uploading and creating link…'
                        : 'Create share link'),
                  ),
                  if (_shareUrl != null) ...[
                    const SizedBox(height: 16),
                    SelectableText(_shareUrl!,
                        style: theme.textTheme.bodyMedium),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () => _copyCaptionAndLink(
                        _captionController.text,
                        _shareUrl!,
                      ),
                      icon: const Icon(Icons.content_copy),
                      label: const Text('Copy caption + link'),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 20),
              AdminSectionCard(
                title: 'Recent share links',
                children: [
                  if (_loadingPosts)
                    const Center(child: CircularProgressIndicator())
                  else if (_posts.isEmpty)
                    const Text('Your created links will appear here.')
                  else
                    ..._posts.map((post) {
                      final link = _siteShareUrl(post);
                      final image = post['imageUrl']?.toString() ?? '';
                      final caption = post['caption']?.toString() ?? '';
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: image.isEmpty
                            ? const Icon(Icons.image_outlined)
                            : ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  image,
                                  width: 52,
                                  height: 52,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) =>
                                      const Icon(Icons.image_outlined),
                                ),
                              ),
                        title: Text(
                          caption,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(link,
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Copy caption + link',
                              onPressed: link.isEmpty
                                  ? null
                                  : () => _copyCaptionAndLink(caption, link),
                              icon: const Icon(Icons.text_snippet_outlined),
                            ),
                            IconButton(
                              tooltip: 'Copy link',
                              onPressed:
                                  link.isEmpty ? null : () => _copyLink(link),
                              icon: const Icon(Icons.copy),
                            ),
                          ],
                        ),
                      );
                    }),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Social platforms may cache link previews. If a preview does not update after changing an image or caption, create a new share link.',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
