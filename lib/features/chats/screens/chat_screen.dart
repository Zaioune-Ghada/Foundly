import 'package:flutter/material.dart';

import '../models/chat.dart';
import '../services/chat_service.dart';
import '../widgets/message_bubble.dart';

class ChatScreen extends StatefulWidget {
  final String chatId;

  const ChatScreen({
    super.key,
    required this.chatId,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  static const Color blue = Color(0xFF0A5BF0);
  static const Color navy = Color(0xFF011C6D);
  static const Color background = Color(0xFFF4F8FE);

  final TextEditingController _messageController =
      TextEditingController();

  final ScrollController _scrollController =
      ScrollController();

  @override
  void initState() {
    super.initState();

    ChatService.instance.markAsRead(widget.chatId);
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _messageController.text.trim();

    if (text.isEmpty) return;

    ChatService.instance.sendMessage(
      widget.chatId,
      text,
    );

    _messageController.clear();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final service = ChatService.instance;

    return AnimatedBuilder(
      animation: service,
      builder: (context, _) {
        final chat = service.getChatById(widget.chatId);

        if (chat == null) {
          return const Scaffold(
            body: Center(
              child: Text('Conversation not found'),
            ),
          );
        }

        return Scaffold(
          backgroundColor: background,

          appBar: AppBar(
            backgroundColor: background,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new,
                color: navy,
                size: 18,
              ),
              onPressed: () => Navigator.pop(context),
            ),
            title: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: const Color(0xFFE8F3FF),
                  child: const Icon(
                    Icons.lock_outline,
                    color: blue,
                    size: 18,
                  ),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        chat.participantName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w900,
                          color: navy,
                        ),
                      ),

                      Text(
                        'Re: ${chat.itemName}',
                        style: const TextStyle(
                          fontSize: 10,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(
                  Icons.flag_outlined,
                  color: navy,
                ),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Report functionality will be added later.',
                      ),
                    ),
                  );
                },
              ),
            ],
          ),

          body: Column(
            children: [
              // SCAN ALERT
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF2D8),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline,
                        color: Color(0xFFB77913),
                        size: 18,
                      ),

                      const SizedBox(width: 8),

                      Expanded(
                        child: Text(
                          chat.role == 'Owner'
                              ? 'Your tag was scanned. '
                                  'The finder contacted you.'
                              : 'You are chatting with the '
                                  'owner of a found item.',
                          style: const TextStyle(
                            fontSize: 10.5,
                            height: 1.4,
                            color: Color(0xFF795515),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // LOCATION CARD
              if (chat.hasLocation)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _locationCard(),
                ),

              // PRIVACY INDICATOR
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.lock_outline,
                      size: 12,
                      color: Color(0xFF64748B),
                    ),

                    const SizedBox(width: 5),

                    Text(
                      'Contact details are hidden',
                      style: TextStyle(
                        fontSize: 9.5,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),

              // MESSAGES
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  itemCount: chat.messages.length,
                  itemBuilder: (context, index) {
                    return MessageBubble(
                      message: chat.messages[index],
                    );
                  },
                ),
              ),

              // ACTIONS
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    _actionButton(
                      icon: Icons.share_outlined,
                      label: 'Share my contact',
                      color: const Color(0xFFE8F3FF),
                      textColor: blue,
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Contact sharing will be implemented later.',
                            ),
                          ),
                        );
                      },
                    ),

                    _actionButton(
                      icon: Icons.check_circle_outline,
                      label: 'Mark as returned',
                      color: const Color(0xFFE2F8EF),
                      textColor: const Color(0xFF14966C),
                      onTap: () {
                        _showReturnedDialog(context);
                      },
                    ),
                  ],
                ),
              ),

              // MESSAGE INPUT
              SafeArea(
                top: false,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(
                    12, 10, 12, 10,
                  ),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(
                      top: BorderSide(
                        color: Color(0xFFE5EAF3),
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.attach_file,
                          color: Color(0xFF64748B),
                        ),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Attachments will be added later.',
                              ),
                            ),
                          );
                        },
                      ),

                      Expanded(
                        child: TextField(
                          controller: _messageController,
                          minLines: 1,
                          maxLines: 4,
                          textCapitalization:
                              TextCapitalization.sentences,
                          decoration: InputDecoration(
                            hintText: 'Type a private message...',
                            hintStyle: const TextStyle(
                              fontSize: 11,
                            ),
                            filled: true,
                            fillColor: background,
                            contentPadding:
                                const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(22),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          onSubmitted: (_) => _sendMessage(),
                        ),
                      ),

                      const SizedBox(width: 8),

                      Material(
                        color: blue,
                        shape: const CircleBorder(),
                        child: InkWell(
                          onTap: _sendMessage,
                          customBorder: const CircleBorder(),
                          child: const Padding(
                            padding: EdgeInsets.all(12),
                            child: Icon(
                              Icons.send,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ================= LOCATION CARD =================

  Widget _locationCard() {
    return Container(
      height: 145,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE5EAF3),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              color: const Color(0xFFE8F3FF),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Icon(
                    Icons.map_outlined,
                    size: 75,
                    color: Color(0xFFB6D5F5),
                  ),

                  const Icon(
                    Icons.location_on,
                    color: blue,
                    size: 42,
                  ),
                ],
              ),
            ),
          ),

          const Padding(
            padding: EdgeInsets.all(10),
            child: Row(
              children: [
                Icon(
                  Icons.location_on_outlined,
                  color: blue,
                  size: 14,
                ),

                SizedBox(width: 5),

                Expanded(
                  child: Text(
                    'Approximate location shared',
                    style: TextStyle(
                      fontSize: 10,
                      color: navy,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ================= ACTION BUTTON =================

  Widget _actionButton({
    required IconData icon,
    required String label,
    required Color color,
    required Color textColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 9,
        ),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: textColor),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= RETURNED DIALOG =================

  void _showReturnedDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Mark item as returned?'),
          content: const Text(
            'This demo will confirm the action locally. '
            'A real return confirmation system will be '
            'connected later.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),

            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Return confirmation recorded in demo.',
                    ),
                  ),
                );
              },
              child: const Text('Confirm'),
            ),
          ],
        );
      },
    );
  }
}