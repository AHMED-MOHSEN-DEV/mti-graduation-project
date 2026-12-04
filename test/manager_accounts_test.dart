import 'package:course_registration/core/errors/rejection_messages.dart';
import 'package:course_registration/core/files/csv.dart';
import 'package:course_registration/core/files/file_gateway.dart';
import 'package:course_registration/core/files/xlsx.dart';
import 'package:course_registration/features/auth/data/user_role.dart';
import 'package:course_registration/features/manager/data/import_file.dart';
import 'package:course_registration/features/manager/data/manager_models.dart';
import 'package:course_registration/features/manager/presentation/accounts_screen.dart';
import 'package:course_registration/features/manager/presentation/widgets/advisees_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'support/manager_harness.dart';

void main() {
  group('csv', () {
    test('parses quotes, commas and line breaks inside cells', () {
      final rows = parseCsv('a,b\r\n"x, y","say ""hi"""\r\n"line1\nline2",z\r\n');
      expect(rows, [
        ['a', 'b'],
        ['x, y', 'say "hi"'],
        ['line1\nline2', 'z'],
      ]);
    });

    test('detects ; and tab delimiters and strips the BOM', () {
      expect(parseCsv('\u{FEFF}code;name\n1;أحمد\n'), [
        ['code', 'name'],
        ['1', 'أحمد'],
      ]);
      expect(parseCsv('code\tname\n1\tx'), [
        ['code', 'name'],
        ['1', 'x'],
      ]);
    });

    test('ignores blank lines and handles a missing final newline', () {
      expect(parseCsv('a,b\n\n1,2'), [
        ['a', 'b'],
        ['1', '2'],
      ]);
    });

    test('round trip keeps values, formula-like cells are protected', () {
      final rows = [
        ['code', 'name'],
        ['1', 'a, b'],
        ['2', '=SUM(A1)'],
        ['3', '-5'],
      ];
      final text = toCsv(rows);
      expect(text, contains("'=SUM(A1)"));
      final maps = csvToMaps(parseCsv(text));
      expect(maps.map((m) => m['name']), ['a, b', '=SUM(A1)', '-5']);
    });
  });

  group('users import file', () {
    test('accepts Arabic and English headers and role names', () {
      final parsed = parseUsersCsv(
          'الكود,الاسم,البرنامج,الدور\n20270001,أحمد,COMM,\n90005,د. منى,,مرشد\n,,,\n');
      expect(parsed.ok, isTrue);
      expect(parsed.rows, hasLength(2));
      expect(parsed.rows.first, {
        'code': '20270001',
        'name': 'أحمد',
        'program': 'COMM',
        'role': '',
      });
      expect(parsed.rows.last['role'], 'advisor');
    });

    test('rejects a file without code or name columns', () {
      expect(parseUsersCsv('a,b\n1,2').error, contains('code'));
      expect(parseUsersCsv('').ok, isFalse);
      expect(parseUsersCsv('code,name\n').error, isNotNull);
    });

    test('the template parses back into its own example rows', () {
      final parsed = parseUsersCsv(usersTemplateCsv());
      expect(parsed.ok, isTrue);
      expect(parsed.rows.first['program'], 'COMM');
    });
  });

  test('system manager role matches the database enum', () {
    expect(UserRole.tryParse('system_manager'), UserRole.systemManager);
    expect(UserRole.systemManager.homePath, UserRole.admin.homePath);
    expect(UserRole.systemManager.landingPath, '/admin/manage/accounts');
    expect(UserRole.admin.landingPath, '/admin/overview');
  });

  test('every code returned by the account functions has a message', () {
    for (final code in [
      'invalid_code', 'invalid_name', 'invalid_role', 'weak_password',
      'program_required', 'program_not_found', 'advisor_not_found',
      'code_exists', 'user_not_found', 'invalid_status', 'not_a_student',
      'has_records', 'empty', 'too_many', 'not_allowed',
    ]) {
      expect(rejectionMessages[code], isNotNull, reason: code);
    }
  });

  for (final (name, size) in [('mobile', mobile), ('desktop', desktop)]) {
    testWidgets('$name: manager lands on accounts and sees the manager tabs',
        (tester) async {
      await pumpManagerApp(tester, size: size);

      expect(find.byType(AccountsScreen), findsOneWidget);
      expect(find.text('الحسابات'), findsWidgets);
      // مسئول النظام: الحسابات والبيانات واللوائح والمواد بس، من غير العمليات اليومية والدرجات
      for (final tab in ['اللوائح', 'المواد', 'البيانات']) {
        expect(find.text(tab), findsWidgets, reason: tab);
      }
      for (final tab in ['الدرجات', 'الاعتماد', 'الشعب', 'المزيد']) {
        expect(find.text(tab), findsNothing, reason: tab);
      }
      // الطلاب أول فلتر
      expect(find.text('20260001'), findsOneWidget);
      expect(find.text('90001'), findsNothing);

      await tester.tap(find.textContaining('الموظفين'));
      await tester.pumpAndSettle();
      expect(find.text('90001'), findsOneWidget);
      expect(find.text('20260001'), findsNothing);
    });
  }

  testWidgets('admin does not get the accounts tab, even by url',
      (tester) async {
    await pumpManagerApp(tester, size: desktop, role: UserRole.admin);

    expect(find.byType(AccountsScreen), findsNothing);
    expect(find.text('المواد'), findsWidgets);
    expect(find.text('الحسابات'), findsNothing);

    GoRouter.of(tester.element(find.byType(Scaffold).first))
        .go('/admin/manage/accounts');
    await tester.pumpAndSettle();
    expect(find.byType(AccountsScreen), findsNothing);
  });

  testWidgets('system manager cannot open approvals or grades, even by url',
      (tester) async {
    await pumpManagerApp(tester, size: desktop);
    for (final path in ['/admin/requests', '/admin/students', '/admin/overview', '/admin/sections']) {
      GoRouter.of(tester.element(find.byType(Scaffold).first)).go(path);
      await tester.pumpAndSettle();
      expect(find.byType(AccountsScreen), findsOneWidget, reason: path);
    }
  });

  testWidgets('search filters the accounts list', (tester) async {
    await pumpManagerApp(tester, size: desktop);

    await tester.enterText(find.byType(TextField).first, '0002');
    await tester.pumpAndSettle();
    expect(find.text('20260002'), findsOneWidget);
    expect(find.text('20260001'), findsNothing);
  });

  testWidgets('advising load: set a doctor limit and distribute students',
      (tester) async {
    final env = await pumpManagerApp(tester, size: desktop);

    await tester.tap(find.byKey(const Key('advising-load')));
    await tester.pumpAndSettle();
    expect(find.text('1 من 2'), findsOneWidget);

    await tester.tap(find.byKey(const Key('edit-capacity-90001')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('advisor-capacity')), '30');
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();
    expect(env.repo.calls, ['capacity(adv-1, 30)']);
    expect(find.text('1 من 30'), findsOneWidget);

    await tester.tap(find.byKey(const Key('distribute-advisees')));
    await tester.pumpAndSettle();
    expect(find.text('هيتعين 1 طالب، وهيفضل 0 من غير مرشد'), findsOneWidget);
    await tester.tap(find.text('تطبيق التوزيع'));
    await tester.pumpAndSettle();
    expect(env.repo.calls.skip(1), ['distribute(true)', 'distribute(false)']);
    expect(find.text('اتعين 1 طالب لمرشدين'), findsOneWidget);
    expect(find.text('2 من 30'), findsOneWidget);
  });

  test('pasted codes: lines, commas and spaces, without repeats', () {
    expect(parsePastedCodes('20260001\r\n20260002, 103052 ;20260001\t\n'), [
      '20260001',
      '20260002',
      '103052',
    ]);
  });

  testWidgets('a doctor gets a chosen list of students, and can lose one',
      (tester) async {
    final env = await pumpManagerApp(tester, size: desktop);
    await tester.tap(find.byKey(const Key('advising-load')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('advisor-load-90001')));
    await tester.pumpAndSettle();
    expect(find.text('طلاب مرشد تجريبي في الإشراف'), findsOneWidget);
    expect(find.text('مفيش طلاب مع الدكتور ده لسه'), findsOneWidget);

    // كود مش موجود: ولا حاجة بتتغير وبيقول أنهي كود
    await tester.tap(find.byKey(const Key('add-advisees')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('paste-codes')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('pasted-codes')), '20260002\nzz9');
    await tester.tap(find.byKey(const Key('select-pasted')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-pick')));
    await tester.pumpAndSettle();
    expect(find.text('أكواد مش موجودة: zz9'), findsOneWidget);
    expect(env.repo.calls, ['assign(adv-1, 20260002+zz9, true)']);

    // اختيار من القائمة
    await tester.tap(find.byKey(const Key('add-advisees')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pick-20260001')));
    await tester.tap(find.byKey(const Key('pick-20260002')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إضافة (2)'));
    await tester.pumpAndSettle();
    // حده 2 ومعاه 1: اتنين كمان يعدّوا الحد
    expect(find.text('عدد طلابه هيبقى 3 وحده 2. زوّد الحد أو قلّل الطلاب.'), findsOneWidget);

    await tester.tap(find.byKey(const Key('add-advisees')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pick-20260001')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-pick')));
    await tester.pumpAndSettle();
    expect(find.textContaining('هيتعين 1 طالب جديد'), findsOneWidget);
    await tester.tap(find.text('تعيين'));
    await tester.pumpAndSettle();
    expect(find.text('اتعين 1 طالب للدكتور'), findsOneWidget);
    expect(
      find.descendant(of: find.byKey(const Key('advisees-list')), matching: find.text('طالب تجريبي 1')),
      findsOneWidget,
    );
    expect(find.text('2 من 2'), findsWidgets);

    await tester.tap(find.byKey(const Key('remove-advisee-20260001')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('شيل'));
    await tester.pumpAndSettle();
    expect(env.repo.calls.last, 'assign(null, 20260001, false)');
    expect(find.text('20260001 بقى من غير مرشد'), findsOneWidget);
    expect(find.text('مفيش طلاب مع الدكتور ده لسه'), findsOneWidget);
  });

  testWidgets('adding a student creates the account and shows the password once',
      (tester) async {
    final env = await pumpManagerApp(tester, size: desktop);

    await tester.tap(find.text('إضافة حساب'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('user-code')), ' 20270001 ');
    await tester.enterText(find.byKey(const Key('user-name')), 'أحمد محمد');
    await tester.tap(inDialog(find.text('إضافة')));
    await tester.pumpAndSettle();

    // البرنامج الوحيد اتختار تلقائيًا
    expect(env.repo.calls, ['create(20270001, أحمد محمد, student, 1, null, , )']);
    expect(find.text('تم إنشاء الحساب'), findsOneWidget);
    expect(find.text('Zx9mK2pQ7w'), findsOneWidget);
    expect(find.text('20270001'), findsWidgets);

    await tester.tap(find.text('تم'));
    await tester.pumpAndSettle();
    expect(find.text('Zx9mK2pQ7w'), findsNothing);
    // الطالب الجديد ظهر في القائمة
    expect(find.text('أحمد محمد'), findsOneWidget);
  });

  testWidgets('adding requires a code and a name', (tester) async {
    final env = await pumpManagerApp(tester, size: mobile);

    await tester.tap(find.text('إضافة حساب'));
    await tester.pumpAndSettle();
    await tester.tap(inDialog(find.text('إضافة')));
    await tester.pumpAndSettle();

    expect(find.text('الكود مطلوب'), findsOneWidget);
    expect(find.text('الاسم مطلوب'), findsOneWidget);
    expect(env.repo.calls, isEmpty);
  });

  testWidgets('a rejection from the database is shown inside the form',
      (tester) async {
    await pumpManagerApp(tester, size: desktop, result: 'code_exists');

    await tester.tap(find.text('إضافة حساب'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('user-code')), '20260001');
    await tester.enterText(find.byKey(const Key('user-name')), 'مكرر');
    await tester.tap(inDialog(find.text('إضافة')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('user-form-error')), findsOneWidget);
    expect(find.text('هذا الكود مستخدم بالفعل'), findsOneWidget);
    // الفورم فضل مفتوح عشان يصلّح
    expect(find.byType(AlertDialog), findsOneWidget);
  });

  testWidgets('editing sends only what changed', (tester) async {
    final env = await pumpManagerApp(tester, size: desktop);

    await tester.tap(find.text('طالب تجريبي 2'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('user-name')), 'اسم معدّل');
    await tester.tap(inDialog(find.text('حفظ')));
    await tester.pumpAndSettle();

    expect(env.repo.calls, ['update(stu-2, اسم معدّل, , null, null, false, null)']);
    expect(find.textContaining('تم حفظ بيانات'), findsOneWidget);
  });

  testWidgets('a student with records cannot change program', (tester) async {
    await pumpManagerApp(tester, size: desktop);

    await tester.tap(find.text('طالب تجريبي 1'));
    await tester.pumpAndSettle();
    expect(find.textContaining('لا يمكن تغييره'), findsOneWidget);
  });

  testWidgets('reset password asks first, then shows the new password',
      (tester) async {
    final env = await pumpManagerApp(tester, size: desktop);

    await tester.tap(find.text('طالب تجريبي 2'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إعادة تعيين كلمة السر'));
    await tester.pumpAndSettle();
    expect(env.repo.calls, isEmpty);

    await tester.tap(find.text('إعادة تعيين'));
    await tester.pumpAndSettle();
    expect(env.repo.calls, ['reset(stu-2)']);
    expect(find.text('Rs3tPw0rd9'), findsOneWidget);
  });

  testWidgets('deleting an account warns, shows what goes, and needs the code',
      (tester) async {
    final env = await pumpManagerApp(tester, size: desktop);

    await tester.tap(find.text('طالب تجريبي 2'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('delete-user')));
    await tester.pumpAndSettle();

    final dialog = find.byKey(const Key('delete-user-dialog'));
    expect(dialog, findsOneWidget);
    expect(find.textContaining('5 درجة'), findsOneWidget);
    expect(find.textContaining('أماكنها هترجع'), findsOneWidget);
    final confirm = find.byKey(const Key('delete-user-confirm'));
    expect(tester.widget<ButtonStyleButton>(confirm).onPressed, isNull);

    await tester.enterText(find.byKey(const Key('delete-confirm-code')), '20260001');
    await tester.pump();
    expect(tester.widget<ButtonStyleButton>(confirm).onPressed, isNull);

    await tester.enterText(find.byKey(const Key('delete-confirm-code')), '20260002');
    await tester.pump();
    await tester.tap(confirm);
    await tester.pumpAndSettle();

    expect(env.repo.calls, ['delete(stu-2, 20260002)']);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('اتمسح حساب طالب تجريبي 2'), findsOneWidget);
    expect(find.text('طالب تجريبي 2'), findsNothing);
  });

  for (final (name, size) in [('mobile', mobile), ('desktop', desktop)]) {
    testWidgets('$name: a staff account is deleted from the list menu', (tester) async {
      final env = await pumpManagerApp(tester, size: size);

      await tester.tap(find.textContaining('الموظفين ('));
      await tester.pumpAndSettle();
      final menu = find.byKey(const Key('user-menu-90001'));
      await tester.scrollUntilVisible(menu, 200,
          scrollable: find
              .descendant(of: find.byKey(const Key('accounts-list')), matching: find.byType(Scrollable))
              .first);
      await tester.pumpAndSettle();
      await tester.tap(menu);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('menu-delete-user')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('delete-user-dialog')), findsOneWidget);
      await tester.enterText(find.byKey(const Key('delete-confirm-code')), '90001');
      await tester.pump();
      await tester.tap(find.byKey(const Key('delete-user-confirm')));
      await tester.pumpAndSettle();

      expect(env.repo.calls, ['delete(adv-1, 90001)']);
      expect(find.text('اتمسح حساب مرشد تجريبي'), findsOneWidget);
      expect(menu, findsNothing);
    });
  }

  testWidgets('an account that cannot be deleted says why', (tester) async {
    final env = await pumpManagerApp(tester, size: desktop);
    env.repo.impactResult = 'cannot_delete_self';

    await tester.tap(find.text('طالب تجريبي 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('delete-user')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('delete-blocked')), findsOneWidget);
    expect(find.byKey(const Key('delete-confirm-code')), findsNothing);
    expect(
      tester.widget<ButtonStyleButton>(find.byKey(const Key('delete-user-confirm'))).onPressed,
      isNull,
    );
  });

  testWidgets('the saved password is shown after a warning', (tester) async {
    final env = await pumpManagerApp(tester, size: desktop);

    await tester.tap(find.text('طالب تجريبي 2'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('reveal-password')));
    await tester.pumpAndSettle();
    expect(find.textContaining('العرض بيتسجل باسمك'), findsOneWidget);
    expect(env.repo.calls, isEmpty);

    await tester.tap(find.widgetWithText(FilledButton, 'عرض كلمة السر'));
    await tester.pumpAndSettle();
    expect(env.repo.calls, ['reveal(stu-2)']);
    expect(find.text('S4vedPw01'), findsOneWidget);
    await tester.tap(find.text('تم'));
    await tester.pumpAndSettle();

    // حساب قديم من غير نسخة
    env.repo.savedPassword = null;
    await tester.tap(find.byKey(const Key('reveal-password')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'عرض كلمة السر'));
    await tester.pumpAndSettle();
    expect(find.textContaining('مفيش نسخة محفوظة'), findsOneWidget);
  });

  testWidgets('import: check, then import, then save the credentials',
      (tester) async {
    final env = await pumpManagerApp(
      tester,
      size: desktop,
      picked: const PickedTextFile(
        name: 'students.csv',
        content: 'code,name,program\n20270001,أحمد,COMM\n20270002,منى,COMM\n',
      ),
    );

    await tester.tap(find.text('استيراد من ملف'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('اختيار ملف'));
    await tester.pumpAndSettle();
    expect(find.text('students.csv'), findsOneWidget);
    expect(find.text('2 حساب'), findsOneWidget);

    await tester.tap(find.text('فحص الملف'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('import-valid')), findsOneWidget);
    expect(env.repo.calls, ['import(2, dryRun: true)']);

    await tester.tap(find.text('استيراد 2 حساب'));
    await tester.pumpAndSettle();
    expect(env.repo.calls.last, 'import(2, dryRun: false)');
    expect(find.byKey(const Key('import-applied')), findsOneWidget);
    expect(find.text('Pw0abcdefgh'), findsOneWidget);

    await tester.tap(find.text('حفظ بيانات الدخول'));
    await tester.pumpAndSettle();
    final saved = env.files.saved['credentials.csv']!;
    expect(saved, contains('20270001,أحمد,Pw0abcdefgh'));
    expect(saved, contains('20270002,منى,Pw1abcdefgh'));
  });

  testWidgets('import: rows with problems are listed and nothing is imported',
      (tester) async {
    final env = await pumpManagerApp(
      tester,
      size: mobile,
      picked: const PickedTextFile(
          name: 'bad.csv', content: 'code,name\n20260001,مكرر\n'),
      report: const ImportReport(
        result: 'ok',
        applied: false,
        dryRun: true,
        total: 1,
        failed: 1,
        rows: [
          ImportRowResult(
              row: 1, code: '20260001', name: 'مكرر', result: 'code_exists'),
        ],
      ),
    );

    await tester.tap(find.text('استيراد من ملف'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('اختيار ملف'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('فحص الملف'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('import-invalid')), findsOneWidget);
    expect(find.text('هذا الكود مستخدم بالفعل'), findsOneWidget);
    // مفيش زرار استيراد طالما فيه مشاكل
    expect(find.textContaining('استيراد 1'), findsNothing);
    expect(env.repo.calls, ['import(1, dryRun: true)']);
  });

  testWidgets('import: a file without the required columns is rejected',
      (tester) async {
    await pumpManagerApp(
      tester,
      size: desktop,
      picked: const PickedTextFile(name: 'x.csv', content: 'a,b\n1,2\n'),
    );

    await tester.tap(find.text('استيراد من ملف'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('اختيار ملف'));
    await tester.pumpAndSettle();

    expect(tester.widget<Text>(find.byKey(const Key('import-file-error'))).data,
        contains('code و name'));
    expect(find.text('فحص الملف'), findsNothing);
  });

  testWidgets('import: the template can be saved', (tester) async {
    final env = await pumpManagerApp(tester, size: desktop);

    await tester.tap(find.text('استيراد من ملف'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('import-template')));
    await tester.pumpAndSettle();

    final sheets = readXlsx(env.files.savedBytes['users-template.xlsx']!);
    expect(sheets.single.rows.first.take(3), ['code', 'name', 'program']);
    expect(parseTableWithSpec(usersSpec, sheets.single.rows).rows, hasLength(2));
  });
}
