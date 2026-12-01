
import 'package:flutter/material.dart';

import '../services/finder_service.dart';
import 'finder_thank_you_screen.dart';

class FinderChatScreen extends StatefulWidget {
  final PublicFoundItem item;
  final String? initialMessage;

  const FinderChatScreen({
    super.key,
    required this.item,
    this.initialMessage,
  });

  @override
  State<FinderChatScreen> createState() =>
      _FinderChatScreenState();
}

class _FinderChatScreenState
    extends State<FinderChatScreen> {
  final TextEditingController _controller =
      TextEditingController();

  final List<Map<String, dynamic>> _messages = [];

  static const blue = Color(0xFF2F6BFF);
  static const navy = Color(0xFF1B2A49);

  @override
  void initState() {
    super.initState();

    _messages.add({
      'text':
          'Hello! I found ${widget.item.name}. '
          'I would like to help return it.',
      'isMe': true,
    });

    if (widget.initialMessage != null &&
        widget.initialMessage!.trim().isNotEmpty) {
      _messages.add({
        'text': widget.initialMessage!.trim(),
        'isMe': true,
      });
    }

    _messages.add({
      'text':
          'Thank you for reaching out! '
          'Let us arrange the return.',
      'isMe': false,
    });
  }

  void _sendMessage() {
    final text = _controller.text.trim();

    if (text.isEmpty) return;

    setState(() {
      _messages.add({
        'text': text,
        'isMe': true,
      });

      _controller.clear();
    });
  }

  void _quickReply(String text) {
    setState(() {
      _messages.add({
        'text': text,
        'isMe': true,
      });
    });
  }

  void _finishDemo() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FinderThankYouScreen(
          item: widget.item,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _bubble(Map<String, dynamic> message) {
    final isMe = message['isMe'] as bool;

    return Align(
      alignment: isMe
          ? Alignment.centerRight
          : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(
          maxWidth: 280,
        ),
        margin: const EdgeInsets.symmetric(
          vertical: 6,
        ),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isMe ? blue : Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          message['text'] as String,
          style: TextStyle(
            color: isMe ? Colors.white : navy,
            height: 1.4,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(
          color: navy,
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.item.ownerDisplayName,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: navy,
              ),
            ),
            const Text(
              'Identity protected',
              style: TextStyle(
                fontSize: 11,
                color: Colors.green,
              ),
            ),
          ],
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Icon(
              Icons.lock_outline,
              color: navy,
            ),
          ),
        ],
      ),

      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                'Chat about returning ${widget.item.name}. '
                'Your identity and contact details stay private.',
                style: const TextStyle(
                  color: navy,
                  fontSize: 12,
                ),
              ),
            ),

            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  return _bubble(_messages[index]);
                },
              ),
            ),

            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              child: Row(
                children: [
                  _quickButton("I'm safe"),
                  _quickButton('Where can we meet?'),
                  _quickButton('Thank you'),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(
                12,
                8,
                12,
                12,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      onSubmitted: (_) => _sendMessage(),
                      decoration: InputDecoration(
                        hintText: 'Type a private message...',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(30),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: _sendMessage,
                    style: IconButton.styleFrom(
                      backgroundColor: blue,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(
                12,
                0,
                12,
                12,
              ),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _finishDemo,
                  icon: const Icon(
                    Icons.check_circle_outline,
                  ),
                  label: const Text(
                    'Simulate return confirmation',
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _quickButton(String text) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ActionChip(
        label: Text(text),
        backgroundColor: Colors.white,
        onPressed: () => _quickReply(text),
      ),
    );
  }
}
