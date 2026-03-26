import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import 'chat_ui.dart';
import 'dynamic_page_background.dart';
import 'modern_app_bar.dart';
import 'responsive.dart';

class AdminChatPage extends StatefulWidget {
  const AdminChatPage({
    super.key,
    required this.userId,
    required this.userName,
  });

  final String userId;
  final String userName;

  @override
  State<AdminChatPage> createState() => _AdminChatPageState();
}

class _AdminChatPageState extends State<AdminChatPage> {
  final TextEditingController messageController = TextEditingController();
  final ScrollController scrollCtrl = ScrollController();
  String? adminId;

  @override
  void initState() {
    super.initState();
    getAdminId();
  }

  Future<void> getAdminId() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      setState(() {
        adminId = user.uid;
      });
    }
  }

  String getConversationId() {
    if (adminId == null) return '';
    final ids = [adminId!, widget.userId]..sort();
    return ids.join('_');
  }

  Future<void> _upsertConversation(String convId, String lastMessage) async {
    if (adminId == null) return;

    final participants = [adminId!, widget.userId]..sort();
    await FirebaseFirestore.instance
        .collection('conversations')
        .doc(convId)
        .set(
      {
        'lastMessage': lastMessage,
        'lastMessageTime': FieldValue.serverTimestamp(),
        'participants': participants,
        'userName': widget.userName,
      },
      SetOptions(merge: true),
    );
  }

  Future<void> sendTextMessage(String text) async {
    final convId = getConversationId();
    if (convId.isEmpty || adminId == null) return;

    await _upsertConversation(convId, text);

    await FirebaseFirestore.instance
        .collection('conversations')
        .doc(convId)
        .collection('messages')
        .add({
      'senderId': adminId,
      'type': 'text',
      'text': text,
      'timestamp': FieldValue.serverTimestamp(),
    });

    messageController.clear();
    scrollDown();
  }

  Future<void> sendImageMessage(File imageFile) async {
    final convId = getConversationId();
    if (convId.isEmpty || adminId == null) return;

    await _upsertConversation(convId, 'image');

    final fileName = '${adminId!}_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final ref = FirebaseStorage.instance
        .ref()
        .child('chat_images')
        .child(convId)
        .child(fileName);

    await ref.putFile(imageFile);
    final url = await ref.getDownloadURL();

    await FirebaseFirestore.instance
        .collection('conversations')
        .doc(convId)
        .collection('messages')
        .add({
      'senderId': adminId,
      'type': 'image',
      'imageUrl': url,
      'timestamp': FieldValue.serverTimestamp(),
    });

    await _upsertConversation(convId, 'image');
    scrollDown();
  }

  void pickImageAndSend() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 75,
    );
    if (picked != null) {
      await sendImageMessage(File(picked.path));
    }
  }

  void scrollDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollCtrl.hasClients) {
        scrollCtrl.animateTo(
          scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String _formatTime(Timestamp? timestamp) {
    final date = timestamp?.toDate();
    if (date == null) return 'Just now';
    return DateFormat('HH:mm').format(date);
  }

  @override
  void dispose() {
    messageController.dispose();
    scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final responsive = context.responsive;
    final topContentInset = ModernAppBar.contentTopInset(
      context,
      extra: responsive.spacing(6),
    );
    final messageMaxWidth = responsive.isSmallPhone
        ? responsive.width * 0.80
        : responsive.width * 0.76;
    final conversationId = getConversationId();

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: ModernAppBar(
        titleText: widget.userName,
        backgroundColor: Colors.white,
        foregroundColor: primary,
        centerTitle: true,
      ),
      body: DynamicPageBackground(
        child: Padding(
          padding: EdgeInsets.only(top: topContentInset),
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  responsive.spacing(12),
                  0,
                  responsive.spacing(12),
                  responsive.spacing(10),
                ),
                child: ChatInfoBanner(
                  title: 'Client Conversation',
                  subtitle:
                      'Share updates, ask for references, or send edited previews.',
                  accentColor: primary,
                  icon: Icons.mark_chat_read_rounded,
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: responsive.spacing(12),
                  ),
                  child: ChatSurface(
                    padding: EdgeInsets.zero,
                    child: StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('conversations')
                          .doc(conversationId)
                          .collection('messages')
                          .orderBy('timestamp', descending: false)
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        final docs = snapshot.data!.docs;
                        if (docs.isEmpty) {
                          return const ChatEmptyState(
                            title: 'No conversation yet',
                            subtitle:
                                'Send the first message to start coordinating with this client.',
                            icon: Icons.forum_outlined,
                          );
                        }

                        scrollDown();

                        return ListView.builder(
                          controller: scrollCtrl,
                          padding: EdgeInsets.fromLTRB(
                            responsive.spacing(14),
                            responsive.spacing(14),
                            responsive.spacing(14),
                            responsive.spacing(18),
                          ),
                          itemCount: docs.length,
                          itemBuilder: (context, index) {
                            final data = docs[index];
                            final isMe = data['senderId'] == adminId;
                            final type = (data['type'] ?? 'text').toString();

                            return ChatMessageBubble(
                              isMe: isMe,
                              maxWidth: messageMaxWidth,
                              senderLabel: isMe ? 'Admin' : widget.userName,
                              timeLabel:
                                  _formatTime(data['timestamp'] as Timestamp?),
                              text: type == 'text'
                                  ? (data['text'] as String? ?? '')
                                  : null,
                              imageUrl: type == 'image'
                                  ? (data['imageUrl'] as String?)
                                  : null,
                            );
                          },
                        );
                      },
                    ),
                  ),
                ),
              ),
              ChatComposer(
                controller: messageController,
                hintText: 'Reply to ${widget.userName}...',
                accentColor: primary,
                onAttach: pickImageAndSend,
                onSend: () {
                  final text = messageController.text.trim();
                  if (text.isNotEmpty) {
                    sendTextMessage(text);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
