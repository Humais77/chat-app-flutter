import 'package:chat_application_flutter_project/database/database_helper.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final syncRepositoryProvider = Provider((ref) {
  return SyncRepository(
    firestore: FirebaseFirestore.instance,
    auth: FirebaseAuth.instance,
    databaseHelper: DatabaseHelper(),
  );
});

class SyncRepository {
  final FirebaseFirestore firestore;
  final FirebaseAuth auth;
  final DatabaseHelper databaseHelper;

  SyncRepository({
    required this.firestore,
    required this.auth,
    required this.databaseHelper,
  });

  // Store messages locally when received
  Future<void> storeMessageLocally(Map<String, dynamic> message) async {
    try {
      await databaseHelper.insertMessage({
        'messageId': message['id'],
        'chatId': _generateChatId(message['senderId'], message['receiverId']),
        'senderId': message['senderId'],
        'text': message['text'],
        'timestamp': (message['timestamp'] as DateTime).toIso8601String(),
        'isRead': 0,
        'isSynced': 1,
      });
    } catch (e) {
      print('Error storing message locally: $e');
    }
  }

  // Store chat locally
  Future<void> storeChatLocally(Map<String, dynamic> chat) async {
    try {
      await databaseHelper.insertChat({
        'chatId': chat['chatId'],
        'userId': chat['userId'],
        'userName': chat['userName'],
        'lastMessage': chat['lastMessage'],
        'lastMessageTime': chat['lastMessageTime']?.toIso8601String(),
        'unreadCount': chat['unreadCount'] ?? 0,
      });
    } catch (e) {
      print('Error storing chat locally: $e');
    }
  }

  // Get local messages
  Future<List<Map<String, dynamic>>> getLocalMessages(String chatId) async {
    return await databaseHelper.getMessages(chatId);
  }

  // Get local chats
  Future<List<Map<String, dynamic>>> getLocalChats() async {
    return await databaseHelper.getChats();
  }

  // Helper method to generate consistent chat ID
  String _generateChatId(String userId1, String userId2) {
    final sortedIds = [userId1, userId2]..sort();
    return '${sortedIds[0]}_${sortedIds[1]}';
  }
}
