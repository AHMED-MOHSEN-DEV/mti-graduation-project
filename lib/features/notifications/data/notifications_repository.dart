import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'notification_models.dart';

/// إشعارات المستخدم الحالي. القراءة والتعليم كمقروء من الجدول مباشرة (الـ RLS بيحصرهم في صاحبهم،
/// والصلاحية على عمود `read_at` بس)، والتحديث اللحظي من Supabase Realtime.
class NotificationsRepository {
  NotificationsRepository(this._client);

  final SupabaseClient _client;

  Future<List<AppNotification>> fetch({int limit = 50}) async {
    final rows = await _client
        .from('notifications')
        .select()
        .order('created_at', ascending: false)
        .limit(limit);
    return [for (final row in rows) AppNotification.fromJson(row)];
  }

  Future<void> markRead(int id) => _client
      .from('notifications')
      .update({'read_at': DateTime.now().toUtc().toIso8601String()})
      .eq('id', id)
      .isFilter('read_at', null);

  Future<void> markAllRead() => _client
      .from('notifications')
      .update({'read_at': DateTime.now().toUtc().toIso8601String()})
      .isFilter('read_at', null);

  /// بيطلع حدث كل ما إشعار اتضاف أو اتعدّل للمستخدم الحالي.
  Stream<void> changes() {
    final userId = _client.auth.currentUser?.id;
    late final StreamController<void> controller;
    RealtimeChannel? channel;

    controller = StreamController<void>(
      onListen: () {
        if (userId == null) return;
        channel = _client
            .channel('notifications-$userId')
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'notifications',
              filter: PostgresChangeFilter(
                type: PostgresChangeFilterType.eq,
                column: 'user_id',
                value: userId,
              ),
              callback: (_) => controller.add(null),
            )
            .subscribe();
      },
      onCancel: () async {
        final c = channel;
        if (c != null) await _client.removeChannel(c);
      },
    );
    return controller.stream;
  }
}
