import 'package:flutter/material.dart';

import '../../chats/screens/chat_screen.dart';
import '../services/finder_service.dart';

class FinderChatScreen extends StatefulWidget {
  final PublicFoundItem item;
  final String? initialMessage;
  final String? chatId;

  const FinderChatScreen({
    super.key,
    required this.item,
    this.initialMessage,
    this.chatId,
  });

  @override
  State<FinderChatScreen> createState() => _FinderChatScreenState();
}

class _FinderChatScreenState extends State<FinderChatScreen> {
  String? _chatId;
  String? _error;

  @override
  void initState() {
    super.initState();
    _chatId = widget.chatId;
    if (_chatId == null) _create();
  }

  Future<void> _create() async {
    setState(() => _error = null);
    try {
      final id = await FinderService().openChat(
        item: widget.item,
        firstMessage: widget.initialMessage,
      );
      if (!mounted) return;
      setState(() => _chatId = id);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    }
  }

  @override
  Widget build(BuildContext context) {
    final id = _chatId;
    if (id != null) return ChatScreen(chatId: id);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF4F7FF),
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF1B2A49)),
      ),
      body: Center(
        child: _error == null
            ? const CircularProgressIndicator()
            : Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_error!, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _create,
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}