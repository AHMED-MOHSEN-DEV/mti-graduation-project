import 'dart:async';

import 'package:course_registration/core/utils/formatters.dart';
import 'package:course_registration/features/notifications/data/notification_models.dart';
import 'package:course_registration/features/notifications/data/notifications_repository.dart';
import 'package:course_registration/features/notifications/providers/notifications_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'student_screens_test.dart' show pumpStudentApp;
import 'support/coordination_harness.dart' show pumpStaffApp;

const _mobile = Size(400, 800);
const _desktop = Size(1400, 900);

Map<String, dynamic> _row(int id, String title, {String? readAt, DateTime? at}) => {
      'id': id,
      'title': title,
      'body': 'نص $title',
      'created_at': (at ?? DateTime.now().subtract(const Duration(minutes: 5)))
          .toUtc()
          .toIso8601String(),
      'read_at': readAt,
    };

class FakeNotificationsRepository implements NotificationsRepository {
  FakeNotificationsRepository(List<Map<String, dynamic>> rows)
      : rows = [...rows];

  final List<Map<String, dynamic>> rows;
  final calls = <String>[];
  final _changes = StreamController<void>.broadcast();
  bool failFetch = false;

  /// إشعار جديد وصل من Realtime.
  void push(Map<String, dynamic> row) {
    rows.insert(0, row);
    _changes.add(null);
  }

  @override
  Future<List<AppNotification>> fetch({int limit = 50}) async {
    if (failFetch) throw Exception('offline');
    return [for (final r in rows) AppNotification.fromJson(r)];
  }

  @override
  Future<void> markRead(int id) async {
    calls.add('read($id)');
    for (final r in rows) {
      if (r['id'] == id) r['read_at'] = DateTime.now().toUtc().toIso8601String();
    }
  }

  @override
  Future<void> markAllRead() async {
    calls.add('read_all');
    for (final r in rows) {
      r['read_at'] ??= DateTime.now().toUtc().toIso8601String();
    }
  }

  @override
  Stream<void> changes() => _changes.stream;
}

Future<FakeNotificationsRepository> _pumpCoordinator(
  WidgetTester tester, {
  required Size size,
  List<Map<String, dynamic>>? rows,
}) async {
  final repo = FakeNotificationsRepository(rows ??
      [
        _row(1, 'تم اعتماد التسجيل'),
        _row(2, 'تم رفض الطلب'),
        _row(3, 'درجة جديدة', readAt: '2026-10-01T10:00:00Z'),
      ]);
  await pumpStaffApp(tester, size: size, overrides: [
    notificationsRepositoryProvider.overrideWithValue(repo),
  ]);
  return repo;
}

int _badgeCount(WidgetTester tester) {
  final badge = tester.widget<Badge>(find.byKey(const Key('notifications-badge')));
  if (!badge.isLabelVisible) return 0;
  return int.parse((badge.label! as Text).data!);
}

void main() {
  group('models', () {
    test('a row parses, and read_at decides if it is read', () {
      final unread = AppNotification.fromJson(_row(1, 'a'));
      final read = AppNotification.fromJson(_row(2, 'b', readAt: '2026-10-01T10:00:00Z'));
      expect(unread.isRead, isFalse);
      expect(read.isRead, isTrue);
      expect(unread.title, 'a');
    });

    test('relative time reads naturally in Arabic', () {
      final now = DateTime(2026, 10, 4, 12);
      String at(Duration ago) => relativeTimeLabel(now.subtract(ago), now: now);
      expect(at(const Duration(seconds: 20)), 'الآن');
      expect(at(const Duration(minutes: 1)), 'منذ دقيقة');
      expect(at(const Duration(minutes: 2)), 'منذ دقيقتين');
      expect(at(const Duration(minutes: 5)), 'منذ 5 دقائق');
      expect(at(const Duration(hours: 3)), 'منذ 3 ساعات');
      expect(at(const Duration(days: 1)), 'منذ يوم');
      expect(at(const Duration(days: 2)), 'منذ يومين');
      expect(at(const Duration(days: 8)), formatDate(now.subtract(const Duration(days: 8))));
    });
  });

  testWidgets('the bell shows how many notifications are unread', (tester) async {
    await _pumpCoordinator(tester, size: _desktop);
    expect(find.byKey(const Key('notifications-bell')), findsOneWidget);
    expect(_badgeCount(tester), 2);
  });

  testWidgets('no badge when everything is read', (tester) async {
    await _pumpCoordinator(tester,
        size: _desktop, rows: [_row(1, 'قديم', readAt: '2026-10-01T10:00:00Z')]);
    expect(_badgeCount(tester), 0);
  });

  testWidgets('opening the list shows each notification, unread ones marked',
      (tester) async {
    await _pumpCoordinator(tester, size: _desktop);
    await tester.tap(find.byKey(const Key('notifications-bell')));
    await tester.pumpAndSettle();

    expect(find.text('تم اعتماد التسجيل'), findsOneWidget);
    expect(find.text('نص تم اعتماد التسجيل'), findsOneWidget);
    expect(find.text('منذ 5 دقائق'), findsNWidgets(3));
    expect(find.byKey(const Key('unread-dot-1')), findsOneWidget);
    expect(find.byKey(const Key('unread-dot-3')), findsNothing);
  });

  testWidgets('tapping a notification marks it read', (tester) async {
    final repo = await _pumpCoordinator(tester, size: _desktop);
    await tester.tap(find.byKey(const Key('notifications-bell')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('notification-1')));
    await tester.pumpAndSettle();

    expect(repo.calls, ['read(1)']);
    expect(find.byKey(const Key('unread-dot-1')), findsNothing);
    expect(find.byKey(const Key('unread-dot-2')), findsOneWidget);

    // الإشعار المقروء مبيتعلّمش تاني
    await tester.tap(find.byKey(const Key('notification-3')));
    await tester.pumpAndSettle();
    expect(repo.calls, ['read(1)']);

    // وبعد الإغلاق الجرس بيعرض الباقي
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(_badgeCount(tester), 1);
  });

  testWidgets('mark all as read clears the badge and disables the button',
      (tester) async {
    final repo = await _pumpCoordinator(tester, size: _desktop);
    await tester.tap(find.byKey(const Key('notifications-bell')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('mark-all-read')));
    await tester.pumpAndSettle();

    expect(repo.calls, ['read_all']);
    expect(find.byKey(const Key('unread-dot-1')), findsNothing);
    expect(find.byKey(const Key('unread-dot-2')), findsNothing);
    expect(tester.widget<TextButton>(find.byKey(const Key('mark-all-read'))).onPressed,
        isNull);
  });

  testWidgets('a notification pushed by realtime shows up without a refresh',
      (tester) async {
    final repo = await _pumpCoordinator(tester, size: _desktop);
    expect(_badgeCount(tester), 2);

    repo.push(_row(4, 'تم اعتماد طلب جديد', at: DateTime.now()));
    await tester.pumpAndSettle();
    expect(_badgeCount(tester), 3);

    await tester.tap(find.byKey(const Key('notifications-bell')));
    await tester.pumpAndSettle();
    expect(find.text('تم اعتماد طلب جديد'), findsOneWidget);
    expect(find.text('الآن'), findsOneWidget);

    // وهو مفتوح: إشعار تاني يظهر فورًا
    repo.push(_row(5, 'إشعار وهو مفتوح', at: DateTime.now()));
    await tester.pumpAndSettle();
    expect(find.text('إشعار وهو مفتوح'), findsOneWidget);
  });

  testWidgets('an empty list shows the empty state', (tester) async {
    await _pumpCoordinator(tester, size: _desktop, rows: const []);
    await tester.tap(find.byKey(const Key('notifications-bell')));
    await tester.pumpAndSettle();
    expect(find.text('لا توجد إشعارات'), findsOneWidget);
  });

  testWidgets('a failed load shows the error state with a retry', (tester) async {
    final repo = FakeNotificationsRepository(const [])..failFetch = true;
    await pumpStaffApp(tester, size: _desktop, overrides: [
      notificationsRepositoryProvider.overrideWithValue(repo),
    ]);
    await tester.tap(find.byKey(const Key('notifications-bell')));
    await tester.pumpAndSettle();
    expect(find.text('إعادة المحاولة'), findsOneWidget);

    repo
      ..failFetch = false
      ..rows.add(_row(1, 'رجع الاتصال'));
    await tester.tap(find.text('إعادة المحاولة'));
    await tester.pumpAndSettle();
    expect(find.text('رجع الاتصال'), findsOneWidget);
  });

  testWidgets('on a phone the list opens as a bottom sheet', (tester) async {
    await _pumpCoordinator(tester, size: _mobile);
    await tester.tap(find.byKey(const Key('notifications-bell')));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text('تم رفض الطلب'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('students get the bell too', (tester) async {
    final repo = FakeNotificationsRepository([_row(1, 'تم اعتماد التسجيل')]);
    await pumpStudentApp(tester, size: _mobile, extraOverrides: [
      notificationsRepositoryProvider.overrideWithValue(repo),
    ]);
    expect(_badgeCount(tester), 1);
  });
}
