import 'package:course_registration/app.dart';
import 'package:course_registration/core/errors/rejection_messages.dart';
import 'package:course_registration/features/admin/data/admin_repository.dart';
import 'package:course_registration/features/admin/data/grade_models.dart';
import 'package:course_registration/features/admin/data/prerequisite_models.dart';
import 'package:course_registration/features/courses/data/plan_course.dart';
import 'package:course_registration/features/admin/presentation/widgets/course_prerequisites_view.dart';
import 'package:course_registration/features/admin/presentation/widgets/semester_grades_dialog.dart';
import 'package:course_registration/features/admin/providers/admin_providers.dart';
import 'package:course_registration/features/auth/data/user_role.dart';
import 'package:course_registration/features/auth/providers/auth_providers.dart';
import 'package:course_registration/features/coordination/providers/coordination_providers.dart';
import 'package:course_registration/features/manager/data/manager_models.dart';
import 'package:course_registration/features/manager/providers/catalog_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'support/coordination_harness.dart' show FakeCoordinationRepository;
import 'support/fixtures.dart';
import 'support/nav.dart';

const mobile = Size(400, 800);
const tablet = Size(800, 1000);
// ديسكتوب عريض: القائمة والتفاصيل جنب بعض (الأضيق بيعرض لوح واحد، اختباره في list_detail_layout_test)
const desktop = Size(1800, 1000);

/// صفوف زي اللي بترجع من `admin_prerequisite_map()` بالظبط.
final sampleMap = [
  {
    'course_id': 1,
    'code': 'MATH 101',
    'title': 'Mathematics (I)',
    'credits': 3,
    'phase': 'preparatory',
    'requirement': 'compulsory',
    'prerequisites': [],
    'unlocks': [
      {'course_id': 2, 'code': 'MATH 102', 'title': 'Mathematics (II)'},
    ],
  },
  {
    'course_id': 2,
    'code': 'MATH 102',
    'title': 'Mathematics (II)',
    'credits': 3,
    'phase': 'preparatory',
    'requirement': 'compulsory',
    'program_id': 7,
    'program_code': 'COMM',
    'prerequisites': [
      {
        'course_id': 1,
        'code': 'MATH 101',
        'title': 'Mathematics (I)',
        'min_grade': 'D',
      },
    ],
    'unlocks': [],
  },
  {
    'course_id': 3,
    'code': 'ELTE 201',
    'title': 'Electric Circuits (I)',
    'credits': 3,
    'phase': 'basic',
    'requirement': 'compulsory',
    'prerequisites': [],
    'unlocks': [],
  },
  {
    'course_id': 4,
    'code': 'GEN 900',
    'title': 'Unplanned Course',
    'credits': 2,
    'phase': null,
    'requirement': null,
    'prerequisites': [],
    'unlocks': [],
  },
].map(CoursePrerequisites.fromJson).toList();

/// المرشحين لمادة MATH 102.
final sampleCandidates = [
  {
    'course_id': 1,
    'code': 'MATH 101',
    'title': 'Mathematics (I)',
    'allowed': false,
    'reason': 'already_exists',
  },
  {
    'course_id': 2,
    'code': 'MATH 102',
    'title': 'Mathematics (II)',
    'allowed': false,
    'reason': 'same_course',
  },
  {
    'course_id': 3,
    'code': 'ELTE 201',
    'title': 'Electric Circuits (I)',
    'allowed': true,
    'reason': null,
  },
  {
    'course_id': 5,
    'code': 'MATH 203',
    'title': 'Mathematics (III)',
    'allowed': false,
    'reason': 'cycle_detected',
  },
].map(PrerequisiteCandidate.fromJson).toList();

class FakeAdminRepository implements AdminRepository {
  FakeAdminRepository({this.result = 'ok'});

  final String result;
  final calls = <String>[];

  @override
  Future<String> addPrerequisite(
    int c,
    int p,
    String g, {
    int? programId,
  }) async {
    calls.add('add($c, $p, $g${programId == null ? '' : ', @$programId'})');
    return result;
  }

  @override
  Future<String> updatePrerequisiteGrade(
    int c,
    int p,
    String g, {
    int? programId,
  }) async {
    calls.add('update($c, $p, $g${programId == null ? '' : ', @$programId'})');
    return result;
  }

  @override
  Future<String> removePrerequisite(int c, int p, {int? programId}) async {
    calls.add('remove($c, $p${programId == null ? '' : ', @$programId'})');
    return result;
  }

  @override
  Future<List<CoursePrerequisites>> fetchPrerequisiteMap({
    int? programId,
  }) async => sampleMap;

  @override
  Future<List<PrerequisiteCandidate>> fetchCandidates(
    int courseId, {
    int? programId,
  }) async => sampleCandidates;

  @override
  Future<List<String>> fetchPassingGrades() async => ['A', 'B', 'C', 'D'];

  @override
  Future<List<AdminStudent>> fetchStudents() async => sampleStudents;

  @override
  Future<List<PlanCourse>> fetchStudentPlan(String studentId) async =>
      samplePlan;

  @override
  Future<List<SemesterOption>> fetchSemesters() async => sampleSemesters;

  @override
  Future<List<String>> fetchAllGrades() async => ['A', 'B', 'C', 'D', 'F', 'W'];

  @override
  Future<String> setGrade(String s, int c, int sem, String g) async {
    calls.add('set_grade($s, $c, $sem, $g)');
    return result;
  }

  @override
  Future<String> deleteGrade(String s, int c, int sem) async {
    calls.add('delete_grade($s, $c, $sem)');
    return result;
  }

  /// المواد اللي هترجع مرفوضة في رصد الفصل الكامل.
  Map<int, String> semesterFailures = {};

  @override
  Future<SemesterGradesResult> setSemesterGrades(
    String s,
    int sem,
    Map<int, String> grades,
  ) async {
    calls.add(
      'semester_grades($s, $sem, ${grades.entries.map((e) => '${e.key}:${e.value}').join(',')})',
    );
    return semesterFailures.isEmpty
        ? SemesterGradesResult(result: result, saved: grades.length)
        : SemesterGradesResult(result: 'failed', failed: semesterFailures);
  }
}

/// صفوف زي اللي بترجع من `admin_list_students()` بالظبط.
final sampleStudents = [
  {
    'id': 'stu-1',
    'university_code': '20260001',
    'full_name': 'طالب تجريبي 1',
    'program': 'هندسة الاتصالات',
    'status': 'active',
    'gpa': 3.25,
    'earned_credits': 36,
    'total_credits': 171,
    'level': 'Sophomore',
  },
  {
    'id': 'stu-2',
    'university_code': '20260002',
    'full_name': 'طالب تجريبي 2',
    'program': 'هندسة الاتصالات',
    'status': 'active',
    'gpa': null,
    'earned_credits': 0,
    'total_credits': 171,
    'level': 'Freshman',
  },
].map(AdminStudent.fromJson).toList();

final sampleSemesters = [
  {'id': 1, 'academic_year': '2026/2027', 'term': 'fall', 'is_current': true},
  {
    'id': 12,
    'academic_year': '2025/2026',
    'term': 'spring',
    'is_current': false,
  },
  {'id': 11, 'academic_year': '2025/2026', 'term': 'fall', 'is_current': false},
].map(SemesterOption.fromJson).toList();

Future<void> openStudentGrades(WidgetTester tester) async {
  await openNavTab(tester, 'الدرجات');
  await tester.tap(find.text('طالب تجريبي 1'));
  await tester.pumpAndSettle();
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
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sessionProvider.overrideWithValue(_session),
        userRoleProvider.overrideWith((ref) => UserRole.admin),
        adminRepositoryProvider.overrideWithValue(repo),
        coordinationRepositoryProvider.overrideWithValue(
          FakeCoordinationRepository(),
        ),
        programsProvider.overrideWith(
          (ref) async => const [
            ProgramOption(
              id: 1,
              code: 'COMM',
              nameAr: 'هندسة الاتصالات',
              totalCredits: 171,
            ),
          ],
        ),
      ],
      child: const App(),
    ),
  );
  await tester.pumpAndSettle();
  // الأدمن بيدخل على النظرة العامة، فنروح لتبويب المتطلبات
  await openNavTab(tester, 'المواد');
  return repo;
}

Future<void> openCourse(WidgetTester tester, String code) async {
  await tester.tap(find.text(code).first);
  await tester.pumpAndSettle();
}

Finder inDetails(Finder matching) => find.descendant(
  of: find.byType(CoursePrerequisitesView),
  matching: matching,
);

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
    expect(groupCourses(sampleMap).map((g) => g.phase), [
      'preparatory',
      'basic',
      null,
    ]);
    expect(
      groupCourses(sampleMap, query: 'elte').single.courses.single.code,
      'ELTE 201',
    );
  });

  test('every admin result code has an Arabic message', () {
    for (final code in [
      'not_allowed',
      'same_course',
      'already_exists',
      'not_found',
      'invalid_grade',
      'cycle_detected',
    ]) {
      expect(rejectionMessages[code], isNotNull, reason: code);
    }
  });

  for (final (name, size) in [
    ('mobile', mobile),
    ('tablet', tablet),
    ('desktop', desktop),
  ]) {
    testWidgets('$name: lists courses by phase and opens a course', (
      tester,
    ) async {
      await pumpAdminApp(tester, size: size);

      expect(find.text('المواد والمتطلبات'), findsOneWidget);
      expect(find.text('المرحلة الإعدادية'), findsOneWidget);
      expect(find.text('خارج الخطة الدراسية'), findsOneWidget);
      expect(find.text('المتطلبات: 1'), findsOneWidget);

      await openCourse(tester, 'MATH 102');
      expect(find.byType(CoursePrerequisitesView), findsOneWidget);
      expect(inDetails(find.text('MATH 101')), findsOneWidget);
      expect(inDetails(find.text('لا توجد مواد تعتمد عليها')), findsOneWidget);
      // على الديسكتوب القائمة لسه ظاهرة جنب التفاصيل
      expect(
        find.byKey(const Key('admin-courses-list')),
        size == desktop ? findsOneWidget : findsNothing,
      );
    });
  }

  testWidgets('search filters the list', (tester) async {
    await pumpAdminApp(tester, size: desktop);

    await tester.enterText(
      find.byKey(const Key('admin-course-search')),
      'elte',
    );
    await tester.pumpAndSettle();
    expect(find.text('ELTE 201'), findsOneWidget);
    expect(find.text('MATH 101'), findsNothing);

    await tester.enterText(find.byKey(const Key('admin-course-search')), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('لا توجد نتائج'), findsOneWidget);
  });

  testWidgets('add: blocked candidates are disabled, allowed one is added', (
    tester,
  ) async {
    final repo = await pumpAdminApp(tester, size: desktop);
    await openCourse(tester, 'MATH 102');
    // المتطلبات تبع البرنامج: نفس المادة متطلباتها بتختلف من برنامج للتاني
    expect(find.byKey(const Key('prerequisites-program')), findsOneWidget);
    expect(find.textContaining('COMM'), findsWidgets);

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
    expect(repo.calls, ['add(2, 3, D, @7)']);
    expect(dialog, findsNothing);
    expect(find.textContaining('تمت إضافة ELTE 201'), findsOneWidget);
  });

  testWidgets('add: a rejection from the database is shown in Arabic', (
    tester,
  ) async {
    await pumpAdminApp(tester, size: mobile, actionResult: 'cycle_detected');
    await openCourse(tester, 'MATH 102');

    await tester.tap(find.text('إضافة متطلب'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('ELTE 201'),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(SnackBar),
        matching: find.textContaining('دائرية'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('changing the grade calls admin_update_prerequisite_grade', (
    tester,
  ) async {
    final repo = await pumpAdminApp(tester, size: desktop);
    await openCourse(tester, 'MATH 102');

    await tester.tap(find.byKey(const Key('grade-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('C').last);
    await tester.pumpAndSettle();

    expect(repo.calls, ['update(2, 1, C, @7)']);
  });

  test('courses are grouped by plan year and term', () {
    final groups = groupCourses([
      for (final (i, slot) in [(1, 2), (0, 1), (1, 1)].indexed)
        CoursePrerequisites.fromJson({
          'course_id': i,
          'code': 'C $i',
          'title': 'T',
          'credits': 3,
          'phase': 'basic',
          'requirement': 'compulsory',
          'prerequisites': [],
          'unlocks': [],
          'plan_year': slot.$1,
          'plan_term': slot.$2,
        }),
    ]);
    expect(groups.map((g) => g.label), [
      'الإعدادي · الترم الأول',
      'أولى تخصص · الترم الأول',
      'أولى تخصص · الترم الثاني',
    ]);
  });

  for (final (name, size) in [
    ('mobile', mobile),
    ('tablet', tablet),
    ('desktop', desktop),
  ]) {
    testWidgets('$name: grades tab lists students and opens the plan table', (
      tester,
    ) async {
      await pumpAdminApp(tester, size: size);
      await openNavTab(tester, 'الدرجات');
      await tester.pumpAndSettle();

      expect(find.text('20260001'), findsOneWidget);
      expect(find.text('3.25'), findsOneWidget);
      expect(find.textContaining('36 من 171'), findsOneWidget);

      await tester.tap(find.text('طالب تجريبي 1'));
      await tester.pumpAndSettle();
      expect(find.text('الإعدادي'), findsOneWidget);
      expect(find.text('الترم الثاني'), findsWidgets);
      expect(find.text('ناجح · B+'), findsOneWidget);
      expect(find.text('راسب · F'), findsOneWidget);
    });
  }

  testWidgets('grades: saving a grade calls admin_set_grade', (tester) async {
    final repo = await pumpAdminApp(tester, size: desktop);
    await openStudentGrades(tester);

    await tester.tap(find.text('MATH 102'));
    await tester.pumpAndSettle();
    final dialog = find.byType(AlertDialog);
    // لازم يختار تقدير الأول
    expect(
      tester
          .widget<FilledButton>(
            find.descendant(
              of: dialog,
              matching: find.bySubtype<FilledButton>(),
            ),
          )
          .onPressed,
      isNull,
    );
    // الافتراضي آخر فصل خلص مش الحالي
    expect(
      find.descendant(of: dialog, matching: find.text('فصل الربيع 2025/2026')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('grade-letter')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('A').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    expect(repo.calls, ['set_grade(stu-1, 3, 12, A)']);
    expect(find.textContaining('تم رصد A في MATH 102'), findsOneWidget);
  });

  Future<void> pickSemesterGrade(
    WidgetTester tester,
    int courseId,
    String grade,
  ) async {
    await tester.tap(find.byKey(Key('sem-grade-$courseId')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(grade).last);
    await tester.pumpAndSettle();
  }

  testWidgets('grades: a full semester is recorded in one step', (
    tester,
  ) async {
    final repo = await pumpAdminApp(tester, size: desktop);
    await openStudentGrades(tester);

    await tester.tap(find.byKey(const Key('semester-grades')));
    await tester.pumpAndSettle();
    final dialog = find.byType(SemesterGradesDialog);
    // المادة اللي نجح فيها مستخبية، واللي لسه ما نجحش فيها ظاهرة
    expect(
      find.descendant(of: dialog, matching: find.text('MATH 101')),
      findsNothing,
    );
    expect(
      find.descendant(of: dialog, matching: find.text('MATH 102')),
      findsOneWidget,
    );
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('sem-grades-save')))
          .onPressed,
      isNull,
    );

    await pickSemesterGrade(tester, 3, 'A');
    expect(find.text('هتترصد مادة واحدة'), findsOneWidget);
    await tester.tap(find.byKey(const Key('sem-grades-save')));
    await tester.pumpAndSettle();

    expect(repo.calls, ['semester_grades(stu-1, 12, 3:A)']);
    expect(find.byType(SemesterGradesDialog), findsNothing);
    expect(find.text('اترصدت مادة واحدة'), findsOneWidget);
  });

  testWidgets(
    'grades: a refused course in the semester is marked and nothing closes',
    (tester) async {
      final repo = await pumpAdminApp(tester, size: mobile);
      repo.semesterFailures = {3: 'retake_grade_capped'};
      await openStudentGrades(tester);

      await tester.tap(find.byKey(const Key('semester-grades')));
      await tester.pumpAndSettle();
      await pickSemesterGrade(tester, 3, 'A');
      await tester.tap(find.byKey(const Key('sem-grades-save')));
      await tester.pumpAndSettle();

      expect(find.byType(SemesterGradesDialog), findsOneWidget);
      expect(find.textContaining('أقصى تقدير للإعادة'), findsOneWidget);
      expect(find.textContaining('مفيش ولا درجة اتسجلت'), findsWidgets);
    },
  );

  testWidgets('grades: deleting an attempt asks for confirmation', (
    tester,
  ) async {
    final repo = await pumpAdminApp(tester, size: mobile);
    await openStudentGrades(tester);

    await tester.tap(find.text('MATH 101'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('حذف الدرجة').first);
    await tester.pumpAndSettle();
    expect(repo.calls, isEmpty);

    await tester.tap(find.text('حذف'));
    await tester.pumpAndSettle();
    expect(repo.calls, ['delete_grade(stu-1, 1, 11)']);
  });

  testWidgets('grades: a rejection from the database is shown in Arabic', (
    tester,
  ) async {
    await pumpAdminApp(tester, size: desktop, actionResult: 'invalid_grade');
    await openStudentGrades(tester);

    await tester.tap(find.text('MATH 102'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('grade-letter')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('A').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(SnackBar),
        matching: find.textContaining('تقدير نجاح'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('remove asks for confirmation first', (tester) async {
    final repo = await pumpAdminApp(tester, size: mobile);
    await openCourse(tester, 'MATH 102');

    await tester.tap(find.byTooltip('حذف المتطلب'));
    await tester.pumpAndSettle();
    expect(repo.calls, isEmpty);

    await tester.tap(find.text('حذف'));
    await tester.pumpAndSettle();
    expect(repo.calls, ['remove(2, 1, @7)']);
  });

  testWidgets(
    'desktop: the course tree links courses and opens a course to manage',
    (tester) async {
      await pumpAdminApp(tester, size: desktop);
      await tester.tap(find.text('شجرة المواد'));
      await tester.pumpAndSettle();

      // "المواد المرتبطة بس" شغال من الأول عند الأدمن: ELTE 201 ملهاش علاقات
      expect(find.byKey(const Key('tree-node-MATH 101')), findsOneWidget);
      expect(find.byKey(const Key('tree-node-ELTE 201')), findsNothing);

      await tester.tap(find.byKey(const Key('tree-node-MATH 102')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('tree-open')));
      await tester.pumpAndSettle();
      expect(find.byType(CoursePrerequisitesView), findsOneWidget);
      expect(inDetails(find.text('Mathematics (II)')), findsOneWidget);
    },
  );
}
