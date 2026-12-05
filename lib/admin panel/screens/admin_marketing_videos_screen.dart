import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:bliss_mobile/config/app_config.dart';
import 'package:bliss_mobile/marketing/marketing_video.dart';
import 'package:bliss_mobile/services/admin_service.dart';

class AdminMarketingVideosScreen extends StatefulWidget {
  const AdminMarketingVideosScreen({super.key});

  @override
  State<AdminMarketingVideosScreen> createState() =>
      _AdminMarketingVideosScreenState();
}

class _AdminMarketingVideosScreenState
    extends State<AdminMarketingVideosScreen> {
  final AdminService _adminService = AdminService();
  final TextEditingController _titleController = TextEditingController();
  String _audience = 'candidate';
  List<MarketingVideo> _videos = const [];
  bool _loading = true;
  bool _saving = false;
  bool _authenticated = false;
  String? _error;

  String get _displayUrl =>
      '${AppConfig.frontendBaseUrl}/#/${_audience == 'candidate' ? 'marketing/candidates' : 'marketing/employers'}';

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _initialize() async {
    await _adminService.initialize();
    if (!mounted) return;
    setState(() => _authenticated = _adminService.isAuthenticated);
    if (_authenticated) await _loadVideos();
    if (mounted && !_authenticated) setState(() => _loading = false);
  }

  Future<void> _loadVideos() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final response = await _adminService.getMarketingVideos(_audience);
      final videos = response.map(MarketingVideo.fromJson).toList();
      if (!mounted) return;
      setState(() {
        _videos = videos;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _selectAudience(String audience) async {
    if (_audience == audience || _saving) return;
    setState(() {
      _audience = audience;
      _videos = const [];
    });
    await _loadVideos();
  }

  Future<void> _uploadVideo() async {
    _titleController.clear();
    final title = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add a playlist video'),
        content: TextField(
          controller: _titleController,
          autofocus: true,
          maxLength: 120,
          decoration: const InputDecoration(
            labelText: 'Video title',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(context, _titleController.text.trim()),
            child: const Text('Choose video'),
          ),
        ],
      ),
    );
    if (title == null || title.isEmpty || !mounted) return;

    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.video,
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;
      final file = result.files.single;
      final Uint8List? bytes = file.bytes;
      if (bytes == null) {
        _showMessage('Could not read the selected video. Try another file.');
        return;
      }
      if (file.size > 100 * 1024 * 1024) {
        _showMessage('Choose a video smaller than 100 MB.');
        return;
      }

      setState(() {
        _saving = true;
        _error = null;
      });
      final response = await _adminService.uploadMarketingVideo(
        bytes: bytes,
        fileName: file.name,
        title: title,
        audience: _audience,
      );
      if (response['success'] != true) {
        throw Exception(
            response['error']?.toString() ?? 'Video upload failed.');
      }
      await _loadVideos();
      if (!mounted) return;
      setState(() => _saving = false);
      _showMessage(
          'Video added to the ${_audienceLabel.toLowerCase()} playlist.');
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _toggleActive(MarketingVideo video, bool isActive) async {
    setState(() => _saving = true);
    try {
      final response = await _adminService.updateMarketingVideo(
        video.id,
        isActive: isActive,
      );
      if (response['success'] != true) {
        throw Exception(
            response['error']?.toString() ?? 'Could not update video.');
      }
      await _loadVideos();
    } catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = error.toString().replaceFirst('Exception: ', '');
        });
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _editTitle(MarketingVideo video) async {
    _titleController.text = video.title;
    final title = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit video title'),
        content: TextField(
          controller: _titleController,
          autofocus: true,
          maxLength: 120,
          decoration: const InputDecoration(
            labelText: 'Video title',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(context, _titleController.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (title == null || title.isEmpty || title == video.title) return;

    await _runAdminAction(() => _adminService.updateMarketingVideo(
          video.id,
          title: title,
        ));
  }

  Future<void> _deleteVideo(MarketingVideo video) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove this video?'),
        content: Text('"${video.title}" will be removed from this playlist.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _runAdminAction(() => _adminService.deleteMarketingVideo(video.id));
  }

  Future<void> _moveVideo(int index, int offset) async {
    final target = index + offset;
    if (target < 0 || target >= _videos.length) return;
    final reordered = List<MarketingVideo>.from(_videos);
    final video = reordered.removeAt(index);
    reordered.insert(target, video);
    setState(() {
      _videos = reordered;
      _saving = true;
    });
    try {
      final response = await _adminService.reorderMarketingVideos(
        _audience,
        reordered.map((item) => item.id).toList(),
      );
      if (response['success'] != true) {
        throw Exception(
            response['error']?.toString() ?? 'Could not reorder playlist.');
      }
    } catch (error) {
      if (!mounted) return;
      final message = error.toString().replaceFirst('Exception: ', '');
      await _loadVideos();
      if (!mounted) return;
      setState(() {
        _error = message;
      });
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _runAdminAction(
    Future<Map<String, dynamic>> Function() action,
  ) async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final response = await action();
      if (response['success'] != true) {
        throw Exception(response['error']?.toString() ?? 'Action failed.');
      }
      await _loadVideos();
    } catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = error.toString().replaceFirst('Exception: ', '');
        });
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String get _audienceLabel =>
      _audience == 'candidate' ? 'Candidate' : 'Employer';

  Future<void> _copyDisplayLink() async {
    await Clipboard.setData(ClipboardData(text: _displayUrl));
    _showMessage('Display link copied. Open it on the reception TV.');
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
    if (!_authenticated) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_outline, size: 44),
              const SizedBox(height: 12),
              const Text(
                  'Sign in as an administrator to manage marketing videos.'),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => Navigator.pushNamed(context, '/admin/login'),
                child: const Text('Open admin sign in'),
              ),
            ],
          ),
        ),
      );
    }

    return Material(
      color: theme.scaffoldBackgroundColor,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1050),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Bliss Connect video playlists',
                  style: theme.textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Manage separate continuous video displays for candidates and employers. The TV player loops active videos and includes a Bliss Connect brand mark.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 20),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.info_outline),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Social livestreaming is not connected yet',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'These playlists power the Bliss Connect website and reception TV. Facebook, TikTok, and YouTube broadcasts need a configured streaming provider and authorized channel credentials.',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    ChoiceChip(
                      label: const Text('Candidates'),
                      selected: _audience == 'candidate',
                      onSelected:
                          _saving ? null : (_) => _selectAudience('candidate'),
                    ),
                    ChoiceChip(
                      label: const Text('Employers'),
                      selected: _audience == 'employer',
                      onSelected:
                          _saving ? null : (_) => _selectAudience('employer'),
                    ),
                    const SizedBox(width: 6),
                    FilledButton.icon(
                      onPressed: _saving ? null : _uploadVideo,
                      icon: _saving
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.video_call_outlined),
                      label: Text(_saving ? 'Working…' : 'Add video'),
                    ),
                    OutlinedButton.icon(
                      onPressed: _copyDisplayLink,
                      icon: const Icon(Icons.tv_outlined),
                      label: const Text('Copy TV display link'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => Navigator.pushNamed(
                          context, '/admin/marketing-media'),
                      icon: const Icon(Icons.photo_library_outlined),
                      label: const Text('Manage images and music'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SelectableText(
                  _displayUrl,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ],
                const SizedBox(height: 16),
                if (_loading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (_videos.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          const Icon(Icons.video_library_outlined, size: 40),
                          const SizedBox(height: 10),
                          Text('No $_audienceLabel videos yet'),
                          const SizedBox(height: 4),
                          const Text(
                            'Add an MP4, M4V, MOV, or WebM video to start this playlist.',
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ..._videos.asMap().entries.map((entry) {
                    final index = entry.key;
                    final video = entry.value;
                    return Card(
                      key: ValueKey(video.id),
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Text('${index + 1}'),
                        ),
                        title: Text(video.title),
                        subtitle: Text(
                          video.isActive
                              ? 'Included in the loop'
                              : 'Hidden from the loop',
                        ),
                        trailing: Wrap(
                          spacing: 0,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            IconButton(
                              tooltip: 'Move up',
                              onPressed: _saving || index == 0
                                  ? null
                                  : () => _moveVideo(index, -1),
                              icon: const Icon(Icons.arrow_upward),
                            ),
                            IconButton(
                              tooltip: 'Move down',
                              onPressed: _saving || index == _videos.length - 1
                                  ? null
                                  : () => _moveVideo(index, 1),
                              icon: const Icon(Icons.arrow_downward),
                            ),
                            IconButton(
                              tooltip: 'Edit title',
                              onPressed:
                                  _saving ? null : () => _editTitle(video),
                              icon: const Icon(Icons.edit_outlined),
                            ),
                            Switch(
                              value: video.isActive,
                              onChanged: _saving
                                  ? null
                                  : (value) => _toggleActive(video, value),
                            ),
                            IconButton(
                              tooltip: 'Remove video',
                              onPressed:
                                  _saving ? null : () => _deleteVideo(video),
                              icon: const Icon(Icons.delete_outline),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
