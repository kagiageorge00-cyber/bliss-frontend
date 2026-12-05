import 'dart:async';

import 'package:flutter/material.dart';

import '../services/employer_chat_service.dart';
import 'candidate_marketplace_screen.dart';

class EmployerChatListScreen extends StatefulWidget {
  const EmployerChatListScreen({super.key, required this.employerId});

  final String employerId;

  @override
  State<EmployerChatListScreen> createState() => _EmployerChatListScreenState();
}

class _EmployerChatListScreenState extends State<EmployerChatListScreen> {
  final _chatService = EmployerChatService();
  List<Map<String, dynamic>> _conversations = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadConversations();
  }

  Future<void> _loadConversations() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final conversations = await _chatService.getConversations();
      if (mounted) setState(() => _conversations = conversations);
    } catch (error) {
      if (mounted) {
        setState(
            () => _error = error.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _conversationId(Map<String, dynamic> data) =>
      (data['conversationId'] ?? data['_id'] ?? '').toString();

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Candidate chats'),
          actions: [
            IconButton(
              tooltip: 'Refresh chats',
              onPressed: _loading ? null : _loadConversations,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        body: _loading && _conversations.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : _error != null && _conversations.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(_error!, textAlign: TextAlign.center),
                          const SizedBox(height: 12),
                          FilledButton(
                              onPressed: _loadConversations,
                              child: const Text('Retry')),
                        ],
                      ),
                    ),
                  )
                : _conversations.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.chat_bubble_outline, size: 48),
                              const SizedBox(height: 12),
                              Text('No candidate conversations yet',
                                  style:
                                      Theme.of(context).textTheme.titleMedium),
                              const SizedBox(height: 8),
                              const Text(
                                'Open a candidate profile to start a chat. Messaging is enabled after an admin-approved deployment.',
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 16),
                              FilledButton.icon(
                                onPressed: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => CandidateMarketplaceScreen(
                                      employerId: widget.employerId,
                                    ),
                                  ),
                                ),
                                icon: const Icon(Icons.people_outline),
                                label: const Text('Browse candidates'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadConversations,
                        child: ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(12),
                          itemCount: _conversations.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final conversation = _conversations[index];
                            final candidateId =
                                (conversation['candidateId'] ?? '').toString();
                            final name =
                                (conversation['candidateName'] ?? candidateId)
                                    .toString();
                            return Card(
                              child: ListTile(
                                leading: const CircleAvatar(
                                    child: Icon(Icons.person_outline)),
                                title: Text(name.isEmpty ? 'Candidate' : name),
                                subtitle: Text(
                                    (conversation['lastMessage'] ??
                                            'Open conversation')
                                        .toString(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => EmployerConversationScreen(
                                      conversationId:
                                          _conversationId(conversation),
                                      employerId: widget.employerId,
                                      candidateId: candidateId,
                                      candidateName: name,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
      );
}

class EmployerConversationScreen extends StatefulWidget {
  const EmployerConversationScreen({
    super.key,
    required this.conversationId,
    required this.employerId,
    required this.candidateId,
    required this.candidateName,
    this.embedded = false,
  });

  final String conversationId;
  final String employerId;
  final String candidateId;
  final String candidateName;
  final bool embedded;

  @override
  State<EmployerConversationScreen> createState() =>
      _EmployerConversationScreenState();
}

class _EmployerConversationScreenState
    extends State<EmployerConversationScreen> {
  final _chatService = EmployerChatService();
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  List<Map<String, dynamic>> _messages = [];
  Timer? _refreshTimer;
  bool _loading = true;
  bool _sending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadMessages();
    _refreshTimer = Timer.periodic(const Duration(seconds: 6), (_) {
      if (mounted && !_sending) _loadMessages(showLoading: false);
    });
  }

  Future<void> _loadMessages({bool showLoading = true}) async {
    if (showLoading && mounted) setState(() => _loading = true);
    try {
      final messages = await _chatService.getMessages(widget.conversationId);
      if (!mounted) return;
      setState(() {
        _messages = messages;
        _error = null;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      await _chatService.sendMessage(
        conversationId: widget.conversationId,
        employerId: widget.employerId,
        candidateId: widget.candidateId,
        message: text,
      );
      _messageController.clear();
      await _loadMessages(showLoading: false);
      if (_scrollController.hasClients) {
        await _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(error.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final conversationBody = Column(
      children: [
        if (_error != null)
          MaterialBanner(
            content: Text(_error!),
            actions: [
              TextButton(onPressed: _loadMessages, child: const Text('Retry'))
            ],
          ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _messages.isEmpty
                  ? const Center(
                      child: Text('Start the conversation with a message.'))
                  : ListView.builder(
                      controller: _scrollController,
                      reverse: true,
                      padding: const EdgeInsets.all(16),
                      itemCount: _messages.length,
                      itemBuilder: (context, index) {
                        final message = _messages[_messages.length - 1 - index];
                        final isMine = message['senderId']?.toString() ==
                            widget.employerId;
                        return Align(
                          alignment: isMine
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Container(
                            constraints: BoxConstraints(
                                maxWidth:
                                    MediaQuery.sizeOf(context).width * .78),
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: isMine
                                  ? colors.primary
                                  : colors.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              (message['message'] ?? '').toString(),
                              style: TextStyle(
                                  color: isMine
                                      ? colors.onPrimary
                                      : colors.onSurface),
                            ),
                          ),
                        );
                      },
                    ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    minLines: 1,
                    maxLines: 5,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      hintText: 'Write a message',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  tooltip: 'Send message',
                  onPressed: _sending ? null : _sendMessage,
                  icon: _sending
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ),
      ],
    );
    if (widget.embedded) return conversationBody;

    return Scaffold(
      appBar: AppBar(
          title: Text(widget.candidateName.isEmpty
              ? 'Candidate chat'
              : widget.candidateName)),
      body: conversationBody,
    );
  }
}
