import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/chats_cubit.dart';
import '../widgets/chat_tile.dart';
import 'chat_screen.dart';
import '../../../core/widgets/foundly_notifications_button.dart';

class ChatsScreen extends StatefulWidget {
  const ChatsScreen({super.key});

  @override
  State<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends State<ChatsScreen> {
  static const Color blue = Color(0xFF0A5BF0);
  static const Color navy = Color(0xFF011C6D);
  static const Color background = Color(0xFFF4F8FE);

  final TextEditingController _searchController =
      TextEditingController();
  late final ChatsCubit _cubit = ChatsCubit();

  final List<String> _filters = [
    'All',
    'As owner',
    'As finder',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChatsCubit, ChatsState>(
      bloc: _cubit,
      builder: (context, state) {
        final chats = state.chats;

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
            title: const Text(
              'Chats',
              style: TextStyle(
                color: navy,
                fontWeight: FontWeight.w900,
                fontSize: 20,
              ),
            ),
                        actions: const [FoundlyNotificationsButton(), SizedBox(width: 6)],
          ),

          body: Column(
            children: [
              // SEARCH
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 4, 18, 14),
                child: TextField(
                  controller: _searchController,
                  onChanged: _cubit.setQuery,
                  decoration: InputDecoration(
                    hintText: 'Search conversations',
                    hintStyle: const TextStyle(fontSize: 12),
                    prefixIcon: const Icon(
                      Icons.search,
                      size: 20,
                      color: Color(0xFF94A3B8),
                    ),
                    suffixIcon: state.query.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: _searchController.clear,
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(
                        color: Color(0xFFE6ECF5),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(
                        color: Color(0xFFE6ECF5),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(
                        color: blue,
                      ),
                    ),
                  ),
                ),
              ),

              // FILTERS
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Row(
                  children: _filters.map((filter) {
                    final selected = filter == state.filter;

                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onTap: () => _cubit.setFilter(filter),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: selected ? blue : Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: selected
                                    ? blue
                                    : const Color(0xFFE5EAF3),
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              filter,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: selected
                                    ? Colors.white
                                    : navy,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 12),

              // PRIVACY MESSAGE
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F3FF),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.lock_outline,
                        color: blue,
                        size: 18,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Identities stay masked to protect your privacy.',
                          style: TextStyle(
                            fontSize: 10.5,
                            color: navy,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // CHAT LIST
              Expanded(
                child: chats.isEmpty
                    ? _emptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(
                          18, 4, 18, 20,
                        ),
                        itemCount: chats.length,
                        itemBuilder: (context, index) {
                          final chat = chats[index];

                          return ChatTile(
                            chat: chat,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ChatScreen(
                                    chatId: chat.id,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.chat_bubble_outline,
              size: 55,
              color: Color(0xFF94A3B8),
            ),

            const SizedBox(height: 15),

            const Text(
              'No conversations found',
              style: TextStyle(
                color: navy,
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Your conversations will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF64748B),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}