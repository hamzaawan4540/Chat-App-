// ignore_for_file: public_member_api_docs, sort_constructors_first

import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dash_chat_2/dash_chat_2.dart';
import 'package:flutter/material.dart';
import 'package:fully_chat_app/Models/chat.dart';
import 'package:fully_chat_app/Models/message.dart';
import 'package:fully_chat_app/Models/user_profile.dart';
import 'package:fully_chat_app/services/auth_services.dart';
import 'package:fully_chat_app/services/database_service.dart';
import 'package:fully_chat_app/services/media_service.dart';
import 'package:get_it/get_it.dart';

class ChatPage extends StatefulWidget {
  final UserProfile chatUser;

  const ChatPage({super.key, required this.chatUser});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final GetIt _getIt = GetIt.instance;

  late AuthServices _authServices;
  late DatabaseService _databaseService;
  late MediaService _mediaService;

  ChatUser? currentUser, otherUser;

  @override
  void initState() {
    super.initState();
    _authServices = _getIt.get<AuthServices>();
    _databaseService = _getIt.get<DatabaseService>();
    _mediaService = _getIt.get<MediaService>();

    currentUser = ChatUser(
      id: _authServices.user!.uid,
      firstName: _authServices.user!.displayName,
    );

    otherUser = ChatUser(
      id: widget.chatUser.uid,
      firstName: widget.chatUser.name,
    );
  }

  // 🧹 Delete chat confirmation
  void _confirmDeleteChat() async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Chat"),
        content: const Text("Are you sure you want to delete this chat?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (shouldDelete == true) {
      await _databaseService.deleteChat(currentUser!.id, otherUser!.id);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.chatUser.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: _confirmDeleteChat,
          ),
        ],
      ),
      body: _buildUI(),
    );
  }

  Widget _buildUI() {
   return StreamBuilder(
  stream: _databaseService.getChatData(currentUser!.id, otherUser!.id),
  builder: (context, snapshot) {
    if (!snapshot.hasData || snapshot.data?.data() == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final data = snapshot.data!.data()!;
    final chat = Chat.fromJson(data);

    List<ChatMessage> messages = _generateChatMessageList(chat.messages ?? []);

    return DashChat(
      messageOptions: const MessageOptions(
        showOtherUsersAvatar: true,
        showTime: true,
      ),
      inputOptions: InputOptions(
        alwaysShowSend: true,
        trailing: [_mediaMessageButton()],
      ),
      currentUser: currentUser!,
      onSend: (chatMessage) {
        _sendMessage(chatMessage);
      },
      messages: messages,
    );
  },
);

  }

  Future<void> _sendMessage(ChatMessage chatMessage) async {
    Message message = Message(
      senderID: currentUser!.id,
      content: chatMessage.text,
      messageType: MessageType.Text,
      sentAt: Timestamp.fromDate(chatMessage.createdAt),
    );

    await _databaseService.sendChatMessage(
      currentUser!.id,
      otherUser!.id,
      message,
    );
  }

  List<ChatMessage> _generateChatMessageList(List<Message> messages) {
    final chatMessages = messages.map((m) {
      return ChatMessage(
        user: m.senderID == currentUser!.id ? currentUser! : otherUser!,
        text: m.content,
        createdAt: m.sentAt.toDate(),
      );
    }).toList();

    chatMessages.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return chatMessages;
  }

  Widget _mediaMessageButton() {
    return IconButton(
      onPressed: () async {
        File? file = await _mediaService.getImageFromGallery();
        if (file != null) {
          // You can later implement image upload & sending here
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Image selected!")),
          );
        }
      },
      icon: Icon(Icons.image, color: Theme.of(context).colorScheme.primary),
    );
  }
}
