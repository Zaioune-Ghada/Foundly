import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/chat.dart';
import '../services/chat_service.dart';

class ChatsState {
  const ChatsState({
    this.chats = const <Chat>[],
    this.filter = 'All',
    this.query = '',
    this.loading = true,
  });

  final List<Chat> chats;
  final String filter;
  final String query;
  final bool loading;
}

/// Owns the search/filter state of the chats list. The data itself comes from
/// [ChatService], which is cached locally for offline use.
class ChatsCubit extends Cubit<ChatsState> {
  ChatsCubit() : super(const ChatsState()) {
    _service.addListener(_refresh);
    _refresh();
  }

  final ChatService _service = ChatService.instance;

  void setFilter(String filter) => _refresh(filter: filter);

  void setQuery(String query) => _refresh(query: query);

  void _refresh({String? filter, String? query}) {
    if (isClosed) return;
    final nextFilter = filter ?? state.filter;
    final nextQuery = (query ?? state.query).trim().toLowerCase();

    final items = _service.chats.where((chat) {
      final roleMatches =
          nextFilter == 'All' ||
          (nextFilter == 'As owner' && chat.role == 'Owner') ||
          (nextFilter == 'As finder' && chat.role == 'Finder');
      final queryMatches =
          nextQuery.isEmpty ||
          chat.participantName.toLowerCase().contains(nextQuery) ||
          chat.itemName.toLowerCase().contains(nextQuery) ||
          chat.lastMessage.toLowerCase().contains(nextQuery);
      return roleMatches && queryMatches;
    }).toList();

    emit(
      ChatsState(
        chats: items,
        filter: nextFilter,
        query: query ?? state.query,
        loading: _service.loading,
      ),
    );
  }

  @override
  Future<void> close() async {
    _service.removeListener(_refresh);
    return super.close();
  }
}
