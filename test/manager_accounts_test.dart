import 'package:course_registration/app.dart';
import 'package:course_registration/core/errors/rejection_messages.dart';
import 'package:course_registration/core/files/csv.dart';
import 'package:course_registration/core/files/file_gateway.dart';
import 'package:course_registration/features/admin/providers/admin_providers.dart';
import 'package:course_registration/features/auth/data/user_role.dart';
import 'package:course_registration/features/auth/providers/auth_providers.dart';
import 'package:course_registration/features/manager/data/import_file.dart';
import 'package:course_registration/features/manager/data/manager_models.dart';
import 'package:course_registration/features/manager/data/manager_repository.dart';
import 'package:course_registration/features/manager/presentation/accounts_screen.dart';
import 'package:course_registration/features/manager/providers/manager_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'admin_prerequisites_test.dart' show FakeAdminRepository;

const mobile = Size(400, 800);
const desktop = Size(1400, 900);

Map<String, dynamic> userJson({
  required String id,
  required String code,
  required String name,
  String role = 'student',
  String? status = 'active',
  int? programId = 1,
  String? advisorId,
  String? advisorName,
  int records = 0,
}) =>
    {
      'id': id,
      'university_code': code,
      'full_name': name,
      'role': role,
      'phone': null,
      'status': role == 'student' ? status : null,
      'program_id': role == 'student' ? programId : null,
      'program_code': role == 'student' ? 'COMM' : null,
      'advisor_id': advisorId,
      'advisor_name': advisorName,
      'admission_semester': role == 'student' ? 1 : null,
      'record_count': records,
    };

class FakeManagerRepository implements ManagerRepository {
  FakeManagerRepository({this.result = 'ok', this.report});

  /// كود النتيجة اللي بترجعه عمليات الكتابة.
  String result;
  ImportReport? report;
  final calls = <String>[];

  final users = [
    userJson(id: 'adv-1', code: '90001', name: 'مرشد تجريبي', role: 'advisor'),
    userJson(id: 'stu-1', code: '20260001', name: 'طالب تجريبي 1', records: 5),
    userJson(id: 'stu-2', code: '20260002', name: 'طالب تجريبي 2'),
  ];

  @override
  Future<List<ManagedUser>> fetchUsers() async =>
      [for (final u in users) ManagedUser.fromJson(u)];

  @override
  Future<List<ProgramOption>> fetchPrograms() async => [
        ProgramOption.fromJson(const {
          'id': 1,
          'code': 'COMM',
          'name_ar': 'هندسة الاتصالات',
          'total_credits': 171,
        }),
      ];

  @override
  Future<AccountResult> createUser({
    required String code,
    required String name,
    required UserRole role,
    int? programId,
    String? advisorId,
    String? phone,
    String? password,
  }) async {
    calls.add('create($code, $name, ${role.dbValue}, $programId, $advisorId, $phone, $password)');
    if (result != 'ok') return AccountResult(result: result);
    users.add(userJson(id: 'new-1', code: code, name: name, role: role.dbValue));
    return const AccountResult(result: 'ok', id: 'new-1', password: 'Zx9mK2pQ7w');
  }

  @override
  Future<String> updateUser(
    String userId, {
    String? name,
    String? phone,
    int? programId,
    String? advisorId,
    bool clearAdvisor = false,
    String? status,
  }) async {
    calls.add('update($userId, $name, $phone, $programId, $advisorId, $clearAdvisor, $status)');
    return result;
  }

  @override
  Future<AccountResult> resetPassword(String userId, {String? password}) async {
    calls.add('reset($userId)');
    return result == 'ok'
        ? const AccountResult(result: 'ok', password: 'Rs3tPw0rd9')
        : AccountResult(result: result);
  }

  @override
  Future<ImportReport> importUsers(
    List<Map<String, String>> rows, {
    required bool dryRun,
  }) async {
    calls.add('import(${rows.length}, dryRun: $dryRun)');
    return report ??
        ImportReport(
          result: 'ok',
          applied: !dryRun,
          dryRun: dryRun,
          total: rows.length,
          failed: 0,
          rows: [
            for (final (i, r) in rows.indexed)
              ImportRowResult(
                row: i + 1,
                code: r['code']!,
                name: r['name']!,
                result: 'ok',
                password: dryRun ? null : 'Pw${i}abcdefgh',
              ),
          ],
        );
  }
}

class FakeFileGateway implements FileGateway {
  FakeFileGateway({this.picked});

  PickedTextFile? picked;
  final saved = <String, String>{};

  @override
  Future<PickedTextFile?> pickTextFile({required List<String> extensions}) async =>
      picked;

  @override
  Future<bool> saveTextFile({
    required String fileName,
    required String content,
    String mimeType = 'text/csv',
  }) async {
    saved[fileName] = content;
    return true;
  }
}

final _session = Session(
  accessToken: 'test',
  tokenType: 'bearer',
  user: const User(
    id: 'mgr-1',
    appMetadata: {},
    userMetadata: {},
    aud: 'authenticated',
    createdAt: '2026-01-01T00:00:00Z',
  ),
);

Future<({FakeManagerRepository repo, FakeFileGateway files})> pumpManagerApp(
  WidgetTester tester, {
  required Size size,
  UserRole role = UserRole.systemManager,
  String result = 'ok',
  ImportReport? report,
  PickedTextFile? picked,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final repo = FakeManagerRepository(result: result, report: report);
  final files = FakeFileGateway(picked: picked);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      sessionProvider.overrideWithValue(_session),
      userRoleProvider.overrideWith((ref) => role),
      managerRepositoryProvider.overrideWithValue(repo),
      adminRepositoryProvider.overrideWithValue(FakeAdminRepository()),
      fileGatewayProvider.overrideWithValue(files),
    ],
    child: const App(),
  ));
  await tester.pumpAndSettle();
  return (repo: repo, files: files);
}

Finder inDialog(Finder f) =>
    find.descendant(of: find.byType(AlertDialog), matching: f);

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
    expect(UserRole.admin.landingPath, '/admin');
  });

  test('every code returned by the account functions has a message', () {
    for (final code in [
      'invalid_code', 'invalid_name', 'invalid_role', 'weak_password',
      'program_required', 'program_not_found', 'advisor_not_found',
      'code_exists', 'user_not_found', 'invalid_status', 'not_a_student',
      'has_records', 'empty', 'too_many', 'not_allowed',
    ]) {
      expect(rejectionMessagesAr[code], isNotNull, reason: code);
    }
  });

  for (final (name, size) in [('mobile', mobile), ('desktop', desktop)]) {
    testWidgets('$name: manager lands on accounts and sees the manager tabs',
        (tester) async {
      await pumpManagerApp(tester, size: size);

      expect(find.byType(AccountsScreen), findsOneWidget);
      expect(find.text('الحسابات'), findsWidgets);
      expect(find.text('المتطلبات'), findsOneWidget);
      expect(find.text('الدرجات'), findsOneWidget);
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
    expect(find.text('المتطلبات'), findsWidgets);
    expect(find.text('الحسابات'), findsNothing);

    GoRouter.of(tester.element(find.byType(Scaffold).first))
        .go('/admin/manage/accounts');
    await tester.pumpAndSettle();
    expect(find.byType(AccountsScreen), findsNothing);
  });

  testWidgets('search filters the accounts list', (tester) async {
    await pumpManagerApp(tester, size: desktop);

    await tester.enterText(find.byType(TextField).first, '0002');
    await tester.pumpAndSettle();
    expect(find.text('20260002'), findsOneWidget);
    expect(find.text('20260001'), findsNothing);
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
    expect(find.text('2 صف'), findsOneWidget);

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

    expect(find.textContaining('code (الكود) و name (الاسم)'), findsWidgets);
    expect(find.text('فحص الملف'), findsNothing);
  });

  testWidgets('import: the template can be saved', (tester) async {
    final env = await pumpManagerApp(tester, size: desktop);

    await tester.tap(find.text('استيراد من ملف'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تنزيل نموذج'));
    await tester.pumpAndSettle();

    expect(env.files.saved['users-template.csv'], startsWith('code,name,program'));
  });
}
