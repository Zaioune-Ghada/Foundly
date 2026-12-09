import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/tag.dart';
import '../services/tag_service.dart';

class TagsState {
  const TagsState({this.tags = const <Tag>[], this.loading = true});

  final List<Tag> tags;
  final bool loading;
}

/// Exposes the owner's tags (offline cache first, Firestore second) to the UI.
class TagsCubit extends Cubit<TagsState> {
  TagsCubit(this.ownerId) : super(const TagsState()) {
    _service.addListener(_refresh);
    _refresh();
  }

  final String ownerId;
  final TagService _service = TagService.instance;

  void _refresh() {
    if (isClosed) return;
    emit(TagsState(tags: _service.tagsFor(ownerId), loading: false));
  }

  Future<void> deleteTag(String tagId) => _service.deleteTag(tagId);

  @override
  Future<void> close() async {
    _service.removeListener(_refresh);
    return super.close();
  }
}
