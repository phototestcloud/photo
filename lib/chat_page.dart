import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import 'app_palette.dart';
import 'chat_ui.dart';
import 'dynamic_page_background.dart';
import 'modern_app_bar.dart';
import 'page_intro_card.dart';
import 'responsive.dart';
import 'security/security_service.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController messageController = TextEditingController();
  final ScrollController scrollCtrl = ScrollController();
  String? currentUserId;
  String? adminUserId;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    getCurrentUserId();
  }

  Future<void> getCurrentUserId() async {
    final user = FirebaseAuth.instance.currentUser;
    setState(() => currentUserId = user?.uid);

    try {
      final resolvedAdminId = await SecurityService.resolveAdminUserId();
      if (!mounted) return;

      if (resolvedAdminId != null) {
        adminUserId = resolvedAdminId;
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Admin account is not configured yet. Check the admin_directory collection.',
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to open chat: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  String getConversationId() {
    if (currentUserId == null || adminUserId == null) return '';
    final ids = [currentUserId!, adminUserId!]..sort();
    return ids.join('_');
  }

  Future<void> _upsertConversation(String convId, String lastMessage) async {
    if (currentUserId == null || adminUserId == null) return;

    final participants = [currentUserId!, adminUserId!]..sort();
    await FirebaseFirestore.instance
        .collection('conversations')
        .doc(convId)
        .set(
      {
        'lastMessage': lastMessage,
        'lastMessageTime': FieldValue.serverTimestamp(),
        'participants': participants,
      },
      SetOptions(merge: true),
    );
  }

  Future<void> sendTextMessage(String text) async {
    if (text.trim().isEmpty || currentUserId == null) return;
    final convId = getConversationId();
    if (convId.isEmpty) return;

    await _upsertConversation(convId, text);

    await FirebaseFirestore.instance
        .collection('conversations')
        .doc(convId)
        .collection('messages')
        .add({
      'senderId': currentUserId,
      'type': 'text',
      'text': text,
      'timestamp': FieldValue.serverTimestamp(),
    });

    messageController.clear();
    scrollDown();
  }

  Future<void> sendImageMessage(File imageFile) async {
    if (currentUserId == null) return;
    final convId = getConversationId();
    if (convId.isEmpty) return;

    await _upsertConversation(convId, 'image');

    final fileName =
        '${currentUserId!}_${DateTime.now().millisecondsSinceEpoch}.jpg';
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
      'senderId': currentUserId,
      'type': 'image',
      'imageUrl': url,
      'timestamp': FieldValue.serverTimestamp(),
    });

    await _upsertConversation(convId, 'image');
    scrollDown();
  }

  void pickImageAndSend() async {
    final picker = ImagePicker();
    final picked =
        await picker.pickImage(source: ImageSource.gallery, imageQuality: 75);
    if (picked != null) {
      await sendImageMessage(File(picked.path));
    }
  }

  void scrollDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollCtrl.hasClients) {
        scrollCtrl.animateTo(
          scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 400),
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
    final palette = AppPalette.of(context);
    final responsive = context.responsive;
    final topContentInset = ModernAppBar.contentTopInset(
      context,
      extra: responsive.spacing(6),
    );
    final messageMaxWidth = responsive.isSmallPhone
        ? responsive.width * 0.80
        : responsive.width * 0.76;

    if (isLoading) {
      return const Scaffold(
        backgroundColor: Colors.transparent,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (currentUserId == null || adminUserId == null) {
      return const Scaffold(
        backgroundColor: Colors.transparent,
        appBar: ModernAppBar(
          titleText: 'Studio Chat',
          subtitleText: 'Direct replies from the studio',
          titleIcon: Icons.chat_bubble_rounded,
        ),
        body: DynamicPageBackground(
          child: ChatEmptyState(
            title: 'Chat unavailable',
            subtitle:
                'Chat needs both an active user account and an active admin account.',
            icon: Icons.chat_bubble_outline_rounded,
          ),
        ),
      );
    }

    final conversationId = getConversationId();

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: const ModernAppBar(
        titleText: 'Studio Chat',
        subtitleText: 'Bookings, edits, and delivery updates',
        titleIcon: Icons.chat_bubble_rounded,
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
                child: const PageIntroCard(
                  eyebrow: 'Direct Line',
                  title: 'Talk with the studio team',
                  subtitle:
                      'Ask about bookings, edits, timelines, or send a sample photo before your session.',
                  icon: Icons.support_agent_rounded,
                  highlights: [
                    'Fast replies',
                    'Photo review',
                    'Booking updates',
                  ],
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
                            title: 'No messages yet',
                            subtitle:
                                'Start the conversation and the studio will reply here.',
                            icon: Icons.chat_bubble_outline_rounded,
                          );
                        }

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
                            final isMe = data['senderId'] == currentUserId;
                            final type = (data['type'] ?? 'text').toString();

                            return ChatMessageBubble(
                              isMe: isMe,
                              maxWidth: messageMaxWidth,
                              senderLabel: isMe ? 'You' : 'Studio',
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
                hintText: 'Write a message...',
                accentColor: palette.primary,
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
