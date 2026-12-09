import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/community_post.dart';
import '../models/post_enums.dart';
import '../services/community_service.dart';

class CommunityState {
  const CommunityState({
    this.posts = const <CommunityPost>[],
    this.category,
    this.query = '',
    this.activeCount = 0,
    this.loading = true,
  });

  final List<CommunityPost> posts;
  final PostCategory? category;
  final String query;
  final int activeCount;
  final bool loading;

  bool get hasFilters => category != null || query.trim().isNotEmpty;
}

class CommunityCubit extends Cubit<CommunityState> {
  CommunityCubit() : super(const CommunityState()) {
    _service.addListener(_refresh);
    _refresh();
  }

  final CommunityService _service = CommunityService.instance;

  void setCategory(PostCategory? category) {
    _refresh(category: category, clearCategory: category == null);
  }

  void setQuery(String query) {
    _refresh(query: query);
  }

  void clearFilters() {
    _refresh(query: '', clearCategory: true);
  }

  Future<void> markSeen(String postId) => _service.markSeen(postId);

  Future<String> startChat(CommunityPost post) =>
      _service.startChatWithAuthor(post);

  void _refresh({
    PostCategory? category,
    bool clearCategory = false,
    String? query,
  }) {
    if (isClosed) return;
    final nextCategory = clearCategory ? null : (category ?? state.category);
    final nextQuery = query ?? state.query;
    emit(
      CommunityState(
        posts: _service.feed(category: nextCategory, query: nextQuery),
        category: nextCategory,
        query: nextQuery,
        activeCount: _service.activeCount,
        loading: false,
      ),
    );
  }

  @override
  Future<void> close() async {
    _service.removeListener(_refresh);
    return super.close();
  }
}
