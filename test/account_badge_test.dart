import 'package:course_registration/features/auth/data/user_role.dart';
import 'package:course_registration/features/auth/presentation/widgets/account_badge.dart';
import 'package:course_registration/features/auth/providers/auth_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/coordination_harness.dart' hide mobile, desktop;
import 'support/manager_harness.dart' show pumpManagerApp;

const mobile = Size(400, 800);
const desktop = Size(1400, 900);

Future<void> pumpBadge(WidgetTester tester, UserRole? role, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(ProviderScope(
    overrides: [
      userRoleProvider.overrideWith((ref) => role),
      currentUserNameProvider.overrideWith((ref) => 'أحمد محسن'),
    ],
    child: MaterialApp(
      home: Scaffold(appBar: AppBar(actions: const [AccountBadge()])),
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  test('every role has its own icon and colour', () {
    expect(UserRole.values.map((r) => r.color).toSet(), hasLength(UserRole.values.length));
    expect(UserRole.values.map((r) => r.icon).toSet(), hasLength(UserRole.values.length));
  });

  for (final role in UserRole.values) {
    testWidgets('${role.name}: the badge names the role, and the name on wide screens',
        (tester) async {
      await pumpBadge(tester, role, desktop);
      expect(find.byKey(const Key('account-role')), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(const Key('account-role'))).data, role.labelAr);
      expect(find.text('أحمد محسن'), findsOneWidget);

      await pumpBadge(tester, role, mobile);
      expect(tester.widget<Text>(find.byKey(const Key('account-role'))).data, role.labelAr);
      // على الموبايل الاسم بيظهر في الـ tooltip بس
      expect(find.text('أحمد محسن'), findsNothing);
      expect(find.byTooltip('${role.labelAr} · أحمد محسن'), findsOneWidget);
    });
  }

  testWidgets('nothing is shown before the role is known', (tester) async {
    await pumpBadge(tester, null, desktop);
    expect(find.byKey(const Key('account-badge')), findsNothing);
  });

  testWidgets('the coordinator app shows the coordinator badge', (tester) async {
    await pumpStaffApp(tester, size: desktop);
    expect(tester.widget<Text>(find.byKey(const Key('account-role'))).data, 'منسق البرنامج');
  });

  testWidgets('the system manager app shows the system manager badge', (tester) async {
    await pumpManagerApp(tester, size: mobile);
    expect(tester.widget<Text>(find.byKey(const Key('account-role'))).data, 'مسئول النظام');
  });
}
