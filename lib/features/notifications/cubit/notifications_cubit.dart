import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/app_notification.dart';
import '../services/notification_service.dart';

class NotificationsState {
  const NotificationsState({
    this.items = const <AppNotification>[],
    this.loading = true,
    this.error,
  });

  final List<AppNotification> items;
  final bool loading;
  final String? error;
}

class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit() : super(const NotificationsState()) {
    _sub = NotificationService.instance.stream().listen(
      (items) {
        if (isClosed) return;
        emit(
          NotificationsState(
            items: items,
            loading: false,
          ),
        );
      },
      onError: (Object error) {
        if (isClosed) return;
        emit(NotificationsState(error: '$error', loading: false));
      },
    );
  }

  final NotificationService _service = NotificationService.instance;
  StreamSubscription<List<AppNotification>>? _sub;

  Future<void> markRead(String id) => _service.markRead(id);

  Future<void> markAllRead() => _service.markAllRead();

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
