import 'package:chat_application_flutter_project/database/database_helper.dart';
import 'package:chat_application_flutter_project/models/contact.dart';
import 'package:chat_application_flutter_project/models/message.dart';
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

  // Sync messages to Firestore
  Future<void> syncMessagesToFirestore() async {
    final unsyncedMessages = await databaseHelper.getUnsyncedMessages();
    final currentUser = auth.currentUser;

    if (currentUser == null) return;

    for (final message in unsyncedMessages) {
      try {
        // Generate unique ID for Firestore
        final messageId = message.messageId.isEmpty
            ? firestore.collection('messages').doc().id
            : message.messageId;

        // Upload to Firestore
        await firestore
            .collection('messages')
            .doc(messageId)
            .set(message.toFirestore());

        // Update contact's last message
        await firestore.collection('contacts').doc(message.receiverId).update({
          'lastMessage': message.text,
          'lastMessageTime': message.timestamp,
        });

        // Mark as synced in local DB
        await databaseHelper.markMessageAsSynced(messageId);
      } catch (e) {
        print('Error syncing message: $e');
      }
    }
  }

  // Sync contacts from Firestore
  Future<void> syncContactsFromFirestore() async {
    final currentUser = auth.currentUser;
    if (currentUser == null) return;

    try {
      final contactsSnapshot = await firestore
          .collection('contacts')
          .where('userId', isEqualTo: currentUser.uid)
          .get();

      for (final doc in contactsSnapshot.docs) {
        final contact = Contact(
          contactId: doc.id,
          name: doc.data()['name'],
          profilePic: doc.data()['profilePic'],
          lastMessage: doc.data()['lastMessage'],
          lastMessageTime: doc.data()['lastMessageTime']?.toDate(),
          isSynced: true,
        );

        await databaseHelper.insertContact(contact);
      }
    } catch (e) {
      print('Error syncing contacts: $e');
    }
  }

  // Get messages from Firestore and store locally
  Future<void> syncMessagesFromFirestore(String chatId) async {
    try {
      final messagesSnapshot = await firestore
          .collection('messages')
          .where('chatId', isEqualTo: chatId)
          .orderBy('timestamp', descending: false)
          .get();

      for (final doc in messagesSnapshot.docs) {
        final data = doc.data();
        final message = Message(
          messageId: doc.id,
          text: data['text'],
          senderId: data['senderId'],
          receiverId: data['receiverId'],
          timestamp: data['timestamp'].toDate(),
          isMe: data['senderId'] == auth.currentUser?.uid,
          isSynced: true,
          chatId: chatId,
        );

        await databaseHelper.insertMessage(message);
      }
    } catch (e) {
      print('Error syncing messages: $e');
    }
  }

  // Send message (stores locally first, then syncs)
  Future<void> sendMessage({
    required String text,
    required String receiverId,
  }) async {
    final currentUser = auth.currentUser;
    if (currentUser == null) return;

    final messageId = firestore.collection('messages').doc().id;
    final timestamp = DateTime.now();
    final chatId = _generateChatId(currentUser.uid, receiverId);

    // Create message
    final message = Message(
      messageId: messageId,
      text: text,
      senderId: currentUser.uid,
      receiverId: receiverId,
      timestamp: timestamp,
      isMe: true,
      isSynced: false,
      chatId: chatId,
    );

    // Store locally
    await databaseHelper.insertMessage(message);

    // Update local contact
    final contact = await databaseHelper.getContact(receiverId);
    if (contact != null) {
      await databaseHelper.updateContactLastMessage(
        receiverId,
        text,
        timestamp,
      );
    }

    // Try to sync immediately
    await syncMessagesToFirestore();
  }

  // Listen for new messages from Firestore
  Stream<List<Message>> getMessagesStream(String chatId) {
    return firestore
        .collection('messages')
        .where('chatId', isEqualTo: chatId)
        .orderBy('timestamp', descending: false)
        .snapshots()
        .asyncMap((snapshot) async {
          // Store new messages locally
          for (final doc in snapshot.docChanges) {
            if (doc.type == DocumentChangeType.added) {
              final data = doc.doc.data()!;
              final message = Message(
                messageId: doc.doc.id,
                text: data['text'],
                senderId: data['senderId'],
                receiverId: data['receiverId'],
                timestamp: data['timestamp'].toDate(),
                isMe: data['senderId'] == auth.currentUser?.uid,
                isSynced: true,
                chatId: chatId,
              );
              await databaseHelper.insertMessage(message);
            }
          }

          // Return from local database
          return await databaseHelper.getMessages(chatId);
        });
  }

  // Helper method to generate consistent chat ID
  String _generateChatId(String userId1, String userId2) {
    final sortedIds = [userId1, userId2]..sort();
    return '${sortedIds[0]}_${sortedIds[1]}';
  }

  // Check connectivity and sync
  Future<void> performFullSync() async {
    await syncContactsFromFirestore();
    await syncMessagesToFirestore();
  }
}
