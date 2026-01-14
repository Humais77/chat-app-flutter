import 'package:chat_application_flutter_project/features/auth/respoitory/auth_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final chatControllerProvider = Provider((ref) {
  return ChatController(
    firestore: FirebaseFirestore.instance,
    authRepository: ref.watch(authRepositoryProvider),
  );
});

class ChatController {
  final FirebaseFirestore firestore;
  final AuthRepository authRepository;

  ChatController({required this.firestore, required this.authRepository});

  // Send message
  Future<void> sendMessage({
    required String receiverId,
    required String text,
    required String receiverName,
  }) async {
    try {
      final currentUser = authRepository.auth.currentUser;
      if (currentUser == null) return;

      final chatId = generateChatId(currentUser.uid, receiverId);
      final timestamp = DateTime.now();

      // Create message
      final messageData = {
        'senderId': currentUser.uid,
        'receiverId': receiverId,
        'text': text,
        'timestamp': timestamp,
        'type': 'text',
      };

      // Save to Firestore
      await firestore
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .add(messageData);

      // Update last message in chat
      await firestore.collection('chats').doc(chatId).set({
        'lastMessage': text,
        'lastMessageTime': timestamp,
        'participants': [currentUser.uid, receiverId],
        'participantNames': {
          currentUser.uid: await _getUserName(currentUser.uid),
          receiverId: receiverName,
        },
      }, SetOptions(merge: true));
    } catch (e) {
      print('Error sending message: $e');
    }
  }

  // Get chat stream
  Stream<List<Map<String, dynamic>>> getChatsStream() {
    final currentUser = authRepository.auth.currentUser;
    if (currentUser == null) return const Stream.empty();

    return firestore
        .collection('chats')
        .where('participants', arrayContains: currentUser.uid)
        .orderBy('lastMessageTime', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            final data = doc.data();
            final participants = List<String>.from(data['participants'] ?? []);
            final participantNames = Map<String, String>.from(
              data['participantNames'] ?? {},
            );

            // Get the other user's name
            String otherUserId = participants.firstWhere(
              (id) => id != currentUser.uid,
            );
            String otherUserName = participantNames[otherUserId] ?? 'Unknown';

            return {
              'chatId': doc.id,
              'userId': otherUserId,
              'userName': otherUserName,
              'lastMessage': data['lastMessage'] ?? '',
              'lastMessageTime': data['lastMessageTime']?.toDate(),
            };
          }).toList();
        });
  }

  // Get messages stream
  Stream<List<Map<String, dynamic>>> getMessagesStream(String chatId) {
    return firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            final data = doc.data();
            return {
              'id': doc.id,
              'senderId': data['senderId'],
              'text': data['text'],
              'timestamp': data['timestamp'].toDate(),
              'isMe': data['senderId'] == authRepository.auth.currentUser?.uid,
            };
          }).toList();
        });
  }

  // Get all users for new chat
  Stream<List<Map<String, dynamic>>> getUsersStream() {
    final currentUser = authRepository.auth.currentUser;
    if (currentUser == null) return const Stream.empty();

    return firestore
        .collection('users')
        .where('uid', isNotEqualTo: currentUser.uid)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            final data = doc.data();
            return {
              'uid': data['uid'],
              'name': data['name'] ?? 'Unknown',
              'email': data['email'] ?? '',
              'profilePic': data['profilePic'],
              'status': data['status'] ?? '',
            };
          }).toList();
        });
  }

  // Helper methods
  String generateChatId(String userId1, String userId2) {
    final sortedIds = [userId1, userId2]..sort();
    return '${sortedIds[0]}_${sortedIds[1]}';
  }

  Future<String> _getUserName(String userId) async {
    final doc = await firestore.collection('users').doc(userId).get();
    return doc.data()?['name'] ?? 'Unknown';
  }
}
