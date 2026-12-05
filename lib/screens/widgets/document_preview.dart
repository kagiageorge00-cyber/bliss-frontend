import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';

class DocumentPreview extends StatefulWidget {
  final String label;
  final String? url;
  final String type;

  const DocumentPreview({
    super.key,
    required this.label,
    required this.url,
    this.type = 'document',
  });

  @override
  State<DocumentPreview> createState() => _DocumentPreviewState();
}

class _DocumentPreviewState extends State<DocumentPreview> {
  VideoPlayerController? _videoController;
  Future<void>? _videoReady;

  bool get _hasUrl => widget.url?.trim().isNotEmpty == true;
  bool get _isImage => widget.type == 'image';
  bool get _isVideo => widget.type == 'video';

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  @override
  void didUpdateWidget(covariant DocumentPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url || oldWidget.type != widget.type) {
      _videoController?.dispose();
      _videoController = null;
      _videoReady = null;
      _initializeVideo();
    }
  }

  void _initializeVideo() {
    if (_hasUrl && _isVideo) {
      final controller =
          VideoPlayerController.networkUrl(Uri.parse(widget.url!));
      _videoController = controller;
      _videoReady = controller.initialize();
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  Future<void> _openUrl() async {
    final uri = Uri.tryParse(widget.url ?? '');
    if (uri == null ||
        !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to open this document.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_hasUrl) return const SizedBox.shrink();

    if (_isImage) {
      return _PreviewFrame(
        label: widget.label,
        onOpen: _openUrl,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.network(
            widget.url!,
            height: 150,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const _UnavailablePreview(),
          ),
        ),
      );
    }

    if (_isVideo && _videoReady != null) {
      return _PreviewFrame(
        label: widget.label,
        onOpen: _openUrl,
        child: FutureBuilder<void>(
          future: _videoReady,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const SizedBox(
                height: 150,
                child: Center(child: CircularProgressIndicator()),
              );
            }
            if (snapshot.hasError ||
                !(_videoController?.value.isInitialized ?? false)) {
              return const _UnavailablePreview();
            }
            return AspectRatio(
              aspectRatio: _videoController!.value.aspectRatio,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  VideoPlayer(_videoController!),
                  IconButton.filled(
                    onPressed: () {
                      setState(() {
                        _videoController!.value.isPlaying
                            ? _videoController!.pause()
                            : _videoController!.play();
                      });
                    },
                    icon: Icon(_videoController!.value.isPlaying
                        ? Icons.pause
                        : Icons.play_arrow),
                  ),
                ],
              ),
            );
          },
        ),
      );
    }

    return _PreviewFrame(
      label: widget.label,
      onOpen: _openUrl,
      child: const _UnavailablePreview(
        icon: Icons.description_outlined,
        message: 'Document uploaded and ready to open',
      ),
    );
  }
}

class _PreviewFrame extends StatelessWidget {
  final String label;
  final Widget child;
  final VoidCallback onOpen;

  const _PreviewFrame({
    required this.label,
    required this.child,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(top: 8),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            child,
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: onOpen,
                icon: const Icon(Icons.open_in_new, size: 16),
                label: const Text('Open full file'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UnavailablePreview extends StatelessWidget {
  final IconData icon;
  final String message;

  const _UnavailablePreview({
    this.icon = Icons.broken_image_outlined,
    this.message = 'Preview unavailable',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 110,
      width: double.infinity,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 32),
          const SizedBox(height: 6),
          Text(message),
        ],
      ),
    );
  }
}
