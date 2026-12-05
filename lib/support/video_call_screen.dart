import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:bliss_mobile/config/app_config.dart';
import 'package:bliss_mobile/widgets/logo.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

bool isVideoInterviewType(String interviewType) {
  final normalizedType =
      interviewType.trim().toLowerCase().replaceAll(' ', '_');
  return !const {'voice', 'voice_call', 'audio', 'audio_call', 'phone'}
      .contains(normalizedType);
}

class VideoCallScreen extends StatefulWidget {
  final String channelName;
  final String token;
  final String? appId;
  final bool videoEnabled;
  final String? callId;
  final String? authToken;
  final Future<void> Function(String status)? onCallStatus;
  final int uid;

  const VideoCallScreen({
    super.key,
    required this.channelName,
    required this.token,
    this.appId,
    this.videoEnabled = true,
    this.callId,
    this.authToken,
    this.onCallStatus,
    this.uid = 0,
  });

  @override
  State<VideoCallScreen> createState() => _VideoCallScreenState();
}

class _VideoCallScreenState extends State<VideoCallScreen> {
  int? _remoteUid;
  int _localUid = 0;
  bool _localUserJoined = false;
  bool _remoteCallEnded = false;
  String? _connectionError;
  String? _callStatusMessage;
  RtcEngine? _engine;
  io.Socket? _callSocket;

  @override
  void initState() {
    super.initState();
    _listenForCallStatus();
    initAgora();
  }

  void _listenForCallStatus() {
    if (widget.callId == null ||
        widget.authToken == null ||
        widget.authToken!.isEmpty) {
      return;
    }
    final url = AppConfig.backendUrl.replaceAll(RegExp(r'/$'), '');
    _callSocket = io.io(
      url,
      <String, dynamic>{
        'transports': ['websocket'],
        'autoConnect': true,
        'path': '/socket.io',
        'auth': {'token': widget.authToken},
        'secure': url.startsWith('https'),
      },
    );
    _callSocket?.on('callStatus', (payload) {
      if (!mounted || payload is! Map || payload['callId'] != widget.callId) {
        return;
      }
      final status = payload['status']?.toString() ?? '';
      if (status == 'declined' || status == 'ended') {
        _remoteCallEnded = true;
        setState(() {
          _callStatusMessage = status == 'declined'
              ? 'Bliss Support could not answer this call.'
              : 'The call has ended.';
        });
        Future<void>.delayed(const Duration(seconds: 2), () {
          if (mounted && Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          }
        });
      } else if (status == 'accepted') {
        setState(() => _callStatusMessage = 'Bliss Support joined the call.');
      }
    });
  }

  Future<void> _endCallAndClose() async {
    if (!_remoteCallEnded) await widget.onCallStatus?.call('ended');
    if (mounted && Navigator.of(context).canPop()) Navigator.of(context).pop();
  }

  Future<void> initAgora() async {
    try {
      final appId = widget.appId?.trim().isNotEmpty == true
          ? widget.appId!.trim()
          : AppConfig.agoraAppId;
      if (appId.isEmpty || appId.startsWith('YOUR_')) {
        throw Exception('The Agora interview service is not configured.');
      }
      if (widget.token.isEmpty || widget.token.startsWith('placeholder-')) {
        throw Exception(
          'A valid interview token is not available. Ask the employer to start the interview, then try again.',
        );
      }

      if (!kIsWeb) {
        final permissions = await [
          Permission.microphone,
          if (widget.videoEnabled) Permission.camera,
        ].request();
        if (permissions.values.any((status) => !status.isGranted)) {
          throw Exception(widget.videoEnabled
              ? 'Camera and microphone permissions are required.'
              : 'Microphone permission is required.');
        }
      }

      final engine = createAgoraRtcEngine();
      _engine = engine;
      await engine.initialize(RtcEngineContext(
        appId: appId,
        channelProfile: ChannelProfileType.channelProfileLiveBroadcasting,
      ));

      engine.registerEventHandler(
        RtcEngineEventHandler(
          onJoinChannelSuccess: (RtcConnection connection, int elapsed) {
            if (!mounted) return;
            final localUid = connection.localUid;
            setState(() {
              if (localUid != null) _localUid = localUid;
              _localUserJoined = true;
            });
          },
          onUserJoined: (RtcConnection connection, int remoteUid, int elapsed) {
            if (!mounted) return;
            setState(() => _remoteUid = remoteUid);
          },
          onUserOffline: (RtcConnection connection, int remoteUid,
              UserOfflineReasonType reason) {
            if (!mounted) return;
            setState(() => _remoteUid = null);
          },
          onError: (ErrorCodeType errorCode, String message) {
            if (!mounted) return;
            setState(() {
              _connectionError =
                  'Interview connection error: $message ($errorCode)';
            });
          },
        ),
      );

      await engine.setClientRole(role: ClientRoleType.clientRoleBroadcaster);
      await engine.enableAudio();
      if (widget.videoEnabled) {
        await engine.enableVideo();
        await engine.startPreview();
      }
      await engine.joinChannel(
        token: widget.token,
        channelId: widget.channelName,
        uid: widget.uid,
        options: ChannelMediaOptions(
          publishCameraTrack: widget.videoEnabled,
          publishMicrophoneTrack: true,
        ),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _connectionError = error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  void dispose() {
    _callSocket?.disconnect();
    _callSocket?.dispose();
    final engine = _engine;
    if (engine != null) {
      engine.leaveChannel();
      engine.release();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final engine = _engine;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.videoEnabled ? 'Video Call' : 'Voice Call'),
        leading: IconButton(
          tooltip: 'End call',
          onPressed: _endCallAndClose,
          icon: const Icon(Icons.call_end_rounded),
        ),
      ),
      body: Stack(
        children: [
          Center(
            child: IgnorePointer(
              child: Opacity(
                opacity: 0.08,
                child: const Logo(width: 240, height: 240),
              ),
            ),
          ),
          Center(
            child: _remoteVideo(),
          ),
          Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 100,
              height: 150,
              child: Center(
                child: _localUserJoined
                    ? widget.videoEnabled
                        ? engine == null
                            ? const CircularProgressIndicator()
                            : AgoraVideoView(
                                controller: VideoViewController(
                                  rtcEngine: engine,
                                  canvas: VideoCanvas(uid: _localUid),
                                ),
                              )
                        : const Icon(Icons.mic, size: 36)
                    : const CircularProgressIndicator(),
              ),
            ),
          ),
          if (_callStatusMessage != null)
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(_callStatusMessage!),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _remoteVideo() {
    if (_connectionError != null) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          _connectionError!,
          textAlign: TextAlign.center,
        ),
      );
    }
    if (_remoteUid != null) {
      if (!widget.videoEnabled) {
        return const Center(
          child: Icon(Icons.mic, size: 48),
        );
      }
      final engine = _engine;
      if (engine == null) {
        return const Text(
          'Connecting to the interview...',
          textAlign: TextAlign.center,
        );
      }
      return AgoraVideoView(
        controller: VideoViewController.remote(
          rtcEngine: engine,
          canvas: VideoCanvas(uid: _remoteUid),
          connection: RtcConnection(channelId: widget.channelName),
        ),
      );
    } else {
      return Text(
        _localUserJoined
            ? 'Connected. Waiting for the other person to join...'
            : 'Connecting to the interview...',
        textAlign: TextAlign.center,
      );
    }
  }
}
