import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:bliss_mobile/candidate_portal/models/candidate_model.dart';
import 'package:bliss_mobile/candidate_portal/services/api_service.dart';
import 'package:bliss_mobile/support/video_call_screen.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key, this.initialConversationId});

  final String? initialConversationId;

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  List<MessageThread> _conversations = [];
  bool _loading = true;
  String? _error;
  bool _openedInitialConversation = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final conversations = await ApiService.getMessages();
      if (!mounted) return;
      setState(() {
        _conversations = conversations;
        _loading = false;
        _error = null;
      });
      final initialConversationId = widget.initialConversationId?.trim() ?? '';
      if (!_openedInitialConversation && initialConversationId.isNotEmpty) {
        _openedInitialConversation = true;
        MessageThread? initialConversation;
        for (final conversation in conversations) {
          if (conversation.id == initialConversationId ||
              conversation.conversationId == initialConversationId) {
            initialConversation = conversation;
            break;
          }
        }
        if (initialConversation != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SupportConversationScreen(
                  conversation: initialConversation!,
                ),
              ),
            ).then((_) {
              if (mounted) _load();
            });
          });
        }
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error.toString();
      });
    }
  }

  Future<void> _contactSupport() async {
    try {
      final conversation = await ApiService.createSupportConversation();
      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => SupportConversationScreen(conversation: conversation),
        ),
      );
      await _load();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open Bliss Support: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bliss Inbox'),
        actions: [
          IconButton(
            tooltip: 'Refresh messages',
            onPressed: _load,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _contactSupport,
        icon: const Icon(Icons.support_agent_rounded),
        label: const Text('Contact Bliss'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.wifi_off_rounded, size: 42),
                        const SizedBox(height: 12),
                        Text('Could not load messages\n$_error',
                            textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: _load,
                          icon: const Icon(Icons.refresh_rounded),
                          label: const Text('Try again'),
                        ),
                      ],
                    ),
                  ),
                )
              : _conversations.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.forum_rounded,
                                size: 54, color: colors.primary),
                            const SizedBox(height: 16),
                            Text('Your Bliss conversations',
                                style: Theme.of(context).textTheme.titleLarge),
                            const SizedBox(height: 8),
                            const Text(
                              'Your employer and support conversations will appear here.',
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 20),
                            FilledButton.icon(
                              onPressed: _contactSupport,
                              icon: const Icon(Icons.chat_rounded),
                              label: const Text('Start a conversation'),
                            ),
                          ],
                        ),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                        itemCount: _conversations.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final conversation = _conversations[index];
                          return Card(
                            clipBehavior: Clip.antiAlias,
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 8),
                              leading: CircleAvatar(
                                backgroundColor: colors.primaryContainer,
                                foregroundColor: colors.primary,
                                child: Icon(conversation.isEmployerConversation
                                    ? Icons.business_center_outlined
                                    : Icons.support_agent_rounded),
                              ),
                              title: Text(conversation.sender,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700)),
                              subtitle: Text(
                                conversation.text.isEmpty
                                    ? 'Open conversation'
                                    : conversation.text,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: const Icon(Icons.chevron_right_rounded),
                              onTap: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => SupportConversationScreen(
                                        conversation: conversation),
                                  ),
                                );
                                await _load();
                              },
                            ),
                          );
                        },
                      ),
                    ),
    );
  }
}

class SupportConversationScreen extends StatefulWidget {
  const SupportConversationScreen({required this.conversation, super.key});

  final MessageThread conversation;

  @override
  State<SupportConversationScreen> createState() =>
      _SupportConversationScreenState();
}

class _SupportConversationScreenState extends State<SupportConversationScreen> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  Timer? _refreshTimer;
  List<Map<String, dynamic>> _messages = [];
  Map<String, dynamic>? _attachment;
  bool _loading = true;
  bool _sending = false;
  bool _startingCall = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadMessages();
    _refreshTimer =
        Timer.periodic(const Duration(seconds: 8), (_) => _loadMessages());
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadMessages() async {
    try {
      final messages =
          await ApiService.getConversationMessages(widget.conversation.id);
      if (!mounted) return;
      setState(() {
        _messages = messages;
        _loading = false;
        _error = null;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
        }
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error.toString();
      });
    }
  }

  Future<void> _pickAttachment() async {
    final selection = await FilePicker.platform.pickFiles(type: FileType.any);
    if (selection == null || selection.files.isEmpty || !mounted) return;
    final path = selection.files.single.path;
    if (path == null || path.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('This file cannot be uploaded from this device.')),
      );
      return;
    }
    setState(() => _attachment = {
          'file': File(path),
          'name': selection.files.single.name,
        });
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (_sending) return;
    if (text.isEmpty && _attachment == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Type a message or attach a file first.')),
      );
      return;
    }
    setState(() => _sending = true);
    try {
      Map<String, dynamic>? uploaded;
      if (_attachment != null) {
        uploaded = await ApiService.uploadConversationAttachment(
          conversationId: widget.conversation.id,
          file: _attachment!['file'] as File,
        );
      }
      final sentMessage = await ApiService.sendConversationMessage(
        conversationId: widget.conversation.id,
        clientMessageId: const Uuid().v4(),
        text: text,
        attachment: uploaded,
      );
      if (!mounted) return;
      setState(() {
        _messages = [..._messages, sentMessage];
        _attachment = null;
      });
      _messageController.clear();
      await _loadMessages();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Message could not be sent: $error')),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _startVoiceCall() async {
    if (!widget.conversation.isSupportConversation) return;
    setState(() => _startingCall = true);
    try {
      final call =
          await ApiService.startSupportVoiceCall(widget.conversation.id);
      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => VideoCallScreen(
            channelName: call['channelName'].toString(),
            token: call['token'].toString(),
            appId: call['appId']?.toString(),
            videoEnabled: false,
            callId: call['callId']?.toString(),
            authToken: ApiService.authToken,
            uid: int.tryParse(call['uid']?.toString() ?? '') ?? 0,
            onCallStatus: (status) => ApiService.updateSupportCallStatus(
              callId: call['callId']?.toString() ?? '',
              conversationId: call['conversationId']?.toString() ?? '',
              status: status,
            ),
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Voice call could not be started: $error')),
      );
    } finally {
      if (mounted) setState(() => _startingCall = false);
    }
  }

  Widget _buildMessage(Map<String, dynamic> message) {
    final mine = message['senderType']?.toString() == 'candidate';
    final text = message['message']?.toString() ?? '';
    final url = message['attachmentUrl']?.toString() ?? '';
    final name = message['attachmentName']?.toString() ?? '';
    final mime = message['attachmentMimeType']?.toString() ?? '';
    final colors = Theme.of(context).colorScheme;
    final color = mine ? colors.primary : colors.surfaceContainerHighest;
    final foreground = mine ? colors.onPrimary : colors.onSurface;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints:
            BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .78),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 5),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(18),
              topRight: const Radius.circular(18),
              bottomLeft: Radius.circular(mine ? 18 : 5),
              bottomRight: Radius.circular(mine ? 5 : 18),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!mine) ...[
                Text(
                  message['senderType']?.toString() == 'support'
                      ? 'Bliss Support'
                      : message['senderType']?.toString() == 'employer'
                          ? widget.conversation.sender
                          : 'Bliss Team',
                  style:
                      TextStyle(color: foreground, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 5),
              ],
              if (url.isNotEmpty)
                _AttachmentPreview(url: url, name: name, mimeType: mime),
              if (text.isNotEmpty &&
                  !(url.isNotEmpty && text == 'Shared $name')) ...[
                if (url.isNotEmpty) const SizedBox(height: 8),
                Text(text, style: TextStyle(color: foreground)),
              ],
              const SizedBox(height: 4),
              Text(
                (message['createdAt'] ?? message['timestamp'] ?? '').toString(),
                style: TextStyle(
                    color: foreground.withValues(alpha: .7), fontSize: 10),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              child: Icon(widget.conversation.isEmployerConversation
                  ? Icons.business_center_outlined
                  : Icons.support_agent_rounded),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.conversation.sender),
                Text(
                  widget.conversation.isEmployerConversation
                      ? 'Employer conversation'
                      : 'Bliss Support',
                  style: const TextStyle(fontSize: 11),
                ),
              ],
            ),
          ],
        ),
        actions: [
          if (widget.conversation.isSupportConversation)
            IconButton(
              tooltip: 'Call Bliss Support',
              onPressed: _startingCall ? null : _startVoiceCall,
              icon: _startingCall
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.call_rounded),
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('Could not load this conversation: $_error'),
                            TextButton(
                                onPressed: _loadMessages,
                                child: const Text('Retry')),
                          ],
                        ),
                      )
                    : _messages.isEmpty
                        ? const Center(
                            child: Padding(
                              padding: EdgeInsets.all(32),
                              child: Text(
                                'Welcome to Bliss Support. Send a message or share a file to get started.',
                                textAlign: TextAlign.center,
                              ),
                            ),
                          )
                        : ListView(
                            controller: _scrollController,
                            padding: const EdgeInsets.all(16),
                            children: _messages.map(_buildMessage).toList(),
                          ),
          ),
          if (_attachment != null)
            ListTile(
              leading: const Icon(Icons.attach_file_rounded),
              title: Text(_attachment!['name'] as String,
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              trailing: IconButton(
                tooltip: 'Remove attachment',
                onPressed:
                    _sending ? null : () => setState(() => _attachment = null),
                icon: const Icon(Icons.close_rounded),
              ),
            ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (!widget.conversation.isEmployerConversation)
                    IconButton(
                      tooltip: 'Attach a photo, video, or document',
                      onPressed: _sending ? null : _pickAttachment,
                      icon: const Icon(Icons.attach_file_rounded),
                    ),
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      minLines: 1,
                      maxLines: 5,
                      decoration: InputDecoration(
                        hintText: 'Message Bliss Support…',
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24)),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 18, vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  IconButton.filled(
                    tooltip: 'Send message',
                    onPressed: _sending ? null : _sendMessage,
                    icon: _sending
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.send_rounded),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AttachmentPreview extends StatelessWidget {
  const _AttachmentPreview({
    required this.url,
    required this.name,
    required this.mimeType,
  });

  final String url;
  final String name;
  final String mimeType;

  @override
  Widget build(BuildContext context) {
    if (mimeType.startsWith('image/')) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.network(
          url,
          width: 240,
          height: 190,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) =>
              _fileCard(context, Icons.broken_image_rounded),
        ),
      );
    }
    if (mimeType.startsWith('video/')) {
      return _VideoAttachment(url: url);
    }
    return InkWell(
      onTap: () =>
          launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
      child: _fileCard(context, Icons.description_rounded),
    );
  }

  Widget _fileCard(BuildContext context, IconData icon) => Container(
        constraints: const BoxConstraints(minWidth: 200, maxWidth: 260),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface.withValues(alpha: .5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon),
            const SizedBox(width: 8),
            Flexible(
              child: Text(name.isEmpty ? 'Open attachment' : name,
                  maxLines: 2, overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
      );
}

class _VideoAttachment extends StatefulWidget {
  const _VideoAttachment({required this.url});
  final String url;

  @override
  State<_VideoAttachment> createState() => _VideoAttachmentState();
}

class _VideoAttachmentState extends State<_VideoAttachment> {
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
        if (snapshot.hasError) return const Icon(Icons.videocam_off_rounded);
        if (snapshot.connectionState != ConnectionState.done) {
          return const SizedBox(
            width: 220,
            height: 130,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        return SizedBox(
          width: 240,
          child: Column(
            children: [
              AspectRatio(
                aspectRatio: _controller.value.aspectRatio,
                child: VideoPlayer(_controller),
              ),
              IconButton(
                onPressed: () => setState(() {
                  _controller.value.isPlaying
                      ? _controller.pause()
                      : _controller.play();
                }),
                icon: Icon(_controller.value.isPlaying
                    ? Icons.pause_rounded
                    : Icons.play_arrow_rounded),
              ),
            ],
          ),
        );
      },
    );
  }
}
