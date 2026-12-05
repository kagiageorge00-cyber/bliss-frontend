import 'dart:async';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../services/api_client.dart';
import 'marketing_video.dart';

class MarketingVideoPlayerScreen extends StatefulWidget {
  const MarketingVideoPlayerScreen({
    super.key,
    required this.audience,
  });

  final String audience;

  @override
  State<MarketingVideoPlayerScreen> createState() =>
      _MarketingVideoPlayerScreenState();
}

class _MarketingVideoPlayerScreenState
    extends State<MarketingVideoPlayerScreen> {
  final ApiClient _apiClient = ApiClient();
  List<MarketingVideo> _videos = const [];
  VideoPlayerController? _controller;
  int _currentIndex = 0;
  bool _loading = true;
  bool _advancing = false;
  String? _error;
  Timer? _retryTimer;

  String get _audienceLabel =>
      widget.audience == 'candidate' ? 'CANDIDATE STORIES' : 'EMPLOYER STORIES';

  @override
  void initState() {
    super.initState();
    _loadPlaylist();
  }

  @override
  void dispose() {
    _retryTimer?.cancel();
    _controller?.removeListener(_onVideoTick);
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _loadPlaylist() async {
    _retryTimer?.cancel();
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final response = await _apiClient.getMarketingVideos(widget.audience);
      final videos = response.map(MarketingVideo.fromJson).toList();
      if (!mounted) return;
      setState(() {
        _videos = videos;
        _loading = false;
      });
      if (videos.isNotEmpty) {
        await _playVideo(0);
      } else {
        _scheduleRetry();
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error.toString().replaceFirst('Exception: ', '');
      });
      _scheduleRetry();
    }
  }

  void _scheduleRetry() {
    _retryTimer?.cancel();
    _retryTimer = Timer(const Duration(seconds: 15), _loadPlaylist);
  }

  Future<void> _playVideo(int index, {int retryCount = 0}) async {
    if (_videos.isEmpty || !mounted) return;
    final previous = _controller;
    previous?.removeListener(_onVideoTick);
    _controller = null;
    await previous?.dispose();

    if (!mounted) return;
    final nextController =
        VideoPlayerController.networkUrl(Uri.parse(_videos[index].videoUrl));
    setState(() {
      _loading = true;
      _error = null;
      _currentIndex = index;
    });

    try {
      await nextController.initialize();
      await nextController.setVolume(0);
      await nextController.setLooping(_videos.length == 1);
      if (!mounted) {
        await nextController.dispose();
        return;
      }

      _controller = nextController;
      nextController.addListener(_onVideoTick);
      setState(() => _loading = false);
      await nextController.play();
    } catch (error) {
      await nextController.dispose();
      if (!mounted) return;
      if (retryCount + 1 < _videos.length) {
        await _playVideo(
          (index + 1) % _videos.length,
          retryCount: retryCount + 1,
        );
        return;
      }
      setState(() {
        _loading = false;
        _error = 'This video could not be played. Trying again may help.';
      });
      _scheduleRetry();
    }
  }

  void _onVideoTick() {
    final controller = _controller;
    if (controller == null ||
        !controller.value.isCompleted ||
        _advancing ||
        _videos.length < 2) {
      return;
    }
    _advancing = true;
    unawaited(_playVideo((_currentIndex + 1) % _videos.length).whenComplete(() {
      _advancing = false;
    }));
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return Scaffold(
      backgroundColor: const Color(0xFF07111D),
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (controller != null && controller.value.isInitialized)
            Center(
              child: AspectRatio(
                aspectRatio: controller.value.aspectRatio,
                child: VideoPlayer(controller),
              ),
            )
          else
            _buildWaitingState(),
          Positioned(
            top: 24,
            left: 28,
            child: _brandTag(),
          ),
          Positioned(
            right: 24,
            bottom: 22,
            child: Text(
              'BLISS CONNECT',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.78),
                fontSize: 16,
                fontWeight: FontWeight.w800,
                letterSpacing: 2,
                shadows: const [
                  Shadow(color: Colors.black87, blurRadius: 10),
                ],
              ),
            ),
          ),
          if (controller != null &&
              controller.value.isInitialized &&
              _videos.isNotEmpty)
            Positioned(
              left: 28,
              bottom: 26,
              child: Text(
                _videos[_currentIndex].title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  shadows: [Shadow(color: Colors.black87, blurRadius: 10)],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _brandTag() {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.48),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Text(
          _audienceLabel,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.4,
          ),
        ),
      ),
    );
  }

  Widget _buildWaitingState() {
    final heading = _error != null
        ? 'Video display unavailable'
        : _loading
            ? 'Loading Bliss Connect videos'
            : _videos.isEmpty
                ? 'Videos are coming soon'
                : 'Preparing the next video';
    final message = _error ??
        (_videos.isEmpty
            ? 'The ${widget.audience} playlist does not have any active videos yet.'
            : 'Bliss Connect helps people connect with the right opportunities.');

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620),
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.play_circle_outline,
                  size: 72, color: Color(0xFF63C391)),
              const SizedBox(height: 18),
              Text(
                'BLISS CONNECT',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.75),
                  fontWeight: FontWeight.w800,
                  letterSpacing: 3,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                heading,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.72),
                  fontSize: 16,
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: _loadPlaylist,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
