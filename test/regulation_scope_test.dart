import 'package:course_registration/features/auth/data/account_scope.dart';
import 'package:course_registration/features/auth/data/user_role.dart';
import 'package:course_registration/features/auth/presentation/widgets/account_badge.dart';
import 'package:course_registration/features/auth/providers/auth_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'student_screens_test.dart' show pumpStudentApp;
import 'support/coordination_harness.dart' show pumpStaffApp;
import 'support/manager_harness.dart' show inDialog, pumpManagerApp, userJson;

const _mobile = Size(400, 800);
const _desktop = Size(1400, 900);

const _comm22 = ScopeProgram(
  id: 2,
  code: 'COMM22',
  name: 'هندسة الاتصالات - لائحة 2022',
  regulationCode: 'R2022',
  regulationName: 'لائحة الساعات المعتمدة 2022',
  published: true,
);

AccountScope _scope({bool published = true, bool all = false}) => AccountScope(
      all: all,
      programs: [
        ScopeProgram(
          id: _comm22.id,
          code: _comm22.code,
          name: _comm22.name,
          regulationCode: _comm22.regulationCode,
          regulationName: _comm22.regulationName,
          published: published,
        ),
      ],
    );

Future<void> _openStaffTab(WidgetTester tester) async {
  await tester.tap(find.textContaining('الموظفين'));
  await tester.pumpAndSettle();
}

Future<void> _pickRole(WidgetTester tester, String label) async {
  await tester.tap(find.byKey(const Key('user-role')));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

void main() {
  test('the scope parses and summarises', () {
    final scope = AccountScope.fromJson({
      'all': false,
      'role': 'coordinator',
      'programs': [
        {
          'id': 1,
          'code': 'COMM',
          'name': 'هندسة الاتصالات',
          'regulation_code': 'R2007',
          'regulation_name': 'لائحة 2007',
          'published': true,
        },
        {
          'id': 2,
          'code': 'COMM22',
          'name': 'اتصالات 2022',
          'regulation_code': 'R2022',
          'regulation_name': 'لائحة 2022',
          'published': false,
        },
      ],
    });
    expect(scope.summary, 'COMM (R2007) + COMM22 (R2022)');
    expect(scope.programs.last.published, isFalse);
    expect(const AccountScope(all: true, programs: []).summary, 'كل البرامج واللوائح');
    expect(const AccountScope(all: false, programs: []).summary, 'لا توجد برامج');
  });

  group('student home', () {
    testWidgets('shows the program and regulation, no warning when published',
        (tester) async {
      await pumpStudentApp(tester,
          size: _desktop,
          extraOverrides: [accountScopeProvider.overrideWith((ref) => _scope())]);
      expect(find.byKey(const Key('student-program')), findsOneWidget);
      expect(find.textContaining('لائحة الساعات المعتمدة 2022'), findsOneWidget);
      expect(find.byKey(const Key('regulation-notice')), findsNothing);
    });

    testWidgets('tells the student the regulation is not published yet',
        (tester) async {
      await pumpStudentApp(tester,
          size: _mobile,
          extraOverrides: [
            accountScopeProvider.overrideWith((ref) => _scope(published: false)),
          ]);
      expect(find.byKey(const Key('regulation-notice')), findsOneWidget);
      expect(find.textContaining('لم تُنشر بعد'), findsOneWidget);
    });

    testWidgets('keeps working when the scope can not be loaded', (tester) async {
      await pumpStudentApp(tester, size: _mobile, extraOverrides: [
        accountScopeProvider.overrideWith((ref) => throw Exception('offline')),
      ]);
      expect(find.byKey(const Key('student-program')), findsNothing);
      expect(find.text('سجّل موادك'), findsOneWidget);
    });
  });

  group('staff scope', () {
    testWidgets('the coordinator overview names the programs it covers',
        (tester) async {
      await pumpStaffApp(tester, size: _desktop, overrides: [
        accountScopeProvider.overrideWith((ref) => _scope()),
      ]);
      expect(find.byKey(const Key('scope-banner')), findsOneWidget);
      expect(find.text('نطاق العمل: COMM22 (R2022)'), findsOneWidget);
    });

    testWidgets('the admin sees that the scope is everything', (tester) async {
      await pumpStaffApp(tester,
          size: _desktop,
          role: UserRole.admin,
          overrides: [
            accountScopeProvider
                .overrideWith((ref) => const AccountScope(all: true, programs: [])),
          ]);
      expect(find.text('نطاق العمل: كل البرامج واللوائح'), findsOneWidget);
    });

    testWidgets('the badge tooltip adds the program for a restricted account',
        (tester) async {
      tester.view.physicalSize = _desktop;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      Future<void> pump(AccountScope scope) async {
        await tester.pumpWidget(ProviderScope(
          key: UniqueKey(),
          overrides: [
            userRoleProvider.overrideWith((ref) => UserRole.coordinator),
            currentUserNameProvider.overrideWith((ref) => 'أحمد محسن'),
            accountScopeProvider.overrideWith((ref) => scope),
          ],
          child: MaterialApp(
            home: Scaffold(appBar: AppBar(actions: const [AccountBadge()])),
          ),
        ));
        await tester.pumpAndSettle();
      }

      await pump(_scope());
      expect(find.byTooltip('منسق البرنامج · أحمد محسن · COMM22 (R2022)'),
          findsOneWidget);
      // الأدمن ومسئول النظام: النطاق هو الكل فمش بيتكرر في الـ tooltip
      await pump(const AccountScope(all: true, programs: []));
      expect(find.byTooltip('منسق البرنامج · أحمد محسن'), findsOneWidget);
    });
  });

  group('accounts', () {
    final coordinator = userJson(
        id: 'crd-1', code: '90002', name: 'منسق تجريبي', role: 'coordinator');
    final scoped = userJson(
        id: 'crd-2', code: '90012', name: 'منسق مقيد', role: 'coordinator',
        staffPrograms: const [1]);

    testWidgets('a student row shows the program with its regulation',
        (tester) async {
      await pumpManagerApp(tester,
          size: _desktop,
          extraUsers: [
            userJson(id: 'stu-9', code: '20290009', name: 'طالب لائحة 2022',
                regulationCode: 'R2022'),
          ]);
      expect(find.textContaining('COMM (R2022)'), findsOneWidget);
    });

    testWidgets('a coordinator row says which programs, or all of them',
        (tester) async {
      await pumpManagerApp(tester, size: _desktop, extraUsers: [coordinator, scoped]);
      await _openStaffTab(tester);
      expect(find.textContaining('كل البرامج'), findsOneWidget);
      expect(find.textContaining('منسق البرنامج · COMM'), findsOneWidget);
    });

    testWidgets('creating a coordinator assigns the chosen programs', (tester) async {
      final env = await pumpManagerApp(tester, size: _desktop);

      await tester.tap(find.text('إضافة حساب'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('user-code')), '90010');
      await tester.enterText(find.byKey(const Key('user-name')), 'منسق جديد');
      await _pickRole(tester, 'منسق البرنامج');
      expect(find.text('البرامج التي ينسقها'), findsOneWidget);
      await tester.tap(find.byKey(const Key('coord-program-1')));
      await tester.pumpAndSettle();
      await tester.tap(inDialog(find.text('إضافة')));
      await tester.pumpAndSettle();

      expect(env.repo.calls, [
        'create(90010, منسق جديد, coordinator, null, null, , )',
        'staff_programs(new-1, 1)',
      ]);
    });

    testWidgets('a coordinator without a chosen program sees all programs',
        (tester) async {
      final env = await pumpManagerApp(tester, size: _desktop);

      await tester.tap(find.text('إضافة حساب'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('user-code')), '90011');
      await tester.enterText(find.byKey(const Key('user-name')), 'منسق عام');
      await _pickRole(tester, 'منسق البرنامج');
      await tester.tap(inDialog(find.text('إضافة')));
      await tester.pumpAndSettle();

      expect(env.repo.calls.where((c) => c.startsWith('staff_programs')), isEmpty);
    });

    testWidgets('only a coordinator gets the programs picker', (tester) async {
      await pumpManagerApp(tester, size: _mobile);
      await tester.tap(find.text('إضافة حساب'));
      await tester.pumpAndSettle();
      expect(find.text('البرامج التي ينسقها'), findsNothing);
      await _pickRole(tester, 'المرشد الأكاديمي');
      expect(find.text('البرامج التي ينسقها'), findsNothing);
    });

    testWidgets('editing a coordinator saves only a changed program set',
        (tester) async {
      final env = await pumpManagerApp(tester, size: _desktop, extraUsers: [scoped]);
      await _openStaffTab(tester);

      await tester.tap(find.text('منسق مقيد'));
      await tester.pumpAndSettle();
      expect(
          tester
              .widget<FilterChip>(find.byKey(const Key('coord-program-1')))
              .selected,
          isTrue);
      // من غير تغيير: مفيش استدعاء للبرامج
      await tester.tap(inDialog(find.text('حفظ')));
      await tester.pumpAndSettle();
      expect(env.repo.calls.where((c) => c.startsWith('staff_programs')), isEmpty);

      await tester.tap(find.text('منسق مقيد'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('coord-program-1')));
      await tester.pumpAndSettle();
      await tester.tap(inDialog(find.text('حفظ')));
      await tester.pumpAndSettle();
      expect(env.repo.calls.last, 'staff_programs(crd-2, )');
    });

    testWidgets('a rejection while assigning programs stays in the form',
        (tester) async {
      await pumpManagerApp(tester,
          size: _desktop, extraUsers: [scoped], result: 'program_not_found');
      await _openStaffTab(tester);
      await tester.tap(find.text('منسق مقيد'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('coord-program-1')));
      await tester.pumpAndSettle();
      await tester.tap(inDialog(find.text('حفظ')));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
    });
  });
}
