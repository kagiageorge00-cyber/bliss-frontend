import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:bliss_mobile/services/admin_service.dart';

class AdminMarketingMediaScreen extends StatefulWidget {
  const AdminMarketingMediaScreen({super.key});

  @override
  State<AdminMarketingMediaScreen> createState() =>
      _AdminMarketingMediaScreenState();
}

class _AdminMarketingMediaScreenState extends State<AdminMarketingMediaScreen> {
  final AdminService _admin = AdminService();
  final TextEditingController _search = TextEditingController();
  String _kind = 'image';
  String _audience = 'shared';
  List<Map<String, dynamic>> _assets = [];
  List<Map<String, dynamic>> _stock = [];
  final Set<String> _selectedImages = {};
  bool _ready = false;
  bool _loading = false;
  bool _busy = false;
  bool _searching = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _initialize() async {
    await _admin.initialize();
    if (!mounted) return;
    setState(() => _ready = _admin.isAuthenticated);
    if (_ready) await _loadAssets();
  }

  Future<void> _loadAssets() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final assets = await _admin.getMarketingAssets(
        kind: _kind,
        audience: _audience,
      );
      if (!mounted) return;
      setState(() {
        _assets = assets;
        final ids = assets.map((asset) => asset['id']?.toString()).toSet();
        _selectedImages.removeWhere((id) => !ids.contains(id));
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = _message(error);
      });
    }
  }

  Future<void> _searchPixabay() async {
    if (_search.text.trim().length < 2) {
      _notify('Enter at least two characters to search.');
      return;
    }
    setState(() {
      _searching = true;
      _error = null;
    });
    try {
      final results = await _admin.searchPixabay(_search.text.trim());
      if (!mounted) return;
      setState(() {
        _stock = results;
        _searching = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _searching = false;
        _error = _message(error);
      });
    }
  }

  Future<void> _importStock(Map<String, dynamic> item) async {
    setState(() => _busy = true);
    try {
      final result = await _admin.importPixabayAsset(
        title: item['title']?.toString() ?? 'Pixabay image',
        audience: _audience,
        sourcePageUrl: item['sourcePageUrl']?.toString() ?? '',
        previewUrl: item['previewUrl']?.toString() ?? '',
        attribution: item['attribution']?.toString() ?? 'Pixabay',
      );
      if (result['success'] != true) {
        throw Exception(result['error'] ?? 'Could not import image.');
      }
      await _loadAssets();
      if (!mounted) return;
      setState(() => _busy = false);
      _notify('Image copied to Bliss Connect media storage.');
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = _message(error);
      });
    }
  }

  Future<void> _upload() async {
    final kind = _kind;
    final selected = await FilePicker.platform.pickFiles(
      type: kind == 'image' ? FileType.image : FileType.audio,
      withData: true,
    );
    if (selected == null || selected.files.isEmpty) return;
    final file = selected.files.single;
    final Uint8List? bytes = file.bytes;
    if (bytes == null || file.size > 25 * 1024 * 1024) {
      _notify(bytes == null
          ? 'Could not read the file. Choose another.'
          : 'Choose a file smaller than 25 MB.');
      return;
    }

    final details = await _assetDetails(kind);
    if (details == null || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await _admin.uploadMarketingAsset(
        bytes: bytes,
        fileName: file.name,
        kind: kind,
        audience: _audience,
        title: details['title'] as String,
        licenseName: details['licenseName'] as String? ?? '',
        licenseUrl: details['licenseUrl'] as String? ?? '',
        attribution: details['attribution'] as String? ?? '',
        allowedPlatforms:
            details['allowedPlatforms'] as List<String>? ?? const [],
        rightsConfirmed: details['rightsConfirmed'] as bool? ?? false,
      );
      if (result['success'] != true) {
        throw Exception(result['error'] ?? 'Upload failed.');
      }
      await _loadAssets();
      if (!mounted) return;
      setState(() => _busy = false);
      _notify(kind == 'image'
          ? 'Image uploaded.'
          : kind == 'music'
              ? 'Licensed music added.'
              : 'Voiceover uploaded.');
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = _message(error);
      });
    }
  }

  Future<Map<String, dynamic>?> _assetDetails(String kind) async {
    final title = TextEditingController();
    final license = TextEditingController();
    final licenseUrl = TextEditingController();
    final credit = TextEditingController();
    final platforms = <String>{};
    var rightsConfirmed = false;
    try {
      return await showDialog<Map<String, dynamic>>(
        context: context,
        builder: (context) => StatefulBuilder(
          builder: (context, update) => AlertDialog(
            title: Text(kind == 'image'
                ? 'Add image'
                : kind == 'music'
                    ? 'Add licensed music'
                    : 'Add voiceover'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: title,
                    autofocus: true,
                    maxLength: 120,
                    decoration: const InputDecoration(labelText: 'Name'),
                  ),
                  if (kind != 'image') ...[
                    TextField(
                      controller: license,
                      decoration: const InputDecoration(
                          labelText: 'License or rights source'),
                    ),
                    TextField(
                      controller: licenseUrl,
                      decoration: const InputDecoration(
                        labelText: 'License link (optional)',
                      ),
                    ),
                    TextField(
                      controller: credit,
                      decoration:
                          const InputDecoration(labelText: 'Required credit'),
                    ),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Platforms covered by the license:'),
                    ),
                    for (final platform in const [
                      'website',
                      'youtube',
                      'facebook',
                      'tiktok',
                    ])
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(_platformName(platform)),
                        value: platforms.contains(platform),
                        onChanged: (value) => update(() {
                          if (value == true) {
                            platforms.add(platform);
                          } else {
                            platforms.remove(platform);
                          }
                        }),
                      ),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title:
                          const Text('I verified the rights for these uses.'),
                      value: rightsConfirmed,
                      onChanged: (value) =>
                          update(() => rightsConfirmed = value ?? false),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () {
                  if (title.text.trim().isEmpty) return;
                  if (kind != 'image' &&
                      (license.text.trim().isEmpty ||
                          platforms.isEmpty ||
                          !rightsConfirmed)) {
                    return;
                  }
                  Navigator.pop(context, {
                    'title': title.text.trim(),
                    'licenseName': license.text.trim(),
                    'licenseUrl': licenseUrl.text.trim(),
                    'attribution': credit.text.trim(),
                    'allowedPlatforms': platforms.toList(),
                    'rightsConfirmed': rightsConfirmed,
                  });
                },
                child: const Text('Upload'),
              ),
            ],
          ),
        ),
      );
    } finally {
      title.dispose();
      license.dispose();
      licenseUrl.dispose();
      credit.dispose();
    }
  }

  Future<void> _createSlideshow() async {
    if (!['candidate', 'employer'].contains(_audience)) {
      _notify('Choose Candidate or Employer audience first.');
      return;
    }
    if (_selectedImages.isEmpty || _selectedImages.length > 8) {
      _notify('Select 1–8 images.');
      return;
    }
    List<Map<String, dynamic>> tracks;
    List<Map<String, dynamic>> voiceovers;
    try {
      tracks = await _admin.getMarketingAssets(
        kind: 'music',
        audience: _audience,
      );
      voiceovers = await _admin.getMarketingAssets(
        kind: 'voiceover',
        audience: _audience,
      );
    } catch (error) {
      _notify('Could not load music: ${_message(error)}');
      return;
    }
    if (!mounted) return;
    final eligibleTracks = tracks.where((track) =>
        (track['allowedPlatforms'] as List?)?.contains('website') == true);
    final eligibleVoiceovers = voiceovers.where((voiceover) =>
        (voiceover['allowedPlatforms'] as List?)?.contains('website') == true);
    final title = TextEditingController();
    final headline = TextEditingController(
      text: _audience == 'candidate'
          ? 'Your next opportunity starts here'
          : 'Find the right people for your team',
    );
    final subheadline = TextEditingController(
      text: _audience == 'candidate'
          ? 'Discover trusted employers and career opportunities with Bliss Connect.'
          : 'Connect with candidates ready to grow your business.',
    );
    final callToAction = TextEditingController(
      text:
          _audience == 'candidate' ? 'Find your next role' : 'Hire with Bliss',
    );
    const templates = {
      'candidate_opportunity': 'Candidate opportunity',
      'employer_hiring': 'Employer hiring',
      'success_story': 'Success story',
      'brand_intro': 'Bliss Connect introduction',
    };
    final templateOptions = templates.entries.where((item) =>
        item.key == 'success_story' ||
        item.key == 'brand_intro' ||
        (_audience == 'candidate'
            ? item.key == 'candidate_opportunity'
            : item.key == 'employer_hiring'));
    const brandColors = {
      '#1769E0': 'Bliss blue',
      '#12805C': 'Growth green',
      '#6B4EFF': 'Bright purple',
      '#E56A24': 'Warm orange',
    };
    String templateId =
        _audience == 'candidate' ? 'candidate_opportunity' : 'employer_hiring';
    String format = 'vertical';
    String brandColor = '#1769E0';
    String musicId = '';
    String voiceoverId = '';
    String logoId = '';
    final details = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) => AlertDialog(
          title: const Text('Create a template video'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: title,
                  autofocus: true,
                  maxLength: 120,
                  decoration: const InputDecoration(labelText: 'Video title'),
                ),
                DropdownButtonFormField<String>(
                  initialValue: templateId,
                  decoration: const InputDecoration(labelText: 'Template'),
                  items: templateOptions
                      .map((item) => DropdownMenuItem(
                            value: item.key,
                            child: Text(item.value),
                          ))
                      .toList(),
                  onChanged: (value) =>
                      update(() => templateId = value ?? templateId),
                ),
                TextField(
                  controller: headline,
                  maxLength: 64,
                  decoration: const InputDecoration(labelText: 'Headline'),
                ),
                TextField(
                  controller: subheadline,
                  maxLength: 120,
                  maxLines: 2,
                  decoration:
                      const InputDecoration(labelText: 'Supporting text'),
                ),
                TextField(
                  controller: callToAction,
                  maxLength: 40,
                  decoration:
                      const InputDecoration(labelText: 'Call to action'),
                ),
                DropdownButtonFormField<String>(
                  initialValue: format,
                  decoration: const InputDecoration(labelText: 'Video format'),
                  items: const [
                    DropdownMenuItem(
                        value: 'vertical',
                        child: Text('Vertical · Reels/TikTok')),
                    DropdownMenuItem(
                        value: 'square', child: Text('Square · social feed')),
                    DropdownMenuItem(
                        value: 'landscape',
                        child: Text('Landscape · TV/YouTube')),
                  ],
                  onChanged: (value) => update(() => format = value ?? format),
                ),
                DropdownButtonFormField<String>(
                  initialValue: brandColor,
                  decoration: const InputDecoration(labelText: 'Brand color'),
                  items: brandColors.entries
                      .map((item) => DropdownMenuItem(
                            value: item.key,
                            child: Text(item.value),
                          ))
                      .toList(),
                  onChanged: (value) =>
                      update(() => brandColor = value ?? brandColor),
                ),
                DropdownButtonFormField<String>(
                  initialValue: logoId,
                  decoration:
                      const InputDecoration(labelText: 'Logo (optional)'),
                  items: [
                    const DropdownMenuItem(value: '', child: Text('No logo')),
                    ..._assets.map((item) => DropdownMenuItem(
                          value: item['id'].toString(),
                          child: Text(item['title'].toString()),
                        )),
                  ],
                  onChanged: (value) => update(() => logoId = value ?? ''),
                ),
                DropdownButtonFormField<String>(
                  initialValue: musicId,
                  decoration: const InputDecoration(
                    labelText: 'Music (optional, website-cleared)',
                  ),
                  items: [
                    const DropdownMenuItem(value: '', child: Text('No music')),
                    ...eligibleTracks.map((item) => DropdownMenuItem(
                          value: item['id'].toString(),
                          child: Text(item['title'].toString()),
                        )),
                  ],
                  onChanged: (value) => update(() => musicId = value ?? ''),
                ),
                DropdownButtonFormField<String>(
                  initialValue: voiceoverId,
                  decoration: const InputDecoration(
                    labelText: 'Voiceover (optional, website-cleared)',
                  ),
                  items: [
                    const DropdownMenuItem(
                        value: '', child: Text('No voiceover')),
                    ...eligibleVoiceovers.map((item) => DropdownMenuItem(
                          value: item['id'].toString(),
                          child: Text(item['title'].toString()),
                        )),
                  ],
                  onChanged: (value) => update(() => voiceoverId = value ?? ''),
                ),
                const SizedBox(height: 8),
                Text(
                    '${_selectedImages.length} photos · at least 5 seconds each; longer voiceovers extend the video'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (title.text.trim().isNotEmpty &&
                    headline.text.trim().isNotEmpty &&
                    subheadline.text.trim().isNotEmpty &&
                    callToAction.text.trim().isNotEmpty) {
                  Navigator.pop(context, {
                    'title': title.text.trim(),
                    'template': templateId,
                    'format': format,
                    'headline': headline.text.trim(),
                    'subheadline': subheadline.text.trim(),
                    'callToAction': callToAction.text.trim(),
                    'brandColor': brandColor,
                    'musicAssetId': musicId,
                    'voiceoverAssetId': voiceoverId,
                    'brandLogoAssetId': logoId,
                  });
                }
              },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
    title.dispose();
    headline.dispose();
    subheadline.dispose();
    callToAction.dispose();
    if (details == null || !mounted) return;

    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await _admin.createMarketingSlideshow(
        title: details['title'] as String,
        audience: _audience,
        imageAssetIds: _selectedImages.toList(),
        template: details['template'] as String,
        format: details['format'] as String,
        headline: details['headline'] as String,
        subheadline: details['subheadline'] as String,
        callToAction: details['callToAction'] as String,
        brandColor: details['brandColor'] as String,
        musicAssetId: (details['musicAssetId'] as String).isEmpty
            ? null
            : details['musicAssetId'] as String,
        voiceoverAssetId: (details['voiceoverAssetId'] as String).isEmpty
            ? null
            : details['voiceoverAssetId'] as String,
        brandLogoAssetId: (details['brandLogoAssetId'] as String).isEmpty
            ? null
            : details['brandLogoAssetId'] as String,
      );
      if (result['success'] != true) {
        throw Exception(result['error'] ?? 'Video creation failed.');
      }
      if (!mounted) return;
      setState(() {
        _busy = false;
        _selectedImages.clear();
      });
      _notify('Slideshow created and added to the $_audience playlist.');
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = _message(error);
      });
    }
  }

  Future<void> _delete(Map<String, dynamic> asset) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete asset?'),
        content: Text('Remove "${asset['title']}" from the media library?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    setState(() => _busy = true);
    try {
      final result = await _admin.deleteMarketingAsset(asset['id'].toString());
      if (result['success'] != true) {
        throw Exception(result['error'] ?? 'Delete failed.');
      }
      await _loadAssets();
      if (mounted) setState(() => _busy = false);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = _message(error);
      });
    }
  }

  static String _message(Object error) =>
      error.toString().replaceFirst('Exception: ', '');

  static String _platformName(String platform) => switch (platform) {
        'website' => 'Bliss Connect website',
        'youtube' => 'YouTube',
        'facebook' => 'Facebook',
        'tiktok' => 'TikTok',
        _ => platform,
      };

  void _notify(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return Scaffold(
        appBar: AppBar(title: const Text('Marketing media')),
        body: Center(
          child: FilledButton(
            onPressed: () => Navigator.pushNamed(context, '/admin/login'),
            child: const Text('Sign in to manage media'),
          ),
        ),
      );
    }
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Marketing media maker')),
      body: RefreshIndicator(
        onRefresh: _loadAssets,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Campaign media library',
              style: theme.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Upload your own media or search Pixabay for stock photos. AI image generation is not included in this free-first version.',
            ),
            const SizedBox(height: 14),
            const Card(
              child: Padding(
                padding: EdgeInsets.all(14),
                child: Text(
                  'Only upload music and narration you have rights to use. Record the platforms covered by each license; rights for one service do not automatically cover another.',
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Video templates currently use still photos. Uploaded video clips are not supported in the composer yet.',
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Images'),
                  selected: _kind == 'image',
                  onSelected: _busy ? null : (_) => _change(kind: 'image'),
                ),
                ChoiceChip(
                  label: const Text('Music'),
                  selected: _kind == 'music',
                  onSelected: _busy ? null : (_) => _change(kind: 'music'),
                ),
                ChoiceChip(
                  label: const Text('Voiceovers'),
                  selected: _kind == 'voiceover',
                  onSelected: _busy ? null : (_) => _change(kind: 'voiceover'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: _audience,
              decoration: const InputDecoration(
                labelText: 'Audience',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'shared', child: Text('Shared brand')),
                DropdownMenuItem(value: 'candidate', child: Text('Candidates')),
                DropdownMenuItem(value: 'employer', child: Text('Employers')),
              ],
              onChanged: _busy
                  ? null
                  : (value) {
                      if (value != null) _change(audience: value);
                    },
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.icon(
                onPressed: _busy ? null : _upload,
                icon: const Icon(Icons.upload_file),
                label: Text(_kind == 'image'
                    ? 'Upload image'
                    : _kind == 'music'
                        ? 'Add licensed music'
                        : 'Upload voiceover'),
              ),
            ),
            if (_kind == 'image') ...[
              const SizedBox(height: 14),
              TextField(
                controller: _search,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _searchPixabay(),
                decoration: InputDecoration(
                  labelText: 'Search Pixabay stock photos',
                  hintText: 'e.g. business team',
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    onPressed: _searching ? null : _searchPixabay,
                    icon: _searching
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.search),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                  'Stock results are credited to Pixabay and copied to Bliss storage.'),
              ..._stock.map((item) => Card(
                    child: ListTile(
                      leading: Image.network(
                        item['previewUrl']?.toString() ?? '',
                        width: 52,
                        height: 52,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(Icons.image),
                      ),
                      title: Text(item['title']?.toString() ?? 'Pixabay photo'),
                      subtitle:
                          Text(item['attribution']?.toString() ?? 'Pixabay'),
                      trailing: IconButton(
                        onPressed: _busy ? null : () => _importStock(item),
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                    ),
                  )),
            ],
            if (_kind == 'image') ...[
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed:
                    _busy || _selectedImages.isEmpty ? null : _createSlideshow,
                icon: const Icon(Icons.movie_creation_outlined),
                label: Text(
                    'Create video from images (${_selectedImages.length}/8)'),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
              if (_error!.contains('PIXABAY_API_KEY'))
                const Text(
                    'Add PIXABAY_API_KEY privately in the backend hosting settings.'),
            ],
            const SizedBox(height: 16),
            Text(
                _kind == 'image'
                    ? 'Image library'
                    : _kind == 'music'
                        ? 'Music library'
                        : 'Voiceover library',
                style: theme.textTheme.titleLarge),
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_assets.isEmpty)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Text('No media assets here yet.'),
              )
            else
              ..._assets.map((asset) {
                final id = asset['id']?.toString() ?? '';
                final platforms =
                    asset['allowedPlatforms'] as List? ?? const [];
                return Card(
                  child: ListTile(
                    leading: _kind == 'image'
                        ? Image.network(
                            asset['url']?.toString() ?? '',
                            width: 48,
                            height: 48,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                const Icon(Icons.image_outlined),
                          )
                        : CircleAvatar(
                            child: Icon(_kind == 'music'
                                ? Icons.music_note
                                : Icons.mic_none)),
                    title: Text(asset['title']?.toString() ?? 'Media asset'),
                    subtitle: Text([
                      asset['source'] == 'pixabay' ? 'Pixabay' : 'Uploaded',
                      if (asset['licenseName']?.toString().isNotEmpty == true)
                        asset['licenseName'].toString(),
                      if (platforms.isNotEmpty)
                        'Permitted: ${platforms.join(', ')}',
                    ].join(' · ')),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_kind == 'image')
                          Checkbox(
                            value: _selectedImages.contains(id),
                            onChanged: _busy || id.isEmpty
                                ? null
                                : (selected) => setState(() {
                                      if (selected == true &&
                                          _selectedImages.length < 8) {
                                        _selectedImages.add(id);
                                      } else {
                                        _selectedImages.remove(id);
                                      }
                                    }),
                          ),
                        IconButton(
                          tooltip: 'Delete',
                          onPressed: _busy ? null : () => _delete(asset),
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
    );
  }

  Future<void> _change({String? kind, String? audience}) async {
    if (_busy) return;
    setState(() {
      if (kind != null) _kind = kind;
      if (audience != null) _audience = audience;
      _selectedImages.clear();
      _stock = [];
    });
    await _loadAssets();
  }
}
