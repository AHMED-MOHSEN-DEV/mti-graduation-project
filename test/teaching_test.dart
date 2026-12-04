import 'package:course_registration/app.dart';
import 'package:course_registration/core/layout/adaptive_scaffold.dart';
import 'package:course_registration/core/router/app_router.dart';
import 'package:course_registration/features/auth/data/user_role.dart';
import 'package:course_registration/features/auth/providers/auth_providers.dart';
import 'package:course_registration/features/advising/providers/advising_providers.dart';
import 'package:course_registration/features/teaching/data/teaching_models.dart';
import 'package:course_registration/features/teaching/data/teaching_repository.dart';
import 'package:course_registration/features/teaching/presentation/widgets/section_roster_view.dart';
import 'package:course_registration/features/teaching/providers/teaching_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'advising_test.dart' show FakeAdvisingRepository;
import 'support/nav.dart';

const mobile = Size(400, 800);
const desktop = Size(1800, 1000);

Map<String, dynamic> teachingJson({
  required int id,
  required String code,
  required String title,
  int confirmed = 2,
  List<Map<String, dynamic>> meetings = const [],
}) => {
  'section_id': id,
  'course_id': id + 100,
  'code': code,
  'title': title,
  'credits': 3,
  'section_no': 1,
  'capacity': 40,
  'enrolled_count': confirmed + 3,
  'confirmed_count': confirmed,
  'semester': {'academic_year': '2026/2027', 'term': 'fall'},
  'meetings': meetings,
};

Map<String, dynamic> rosterJson(
  String id,
  String code,
  String name, {
  String? grade,
  bool improvement = false,
}) => {
  'student_id': id,
  'university_code': code,
  'full_name': name,
  'is_improvement': improvement,
  'grade': grade,
};

class FakeTeachingRepository implements TeachingRepository {
  FakeTeachingRepository({this.result = 'ok'});

  String result;
  final calls = <String>[];

  final sections = [
    teachingJson(
      id: 38,
      code: 'ELTE 310',
      title: 'Antennas & Waves Propagation',
      meetings: [
        {
          'day': 3,
          'start': '13:00',
          'end': '14:40',
          'kind': 'tutorial',
          'room': 'H402',
        },
        {
          'day': 1,
          'start': '09:00',
          'end': '10:40',
          'kind': 'lecture',
          'room': 'H402',
        },
      ],
    ),
    teachingJson(
      id: 28,
      code: 'ELTE 313',
      title: 'Optical Communication Systems',
      confirmed: 0,
      meetings: [
        {
          'day': 1,
          'start': '08:00',
          'end': '09:40',
          'kind': 'lecture',
          'room': 'H201',
        },
      ],
    ),
  ];

  final rosters = <int, List<Map<String, dynamic>>>{
    38: [
      rosterJson('stu-1', '20260001', 'أحمد محسن', grade: 'B+'),
      rosterJson('stu-2', '20260002', 'منى حسن', improvement: true),
    ],
    28: [],
  };

  @override
  Future<List<TeachingSection>> fetchSections() async => [
    for (final s in sections) TeachingSection.fromJson(s),
  ];

  @override
  Future<List<RosterStudent>> fetchRoster(int sectionId) async => [
    for (final r in rosters[sectionId] ?? const []) RosterStudent.fromJson(r),
  ];

  @override
  Future<List<String>> fetchGradeLetters() async => [
    'A',
    'A-',
    'B+',
    'B',
    'C',
    'D',
    'F',
    'FW',
    'I',
  ];

  @override
  Future<String> setGrade(
    int sectionId,
    String studentId,
    String? grade,
  ) async {
    calls.add('grade($sectionId, $studentId, $grade)');
    if (result == 'ok') {
      rosters[sectionId]!.firstWhere(
        (r) => r['student_id'] == studentId,
      )['grade'] = grade;
    }
    return result;
  }
}

final _session = Session(
  accessToken: 'test',
  tokenType: 'bearer',
  user: const User(
    id: 'ins-1',
    appMetadata: {},
    userMetadata: {},
    aud: 'authenticated',
    createdAt: '2026-01-01T00:00:00Z',
  ),
);

Future<FakeTeachingRepository> pumpInstructorApp(
  WidgetTester tester, {
  required Size size,
  String result = 'ok',
  FakeTeachingRepository? repository,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final repo = repository ?? FakeTeachingRepository(result: result);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sessionProvider.overrideWithValue(_session),
        // مفيش دور لعضو هيئة التدريس: الدكتور مرشد، وشعبه تبويب في نفس الحساب
        userRoleProvider.overrideWith((ref) => UserRole.advisor),
        advisingRepositoryProvider.overrideWithValue(FakeAdvisingRepository()),
        teachingRepositoryProvider.overrideWithValue(repo),
      ],
      child: const App(),
    ),
  );
  await tester.pumpAndSettle();
  // تبويب شعبي (بأي لغة)
  GoRouter.of(
    tester.element(find.byType(AdaptiveScaffold)),
  ).go(AppRoutes.advisorSections);
  await tester.pumpAndSettle();
  return repo;
}

Finder inRoster(Finder f) =>
    find.descendant(of: find.byType(SectionRosterView), matching: f);

Future<void> chooseGrade(WidgetTester tester, String code, String label) async {
  await tester.tap(find.byKey(Key('grade-$code')));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

void main() {
  test('models parse the rows the database returns', () {
    final repo = FakeTeachingRepository();
    final section = TeachingSection.fromJson(repo.sections.first);
    expect(section.confirmedCount, 2);
    expect(section.semesterLabel, 'فصل الخريف 2026/2027');
    expect(section.matches('elte310'), isTrue);
    expect(section.matches('antennas'), isTrue);
    expect(section.matches('math'), isFalse);

    final student = RosterStudent.fromJson(
      rosterJson('s', '20260001', 'أحمد', grade: 'A'),
    );
    expect(student.grade, 'A');
    expect(student.matches('0001'), isTrue);
    expect(RosterStudent.fromJson(rosterJson('s', '1', 'x')).grade, isNull);
  });

  for (final (name, size) in [('mobile', mobile), ('desktop', desktop)]) {
    testWidgets('$name: lists my sections with their meetings', (tester) async {
      await pumpInstructorApp(tester, size: size);

      expect(find.text('ELTE 310'), findsOneWidget);
      expect(find.text('ELTE 313'), findsOneWidget);
      expect(find.text('الطلاب المعتمدون: 2'), findsOneWidget);
      expect(find.textContaining('الإثنين 09:00–10:40'), findsOneWidget);
    });
  }

  testWidgets('desktop: the roster opens beside the list', (tester) async {
    await pumpInstructorApp(tester, size: desktop);

    expect(find.text('اختر شعبة لرصد درجات طلابها'), findsOneWidget);
    await tester.tap(find.text('ELTE 310'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('teaching-sections')), findsOneWidget);
    expect(inRoster(find.text('20260001')), findsOneWidget);
    expect(inRoster(find.text('أحمد محسن')), findsOneWidget);
    expect(inRoster(find.text('تحسين')), findsOneWidget);
    expect(inRoster(find.text('رُصدت 1 من 2')), findsOneWidget);
  });

  testWidgets('mobile: the roster opens as its own page', (tester) async {
    await pumpInstructorApp(tester, size: mobile);

    await tester.tap(find.text('ELTE 310'));
    await tester.pumpAndSettle();
    expect(find.text('كشف الطلاب'), findsOneWidget);
    expect(find.byKey(const Key('teaching-sections')), findsNothing);
    expect(inRoster(find.text('منى حسن')), findsOneWidget);
  });

  testWidgets('choosing a grade saves it right away', (tester) async {
    final repo = await pumpInstructorApp(tester, size: desktop);
    await tester.tap(find.text('ELTE 310'));
    await tester.pumpAndSettle();

    await chooseGrade(tester, '20260002', 'A');

    expect(repo.calls, ['grade(38, stu-2, A)']);
    expect(find.text('تم رصد A لـ 20260002'), findsOneWidget);
    expect(inRoster(find.text('رُصدت 2 من 2')), findsOneWidget);
  });

  testWidgets('a grade can be cleared', (tester) async {
    final repo = await pumpInstructorApp(tester, size: desktop);
    await tester.tap(find.text('ELTE 310'));
    await tester.pumpAndSettle();

    await chooseGrade(tester, '20260001', 'بدون درجة');

    expect(repo.calls, ['grade(38, stu-1, null)']);
    expect(find.text('تم مسح درجة 20260001'), findsOneWidget);
    expect(inRoster(find.text('رُصدت 0 من 2')), findsOneWidget);
  });

  testWidgets('choosing the same grade again sends nothing', (tester) async {
    final repo = await pumpInstructorApp(tester, size: desktop);
    await tester.tap(find.text('ELTE 310'));
    await tester.pumpAndSettle();

    await chooseGrade(tester, '20260001', 'B+');
    expect(repo.calls, isEmpty);
  });

  testWidgets('a database rejection is shown in Arabic', (tester) async {
    await pumpInstructorApp(tester, size: desktop, result: 'not_found');
    await tester.tap(find.text('ELTE 310'));
    await tester.pumpAndSettle();

    await chooseGrade(tester, '20260002', 'A');

    expect(
      find.descendant(
        of: find.byType(SnackBar),
        matching: find.text('الطالب غير مسجل في هذه الشعبة'),
      ),
      findsOneWidget,
    );
    // الدرجة ماتغيرتش
    expect(inRoster(find.text('رُصدت 1 من 2')), findsOneWidget);
  });

  testWidgets('a section with no students explains why', (tester) async {
    await pumpInstructorApp(tester, size: desktop);
    await tester.tap(find.text('ELTE 313'));
    await tester.pumpAndSettle();

    expect(inRoster(find.text('لا يوجد طلاب مسجلون')), findsOneWidget);
  });

  testWidgets('students and sections can be searched', (tester) async {
    await pumpInstructorApp(tester, size: desktop);

    await tester.enterText(find.byType(TextField).first, '313');
    await tester.pumpAndSettle();
    expect(find.text('ELTE 313'), findsOneWidget);
    expect(find.text('ELTE 310'), findsNothing);

    await tester.enterText(find.byType(TextField).first, '');
    await tester.pumpAndSettle();
    await tester.tap(find.text('ELTE 310'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'منى');
    await tester.pumpAndSettle();
    expect(inRoster(find.text('منى حسن')), findsOneWidget);
    expect(inRoster(find.text('أحمد محسن')), findsNothing);
  });

  testWidgets('no sections is explained', (tester) async {
    final repo = FakeTeachingRepository()..sections.clear();
    await pumpInstructorApp(tester, size: desktop, repository: repo);

    expect(find.text('لا توجد شعب'), findsOneWidget);
  });

  for (final (name, size) in [('mobile', mobile), ('desktop', desktop)]) {
    testWidgets(
      '$name: the weekly schedule groups meetings by day in time order',
      (tester) async {
        await pumpInstructorApp(tester, size: size);
        await openNavTab(tester, 'الجدول');

        // الإثنين: 08:00 ثم 09:00 (على الديسكتوب فترات جنب بعض من اليمين، وعلى الموبايل تحت بعض)
        final monday = find.byKey(const Key('day-1'));
        expect(find.text('الإثنين'), findsWidgets);
        final first = tester.getCenter(
          find.descendant(of: monday, matching: find.text('ELTE 313')),
        );
        final second = tester.getCenter(
          find.descendant(of: monday, matching: find.text('ELTE 310')),
        );
        if (size == mobile) {
          expect(first.dy, lessThan(second.dy));
        } else {
          expect(first.dx, greaterThan(second.dx));
          expect(find.byKey(const Key('period-grid')), findsOneWidget);
          expect(find.text('13:00 - 14:40'), findsOneWidget);
        }
        // الأربعاء: تمارين بعد الظهر
        if (size == mobile) {
          await tester.tap(find.text('الأربعاء'));
          await tester.pumpAndSettle();
        }
        expect(
          find.descendant(
            of: find.byKey(const Key('day-3'), skipOffstage: false),
            matching: find.text('ELTE 310', skipOffstage: false),
          ),
          findsOneWidget,
        );
        expect(find.byKey(const Key('day-0')), findsNothing);
      },
    );
  }

  testWidgets('an empty schedule is explained', (tester) async {
    final repo = FakeTeachingRepository();
    for (final s in repo.sections) {
      s['meetings'] = <Map<String, dynamic>>[];
    }
    await pumpInstructorApp(tester, size: desktop, repository: repo);
    await openNavTab(tester, 'الجدول');

    expect(find.text('لا توجد مواعيد'), findsOneWidget);
  });
}
