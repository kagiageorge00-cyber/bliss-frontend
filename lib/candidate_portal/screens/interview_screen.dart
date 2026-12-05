import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:bliss_mobile/candidate_portal/models/candidate_model.dart';
import 'package:bliss_mobile/candidate_portal/screens/messages_screen.dart';
import 'package:bliss_mobile/candidate_portal/services/api_service.dart';
import 'package:bliss_mobile/support/video_call_screen.dart';

class InterviewScreen extends StatefulWidget {
  const InterviewScreen({super.key});

  @override
  State<InterviewScreen> createState() => _InterviewScreenState();
}

class _InterviewScreenState extends State<InterviewScreen> {
  List<InterviewSession> _sessions = [];
  bool _loading = true;
  String? _error;
  String? _respondingInterviewId;
  String? _joiningInterviewId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool showLoading = true}) async {
    if (showLoading) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final sessions = await ApiService.getInterviews();
      if (!mounted) return;
      setState(() {
        _sessions = sessions;
        _error = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _join(InterviewSession session) async {
    setState(() => _joiningInterviewId = session.id);
    try {
      final refreshedSessions = await ApiService.getInterviews();
      if (!mounted) return;
      InterviewSession? latestSession;
      for (final interview in refreshedSessions) {
        if (interview.id == session.id) {
          latestSession = interview;
          break;
        }
      }
      if (latestSession == null) {
        throw Exception('This interview is no longer available.');
      }
      final sessionToJoin = latestSession;

      if (_normalize(sessionToJoin.status) != 'accepted') {
        throw Exception('Accept this interview before joining.');
      }
      if (_normalize(sessionToJoin.meetingStatus) != 'active') {
        throw Exception('The employer has not started this interview yet.');
      }

      if (_isTextInterview(sessionToJoin.interviewType)) {
        await _openMessages(sessionToJoin.chatChannelId);
        return;
      }

      if (sessionToJoin.channelName.isNotEmpty) {
        if (sessionToJoin.rtcAppId.isEmpty || sessionToJoin.token.isEmpty) {
          throw Exception(
            'The employer needs to start this interview before you can join.',
          );
        }
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => VideoCallScreen(
              channelName: sessionToJoin.channelName,
              token: sessionToJoin.token,
              appId: sessionToJoin.rtcAppId,
              videoEnabled: isVideoInterviewType(sessionToJoin.interviewType),
            ),
          ),
        );
        return;
      }

      if (sessionToJoin.joinUrl.isNotEmpty) {
        final uri = Uri.tryParse(sessionToJoin.joinUrl);
        if (uri != null &&
            (uri.scheme == 'https' || uri.scheme == 'http') &&
            await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
          return;
        }
      }

      throw Exception(
        'Unable to open the interview link. Please try again later or contact support.',
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    } finally {
      if (mounted) setState(() => _joiningInterviewId = null);
    }
  }

  Future<void> _respond(InterviewSession session, String response) async {
    setState(() => _respondingInterviewId = session.id);
    try {
      await ApiService.respondToInterview(
        interviewId: session.id,
        response: response,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Interview ${response[0].toUpperCase()}${response.substring(1)}',
          ),
        ),
      );
      await _load();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(error.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _respondingInterviewId = null);
    }
  }

  Future<void> _openMessages(String conversationId) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MessagesScreen(initialConversationId: conversationId),
      ),
    );
  }

  String _normalize(String value) =>
      value.trim().toLowerCase().replaceAll(RegExp(r'[\s-]+'), '_');

  bool _isTextInterview(String type) {
    switch (_normalize(type)) {
      case 'text':
      case 'chat_message':
      case 'chat':
      case 'message':
        return true;
      default:
        return false;
    }
  }

  IconData _getInterviewTypeIcon(String type) {
    switch (_normalize(type)) {
      case 'video_call':
      case 'video':
        return Icons.videocam;
      case 'voice_call':
      case 'voice':
      case 'phone':
        return Icons.phone;
      case 'chat_message':
      case 'chat':
      case 'message':
      case 'text':
        return Icons.message;
      default:
        return Icons.video_call;
    }
  }

  String _getInterviewTypeLabel(String type) {
    switch (_normalize(type)) {
      case 'video_call':
      case 'video':
        return 'Video call';
      case 'voice_call':
      case 'voice':
      case 'phone':
        return 'Voice call';
      case 'chat_message':
      case 'chat':
      case 'message':
      case 'text':
        return 'Chat interview';
      default:
        return type.replaceAll('_', ' ');
    }
  }

  Color _getInterviewTypeColor(String type, ColorScheme colors) {
    switch (_normalize(type)) {
      case 'video_call':
      case 'video':
        return colors.primary;
      case 'voice_call':
      case 'voice':
      case 'phone':
        return colors.secondary;
      case 'chat_message':
      case 'chat':
      case 'message':
      case 'text':
        return colors.tertiary;
      default:
        return colors.primary;
    }
  }

  String _getStatusLabel(String status) {
    switch (_normalize(status)) {
      case 'requested':
        return 'Awaiting your response';
      case 'accepted':
        return 'Accepted';
      case 'declined':
        return 'Declined';
      case 'completed':
        return 'Completed';
      case 'passed':
        return 'Passed';
      case 'failed':
        return 'Not selected';
      default:
        return status.replaceAll('_', ' ');
    }
  }

  Color _getStatusColor(String status, ColorScheme colors) {
    switch (_normalize(status)) {
      case 'requested':
        return colors.tertiary;
      case 'accepted':
        return colors.primary;
      case 'declined':
      case 'failed':
        return colors.error;
      case 'completed':
      case 'passed':
        return Colors.green;
      default:
        return colors.onSurfaceVariant;
    }
  }

  Widget _detailRow({
    required IconData icon,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 10),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget _statusBadge(String status, ColorScheme colors) {
    final color = _getStatusColor(status, colors);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _getStatusLabel(status),
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 72),
        Icon(Icons.event_available, size: 64, color: colors.primary),
        const SizedBox(height: 16),
        Text(
          'No interviews scheduled',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        Text(
          'When an employer invites you to interview, the schedule and instructions will appear here.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }

  Widget _buildErrorState(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_outlined, size: 48, color: colors.error),
            const SizedBox(height: 12),
            Text(
              'Could not load interviews',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(_error!, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _load,
              icon: const Icon(Icons.refresh),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInterviewCard(
    BuildContext context,
    InterviewSession session,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final typeColor = _getInterviewTypeColor(session.interviewType, colors);
    final normalizedStatus = _normalize(session.status);
    final meetingActive = _normalize(session.meetingStatus) == 'active';
    final isText = _isTextInterview(session.interviewType);
    final hasJoinData = session.joinUrl.isNotEmpty ||
        (session.channelName.isNotEmpty &&
            session.rtcAppId.isNotEmpty &&
            session.token.isNotEmpty);
    final canRespond = normalizedStatus == 'requested';
    final canJoin = normalizedStatus == 'accepted' &&
        meetingActive &&
        (isText || hasJoinData);
    final isResponding = _respondingInterviewId == session.id;
    final isJoining = _joiningInterviewId == session.id;

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: typeColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    _getInterviewTypeIcon(session.interviewType),
                    color: typeColor,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        session.employerName,
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      Text(session.title, style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _statusBadge(session.status, colors),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: typeColor.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _getInterviewTypeLabel(session.interviewType),
                style: TextStyle(
                  color: typeColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            _detailRow(
              icon: Icons.schedule_outlined,
              value: session.scheduledAt,
            ),
            if (session.location.trim().isNotEmpty)
              _detailRow(
                icon: Icons.location_on_outlined,
                value: session.location,
              ),
            if (session.message.trim().isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Message from the employer',
                style: theme.textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text(session.message, style: theme.textTheme.bodyMedium),
            ],
            if (canRespond) ...[
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: isResponding || isJoining
                          ? null
                          : () => _respond(session, 'declined'),
                      child: const Text('Decline'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: isResponding || isJoining
                          ? null
                          : () => _respond(session, 'accepted'),
                      child: isResponding
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Accept invitation'),
                    ),
                  ),
                ],
              ),
            ] else if (canJoin) ...[
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: isJoining ? null : () => _join(session),
                  icon: isJoining
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Icon(isText
                          ? Icons.message_outlined
                          : _getInterviewTypeIcon(session.interviewType)),
                  label: Text(isText ? 'Open messages' : 'Join interview'),
                  style: FilledButton.styleFrom(
                    backgroundColor: typeColor,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ] else if (normalizedStatus == 'accepted') ...[
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  isText
                      ? 'The employer will start the chat when ready.'
                      : 'Your invitation is accepted. The employer will start the interview when ready.',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Interviews')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? _buildErrorState(context)
              : RefreshIndicator(
                  onRefresh: () => _load(showLoading: false),
                  child: _sessions.isEmpty
                      ? _buildEmptyState(context)
                      : ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(16),
                          itemCount: _sessions.length,
                          itemBuilder: (context, index) =>
                              _buildInterviewCard(context, _sessions[index]),
                        ),
                ),
    );
  }
}
