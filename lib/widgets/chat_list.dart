import 'package:chat_application_flutter_project/widgets/my_message_card.dart';
import 'package:chat_application_flutter_project/widgets/sender_message_card.dart';
import 'package:flutter/material.dart';

class ChatList extends StatelessWidget {
  final List<Map<String, dynamic>> messages;

  const ChatList({super.key, required this.messages});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      reverse: true,
      padding: const EdgeInsets.all(16),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final message = messages[index];
        final isMe = message['isMe'];
        final text = message['text'];
        final timestamp = message['timestamp'] as DateTime;

        if (isMe) {
          return MyMessageCard(
            message: text,
            date: _formatTime(timestamp),
            isSynced: true,
          );
        } else {
          return SenderMessageCard(message: text, date: _formatTime(timestamp));
        }
      },
    );
  }

  String _formatTime(DateTime time) {
    return '${time.hour}:${time.minute.toString().padLeft(2, '0')}';
  }
}
