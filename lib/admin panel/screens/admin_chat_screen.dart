import 'package:flutter/material.dart';
import '../widgets/admin_panel_widgets.dart';
import '../../services/admin_service.dart';

class AdminChatScreen extends StatefulWidget {
  const AdminChatScreen({super.key});

  @override
  State<AdminChatScreen> createState() => _AdminChatScreenState();
}

class _AdminChatScreenState extends State<AdminChatScreen> {
  final AdminService _adminService = AdminService();
  final TextEditingController _replyController = TextEditingController();
  List<Map<String, dynamic>> _conversations = [];
  List<Map<String, dynamic>> _messages = [];
  Map<String, dynamic>? _selectedConversation;
  bool _loading = true;
  bool _sending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadConversations();
  }

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  Future<void> _loadConversations() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final conversations = await _adminService.getCandidateConversations();
      if (!mounted) return;
      setState(() {
        _conversations = conversations;
        _selectedConversation =
            conversations.isNotEmpty ? conversations[0] : null;
        _loading = false;
      });
      if (_selectedConversation != null) {
        await _loadMessages(_selectedConversation!['id']?.toString() ?? '');
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Unable to load conversations from the backend.';
        _loading = false;
      });
    }
  }

  Future<void> _loadMessages(String conversationId) async {
    if (conversationId.isEmpty) return;
    setState(() {
      _loading = true;
      _error = null;
      _messages = [];
    });
    try {
      final messages = await _adminService.getCandidateMessages(conversationId);
      if (!mounted) return;
      setState(() {
        _messages = messages;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Unable to load messages for the selected conversation.';
        _loading = false;
      });
    }
  }

  Future<void> _sendReply() async {
    final text = _replyController.text.trim();
    final conversationId = _selectedConversation?['id']?.toString() ?? '';
    if (text.isEmpty || conversationId.isEmpty) return;

    setState(() {
      _sending = true;
    });

    final success =
        await _adminService.sendCandidateMessage(conversationId, text);
    if (!mounted) return;

    if (success) {
      _replyController.clear();
      await _loadMessages(conversationId);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to send reply.')),
      );
    }

    setState(() {
      _sending = false;
    });
  }

  bool _isAdminMessage(Map<String, dynamic> message) {
    final sender = (message['sender'] ?? '').toString().toLowerCase();
    return sender.contains('admin') || sender.contains('support');
  }

  @override
  Widget build(BuildContext context) {
    final title = 'Bliss Chat Management';
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(
                  'Answer candidate conversations, monitor live chats, and keep the Bliss app messaging flow connected.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? Center(child: Text(_error!))
                    : LayoutBuilder(
                        builder: (context, constraints) {
                          final isWide = constraints.maxWidth >= 900;
                          return isWide
                              ? Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Expanded(
                                        flex: 2,
                                        child: _buildConversationPanel()),
                                    const SizedBox(width: 12),
                                    Expanded(
                                        flex: 3, child: _buildMessagePanel()),
                                  ],
                                )
                              : Column(
                                  children: [
                                    Expanded(child: _buildConversationPanel()),
                                    const SizedBox(height: 12),
                                    Expanded(child: _buildMessagePanel()),
                                  ],
                                );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildConversationPanel() {
    return AdminSectionCard(
      title: 'Candidate conversations',
      children: [
        if (_conversations.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('No conversations available.'),
          )
        else
          ..._conversations.map((conversation) {
            final selected = conversation['id'] == _selectedConversation?['id'];
            return ListTile(
              selected: selected,
              title: Text(conversation['title']?.toString() ?? 'Conversation'),
              subtitle: Text(conversation['lastMessage']?.toString() ??
                  conversation['summary']?.toString() ??
                  'Tap to view messages'),
              trailing: Text(conversation['updatedAt']?.toString() ?? ''),
              onTap: () {
                setState(() {
                  _selectedConversation = conversation;
                });
                _loadMessages(conversation['id']?.toString() ?? '');
              },
            );
          }),
      ],
    );
  }

  Widget _buildMessagePanel() {
    if (_selectedConversation == null) {
      return const AdminSectionCard(
        title: 'Conversation details',
        children: [
          Padding(
            padding: EdgeInsets.all(16),
            child: Text('Select a conversation to display messages.'),
          ),
        ],
      );
    }

    return AdminSectionCard(
      title: 'Messages',
      trailing: Text(
        _selectedConversation?['customerName']?.toString() ??
            _selectedConversation?['title']?.toString() ??
            'Candidate conversation',
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      children: [
        if (_messages.isEmpty)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'No messages yet. Use the form below to send the first reply.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          )
        else
          SizedBox(
            height: 360,
            child: ListView.separated(
              itemCount: _messages.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final message = _messages[index];
                final isAdmin = _isAdminMessage(message);
                return Align(
                  alignment:
                      isAdmin ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.7),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isAdmin
                          ? Theme.of(context).colorScheme.primary.withAlpha(36)
                          : Theme.of(context)
                              .colorScheme
                              .surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          message['text']?.toString() ??
                              message['body']?.toString() ??
                              '—',
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${message['sender'] ?? 'Unknown'} · ${message['createdAt'] ?? ''}',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _replyController,
                minLines: 1,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'Type your reply...',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton(
              onPressed: _sending ? null : _sendReply,
              child: _sending
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Send'),
            ),
          ],
        ),
      ],
    );
  }
}
