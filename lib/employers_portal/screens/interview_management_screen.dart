import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/interview_model.dart';
import '../services/interview_service.dart';
import 'package:bliss_mobile/support/video_call_screen.dart';
import 'employer_chat_screen.dart';

class InterviewManagementScreen extends StatefulWidget {
  final String candidateId;

  const InterviewManagementScreen({super.key, this.candidateId = ''});

  @override
  State<InterviewManagementScreen> createState() =>
      _InterviewManagementScreenState();
}

class _InterviewManagementScreenState extends State<InterviewManagementScreen> {
  final InterviewService _interviewService = InterviewService();
  final List<Map<String, dynamic>> _interviews = [];
  bool _loading = false;
  String _message = '';
  String _selectedInterviewType = 'video_call'; // Default to video call

  @override
  void initState() {
    super.initState();
    _loadInterviews();
  }

  String _normalizeInterviewType(String? value) {
    return (value ?? '')
        .toString()
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'\s+'), '_');
  }

  Future<void> _loadInterviews() async {
    setState(() => _loading = true);
    final result = await _interviewService.getInterviews();
    if (!mounted) return;
    if (result['success'] == true) {
      setState(() {
        _interviews.clear();
        for (final interview in result['interviews'] as List) {
          _interviews.add({
            'id': interview.id,
            'employerId': interview.employerId,
            'candidateId': interview.candidateMongoId ?? interview.candidateId,
            'candidateName': interview.candidateName ?? interview.candidateId,
            'chatChannelId': interview.chatChannelId ?? '',
            'candidate': interview.candidateName ?? interview.candidateId,
            'position': 'Interview Request',
            'type': _normalizeInterviewType(interview.interviewType),
            'status': interview.status,
            'date': interview.interviewDate.toLocal().toString().split(' ')[0],
            'time': interview.interviewTime,
            'meetingLink': interview.meetingLink ?? '',
            'channelName': interview.channelName ?? '',
            'token': interview.agoraToken ?? '',
            'appId': interview.rtcAppId ?? '',
          });
        }
      });
    } else {
      setState(() => _message = result['error'] ?? 'Unable to load interviews');
    }
    setState(() => _loading = false);
  }

  Future<void> _startInterview(Map<String, dynamic> interview) async {
    setState(() => _message = 'Starting interview...');
    try {
      final result =
          await _interviewService.startInterview(interview['id'].toString());
      if (!mounted) return;
      if (result['success'] != true) {
        throw Exception(
          result['error']?.toString() ?? 'Unable to start the interview.',
        );
      }

      final startedInterview = result['interview'] as InterviewModel;
      interview['channelName'] = startedInterview.channelName ?? '';
      interview['token'] = startedInterview.agoraToken ?? '';
      interview['appId'] = startedInterview.rtcAppId ?? '';
      interview['meetingLink'] = startedInterview.meetingLink ?? '';
      interview['chatChannelId'] = startedInterview.chatChannelId ?? '';
      interview['status'] = 'In Progress';

      final type = _normalizeInterviewType(interview['type']);
      if (type == 'text' ||
          type == 'chat_message' ||
          type == 'chat' ||
          type == 'message') {
        final conversationId =
            (interview['chatChannelId'] ?? '').toString().trim();
        if (conversationId.isEmpty) {
          throw Exception('This interview does not have a chat conversation.');
        }
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => EmployerConversationScreen(
              conversationId: conversationId,
              employerId: (interview['employerId'] ?? '').toString(),
              candidateId: (interview['candidateId'] ?? '').toString(),
              candidateName: (interview['candidateName'] ?? '').toString(),
            ),
          ),
        );
        if (!mounted) return;
        setState(() {
          _message = 'Interview chat ended.';
        });
        return;
      }

      await _joinInterview(interview);
      if (!mounted) return;
      setState(() {
        _message = 'Interview started. Record the result after the interview.';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _message = error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _joinInterview(Map<String, dynamic> interview) async {
    final channelName = (interview['channelName'] ?? '').toString();
    final token = (interview['token'] ?? '').toString();
    if (channelName.isNotEmpty) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => VideoCallScreen(
            channelName: channelName,
            token: token,
            appId: (interview['appId'] ?? '').toString(),
            videoEnabled:
                isVideoInterviewType((interview['type'] ?? '').toString()),
          ),
        ),
      );
      return;
    }

    final meetingLink = (interview['meetingLink'] ?? '').toString();
    if (meetingLink.isNotEmpty) {
      final uri = Uri.tryParse(meetingLink);
      if (uri != null && await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        return;
      }
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Unable to open the interview link. Please try again later or contact support.',
        ),
      ),
    );
  }

  void _showInterviewTypeDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (BuildContext context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Select Interview Type',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              _interviewTypeOption(
                icon: Icons.videocam,
                title: 'Video Call',
                description: 'Face-to-face video interview',
                value: 'video_call',
              ),
              const SizedBox(height: 12),
              _interviewTypeOption(
                icon: Icons.phone,
                title: 'Voice Call',
                description: 'Audio-only interview',
                value: 'voice_call',
              ),
              const SizedBox(height: 12),
              _interviewTypeOption(
                icon: Icons.message,
                title: 'Chat Message',
                description: 'Text-based interview',
                value: 'chat_message',
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _showScheduleInterviewDialog(_selectedInterviewType);
                  },
                  child: const Text('Continue'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _interviewTypeOption({
    required IconData icon,
    required String title,
    required String description,
    required String value,
  }) {
    final isSelected = _selectedInterviewType == value;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedInterviewType = value);
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected ? Colors.blue : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
          color: isSelected
              ? Colors.blue.withValues(alpha: 0.1)
              : Colors.transparent,
        ),
        child: Row(
          children: [
            Icon(icon,
                size: 32, color: isSelected ? Colors.blue : Colors.grey[600]),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? Colors.blue : Colors.black,
                    ),
                  ),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle, color: Colors.blue, size: 24),
          ],
        ),
      ),
    );
  }

  void _showScheduleInterviewDialog(String interviewType) {
    final dateController = TextEditingController();
    final timeController = TextEditingController();
    final messageController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Schedule Interview'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Type: ${_getInterviewTypeLabel(interviewType)}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: dateController,
                  decoration: InputDecoration(
                    labelText: 'Interview Date',
                    hintText: 'YYYY-MM-DD',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    prefixIcon: const Icon(Icons.calendar_today),
                  ),
                  readOnly: true,
                  onTap: () async {
                    final pickedDate = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 90)),
                    );
                    if (pickedDate != null) {
                      dateController.text = pickedDate.toString().split(' ')[0];
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: timeController,
                  decoration: InputDecoration(
                    labelText: 'Interview Time',
                    hintText: 'HH:MM',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    prefixIcon: const Icon(Icons.access_time),
                  ),
                  readOnly: true,
                  onTap: () async {
                    final pickedTime = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.now(),
                    );
                    if (context.mounted && pickedTime != null) {
                      timeController.text = pickedTime.format(context);
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: messageController,
                  decoration: InputDecoration(
                    labelText: 'Message to Candidate',
                    hintText: 'Add interview details or instructions',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    prefixIcon: const Icon(Icons.message),
                  ),
                  maxLines: 3,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: dateController.text.isNotEmpty &&
                      timeController.text.isNotEmpty &&
                      messageController.text.isNotEmpty
                  ? () => _scheduleInterview(
                        interviewType: interviewType,
                        date: dateController.text,
                        time: timeController.text,
                        message: messageController.text,
                      )
                  : null,
              child: const Text('Schedule'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _scheduleInterview({
    required String interviewType,
    required String date,
    required String time,
    required String message,
  }) async {
    Navigator.pop(context);
    setState(() => _message = 'Scheduling interview...');

    final result = await _interviewService.requestInterview(
      candidateId: widget.candidateId,
      interviewType: interviewType,
      interviewDate: date,
      interviewTime: time,
      message: message,
    );

    if (!mounted) return;
    if (result['success'] == true) {
      setState(() => _message = 'Interview scheduled successfully!');
      _loadInterviews(); // Refresh the list
    } else {
      setState(
          () => _message = result['error'] ?? 'Failed to schedule interview');
    }
  }

  String _getInterviewTypeLabel(String type) {
    switch (_normalizeInterviewType(type)) {
      case 'video_call':
      case 'video':
        return '📹 Video Call';
      case 'voice_call':
      case 'voice':
        return '☎️ Voice Call';
      case 'chat_message':
      case 'chat':
      case 'message':
      case 'text':
        return '💬 Chat Message';
      default:
        return type.replaceAll('_', ' ');
    }
  }

  IconData _getInterviewTypeIcon(String type) {
    switch (_normalizeInterviewType(type)) {
      case 'video_call':
      case 'video':
        return Icons.videocam;
      case 'voice_call':
      case 'voice':
        return Icons.phone;
      case 'chat_message':
      case 'chat':
      case 'message':
      case 'text':
        return Icons.message;
      default:
        return Icons.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Interview Management'),
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showInterviewTypeDialog,
        tooltip: 'Schedule New Interview',
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (_message.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _message.contains('successfully')
                        ? Colors.green[50]
                        : Colors.blue[50],
                    border: Border.all(
                      color: _message.contains('successfully')
                          ? Colors.green
                          : Colors.blue,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _message.contains('successfully')
                            ? Icons.check_circle
                            : Icons.info,
                        color: _message.contains('successfully')
                            ? Colors.green
                            : Colors.blue,
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Text(_message)),
                    ],
                  ),
                ),
              ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _interviews.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.calendar_today,
                                  size: 64, color: Colors.grey[300]),
                              const SizedBox(height: 16),
                              Text(
                                'No interviews scheduled',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.grey[600],
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Tap the + button to schedule a new interview',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _interviews.length,
                          itemBuilder: (context, index) {
                            final interview = _interviews[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              elevation: 2,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ListTile(
                                    leading: Icon(
                                      _getInterviewTypeIcon(
                                          interview['type'] ?? 'video_call'),
                                      color: Colors.blue,
                                      size: 28,
                                    ),
                                    title: Text(interview['candidate']),
                                    subtitle: Text(
                                      '${interview['position']} • ${interview['date']} ${interview['time']}',
                                    ),
                                    trailing: Chip(
                                      label: Text(interview['status']),
                                      backgroundColor:
                                          _getStatusColor(interview['status']),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: Colors.blue[50],
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            _getInterviewTypeIcon(
                                                interview['type'] ??
                                                    'video_call'),
                                            size: 16,
                                            color: Colors.blue,
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            _getInterviewTypeLabel(
                                                interview['type'] ??
                                                    'video_call'),
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.blue,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                        16, 12, 16, 16),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: OutlinedButton(
                                            onPressed: () =>
                                                _startInterview(interview),
                                            child:
                                                const Text('Start Interview'),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: ElevatedButton(
                                            onPressed: () =>
                                                _joinInterview(interview),
                                            child: const Text('Join Interview'),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.trim().toLowerCase().replaceAll(' ', '_')) {
      case 'completed':
      case 'passed':
        return Colors.green;
      case 'failed':
      case 'declined':
        return Colors.red;
      case 'in_progress':
      case 'in progress':
        return Colors.orange;
      case 'accepted':
      case 'scheduled':
      case 'requested':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }
}
