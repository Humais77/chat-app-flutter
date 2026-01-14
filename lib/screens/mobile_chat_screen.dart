import 'package:chat_application_flutter_project/colors.dart';
import 'package:chat_application_flutter_project/models/message.dart';
import 'package:chat_application_flutter_project/repositories/sync_repository.dart';
import 'package:chat_application_flutter_project/widgets/chat_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MobileChatScreen extends ConsumerStatefulWidget {
  final String contactId;
  final String contactName;

  const MobileChatScreen({
    super.key,
    required this.contactId,
    required this.contactName,
  });

  @override
  ConsumerState<MobileChatScreen> createState() => _MobileChatScreenState();
}

class _MobileChatScreenState extends ConsumerState<MobileChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  late String chatId;

  @override
  void initState() {
    super.initState();
    final currentUser = ref.read(syncRepositoryProvider).auth.currentUser;
    if (currentUser != null) {
      final ids = [currentUser.uid, widget.contactId]..sort();
      chatId = '${ids[0]}_${ids[1]}';

      // Sync messages when screen loads
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(syncRepositoryProvider).syncMessagesFromFirestore(chatId);
      });
    } else {
      chatId = '';
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    if (_messageController.text.trim().isNotEmpty) {
      ref
          .read(syncRepositoryProvider)
          .sendMessage(
            text: _messageController.text.trim(),
            receiverId: widget.contactId,
          );
      _messageController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final syncRepo = ref.watch(syncRepositoryProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: appBarColor,
        title: Text(widget.contactName),
        centerTitle: false,
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.video_call)),
          IconButton(onPressed: () {}, icon: const Icon(Icons.call)),
          IconButton(onPressed: () {}, icon: const Icon(Icons.more_vert)),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<Message>>(
              stream: syncRepo.getMessagesStream(chatId),
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  return ChatList(messages: snapshot.data!);
                }
                return const Center(child: CircularProgressIndicator());
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: mobileChatBoxColor,
                      prefixIcon: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20.0),
                        child: Icon(Icons.emoji_emotions, color: Colors.grey),
                      ),
                      suffixIcon: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20.0),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              onPressed: () {},
                              icon: const Icon(
                                Icons.camera_alt,
                                color: Colors.grey,
                              ),
                            ),
                            IconButton(
                              onPressed: () {},
                              icon: const Icon(
                                Icons.attach_file,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      hintText: 'Type a message!',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20.0),
                        borderSide: const BorderSide(
                          width: 0,
                          style: BorderStyle.none,
                        ),
                      ),
                      contentPadding: const EdgeInsets.all(10),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                IconButton(
                  onPressed: _sendMessage,
                  icon: const Icon(Icons.send),
                  color: tabColor,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
