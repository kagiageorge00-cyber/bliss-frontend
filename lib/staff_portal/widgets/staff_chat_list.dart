import 'package:flutter/material.dart';
import 'package:bliss_mobile/theme.dart';
import 'package:bliss_mobile/staff_portal/models/staff_models.dart';
import 'package:bliss_mobile/staff_portal/utils/message_time_formatter.dart';

class StaffChatList extends StatelessWidget {
  final List<StaffConversationModel> conversations;
  final String? selectedConversationId;
  final ValueChanged<StaffConversationModel>? onConversationSelected;

  const StaffChatList({
    super.key,
    required this.conversations,
    this.selectedConversationId,
    this.onConversationSelected,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      itemCount: conversations.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final item = conversations[index];
        final isSelected = item.conversationId == selectedConversationId;
        return ListTile(
          selected: isSelected,
          selectedTileColor: Colors.grey.shade900,
          onTap: () => onConversationSelected?.call(item),
          leading: CircleAvatar(
            backgroundColor: BrandColors.green,
            child: Text(item.customerName.substring(0, 1).toUpperCase()),
          ),
          title: Text(item.customerName),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.circle,
                    size: 8,
                    color: item.online ? Colors.green : Colors.grey,
                  ),
                  const SizedBox(width: 5),
                  Text(item.online ? 'Online' : 'Offline'),
                ],
              ),
              Text('${item.blissId} • ${item.lastMessage}'),
            ],
          ),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                formatMessageTimestamp(
                  item.lastMessageAt?.toIso8601String() ?? '',
                ),
                style: const TextStyle(fontSize: 12),
              ),
              if (item.unreadCount != null && item.unreadCount! > 0)
                Container(
                  margin: const EdgeInsets.only(top: 4),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                      color: Colors.redAccent,
                      borderRadius: BorderRadius.circular(20)),
                  child: Text(item.unreadCount!.toString(),
                      style:
                          const TextStyle(color: Colors.white, fontSize: 12)),
                ),
            ],
          ),
        );
      },
    );
  }
}
