class Message {
  final int? id;
  final String messageId;
  final String text;
  final String senderId;
  final String receiverId;
  final DateTime timestamp;
  final bool isMe;
  final bool isSynced;
  final String? chatId;

  Message({
    this.id,
    required this.messageId,
    required this.text,
    required this.senderId,
    required this.receiverId,
    required this.timestamp,
    required this.isMe,
    this.isSynced = false,
    this.chatId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'messageId': messageId,
      'text': text,
      'senderId': senderId,
      'receiverId': receiverId,
      'timestamp': timestamp.toIso8601String(),
      'isMe': isMe ? 1 : 0,
      'isSynced': isSynced ? 1 : 0,
      'chatId': chatId,
    };
  }

  factory Message.fromMap(Map<String, dynamic> map) {
    return Message(
      id: map['id'],
      messageId: map['messageId'],
      text: map['text'],
      senderId: map['senderId'],
      receiverId: map['receiverId'],
      timestamp: DateTime.parse(map['timestamp']),
      isMe: map['isMe'] == 1,
      isSynced: map['isSynced'] == 1,
      chatId: map['chatId'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'text': text,
      'senderId': senderId,
      'receiverId': receiverId,
      'timestamp': timestamp,
      'isMe': isMe,
    };
  }
}
