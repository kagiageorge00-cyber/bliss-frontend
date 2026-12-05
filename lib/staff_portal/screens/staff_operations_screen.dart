import 'dart:async';
import 'dart:io';

import 'package:fl_chart/fl_chart.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:record/record.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import 'package:bliss_mobile/config/app_config.dart';
import 'package:bliss_mobile/theme.dart';
import 'package:bliss_mobile/staff_portal/models/staff_models.dart';
import 'package:bliss_mobile/staff_portal/utils/message_time_formatter.dart';
import 'package:bliss_mobile/staff_portal/auth/staff_auth.dart';
import 'package:bliss_mobile/staff_portal/screens/staff_notifications_screen.dart';
import 'package:bliss_mobile/staff_portal/services/staff_api_service.dart';
import 'package:bliss_mobile/staff_portal/widgets/staff_video_preview.dart';
import 'package:bliss_mobile/support/video_call_screen.dart';
import 'package:url_launcher/url_launcher.dart';

String _replyDeliveryStatus(Map<String, dynamic> reply) {
  final channels =
      reply['channels'] is Map ? reply['channels'] as Map : const {};
  final appInbox =
      channels['appInbox'] is Map ? channels['appInbox'] as Map : const {};
  final whatsapp =
      channels['whatsapp'] is Map ? channels['whatsapp'] as Map : const {};
  if (reply['channel'] == 'bliss_app') {
    if (appInbox['success'] == true) {
      return 'Reply saved and synced to the Bliss app.';
    }

    return 'Reply saved in staff inbox, but it could not be synced to the Bliss app: '
        '${appInbox['error'] ?? appInbox['reason'] ?? 'conversation unavailable'}';
  }

  final push = channels['push'] is Map ? channels['push'] as Map : const {};
  final pushSent = push['sent'] is num ? (push['sent'] as num).toInt() : 0;

  if (whatsapp['success'] == true) {
    return 'Reply saved. WhatsApp accepted the message; app push sent to $pushSent device(s).';
  }

  final whatsappError = whatsapp['error']?.toString();
  return whatsappError?.isNotEmpty == true
      ? 'Reply saved in Bliss Connect; WhatsApp did not send: $whatsappError'
      : 'Reply saved in Bliss Connect; no opted-in WhatsApp recipient was available.';
}

class StaffOperationsScreen extends StatefulWidget {
  const StaffOperationsScreen({super.key});

  @override
  State<StaffOperationsScreen> createState() => _StaffOperationsScreenState();
}

class _StaffOperationsScreenState extends State<StaffOperationsScreen> {
  late Future<List<StaffConversationModel>> _conversationsFuture;
  Future<List<StaffMessageModel>> _messagesFuture = Future.value([]);
  final ScrollController _messagesScrollController = ScrollController();
  final TextEditingController _replyController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  final AudioRecorder _audioRecorder = AudioRecorder();
  Timer? _refreshTimer;
  io.Socket? _inboxSocket;
  bool _isRefreshing = false;
  bool _isCallDialogOpen = false;
  bool _isSendingReply = false;
  bool _isSharingJob = false;
  bool _isRecordingVoice = false;
  final List<String> _filters = const [
    'All',
    'New',
    'Open',
    'Waiting Candidate',
    'Waiting Staff',
    'Closed',
  ];
  static const List<String> _serviceQueues = [
    'All chats',
    'Candidate Chats',
    'Employer Chats',
    'Visa Applications',
    'Ticket Booking Chats',
    'Holiday Booking Chats',
    'Holiday Chat',
    'Unclassified',
  ];
  String _selectedFilter = 'All';
  String _selectedQueue = 'All chats';
  String _selectedChannel = 'All';
  String _replyChannel = 'bliss_app';
  StaffConversationModel? _selectedConversation;
  bool _showMobileThread = false;
  String _currentStaffName = '';
  String _currentStaffEmail = '';

  @override
  void initState() {
    super.initState();
    _conversationsFuture = StaffApiService.fetchChats();
    _loadCurrentStaffIdentity();
    _connectInboxSocket();
    _refreshTimer = Timer.periodic(const Duration(seconds: 20), (_) {
      _refreshLiveData();
    });
  }

  Future<void> _loadCurrentStaffIdentity() async {
    final staff = await StaffAuth.getStaff();
    if (!mounted || staff == null) return;
    setState(() {
      _currentStaffName = (staff['fullName'] ?? staff['name'] ?? '')
          .toString()
          .trim()
          .toLowerCase();
      _currentStaffEmail =
          (staff['email'] ?? '').toString().trim().toLowerCase();
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _inboxSocket?.disconnect();
    _inboxSocket?.dispose();
    _replyController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    _messagesScrollController.dispose();
    unawaited(_audioRecorder.dispose());
    super.dispose();
  }

  Future<void> _connectInboxSocket() async {
    final token = await StaffAuth.getToken();
    if (!mounted || token == null || token.isEmpty) return;
    final url = AppConfig.backendUrl.replaceAll(RegExp(r'/$'), '');
    final socket = io.io(
      url,
      <String, dynamic>{
        'transports': ['websocket'],
        'autoConnect': true,
        'path': '/socket.io',
        'auth': {'token': token},
        'secure': url.startsWith('https'),
      },
    );
    _inboxSocket = socket;
    socket.on('notification', (payload) {
      if (!mounted || payload is! Map) return;
      final notification = Map<String, dynamic>.from(payload);
      _refreshLiveData();
      final type = notification['notificationType']?.toString() ?? '';
      if (type == 'bliss_app_message' || type == 'support_call') {
        final message = notification['message']?.toString() ??
            notification['title']?.toString() ??
            'New Bliss inbox activity';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            action: SnackBarAction(
              label: 'OPEN',
              onPressed: () async {
                final id = notification['entityId']?.toString() ?? '';
                if (id.isEmpty) return;
                await _refreshLiveData();
                if (!context.mounted) return;
                final conversations = await StaffApiService.fetchChats();
                final match =
                    conversations.where((item) => item.conversationId == id);
                if (match.isNotEmpty) _loadConversationMessages(match.first);
              },
            ),
          ),
        );
      }
    });
    socket.on('incomingCall', (payload) {
      if (payload is Map) _showIncomingCall(Map<String, dynamic>.from(payload));
    });
  }

  Future<void> _showIncomingCall(Map<String, dynamic> call) async {
    if (!mounted || _isCallDialogOpen) return;
    _isCallDialogOpen = true;
    final conversationId = call['conversationId']?.toString() ?? '';
    final callId = call['callId']?.toString() ?? '';
    final action = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        icon:
            const Icon(Icons.call_rounded, color: BrandColors.green, size: 34),
        title: Text(
          call['videoEnabled'] == true
              ? 'Incoming video call'
              : 'Incoming voice call',
        ),
        content:
            Text('${call['customerName'] ?? 'A customer'} is calling support.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, 'declined'),
            child: const Text('Decline'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.pop(dialogContext, 'accepted'),
            icon: Icon(
              call['videoEnabled'] == true
                  ? Icons.videocam_rounded
                  : Icons.call_rounded,
            ),
            label: const Text('Answer'),
          ),
        ],
      ),
    );
    _isCallDialogOpen = false;
    if (!mounted ||
        action == null ||
        conversationId.isEmpty ||
        callId.isEmpty) {
      return;
    }
    try {
      await StaffApiService.updateSupportCallStatus(
        conversationId: conversationId,
        callId: callId,
        status: action,
      );
      if (action != 'accepted' || !mounted) return;
      final staffToken = await StaffAuth.getToken();
      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => VideoCallScreen(
            channelName: call['channelName'].toString(),
            token: call['token'].toString(),
            appId: call['appId']?.toString(),
            videoEnabled: call['videoEnabled'] == true,
            callId: callId,
            authToken: staffToken,
            uid: int.tryParse(call['uid']?.toString() ?? '') ?? 0,
            onCallStatus: (status) => StaffApiService.updateSupportCallStatus(
              conversationId: conversationId,
              callId: callId,
              status: status,
            ),
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not join the call: $error')),
      );
    }
  }

  Future<void> _refreshLiveData() async {
    if (!mounted || _isRefreshing) return;
    _isRefreshing = true;
    try {
      final conversations = await StaffApiService.fetchChats();
      final selectedId = _selectedConversation?.conversationId;
      StaffConversationModel? refreshedSelection;
      List<StaffMessageModel>? refreshedMessages;
      if (selectedId != null) {
        for (final conversation in conversations) {
          if (conversation.conversationId == selectedId) {
            refreshedSelection = conversation;
            break;
          }
        }
        if (refreshedSelection != null) {
          refreshedMessages =
              await StaffApiService.fetchChatMessages(selectedId);
        }
      }
      if (!mounted) return;
      setState(() {
        _conversationsFuture = Future.value(conversations);
        if (refreshedSelection != null) {
          _selectedConversation = refreshedSelection;
          _messagesFuture =
              Future.value(refreshedMessages ?? <StaffMessageModel>[]);
        }
      });
    } catch (_) {
      // Keep the last successful data visible during temporary connection drops.
    } finally {
      _isRefreshing = false;
    }
  }

  List<StaffConversationModel> _filterConversations(
      List<StaffConversationModel> conversations) {
    final channelFiltered = _selectedChannel == 'All'
        ? conversations
        : conversations.where((conversation) {
            final channels = conversation.channels;
            if (channels.isEmpty) return _selectedChannel == 'Bliss app';
            return channels.contains(
              _selectedChannel == 'WhatsApp' ? 'whatsapp' : 'bliss_app',
            );
          }).toList();
    final queueFiltered = _queueConversations(channelFiltered);
    final statusFiltered = _selectedFilter == 'All'
        ? queueFiltered
        : queueFiltered
            .where((conversation) =>
                conversation.status.toLowerCase() ==
                _selectedFilter.toLowerCase())
            .toList();
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return statusFiltered;
    return statusFiltered.where((conversation) {
      return conversation.customerName.toLowerCase().contains(query) ||
          conversation.blissId.toLowerCase().contains(query) ||
          conversation.lastMessage.toLowerCase().contains(query) ||
          conversation.country.toLowerCase().contains(query) ||
          conversation.queueName.toLowerCase().contains(query);
    }).toList();
  }

  List<StaffConversationModel> _queueConversations(
      List<StaffConversationModel> conversations) {
    return _selectedQueue == 'All chats'
        ? conversations
        : conversations
            .where(
                (conversation) => _belongsToQueue(conversation, _selectedQueue))
            .toList();
  }

  bool _belongsToQueue(StaffConversationModel conversation, String queue) {
    final metadata = conversation.queueName.trim().toLowerCase();
    final type = conversation.queueType.trim().toLowerCase();
    final userType = conversation.userType.trim().toLowerCase();
    if (type == 'unclassified' || metadata == 'unclassified') {
      return queue == 'Unclassified';
    }
    if (type.isNotEmpty) {
      if (_serviceQueues.contains(queue)) return type == queue.toLowerCase();
      return conversation.queueName.trim() == queue;
    }
    switch (queue) {
      case 'Candidate Chats':
        return metadata.contains('candidate') ||
            userType.contains('candidate') ||
            userType.contains('applicant') ||
            userType.contains('jobseeker');
      case 'Employer Chats':
        return metadata.contains('employer') || userType.contains('employer');
      case 'Visa Applications':
        return metadata.contains('visa');
      case 'Ticket Booking Chats':
        return metadata.contains('ticket') ||
            metadata.contains('flight booking');
      case 'Holiday Booking Chats':
        return metadata.contains('holiday booking') ||
            metadata.contains('holiday reservation');
      case 'Holiday Chat':
        return metadata == 'holiday' || metadata == 'holiday chat';
      case 'Unclassified':
        return metadata.isEmpty &&
            !userType.contains('candidate') &&
            !userType.contains('employer');
      default:
        return conversation.queueName.trim() == queue;
    }
  }

  List<String> _availableQueues(List<StaffConversationModel> conversations) {
    final queues = <String>{..._serviceQueues};
    for (final conversation in conversations) {
      final name = conversation.queueName.trim();
      if (name.isNotEmpty &&
          !_serviceQueues
              .any((item) => item.toLowerCase() == name.toLowerCase())) {
        queues.add(name);
      }
    }
    return queues.toList();
  }

  bool _isOperationsLead(Map<String, dynamic>? staff) {
    final role = staff?['role']?.toString().trim().toLowerCase() ?? '';
    final rank = staff?['rank']?.toString().trim().toLowerCase() ?? '';
    return const {
          'admin',
          'administrator',
          'super admin',
          'system administrator',
          'operations lead',
          'operations manager',
          'supervisor',
        }.contains(role) ||
        const {'administrator', 'supervisor'}.contains(rank);
  }

  String _defaultQueueForDepartment(String department) => switch (department) {
        'Recruitment' => 'Candidate Chats',
        'Employer Relations' => 'Employer Chats',
        'Visa' => 'Visa Applications',
        'Travel' => 'Holiday Chat',
        _ => 'Unclassified',
      };

  List<String> _queuesForDepartment(String department) => switch (department) {
        'Recruitment' => const ['Candidate Chats'],
        'Employer Relations' => const ['Employer Chats'],
        'Visa' => const ['Visa Applications'],
        'Travel' => const [
            'Ticket Booking Chats',
            'Holiday Booking Chats',
            'Holiday Chat',
          ],
        _ => const ['Unclassified'],
      };

  Future<void> _assignConversation(StaffConversationModel conversation) async {
    Map<String, dynamic>? staff;
    try {
      staff = await StaffAuth.getStaff();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not load your staff account: $error')),
      );
      return;
    }
    if (!mounted) return;
    final canTransfer = _isOperationsLead(staff);
    final departments = <String>[
      'Recruitment',
      'Employer Relations',
      'Visa',
      'Travel',
      'Customer Care',
    ];
    String selectedDepartment =
        conversation.department.isEmpty || conversation.department == '—'
            ? 'Customer Care'
            : conversation.department;
    if (!departments.contains(selectedDepartment)) {
      departments.add(selectedDepartment);
    }
    final initialQueueType = conversation.queueType.isNotEmpty
        ? conversation.queueType
        : _defaultQueueForDepartment(selectedDepartment);
    String selectedQueueType =
        _queuesForDepartment(selectedDepartment).contains(initialQueueType)
            ? initialQueueType
            : _defaultQueueForDepartment(selectedDepartment);
    String selectedAssignee =
        conversation.assignedTo.contains('@') ? conversation.assignedTo : '';
    var staffFuture = StaffApiService.fetchStaffAccounts(
      department: selectedDepartment,
      conversationId: conversation.conversationId,
    );
    var saving = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title:
              Text(canTransfer ? 'Route conversation' : 'Assign conversation'),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (canTransfer) ...[
                  const Text('Service department'),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: selectedDepartment,
                    items: departments
                        .map((department) => DropdownMenuItem(
                              value: department,
                              child: Text(department),
                            ))
                        .toList(),
                    onChanged: saving
                        ? null
                        : (department) {
                            if (department == null) return;
                            setDialogState(() {
                              selectedDepartment = department;
                              selectedQueueType =
                                  _defaultQueueForDepartment(department);
                              selectedAssignee = '';
                              staffFuture = StaffApiService.fetchStaffAccounts(
                                department: department,
                                conversationId: conversation.conversationId,
                              );
                            });
                          },
                  ),
                  const SizedBox(height: 12),
                  const Text('Chat queue'),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: selectedQueueType,
                    items: _queuesForDepartment(selectedDepartment)
                        .map((queue) => DropdownMenuItem(
                              value: queue,
                              child: Text(queue),
                            ))
                        .toList(),
                    onChanged: saving
                        ? null
                        : (queue) {
                            if (queue != null) {
                              setDialogState(() => selectedQueueType = queue);
                            }
                          },
                  ),
                  const SizedBox(height: 16),
                ],
                const Text('Assigned staff member'),
                const SizedBox(height: 8),
                FutureBuilder<List<StaffAccountModel>>(
                  future: staffFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const LinearProgressIndicator();
                    }
                    if (snapshot.hasError) {
                      return Text('Could not load staff: ${snapshot.error}');
                    }
                    final accounts = snapshot.data ?? <StaffAccountModel>[];
                    final emails =
                        accounts.map((account) => account.email).toSet();
                    final value = emails.contains(selectedAssignee)
                        ? selectedAssignee
                        : '';
                    return DropdownButtonFormField<String>(
                      initialValue: value,
                      isExpanded: true,
                      items: [
                        const DropdownMenuItem(
                            value: '', child: Text('Unassigned')),
                        ...accounts.map((account) => DropdownMenuItem(
                              value: account.email,
                              child:
                                  Text('${account.fullName} · ${account.role}'),
                            )),
                      ],
                      onChanged: saving
                          ? null
                          : (assignee) => setDialogState(
                                () => selectedAssignee = assignee ?? '',
                              ),
                    );
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: saving
                  ? null
                  : () async {
                      setDialogState(() => saving = true);
                      try {
                        final updated =
                            await StaffApiService.assignConversation(
                          conversationId: conversation.conversationId,
                          assignedTo: selectedAssignee,
                          department: selectedDepartment,
                          queueType: selectedQueueType,
                        );
                        if (!context.mounted) return;
                        setState(() {
                          _selectedConversation =
                              StaffConversationModel.fromJson(updated);
                          _conversationsFuture = StaffApiService.fetchChats();
                        });
                        Navigator.pop(dialogContext);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content:
                                  Text('Conversation routed successfully')),
                        );
                      } catch (error) {
                        if (!context.mounted) return;
                        setDialogState(() => saving = false);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                              content:
                                  Text('Could not route conversation: $error')),
                        );
                      }
                    },
              child: Text(saving ? 'Saving…' : 'Save routing'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _updateConversationStatus(
      StaffConversationModel conversation, String status) async {
    try {
      final updated = await StaffApiService.updateChatStatus(
        conversationId: conversation.conversationId,
        status: status,
      );
      if (!mounted) return;
      setState(() {
        _selectedConversation = StaffConversationModel.fromJson(updated);
        _conversationsFuture = StaffApiService.fetchChats();
      });
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update status: $error')),
      );
    }
  }

  Future<void> _scheduleFollowUp(StaffConversationModel conversation) async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate:
          conversation.nextFollowUpAt ?? now.add(const Duration(days: 1)),
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (pickedDate == null || !mounted) return;
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: conversation.nextFollowUpAt == null
          ? const TimeOfDay(hour: 9, minute: 0)
          : TimeOfDay.fromDateTime(conversation.nextFollowUpAt!),
    );
    if (pickedTime == null || !mounted) return;
    final scheduled = DateTime(pickedDate.year, pickedDate.month,
        pickedDate.day, pickedTime.hour, pickedTime.minute);
    try {
      final updated = await StaffApiService.scheduleChatFollowUp(
        conversationId: conversation.conversationId,
        nextFollowUpAt: scheduled,
        followUpNote: conversation.followUpNote,
      );
      if (!mounted) return;
      setState(() {
        _selectedConversation = StaffConversationModel.fromJson(updated);
        _conversationsFuture = StaffApiService.fetchChats();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Follow-up scheduled')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not schedule follow-up: $error')),
      );
    }
  }

  void _scrollToLatestMessage() {
    if (_messagesScrollController.hasClients) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_messagesScrollController.hasClients) return;
        _messagesScrollController.animateTo(
          _messagesScrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
        );
      });
    }
  }

  Future<void> _loadConversationMessages(
      StaffConversationModel conversation) async {
    if (!mounted) return;
    setState(() {
      _selectedConversation = conversation.copyWith(unreadCount: 0);
      _replyChannel = conversation.channels.contains('whatsapp') &&
              (_selectedChannel == 'WhatsApp' ||
                  !conversation.channels.contains('bliss_app'))
          ? 'whatsapp'
          : 'bliss_app';
      _showMobileThread = true;
      _messagesFuture =
          StaffApiService.fetchChatMessages(conversation.conversationId);
      _conversationsFuture = StaffApiService.fetchChats();
    });
    await Future.microtask(_scrollToLatestMessage);
  }

  Future<void> _sendReply() async {
    final conversation = _selectedConversation;
    final text = _replyController.text.trim();
    if (conversation == null ||
        !conversation.canReply ||
        text.isEmpty ||
        _isSendingReply) {
      return;
    }

    setState(() => _isSendingReply = true);
    try {
      final result = await StaffApiService.replyToConversation(
        conversationId: conversation.conversationId,
        text: text,
        channel: _replyChannel,
      );
      if (!mounted) return;
      _replyController.clear();
      setState(() {
        _messagesFuture =
            StaffApiService.fetchChatMessages(conversation.conversationId);
        _conversationsFuture = StaffApiService.fetchChats();
        _selectedConversation = conversation.copyWith(
          status: 'Waiting Candidate',
          unreadCount: 0,
          lastMessage: text,
          lastActive: 'Just now',
          lastMessageAt: DateTime.now(),
        );
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_replyDeliveryStatus(result))),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Reply failed: $error')),
      );
    } finally {
      if (mounted) setState(() => _isSendingReply = false);
    }
  }

  Future<void> _shareMarketplaceJob() async {
    final conversation = _selectedConversation;
    if (conversation == null ||
        !conversation.canReply ||
        _replyChannel != 'bliss_app' ||
        _isSendingReply ||
        _isSharingJob) {
      return;
    }

    setState(() => _isSharingJob = true);
    try {
      final jobs = await StaffApiService.fetchChatShareableJobs();
      if (!mounted) return;
      if (jobs.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('There are no active jobs to share.')),
        );
        return;
      }

      String searchQuery = '';
      final job = await showDialog<Map<String, dynamic>>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (context, setDialogState) {
            final query = searchQuery.trim().toLowerCase();
            final filteredJobs = jobs.where((item) {
              final searchable = [
                item['title'],
                item['jobId'],
                item['employerName'],
                item['location'],
              ].join(' ').toLowerCase();
              return query.isEmpty || searchable.contains(query);
            }).toList();

            return AlertDialog(
              title: const Text('Share a marketplace job'),
              content: SizedBox(
                width: 520,
                height: 420,
                child: Column(
                  children: [
                    TextField(
                      autofocus: true,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search_rounded),
                        hintText: 'Search title, employer, location, or ID',
                      ),
                      onChanged: (value) =>
                          setDialogState(() => searchQuery = value),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: filteredJobs.isEmpty
                          ? const Center(
                              child: Text('No active jobs match that search.'),
                            )
                          : ListView.separated(
                              itemCount: filteredJobs.length,
                              separatorBuilder: (_, __) =>
                                  const Divider(height: 1),
                              itemBuilder: (context, index) {
                                final item = filteredJobs[index];
                                return ListTile(
                                  title: Text(
                                    item['title']?.toString() ??
                                        'Job opportunity',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  subtitle: Text(
                                    [
                                      item['employerName'],
                                      item['location'],
                                      item['jobId'],
                                    ]
                                        .whereType<String>()
                                        .where((value) => value.isNotEmpty)
                                        .join(' · '),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  trailing:
                                      const Icon(Icons.send_rounded, size: 18),
                                  onTap: () =>
                                      Navigator.of(dialogContext).pop(item),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
              ],
            );
          },
        ),
      );
      if (!mounted || job == null) return;

      final jobId = job['jobId']?.toString().trim() ?? '';
      final title = job['title']?.toString().trim() ?? 'Job opportunity';
      if (jobId.isEmpty) {
        throw StateError('The selected listing is missing its job ID.');
      }

      setState(() => _isSendingReply = true);
      final result = await StaffApiService.replyToConversation(
        conversationId: conversation.conversationId,
        text: 'Shared job: $title',
        channel: 'bliss_app',
        jobId: jobId,
      );
      if (!mounted) return;

      final channels =
          result['channels'] is Map ? result['channels'] as Map : const {};
      final appInbox =
          channels['appInbox'] is Map ? channels['appInbox'] as Map : const {};
      setState(() {
        _messagesFuture =
            StaffApiService.fetchChatMessages(conversation.conversationId);
        _conversationsFuture = StaffApiService.fetchChats();
        _selectedConversation = conversation.copyWith(
          status: 'Waiting Candidate',
          unreadCount: 0,
          lastMessage: 'Shared job: $title',
          lastActive: 'Just now',
          lastMessageAt: DateTime.now(),
        );
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            appInbox['success'] == true
                ? 'Job shared with the customer.'
                : 'Job saved, but could not be delivered to the Bliss app: '
                    '${appInbox['error'] ?? appInbox['reason'] ?? 'delivery failed'}',
          ),
        ),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not share the job: $error')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSendingReply = false;
          _isSharingJob = false;
        });
      }
    }
  }

  Future<void> _uploadReplyFile(File file, {required String filename}) async {
    await _uploadReplyBytes(await file.readAsBytes(), filename: filename);
  }

  Future<void> _uploadReplyBytes(Uint8List bytes,
      {required String filename}) async {
    final conversation = _selectedConversation;
    if (conversation == null || !conversation.canReply || _isSendingReply) {
      return;
    }
    final caption = _replyController.text.trim();
    setState(() => _isSendingReply = true);
    try {
      final result = await StaffApiService.uploadChatAttachment(
        conversationId: conversation.conversationId,
        bytes: bytes,
        filename: filename,
        channel: _replyChannel,
        caption: caption,
      );
      if (!mounted) return;
      _replyController.clear();
      setState(() {
        _messagesFuture =
            StaffApiService.fetchChatMessages(conversation.conversationId);
        _conversationsFuture = StaffApiService.fetchChats();
      });
      final channels =
          result['channels'] is Map ? result['channels'] as Map : const {};
      final delivery =
          channels['whatsapp'] is Map ? channels['whatsapp'] as Map : const {};
      final appInbox =
          channels['appInbox'] is Map ? channels['appInbox'] as Map : const {};
      final status = _replyChannel == 'whatsapp'
          ? delivery['success'] == true
              ? 'Attachment saved and sent through WhatsApp.'
              : 'Attachment saved; WhatsApp did not send: ${delivery['error'] ?? 'delivery failed'}'
          : appInbox['success'] == true
              ? 'Attachment saved and synced to the Bliss app.'
              : 'Attachment saved in staff inbox, but it could not be synced to the Bliss app: ${appInbox['error'] ?? appInbox['reason'] ?? 'conversation unavailable'}';
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(status)));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Attachment could not be sent: $error')),
      );
    } finally {
      if (mounted) setState(() => _isSendingReply = false);
    }
  }

  Future<void> _pickReplyFile() async {
    try {
      final selection = await FilePicker.platform.pickFiles(
        type: FileType.any,
        withData: kIsWeb,
      );
      if (selection == null || selection.files.isEmpty || !mounted) return;
      final selected = selection.files.single;
      if (selected.bytes != null) {
        await _uploadReplyBytes(selected.bytes!, filename: selected.name);
        return;
      }
      final path = selected.path;
      if (path == null || path.isEmpty) {
        throw Exception(
            'This file cannot be opened from the selected location.');
      }
      await _uploadReplyFile(File(path), filename: selected.name);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not select the file: $error')),
      );
    }
  }

  Future<void> _recordVideoReply() async {
    try {
      final video = await ImagePicker().pickVideo(
        source: ImageSource.camera,
        maxDuration: const Duration(minutes: 5),
      );
      if (video == null || !mounted) return;
      await _uploadReplyBytes(await video.readAsBytes(), filename: video.name);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not record video: $error')),
      );
    }
  }

  Future<void> _toggleVoiceRecording() async {
    if (_isRecordingVoice) {
      try {
        final path = await _audioRecorder.stop();
        if (mounted) setState(() => _isRecordingVoice = false);
        if (path == null) throw Exception('No voice recording was created.');
        late final Uint8List bytes;
        late final String filename;
        if (kIsWeb) {
          final response = await http.get(Uri.parse(path));
          if (response.statusCode < 200 || response.statusCode >= 300) {
            throw Exception('The voice recording could not be read.');
          }
          bytes = response.bodyBytes;
          final mimeType =
              response.headers['content-type']?.split(';').first.trim() ?? '';
          final extension = switch (mimeType) {
            'audio/mp4' => 'm4a',
            'audio/ogg' => 'ogg',
            'audio/opus' => 'opus',
            'audio/aac' => 'aac',
            'audio/wav' => 'wav',
            _ => 'webm',
          };
          filename =
              'bliss-voice-${DateTime.now().millisecondsSinceEpoch}.$extension';
        } else {
          bytes = await File(path).readAsBytes();
          filename = path.split(Platform.pathSeparator).last;
        }
        await _uploadReplyBytes(bytes, filename: filename);
      } catch (error) {
        if (!mounted) return;
        setState(() => _isRecordingVoice = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Voice recording could not be sent: $error')),
        );
      }
      return;
    }

    try {
      if (!await _audioRecorder.hasPermission()) {
        throw Exception('Microphone permission was not granted.');
      }
      final webEncoder =
          kIsWeb && await _audioRecorder.isEncoderSupported(AudioEncoder.opus);
      final encoder = webEncoder ? AudioEncoder.opus : AudioEncoder.aacLc;
      if (!await _audioRecorder.isEncoderSupported(encoder)) {
        throw Exception('Voice recording is not supported on this device.');
      }
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final path = kIsWeb
          ? 'bliss-voice-$timestamp.webm'
          : '${Directory.systemTemp.path}${Platform.pathSeparator}bliss-voice-$timestamp.m4a';
      await _audioRecorder.start(
        RecordConfig(
          encoder: encoder,
          bitRate: 64000,
          sampleRate: 24000,
          numChannels: 1,
        ),
        path: path,
      );
      if (mounted) setState(() => _isRecordingVoice = true);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not start voice recording: $error')),
      );
    }
  }

  Widget _buildReplyComposer() {
    final conversation = _selectedConversation;
    final canSendWhatsApp = conversation?.channels.contains('whatsapp') == true;
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          border: Border(top: BorderSide(color: Colors.grey.shade200)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (canSendWhatsApp)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('Bliss app'),
                      selected: _replyChannel == 'bliss_app',
                      onSelected: (_) =>
                          setState(() => _replyChannel = 'bliss_app'),
                    ),
                    ChoiceChip(
                      avatar: const Icon(Icons.chat_rounded, size: 16),
                      label: const Text('WhatsApp'),
                      selected: _replyChannel == 'whatsapp',
                      onSelected: (_) =>
                          setState(() => _replyChannel = 'whatsapp'),
                    ),
                  ],
                ),
              ),
            if (_isRecordingVoice)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    const Icon(Icons.fiber_manual_record,
                        color: Colors.red, size: 16),
                    const SizedBox(width: 8),
                    const Expanded(child: Text('Recording voice message…')),
                    TextButton(
                      onPressed: _toggleVoiceRecording,
                      child: const Text('Stop & send'),
                    ),
                  ],
                ),
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (_replyChannel == 'bliss_app' &&
                    conversation?.channels.contains('bliss_app') == true)
                  IconButton(
                    tooltip: 'Share a marketplace job',
                    onPressed: _isSendingReply || _isSharingJob
                        ? null
                        : _shareMarketplaceJob,
                    icon: _isSharingJob
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.work_outline_rounded),
                  ),
                IconButton(
                  tooltip: 'Attach a file',
                  onPressed: _isSendingReply ? null : _pickReplyFile,
                  icon: const Icon(Icons.attach_file_rounded),
                ),
                IconButton(
                  tooltip: 'Record a video',
                  onPressed: _isSendingReply ? null : _recordVideoReply,
                  icon: const Icon(Icons.videocam_outlined),
                ),
                IconButton(
                  tooltip: _isRecordingVoice
                      ? 'Stop and send voice message'
                      : 'Record voice',
                  onPressed: _isSendingReply ? null : _toggleVoiceRecording,
                  color: _isRecordingVoice ? Colors.red : null,
                  icon: Icon(_isRecordingVoice
                      ? Icons.stop_circle_outlined
                      : Icons.mic_none_rounded),
                ),
                Expanded(
                  child: TextField(
                    controller: _replyController,
                    minLines: 1,
                    maxLines: 4,
                    textCapitalization: TextCapitalization.sentences,
                    onSubmitted: (_) => _sendReply(),
                    decoration: InputDecoration(
                      hintText: _replyChannel == 'whatsapp'
                          ? 'Write a WhatsApp reply…'
                          : 'Write a Bliss app reply…',
                      filled: true,
                      fillColor:
                          Theme.of(context).colorScheme.surfaceContainerHighest,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  tooltip: _replyChannel == 'whatsapp'
                      ? 'Send WhatsApp reply'
                      : 'Send reply',
                  onPressed: _isSendingReply ? null : _sendReply,
                  icon: _isSendingReply
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send_rounded),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReadOnlyNotice() {
    return SafeArea(
      top: false,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          border: Border(top: BorderSide(color: Colors.grey.shade200)),
        ),
        child: const Text(
          'You can view this conversation, but replies are restricted to its assigned team.',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  String _statusLabel(String value) {
    final normalized = value.trim();
    if (normalized.isEmpty) return 'Open';
    return normalized;
  }

  Color _statusColor(String value) {
    final normalized = value.toLowerCase();
    if (normalized.contains('new')) return Colors.blueAccent;
    if (normalized.contains('waiting candidate')) return Colors.orange;
    if (normalized.contains('waiting staff')) return Colors.purple;
    if (normalized.contains('closed')) return Colors.grey;
    if (normalized.contains('urgent')) return Colors.red;
    if (normalized.contains('replied')) return BrandColors.green;
    return BrandColors.green;
  }

  Widget _buildEmptyState(
      {required IconData icon,
      required String title,
      required String subtitle}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: BrandColors.green.withAlpha((255 * 0.12).round()),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Icon(icon, size: 34, color: BrandColors.green),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: TextField(
        controller: _searchController,
        focusNode: _searchFocusNode,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search_rounded),
          hintText: 'Search conversations',
          filled: true,
          fillColor: Theme.of(context).colorScheme.surface,
        ),
      ),
    );
  }

  Widget _buildChannelTabs(List<StaffConversationModel> conversations) {
    final tabs = const ['All', 'WhatsApp', 'Bliss app'];
    return SizedBox(
      height: 46,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: tabs.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final tab = tabs[index];
          final count = tab == 'All'
              ? conversations.length
              : conversations.where((conversation) {
                  if (conversation.channels.isEmpty) return tab == 'Bliss app';
                  return conversation.channels.contains(
                    tab == 'WhatsApp' ? 'whatsapp' : 'bliss_app',
                  );
                }).length;
          final selected = _selectedChannel == tab;
          return ChoiceChip(
            avatar: tab == 'WhatsApp'
                ? Icon(
                    Icons.chat_rounded,
                    size: 16,
                    color: selected ? BrandColors.green : null,
                  )
                : null,
            label: Text('$tab ($count)'),
            selected: selected,
            onSelected: (_) => setState(() {
              _selectedChannel = tab;
              _selectedConversation = null;
              _showMobileThread = false;
            }),
            selectedColor: BrandColors.green.withAlpha(28),
            backgroundColor: Theme.of(context).colorScheme.surface,
            side: BorderSide(
              color: selected ? BrandColors.green : Colors.grey.shade300,
            ),
          );
        },
      ),
    );
  }

  Widget _buildFilterChips(List<StaffConversationModel> conversations) {
    final queueConversations = _queueConversations(conversations);
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final filter = _filters[index];
          final count = switch (filter) {
            'All' => queueConversations.length,
            'New' => queueConversations
                .where((conversation) =>
                    conversation.status.toLowerCase() == 'new')
                .length,
            'Open' => queueConversations
                .where((conversation) =>
                    conversation.status.toLowerCase() == 'open')
                .length,
            'Waiting Candidate' => queueConversations
                .where((conversation) =>
                    conversation.status.toLowerCase() == 'waiting candidate')
                .length,
            'Waiting Staff' => queueConversations
                .where((conversation) =>
                    conversation.status.toLowerCase() == 'waiting staff')
                .length,
            'Closed' => queueConversations
                .where((conversation) =>
                    conversation.status.toLowerCase() == 'closed')
                .length,
            _ => 0,
          };
          final isSelected = filter == _selectedFilter;
          return ChoiceChip(
            label: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(filter),
                if (count > 0) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Colors.white
                          : Theme.of(context)
                              .colorScheme
                              .primary
                              .withAlpha((255 * 0.12).round()),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      count.toString(),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: isSelected
                                ? Theme.of(context).colorScheme.primary
                                : null,
                          ),
                    ),
                  ),
                ],
              ],
            ),
            selected: isSelected,
            onSelected: (_) => setState(() => _selectedFilter = filter),
            selectedColor: Theme.of(context)
                .colorScheme
                .primary
                .withAlpha((255 * 0.12).round()),
            backgroundColor: Theme.of(context).colorScheme.surface,
            side: BorderSide(
                color: isSelected
                    ? Theme.of(context).colorScheme.primary
                    : Colors.transparent),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          );
        },
      ),
    );
  }

  Widget _buildQueueChips(List<StaffConversationModel> conversations) {
    final queues = _availableQueues(conversations);
    return SizedBox(
      height: 46,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: queues.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final queue = queues[index];
          final count = queue == 'All chats'
              ? conversations.length
              : conversations
                  .where((item) => _belongsToQueue(item, queue))
                  .length;
          final selected = _selectedQueue == queue;
          return ChoiceChip(
            label: Text('$queue ($count)'),
            selected: selected,
            onSelected: (_) => setState(() {
              _selectedQueue = queue;
              _selectedConversation = null;
            }),
            selectedColor: Theme.of(context).colorScheme.primary.withAlpha(30),
            backgroundColor: Theme.of(context).colorScheme.surface,
          );
        },
      ),
    );
  }

  Widget _buildConversationList(List<StaffConversationModel> conversations) {
    final visible = _filterConversations(conversations);

    if (visible.isEmpty) {
      return _buildEmptyState(
        icon: Icons.inbox_outlined,
        title: 'No conversations in this queue',
        subtitle:
            'New applicant messages will appear here automatically as they arrive.',
      );
    }

    return ListView.separated(
      itemCount: visible.length,
      separatorBuilder: (_, __) =>
          Divider(height: 1, color: Colors.grey.shade200),
      itemBuilder: (context, index) {
        final conversation = visible[index];
        final isSelected = _selectedConversation?.conversationId ==
            conversation.conversationId;
        final firstLetter = conversation.customerName.trim().isNotEmpty
            ? conversation.customerName.trim()[0].toUpperCase()
            : 'C';

        return Material(
          color: isSelected
              ? Theme.of(context)
                  .colorScheme
                  .primary
                  .withAlpha((255 * 0.06).round())
              : null,
          child: InkWell(
            onTap: () => _loadConversationMessages(conversation),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor:
                        BrandColors.green.withAlpha((255 * 0.12).round()),
                    foregroundColor: BrandColors.green,
                    child: Text(firstLetter),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                conversation.customerName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                            ),
                            Text(
                              formatMessageTimestamp(
                                conversation.lastMessageAt?.toIso8601String() ??
                                    '',
                              ),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.circle,
                              size: 9,
                              color: conversation.online
                                  ? Colors.green
                                  : Colors.grey,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              conversation.online ? 'Online' : 'Offline',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: conversation.online
                                        ? Colors.green.shade700
                                        : Colors.grey.shade600,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              conversation.blissId,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: _statusColor(conversation.status)
                                    .withAlpha((255 * 0.12).round()),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                _statusLabel(conversation.status),
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(
                                      color: _statusColor(conversation.status),
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          conversation.lastMessage,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (conversation.unreadCount != null &&
                      conversation.unreadCount! > 0)
                    Container(
                      padding: const EdgeInsets.all(6),
                      constraints:
                          const BoxConstraints(minWidth: 22, minHeight: 22),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        conversation.unreadCount!.toString(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 11,
                            color: Colors.white,
                            fontWeight: FontWeight.w700),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  List<Widget> _buildMessageWidgets(List<StaffMessageModel> messages) {
    final widgets = <Widget>[];
    String? lastDateKey;

    for (final message in messages) {
      final dateKey = _formatDateForSeparator(message.timestamp);
      if (dateKey != null && lastDateKey != dateKey) {
        widgets.add(
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  dateKey,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
            ),
          ),
        );
        lastDateKey = dateKey;
      }

      final sender = message.sender.trim().toLowerCase();
      final isMine = sender == 'staff' ||
          sender == _currentStaffName ||
          sender == _currentStaffEmail ||
          sender == _selectedConversation?.assignedTo.trim().toLowerCase();

      widgets.add(
        Align(
          alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: (MediaQuery.of(context).size.width *
                      (MediaQuery.of(context).size.width < 700 ? 0.88 : 0.68))
                  .clamp(280, 780)
                  .toDouble(),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                crossAxisAlignment:
                    isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: [
                  Text(
                    message.senderName.isNotEmpty
                        ? message.senderName
                        : message.sender,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                  ),
                  if (message.channel.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      switch (message.channel) {
                        'whatsapp' => 'WHATSAPP',
                        'bliss_app' => 'BLISS APP',
                        _ => 'BLISS CONNECT',
                      },
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: Colors.grey.shade600,
                            letterSpacing: 0.8,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ],
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color:
                          isMine ? BrandColors.green : const Color(0xFFF0F8F3),
                      border: Border.all(
                        color: isMine
                            ? BrandColors.green
                            : BrandColors.green.withAlpha(35),
                      ),
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(18),
                        topRight: const Radius.circular(18),
                        bottomLeft: Radius.circular(isMine ? 18 : 6),
                        bottomRight: Radius.circular(isMine ? 6 : 18),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha((255 * 0.04).round()),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (message.type.toLowerCase() == 'job_alert' &&
                            message.jobData != null)
                          _buildStaffJobCard(message)
                        else if (message.attachmentUrl.isNotEmpty)
                          _buildStaffAttachment(message, isMine)
                        else if (message.type.toLowerCase() != 'text')
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 8),
                            decoration: BoxDecoration(
                              color:
                                  Colors.black.withAlpha((255 * 0.04).round()),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.attach_file_rounded, size: 16),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    message.text.isNotEmpty
                                        ? message.text
                                        : 'Attachment',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          Text(
                            message.text,
                            style:
                                Theme.of(context).textTheme.bodyLarge?.copyWith(
                                      fontSize: 16,
                                      height: 1.4,
                                      color: isMine
                                          ? Colors.white
                                          : const Color(0xFF17382B),
                                    ),
                          ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              formatMessageTimestamp(message.timestamp),
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: isMine
                                        ? Colors.white70
                                        : Colors.grey.shade600,
                                  ),
                            ),
                            if (isMine) ...[
                              const SizedBox(width: 8),
                              Icon(
                                message.read || message.delivered
                                    ? Icons.done_all_rounded
                                    : Icons.done_rounded,
                                size: 14,
                                color: message.read
                                    ? const Color(0xFF45C58A)
                                    : isMine
                                        ? Colors.white70
                                        : Colors.grey.shade600,
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return widgets;
  }

  Widget _buildBrandedMessageHistory(List<StaffMessageModel> messages) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Opacity(
            opacity: 0.28,
            child: Image.asset(
              'assets/images/background1.png',
              fit: BoxFit.cover,
              alignment: Alignment.center,
            ),
          ),
          ListView(
            controller: _messagesScrollController,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            children: _buildMessageWidgets(messages),
          ),
        ],
      ),
    );
  }

  Widget _buildStaffJobCard(StaffMessageModel message) {
    final job = message.jobData!;
    final title = job['title']?.toString() ?? 'Job opportunity';
    final details = [
      job['employerName'],
      job['location'],
      job['employmentType'],
    ].whereType<String>().where((value) => value.isNotEmpty).join(' · ');
    return Container(
      width: 270,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(24),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withAlpha(55)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.work_outline_rounded, size: 18),
              SizedBox(width: 6),
              Text(
                'MARKETPLACE JOB',
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          if (details.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(details, style: const TextStyle(fontSize: 12)),
          ],
        ],
      ),
    );
  }

  Widget _buildStaffAttachment(StaffMessageModel message, bool isMine) {
    final url = message.attachmentUrl;
    final mime = message.attachmentMimeType.toLowerCase();
    if (mime.startsWith('image/')) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.network(
          url,
          width: 280,
          height: 220,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const Padding(
            padding: EdgeInsets.all(12),
            child: Text('Image preview is unavailable.'),
          ),
        ),
      );
    }

    if (mime.startsWith('video/')) {
      return StaffVideoPreview(url: url);
    }
    return InkWell(
      onTap: () => _openStaffAttachment(url),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: (isMine ? Colors.white : BrandColors.green).withAlpha(20),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.description_rounded),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                message.attachmentName.isEmpty
                    ? 'Open document'
                    : message.attachmentName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.open_in_new_rounded, size: 16),
          ],
        ),
      ),
    );
  }

  Future<void> _openStaffAttachment(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null ||
        !uri.hasAuthority ||
        !const {'http', 'https'}.contains(uri.scheme.toLowerCase())) {
      _showAttachmentError('This attachment has an invalid link.');
      return;
    }

    try {
      final opened = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!opened && mounted) {
        _showAttachmentError(
          'This attachment could not be opened on this device.',
        );
      }
    } catch (error) {
      if (mounted) {
        _showAttachmentError('This attachment could not be opened: $error');
      }
    }
  }

  void _showAttachmentError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget _buildInboxInsights(List<StaffConversationModel> conversations) {
    final statuses = [
      (
        'New',
        conversations
            .where((item) => item.status.toLowerCase() == 'new')
            .length,
        BrandColors.green
      ),
      (
        'Open',
        conversations
            .where((item) => item.status.toLowerCase() == 'open')
            .length,
        Colors.teal
      ),
      (
        'Waiting',
        conversations
            .where((item) => item.status.toLowerCase().contains('waiting'))
            .length,
        Colors.orange
      ),
      (
        'Closed',
        conversations
            .where((item) => item.status.toLowerCase() == 'closed')
            .length,
        Colors.blueGrey
      ),
    ];
    final maxValue = statuses.fold<int>(
        1, (maximum, item) => item.$2 > maximum ? item.$2 : maximum);
    return Card(
      margin: const EdgeInsets.fromLTRB(8, 8, 8, 4),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 8, 10, 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.insights_rounded,
                    size: 18, color: BrandColors.green),
                const SizedBox(width: 7),
                Text('Inbox overview',
                    style: Theme.of(context).textTheme.titleSmall),
                const Spacer(),
                Text('${conversations.length} total',
                    style: Theme.of(context).textTheme.labelSmall),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 72,
              child: BarChart(
                BarChartData(
                  maxY: maxValue.toDouble() + 1,
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, _) {
                          final index = value.toInt();
                          if (index < 0 || index >= statuses.length) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: 5),
                            child: Text(statuses[index].$1,
                                style: const TextStyle(fontSize: 9)),
                          );
                        },
                      ),
                    ),
                  ),
                  barGroups: [
                    for (var index = 0; index < statuses.length; index++)
                      BarChartGroupData(
                        x: index,
                        barRods: [
                          BarChartRodData(
                            toY: statuses[index].$2.toDouble(),
                            color: statuses[index].$3,
                            width: 24,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String? _formatDateForSeparator(String rawTimestamp) {
    final value = rawTimestamp.trim();
    if (value.isEmpty) return null;

    DateTime? parsed;
    try {
      parsed = DateTime.parse(value);
    } catch (_) {
      final normalized = value.replaceFirst('T', ' ');
      try {
        parsed = DateTime.parse(normalized);
      } catch (_) {
        return null;
      }
    }

    final today = DateTime.now();
    final difference = DateTime(today.year, today.month, today.day)
        .difference(DateTime(parsed.year, parsed.month, parsed.day))
        .inDays;

    if (difference == 0) return 'Today';
    if (difference == 1) return 'Yesterday';
    return '${parsed.day}/${parsed.month}/${parsed.year}';
  }

  Widget _buildThreadHeader(StaffConversationModel conversation) {
    final name = conversation.customerName.trim();
    const statuses = [
      'New',
      'Open',
      'Waiting Candidate',
      'Waiting Staff',
      'Closed',
    ];
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: BrandColors.green.withAlpha(24),
                foregroundColor: BrandColors.green,
                child: Text(name.isEmpty ? 'C' : name[0].toUpperCase()),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      conversation.customerName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      [
                        if (conversation.blissId.isNotEmpty)
                          'Bliss ID ${conversation.blissId}',
                        if (conversation.channels.contains('whatsapp'))
                          'WhatsApp'
                        else
                          'Bliss app',
                        conversation.country,
                      ].where((part) => part.trim().isNotEmpty).join(' | '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: _statusColor(conversation.status).withAlpha(24),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  _statusLabel(conversation.status),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: _statusColor(conversation.status),
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                if (conversation.canReply) ...[
                  IconButton(
                    tooltip: 'Assign or route conversation',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => _assignConversation(conversation),
                    icon: const Icon(Icons.assignment_ind_outlined),
                  ),
                  IconButton(
                    tooltip: 'Schedule follow-up',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => _scheduleFollowUp(conversation),
                    icon: const Icon(Icons.alarm_add_outlined),
                  ),
                  TextButton.icon(
                    onPressed: () => _composeMultichannelMessage(conversation),
                    icon: const Icon(Icons.forum_outlined, size: 18),
                    label: const Text('Message'),
                  ),
                  const SizedBox(width: 8),
                  DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: statuses.contains(conversation.status)
                          ? conversation.status
                          : 'Open',
                      onChanged: (status) {
                        if (status != null && status != conversation.status) {
                          _updateConversationStatus(conversation, status);
                        }
                      },
                      items: statuses
                          .map((status) => DropdownMenuItem(
                                value: status,
                                child: Text(status),
                              ))
                          .toList(),
                    ),
                  ),
                ] else
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Text('View only — assigned to another team'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _composeMultichannelMessage(
      StaffConversationModel conversation) async {
    final messageController = TextEditingController();
    final subjectController =
        TextEditingController(text: 'Message from Bliss Connect');
    var sendWhatsApp = true;
    var sendApp = true;
    var sendEmail = true;
    var sending = false;
    final channels = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Message ${conversation.customerName}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: sendWhatsApp,
                  title: const Text('WhatsApp'),
                  subtitle: const Text('Only sent to opted-in contacts.'),
                  onChanged: (value) =>
                      setDialogState(() => sendWhatsApp = value ?? false),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: sendApp,
                  title: const Text('Bliss app'),
                  subtitle: const Text('Send an app notification.'),
                  onChanged: (value) =>
                      setDialogState(() => sendApp = value ?? false),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: sendEmail,
                  title: const Text('Email'),
                  onChanged: (value) =>
                      setDialogState(() => sendEmail = value ?? false),
                ),
                if (sendEmail) ...[
                  TextField(
                    controller: subjectController,
                    decoration:
                        const InputDecoration(labelText: 'Email subject'),
                  ),
                  const SizedBox(height: 12),
                ],
                TextField(
                  controller: messageController,
                  minLines: 3,
                  maxLines: 6,
                  decoration: const InputDecoration(
                    labelText: 'Message',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: sending ? null : () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton.icon(
              onPressed: sending || (!sendWhatsApp && !sendApp && !sendEmail)
                  ? null
                  : () async {
                      final message = messageController.text.trim();
                      if (message.isEmpty) return;
                      setDialogState(() => sending = true);
                      try {
                        final result =
                            await StaffApiService.sendMultichannelMessage(
                          conversationId: conversation.conversationId,
                          text: message,
                          subject: subjectController.text.trim(),
                          whatsapp: sendWhatsApp,
                          app: sendApp,
                          email: sendEmail,
                        );
                        if (!dialogContext.mounted) return;
                        Navigator.pop(dialogContext, result);
                      } catch (error) {
                        setDialogState(() => sending = false);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Message failed: $error')),
                        );
                      }
                    },
              icon: sending
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.send_rounded),
              label: Text(sending ? 'Sending…' : 'Send'),
            ),
          ],
        ),
      ),
    );
    messageController.dispose();
    subjectController.dispose();
    if (!mounted || channels == null) return;
    final reports = channels.entries.map((entry) {
      final details = entry.value is Map ? entry.value as Map : const {};
      final success = details['success'] == true;
      final sent = details['sent'];
      final label = entry.key == 'app'
          ? 'Bliss app'
          : entry.key[0].toUpperCase() + entry.key.substring(1);
      return '$label: ${success ? (sent is num ? 'sent to ${sent.toInt()} device(s)' : 'sent') : details['error'] ?? 'not delivered'}';
    }).join('\n');
    setState(() {
      _messagesFuture =
          StaffApiService.fetchChatMessages(conversation.conversationId);
      _conversationsFuture = StaffApiService.fetchChats();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(reports.isEmpty ? 'Message saved.' : reports)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: BrandColors.green.withAlpha((255 * 0.12).round()),
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Icon(Icons.forum_rounded, color: BrandColors.green),
            ),
            const SizedBox(width: 11),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Bliss Inbox',
                    style: Theme.of(context).textTheme.titleMedium),
                Text(
                  'Customer conversations',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ],
        ),
        centerTitle: false,
        actions: [
          IconButton(
            tooltip: 'Refresh conversations',
            onPressed: _refreshLiveData,
            icon: const Icon(Icons.refresh_rounded),
          ),
          IconButton(
            tooltip: 'Notifications',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const StaffNotificationsScreen(),
              ),
            ),
            icon: const Icon(Icons.notifications_active_outlined),
          ),
          IconButton(
            tooltip: 'Search conversations',
            onPressed: () => _searchFocusNode.requestFocus(),
            icon: const Icon(Icons.search_rounded),
          ),
        ],
      ),
      body: FutureBuilder<List<StaffConversationModel>>(
        future: _conversationsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _buildEmptyState(
              icon: Icons.error_outline_rounded,
              title: 'Unable to load conversations',
              subtitle:
                  'Please refresh or check the backend connection before continuing.',
            );
          }

          final conversations = snapshot.data ?? <StaffConversationModel>[];
          if (conversations.isEmpty) {
            return _buildEmptyState(
              icon: Icons.chat_bubble_outline_rounded,
              title: 'No conversations yet',
              subtitle:
                  'Incoming candidate messages and staff replies will appear here once available.',
            );
          }

          final visibleConversations = _filterConversations(conversations);

          return LayoutBuilder(
            builder: (context, constraints) {
              final isDesktop = constraints.maxWidth >= 900;
              final leftWidth = isDesktop
                  ? (constraints.maxWidth >= 1500 ? 360.0 : 320.0)
                  : 320.0;
              final selectionIsVisible = visibleConversations.any(
                (conversation) =>
                    conversation.conversationId ==
                    _selectedConversation?.conversationId,
              );
              if (isDesktop &&
                  visibleConversations.isNotEmpty &&
                  !selectionIsVisible) {
                WidgetsBinding.instance.addPostFrameCallback(
                  (_) => _loadConversationMessages(visibleConversations.first),
                );
              } else if (visibleConversations.isEmpty &&
                  _selectedConversation != null) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) {
                    setState(() {
                      _selectedConversation = null;
                      _showMobileThread = false;
                    });
                  }
                });
              }

              if (isDesktop) {
                return Row(
                  children: [
                    SizedBox(
                      width: leftWidth,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          border: Border(
                              right: BorderSide(color: Colors.grey.shade200)),
                        ),
                        child: Column(
                          children: [
                            _buildInboxInsights(conversations),
                            _buildSearchField(),
                            _buildChannelTabs(conversations),
                            _buildQueueChips(conversations),
                            _buildFilterChips(conversations),
                            const SizedBox(height: 8),
                            Expanded(
                                child: _buildConversationList(conversations)),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: _selectedConversation == null
                          ? _buildEmptyState(
                              icon: Icons.message_rounded,
                              title: 'Select a conversation',
                              subtitle:
                                  'Choose a candidate thread from the left panel to view the full conversation.',
                            )
                          : Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                children: [
                                  Expanded(
                                    child: Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(24),
                                        color: Theme.of(context)
                                            .colorScheme
                                            .surface,
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withAlpha(
                                                (255 * 0.04).round()),
                                            blurRadius: 10,
                                            offset: const Offset(0, 8),
                                          ),
                                        ],
                                      ),
                                      child: Column(
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.all(16),
                                            child: _buildThreadHeader(
                                                _selectedConversation!),
                                          ),
                                          const Divider(height: 1),
                                          Expanded(
                                            child: FutureBuilder<
                                                List<StaffMessageModel>>(
                                              future: _messagesFuture,
                                              builder:
                                                  (context, messageSnapshot) {
                                                if (messageSnapshot
                                                        .connectionState ==
                                                    ConnectionState.waiting) {
                                                  return const Center(
                                                      child:
                                                          CircularProgressIndicator());
                                                }
                                                if (messageSnapshot.hasError) {
                                                  return _buildEmptyState(
                                                    icon: Icons
                                                        .warning_amber_rounded,
                                                    title:
                                                        'Unable to load thread',
                                                    subtitle:
                                                        'The conversation may be temporarily unavailable.',
                                                  );
                                                }

                                                final messages =
                                                    messageSnapshot.data ??
                                                        <StaffMessageModel>[];
                                                if (messages.isEmpty) {
                                                  return _buildEmptyState(
                                                    icon: Icons
                                                        .chat_bubble_outline_rounded,
                                                    title: 'No messages yet',
                                                    subtitle:
                                                        'Start the conversation or wait for the candidate to reply.',
                                                  );
                                                }

                                                WidgetsBinding.instance
                                                    .addPostFrameCallback((_) =>
                                                        _scrollToLatestMessage());

                                                return _buildBrandedMessageHistory(
                                                    messages);
                                              },
                                            ),
                                          ),
                                          const Divider(height: 1),
                                          _selectedConversation!.canReply
                                              ? _buildReplyComposer()
                                              : _buildReadOnlyNotice(),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                    ),
                  ],
                );
              }

              if (!_showMobileThread || _selectedConversation == null) {
                return Column(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        border: Border(
                            bottom: BorderSide(color: Colors.grey.shade200)),
                      ),
                      child: Column(
                        children: [
                          _buildSearchField(),
                          _buildChannelTabs(conversations),
                          _buildQueueChips(conversations),
                          _buildFilterChips(conversations),
                        ],
                      ),
                    ),
                    Expanded(child: _buildConversationList(conversations)),
                  ],
                );
              }

              return Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(8, 8, 12, 8),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      border: Border(
                          bottom: BorderSide(color: Colors.grey.shade200)),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: 'Back to conversations',
                          onPressed: () =>
                              setState(() => _showMobileThread = false),
                          icon: const Icon(Icons.arrow_back_rounded),
                        ),
                        Expanded(
                            child: _buildThreadHeader(_selectedConversation!)),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Expanded(
                          child: FutureBuilder<List<StaffMessageModel>>(
                            future: _messagesFuture,
                            builder: (context, messageSnapshot) {
                              if (messageSnapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return const Center(
                                    child: CircularProgressIndicator());
                              }
                              if (messageSnapshot.hasError) {
                                return _buildEmptyState(
                                  icon: Icons.warning_amber_rounded,
                                  title: 'Unable to load thread',
                                  subtitle:
                                      'The conversation may be temporarily unavailable.',
                                );
                              }

                              final messages =
                                  messageSnapshot.data ?? <StaffMessageModel>[];
                              if (messages.isEmpty) {
                                return _buildEmptyState(
                                  icon: Icons.chat_bubble_outline_rounded,
                                  title: 'No messages yet',
                                  subtitle:
                                      'Start the conversation or wait for the candidate to reply.',
                                );
                              }

                              WidgetsBinding.instance.addPostFrameCallback(
                                  (_) => _scrollToLatestMessage());

                              return _buildBrandedMessageHistory(messages);
                            },
                          ),
                        ),
                        _selectedConversation!.canReply
                            ? _buildReplyComposer()
                            : _buildReadOnlyNotice(),
                      ],
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
