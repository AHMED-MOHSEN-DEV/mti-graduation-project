import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supabase/supabase_provider.dart';
import '../../auth/providers/auth_providers.dart';
import '../data/notification_models.dart';
import '../data/notifications_repository.dart';

final notificationsRepositoryProvider = Provider<NotificationsRepository>(
  (ref) => NotificationsRepository(ref.watch(supabaseClientProvider)),
);

/// كل كام ثانية بنجيب الإشعارات تاني كاحتياطي لو الاتصال اللحظي اتقطع.
const notificationsPollInterval = Duration(seconds: 60);

/// إشعارات المستخدم، الأحدث أولًا. بتتحدث لحظيًا مع Realtime، وكل دقيقة كاحتياطي.
final notificationsProvider = StreamProvider<List<AppNotification>>((ref) async* {
  ref.watch(sessionProvider.select((s) => s?.user.id));
  final repo = ref.watch(notificationsRepositoryProvider);

  final refresh = StreamController<void>();
  StreamSubscription<void>? live;
  try {
    live = repo.changes().listen((_) => refresh.add(null), onError: (_) {});
  } catch (_) {
    // من غير اتصال لحظي بنكتفي بالتحديث الدوري
  }
  final timer = Timer.periodic(notificationsPollInterval, (_) => refresh.add(null));
  ref.onDispose(() {
    timer.cancel();
    live?.cancel();
    refresh.close();
  });

  yield await repo.fetch();
  await for (final _ in refresh.stream) {
    try {
      yield await repo.fetch();
    } catch (_) {
      // بنفضل على آخر قايمة وصلت
    }
  }
});

/// عدد الإشعارات اللي لسه متقراتش.
final unreadNotificationsProvider = Provider<int>((ref) {
  final list = ref.watch(notificationsProvider).value ?? const <AppNotification>[];
  return list.where((n) => !n.isRead).length;
});

class NotificationActions {
  NotificationActions(this._ref);

  final Ref _ref;

  NotificationsRepository get _repo => _ref.read(notificationsRepositoryProvider);

  Future<void> markRead(int id) async {
    await _repo.markRead(id);
    _ref.invalidate(notificationsProvider);
  }

  Future<void> markAllRead() async {
    await _repo.markAllRead();
    _ref.invalidate(notificationsProvider);
  }
}

final notificationActionsProvider =
    Provider<NotificationActions>((ref) => NotificationActions(ref));
