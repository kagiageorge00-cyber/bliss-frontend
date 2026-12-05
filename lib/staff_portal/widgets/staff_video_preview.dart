import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class StaffVideoPreview extends StatefulWidget {
  const StaffVideoPreview({required this.url, super.key});

  final String url;

  @override
  State<StaffVideoPreview> createState() => _StaffVideoPreviewState();
}

class _StaffVideoPreviewState extends State<StaffVideoPreview> {
  late final VideoPlayerController _controller;
  late final Future<void> _initialized;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.url));
    _initialized = _controller.initialize();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _initialized,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Padding(
            padding: EdgeInsets.all(12),
            child: Text('Video preview is unavailable.'),
          );
        }
        if (snapshot.connectionState != ConnectionState.done) {
          return const SizedBox(
            width: 240,
            height: 140,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        return SizedBox(
          width: 280,
          child: Column(
            children: [
              AspectRatio(
                aspectRatio: _controller.value.aspectRatio,
                child: VideoPlayer(_controller),
              ),
              IconButton(
                tooltip: _controller.value.isPlaying
                    ? 'Pause video'
                    : 'Play video',
                onPressed: () => setState(() {
                  _controller.value.isPlaying
                      ? _controller.pause()
                      : _controller.play();
                }),
                icon: Icon(
                  _controller.value.isPlaying
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
