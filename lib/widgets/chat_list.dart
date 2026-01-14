import 'package:chat_application_flutter_project/models/message.dart';
import 'package:chat_application_flutter_project/widgets/my_message_card.dart';
import 'package:chat_application_flutter_project/widgets/sender_message_card.dart';
import 'package:flutter/material.dart';

class ChatList extends StatelessWidget {
  final List<Message> messages;

  const ChatList({Key? key, required this.messages}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      reverse: true,
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final message = messages[index];
        if (message.isMe) {
          return MyMessageCard(
            message: message.text,
            date: _formatTime(message.timestamp),
            isSynced: message.isSynced,
          );
        }
        return SenderMessageCard(
          message: message.text,
          date: _formatTime(message.timestamp),
        );
      },
    );
  }

  String _formatTime(DateTime time) {
    return '${time.hour}:${time.minute.toString().padLeft(2, '0')}';
  }
}
