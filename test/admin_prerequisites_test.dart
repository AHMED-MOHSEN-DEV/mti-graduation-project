import 'package:course_registration/app.dart';
import 'package:course_registration/core/errors/rejection_messages.dart';
import 'package:course_registration/features/admin/data/admin_repository.dart';
import 'package:course_registration/features/admin/data/prerequisite_models.dart';
import 'package:course_registration/features/admin/presentation/widgets/course_prerequisites_view.dart';
import 'package:course_registration/features/admin/providers/admin_providers.dart';
import 'package:course_registration/features/auth/data/user_role.dart';
import 'package:course_registration/features/auth/providers/auth_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const mobile = Size(400, 800);
const tablet = Size(800, 1000);
const desktop = Size(1400, 900);

/// صفوف زي اللي بترجع من `admin_prerequisite_map()` بالظبط.
final sampleMap = [
  {
    'course_id': 1, 'code': 'MATH 101', 'title': 'Mathematics (I)',
    'credits': 3, 'phase': 'preparatory', 'requirement': 'compulsory',
    'prerequisites': [],
    'unlocks': [
      {'course_id': 2, 'code': 'MATH 102', 'title': 'Mathematics (II)'},
    ],
  },
  {
    'course_id': 2, 'code': 'MATH 102', 'title': 'Mathematics (II)',
    'credits': 3, 'phase': 'preparatory', 'requirement': 'compulsory',
    'prerequisites': [
      {'course_id': 1, 'code': 'MATH 101', 'title': 'Mathematics (I)', 'min_grade': 'D'},
    ],
    'unlocks': [],
  },
  {
    'course_id': 3, 'code': 'ELTE 201', 'title': 'Electric Circuits (I)',
    'credits': 3, 'phase': 'basic', 'requirement': 'compulsory',
    'prerequisites': [], 'unlocks': [],
  },
  {
    'course_id': 4, 'code': 'GEN 900', 'title': 'Unplanned Course',
    'credits': 2, 'phase': null, 'requirement': null,
    'prerequisites': [], 'unlocks': [],
  },
].map(CoursePrerequisites.fromJson).toList();

/// المرشحين لمادة MATH 102.
final sampleCandidates = [
  {'course_id': 1, 'code': 'MATH 101', 'title': 'Mathematics (I)', 'allowed': false, 'reason': 'already_exists'},
  {'course_id': 2, 'code': 'MATH 102', 'title': 'Mathematics (II)', 'allowed': false, 'reason': 'same_course'},
  {'course_id': 3, 'code': 'ELTE 201', 'title': 'Electric Circuits (I)', 'allowed': true, 'reason': null},
  {'course_id': 5, 'code': 'MATH 203', 'title': 'Mathematics (III)', 'allowed': false, 'reason': 'cycle_detected'},
].map(PrerequisiteCandidate.fromJson).toList();

class FakeAdminRepository implements AdminRepository {
  FakeAdminRepository({this.result = 'ok'});

  final String result;
  final calls = <String>[];

  @override
  Future<String> addPrerequisite(int c, int p, String g) async {
    calls.add('add($c, $p, $g)');
    return result;
  }

  @override
  Future<String> updatePrerequisiteGrade(int c, int p, String g) async {
    calls.add('update($c, $p, $g)');
    return result;
  }

  @override
  Future<String> removePrerequisite(int c, int p) async {
    calls.add('remove($c, $p)');
    return result;
  }

  @override
  Future<List<CoursePrerequisites>> fetchPrerequisiteMap() async => sampleMap;

  @override
  Future<List<PrerequisiteCandidate>> fetchCandidates(int courseId) async =>
      sampleCandidates;

  @override
  Future<List<String>> fetchPassingGrades() async => ['A', 'B', 'C', 'D'];
}

final _session = Session(
  accessToken: 'test',
  tokenType: 'bearer',
  user: const User(
    id: 'admin-1',
    appMetadata: {},
    userMetadata: {},
    aud: 'authenticated',
    createdAt: '2026-01-01T00:00:00Z',
  ),
);

Future<FakeAdminRepository> pumpAdminApp(
  WidgetTester tester, {
  required Size size,
  String actionResult = 'ok',
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final repo = FakeAdminRepository(result: actionResult);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      sessionProvider.overrideWithValue(_session),
      userRoleProvider.overrideWith((ref) => UserRole.admin),
      adminRepositoryProvider.overrideWithValue(repo),
    ],
    child: const App(),
  ));
  await tester.pumpAndSettle();
  return repo;
}

Future<void> openCourse(WidgetTester tester, String code) async {
  await tester.tap(find.text(code).first);
  await tester.pumpAndSettle();
}

Finder inDetails(Finder matching) => find.descendant(
    of: find.byType(CoursePrerequisitesView), matching: matching);

void main() {
  test('CoursePrerequisites parses a row from admin_prerequisite_map', () {
    final course = sampleMap[1];
    expect(course.code, 'MATH 102');
    expect(course.prerequisites.single.minGrade, 'D');
    expect(sampleMap[0].unlocks.single.code, 'MATH 102');
    expect(sampleMap[3].phase, isNull);
    expect(course.matches('math102'), isTrue);
    expect(course.matches('circuits'), isFalse);
  });

  test('groupCourses follows study-plan order, unplanned courses last', () {
    expect(groupCourses(sampleMap).map((g) => g.phase),
        ['preparatory', 'basic', null]);
    expect(groupCourses(sampleMap, query: 'elte').single.courses.single.code,
        'ELTE 201');
  });

  test('every admin result code has an Arabic message', () {
    for (final code in [
      'not_allowed', 'same_course', 'already_exists', 'not_found',
      'invalid_grade', 'cycle_detected',
    ]) {
      expect(rejectionMessagesAr[code], isNotNull, reason: code);
    }
  });

  for (final (name, size) in [
    ('mobile', mobile),
    ('tablet', tablet),
    ('desktop', desktop),
  ]) {
    testWidgets('$name: lists courses by phase and opens a course',
        (tester) async {
      await pumpAdminApp(tester, size: size);

      expect(find.text('المتطلبات السابقة'), findsOneWidget);
      expect(find.text('المرحلة الإعدادية'), findsOneWidget);
      expect(find.text('خارج الخطة الدراسية'), findsOneWidget);
      expect(find.text('المتطلبات: 1'), findsOneWidget);

      await openCourse(tester, 'MATH 102');
      expect(find.byType(CoursePrerequisitesView), findsOneWidget);
      expect(inDetails(find.text('MATH 101')), findsOneWidget);
      expect(inDetails(find.text('لا توجد مواد تعتمد عليها')), findsOneWidget);
      // على الديسكتوب القائمة لسه ظاهرة جنب التفاصيل
      expect(find.byKey(const Key('admin-courses-list')),
          size == desktop ? findsOneWidget : findsNothing);
    });
  }

  testWidgets('search filters the list', (tester) async {
    await pumpAdminApp(tester, size: desktop);

    await tester.enterText(find.byType(TextField), 'elte');
    await tester.pumpAndSettle();
    expect(find.text('ELTE 201'), findsOneWidget);
    expect(find.text('MATH 101'), findsNothing);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('لا توجد نتائج'), findsOneWidget);
  });

  testWidgets('add: blocked candidates are disabled, allowed one is added',
      (tester) async {
    final repo = await pumpAdminApp(tester, size: desktop);
    await openCourse(tester, 'MATH 102');

    await tester.tap(find.text('إضافة متطلب'));
    await tester.pumpAndSettle();
    final dialog = find.byType(AlertDialog);
    Finder inDialog(Finder f) => find.descendant(of: dialog, matching: f);

    // المادة نفسها مش في القائمة، واللي هيعمل دايرة مقفول ومعاه السبب
    expect(inDialog(find.text('MATH 102')), findsNothing);
    expect(inDialog(find.text('متطلب سابق بالفعل')), findsOneWidget);
    expect(inDialog(find.textContaining('حلقة دائرية')), findsOneWidget);
    await tester.tap(inDialog(find.text('MATH 203')));
    await tester.pumpAndSettle();
    expect(repo.calls, isEmpty);
    expect(dialog, findsOneWidget);

    await tester.tap(inDialog(find.text('ELTE 201')));
    await tester.pumpAndSettle();
    // أقل تقدير نجاح هو الافتراضي
    expect(repo.calls, ['add(2, 3, D)']);
    expect(dialog, findsNothing);
    expect(find.textContaining('تمت إضافة ELTE 201'), findsOneWidget);
  });

  testWidgets('add: a rejection from the database is shown in Arabic',
      (tester) async {
    await pumpAdminApp(tester, size: mobile, actionResult: 'cycle_detected');
    await openCourse(tester, 'MATH 102');

    await tester.tap(find.text('إضافة متطلب'));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(
        of: find.byType(AlertDialog), matching: find.text('ELTE 201')));
    await tester.pumpAndSettle();

    expect(
        find.descendant(
            of: find.byType(SnackBar), matching: find.textContaining('دائرية')),
        findsOneWidget);
  });

  testWidgets('changing the grade calls admin_update_prerequisite_grade',
      (tester) async {
    final repo = await pumpAdminApp(tester, size: desktop);
    await openCourse(tester, 'MATH 102');

    await tester.tap(find.byKey(const Key('grade-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('C').last);
    await tester.pumpAndSettle();

    expect(repo.calls, ['update(2, 1, C)']);
  });

  testWidgets('remove asks for confirmation first', (tester) async {
    final repo = await pumpAdminApp(tester, size: mobile);
    await openCourse(tester, 'MATH 102');

    await tester.tap(find.byTooltip('حذف المتطلب'));
    await tester.pumpAndSettle();
    expect(repo.calls, isEmpty);

    await tester.tap(find.text('حذف'));
    await tester.pumpAndSettle();
    expect(repo.calls, ['remove(2, 1)']);
  });
}
