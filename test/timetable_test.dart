import 'package:course_registration/features/admin/data/prerequisite_models.dart';
import 'package:course_registration/features/admin/providers/admin_providers.dart';
import 'package:course_registration/features/auth/data/account_scope.dart';
import 'package:course_registration/features/auth/providers/auth_providers.dart';
import 'package:course_registration/features/coordination/data/coordination_models.dart';
import 'package:course_registration/core/widgets/period_timetable.dart';
import 'package:course_registration/features/coordination/presentation/widgets/program_timetable_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/coordination_harness.dart';
import 'support/nav.dart';

StaffSection section(
  int id,
  String code,
  List<Map<String, dynamic>> meetings, {
  int? course,
  String? group,
}) => StaffSection.fromJson({
  ...sectionJson2(id: id, code: code, title: code),
  'course_id': course ?? id + 100,
  'meetings': meetings,
  'group_name': ?group,
});

Map<String, dynamic> meet(
  int day,
  String start,
  String end, [
  String kind = 'lecture',
]) => {'day': day, 'start': start, 'end': end, 'kind': kind, 'room': 'R'};

CoursePrerequisites planCourse(int courseId, String code, int year, int term) =>
    CoursePrerequisites(
      courseId: courseId,
      code: code,
      title: code,
      credits: 3,
      phase: 'basic',
      requirement: 'compulsory',
      prerequisites: const [],
      unlocks: const [],
      planYear: year,
      planTerm: term,
    );

final plan = [
  planCourse(101, 'MATH 101', 1, 1),
  planCourse(102, 'PHY 107', 1, 1),
  planCourse(103, 'ELE 201', 2, 1),
];

void main() {
  periodTests();
  scopeTests();

  test('overlaps between courses of the same year and term are conflicts', () {
    final sections = [
      section(1, 'MATH 101', [meet(0, '09:00', '10:40')]),
      // متداخلة مع MATH 101 في نفس الترم = تعارض
      section(2, 'PHY 107', [meet(0, '10:00', '11:30', 'tutorial')]),
      // نفس الميعاد بس سنة تانية = مش تعارض
      section(3, 'ELE 201', [meet(0, '09:00', '10:40')]),
      // شعبة تانية لنفس المادة متداخلة = عادي
      section(4, 'MATH 101', [meet(0, '09:30', '11:00')], course: 101),
      // مادة مش في خطة البرنامج = مش ظاهرة
      section(5, 'XYZ 999', [meet(1, '09:00', '10:00')]),
      // من غير مواعيد
      section(6, 'PHY 107', const [], course: 102),
    ];
    final t = buildTimetable(sections, plan);
    expect(t.slots.length, 4);
    expect(t.noMeetings.map((s) => s.sectionId), [6]);
    final byId = {
      for (final e in t.conflicts.entries) e.key.section.sectionId: e.value,
    };
    expect(byId[1], {'PHY 107'});
    expect(byId[2], {'MATH 101'});
    expect(byId[4], {'PHY 107'});
    expect(byId.containsKey(3), isFalse);

    final year2 = buildTimetable(sections, plan, year: 2);
    expect(year2.slots.map((s) => s.section.sectionId), [3]);
    expect(year2.conflicts, isEmpty);
  });

  test('groups attend their own meetings; a shared lecture is one cell', () {
    StaffSection grouped(int id, String code, String group, int course,
            List<Map<String, dynamic>> meetings) =>
        section(id, code, meetings, course: course, group: group);
    final lecture = meet(0, '09:00', '10:40');
    final sections = [
      // محاضرة واحدة بتحضرها المجموعتين 1-C و2-C
      grouped(1, 'MATH 101', 'Phase 1-C', 101, [lecture]),
      grouped(2, 'MATH 101', 'Phase 2-C', 101, [lecture]),
      // نفس الوقت لمجموعة تانية (1-D) = مش تعارض
      grouped(3, 'PHY 107', 'Phase 1-D', 102, [meet(0, '09:00', '10:00', 'lab')]),
      // جوه نفس المجموعة 2-C = تعارض
      grouped(4, 'PHY 107', 'Phase 2-C', 102, [meet(0, '10:00', '11:00', 'lab')]),
    ];
    final t = buildTimetable(sections, plan);
    final byId = {
      for (final e in t.conflicts.entries) e.key.section.sectionId: e.value,
    };
    expect(byId.keys.toSet(), {2, 4});
    expect(byId[2], {'PHY 107'});

    final cells = sharedMeetings(t.slots);
    expect(cells.length, 3);
    final shared = cells.firstWhere((c) => c.length == 2);
    expect(groupsLabel(shared), 'Phase 1-C، 2-C');
  });

  for (final (name, size) in [('mobile', mobile), ('desktop', desktop)]) {
    testWidgets('$name: the sections tab switches to the program timetable', (
      tester,
    ) async {
      final repo = FakeCoordinationRepository();
      repo.sections[1] = {
        ...repo.sections[1],
        'meetings': [meet(0, '10:00', '11:30', 'tutorial')],
      };
      await pumpStaffApp(
        tester,
        size: size,
        repository: repo,
        overrides: [
          accountScopeProvider.overrideWith(
            (ref) => const AccountScope(
              all: false,
              programs: [
                ScopeProgram(
                  id: 1,
                  code: 'COMM',
                  name: 'هندسة الاتصالات',
                  regulationCode: '2007',
                  regulationName: '2007',
                  published: true,
                ),
              ],
            ),
          ),
          programPrerequisiteMapProvider.overrideWith((ref, id) => plan),
        ],
      );
      await openNavTab(tester, 'الشعب');
      await openTimetable(tester);

      if (size == mobile) {
        await tester.ensureVisible(find.widgetWithText(Tab, 'الأحد'));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(Tab, 'الأحد'));
        await tester.pumpAndSettle();
      }
      // برنامج واحد بيتختار لوحده، والميعادين المتداخلين في نفس الترم بيتعلموا
      expect(find.byKey(const Key('slot-1-0-09:00')), findsOneWidget);
      expect(
        find.byKey(const Key('slot-2-0-10:00'), skipOffstage: false),
        findsOneWidget,
      );
      expect(find.byKey(const Key('timetable-conflicts')), findsOneWidget);

      await tester.ensureVisible(find.byKey(const Key('slot-1-0-09:00')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('slot-1-0-09:00')));
      await tester.pumpAndSettle();
      expect(find.text('Mathematics (I)'), findsWidgets);
    });
  }

  for (final (name, size) in [('mobile', mobile), ('desktop', desktop)]) {
    testWidgets(
      '$name: uploaded groups show one group at a time like the faculty sheets',
      (tester) async {
        final repo = FakeCoordinationRepository();
        repo.sections[0] = {
          ...repo.sections[0],
          'group_name': 'Electrical Phase 1-A',
        };
        repo.sections[1] = {
          ...repo.sections[1],
          'group_name': 'Electrical Phase 1-A',
          'meetings': [
            {
              'day': 0,
              'start': '10:00',
              'end': '11:30',
              'kind': 'tutorial',
              'room': 'B2',
              'staff': 'Eng. Ali',
            },
          ],
        };
        repo.sections[2] = {
          ...repo.sections[2],
          'group_name': 'Electrical Phase 1-B',
        };
        await pumpStaffApp(tester, size: size, repository: repo);
        await openNavTab(tester, 'الشعب');
        await openTimetable(tester);

        if (size == mobile) {
          await tester.ensureVisible(find.widgetWithText(Tab, 'الأحد'));
          await tester.pumpAndSettle();
          await tester.tap(find.widgetWithText(Tab, 'الأحد'));
          await tester.pumpAndSettle();
        }
        // أول مجموعة بتتعرض لوحدها من غير ما نختار برنامج، والمادتين المتداخلتين فيها بيتعلموا
        expect(find.byKey(const Key('timetable-group')), findsOneWidget);
        expect(find.byKey(const Key('timetable-title')), findsOneWidget);
        expect(find.text('Electrical Phase 1-A'), findsWidgets);
        expect(find.byKey(const Key('slot-1-0-09:00')), findsOneWidget);
        expect(
          find.byKey(const Key('slot-2-0-10:00'), skipOffstage: false),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('slot-3-0-09:00'), skipOffstage: false),
          findsNothing,
        );
        expect(find.byKey(const Key('timetable-conflicts')), findsOneWidget);
        if (size == desktop) {
          expect(find.byKey(const Key('period-grid')), findsOneWidget);
          expect(find.text('الفترة 1'), findsOneWidget);
          expect(find.text('Eng. Ali'), findsOneWidget);
        }

        // من غير برامج في النطاق مفيش اختيار قسم وبرنامج
        expect(find.byKey(const Key('sections-scope')), findsNothing);
        expect(find.byKey(const Key('department-all')), findsNothing);
      },
    );
  }
}

Future<void> openTimetable(WidgetTester tester) async {
  await tester.tap(
    find.descendant(
      of: find.byKey(const Key('sections-mode')),
      matching: find.byIcon(Icons.calendar_view_week_outlined),
    ),
  );
  await tester.pumpAndSettle();
}

ScopeProgram scopeProgram(int id, String code, int? departmentId) =>
    ScopeProgram(
      id: id,
      code: code,
      name: code,
      regulationCode: '2022',
      regulationName: '2022',
      published: true,
      departmentId: departmentId,
      departmentCode: switch (departmentId) {
        10 => 'ELEC',
        20 => 'CIVIL',
        _ => null,
      },
      departmentName: switch (departmentId) {
        10 => 'الهندسة الكهربائية',
        20 => 'الهندسة المدنية',
        _ => null,
      },
    );

void scopeTests() {
  for (final (name, size) in [('mobile', mobile), ('desktop', desktop)]) {
    testWidgets(
      '$name: sections are chosen by department, then program, then year',
      (tester) async {
        await pumpStaffApp(
          tester,
          size: size,
          overrides: [
            accountScopeProvider.overrideWith(
              (ref) => AccountScope(
                all: true,
                programs: [
                  scopeProgram(1, 'COMM22', 10),
                  scopeProgram(2, 'CONTROL22', 10),
                  scopeProgram(3, 'CIVIL22', 20),
                ],
              ),
            ),
            programPrerequisiteMapProvider.overrideWith(
              (ref, id) => switch (id) {
                1 => plan,
                2 => [planCourse(101, 'MATH 101', 1, 1)],
                _ => <CoursePrerequisites>[],
              },
            ),
          ],
        );
        await openNavTab(tester, 'الشعب');
        final mobileSize = size == mobile;

        Future<void> choose(String key) async {
          if (mobileSize && find.byKey(const Key('sections-scope-done')).evaluate().isEmpty) {
            await tester.tap(find.byKey(const Key('sections-scope')));
            await tester.pumpAndSettle();
          }
          await tester.ensureVisible(find.byKey(Key(key)));
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(Key(key)));
          await tester.pumpAndSettle();
        }

        Future<void> done() async {
          if (!mobileSize) return;
          await tester.ensureVisible(find.byKey(const Key('sections-scope-done')));
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(const Key('sections-scope-done')));
          await tester.pumpAndSettle();
        }

        Finder card(String code) => find.descendant(
          of: find.byKey(const Key('sections-list')),
          matching: find.text(code),
        );

        // كل الأقسام: كل الشعب
        expect(card('MATH 101'), findsOneWidget);
        expect(card('PHY 107'), findsOneWidget);

        // التخصص الرئيسي: برامجه بس
        await choose('department-chip-10');
        expect(find.byKey(const Key('program-chip-1')), findsOneWidget);
        expect(find.byKey(const Key('program-chip-2')), findsOneWidget);
        expect(find.byKey(const Key('program-chip-3')), findsNothing);

        // التخصص الفرعي: مواد خطته بس، وعنوان السنة والترم
        await choose('program-chip-2');
        await done();
        expect(card('MATH 101'), findsOneWidget);
        expect(card('PHY 107'), findsNothing);
        expect(find.text('أولى تخصص · الترم الأول'), findsOneWidget);
        if (mobileSize) {
          expect(
            find.descendant(
              of: find.byKey(const Key('sections-scope')),
              matching: find.textContaining('CONTROL22'),
            ),
            findsOneWidget,
          );
        }

        // برنامج تاني وسنة معينة
        await choose('program-chip-1');
        await choose('year-chip-2');
        await done();
        expect(card('CHM 106'), findsOneWidget);
        expect(card('MATH 101'), findsNothing);
        expect(find.text('ثانية تخصص · الترم الأول'), findsOneWidget);

        // قسم برنامجه الوحيد من غير شعب
        await choose('department-chip-20');
        await done();
        expect(find.byKey(const Key('sections-list')), findsNothing);
        expect(find.text('مفيش شعب لمواد البرنامج ده في الاختيار ده'), findsOneWidget);

        // الجدول الأسبوعي على نفس الاختيار: برنامج مختار = جدول خطته
        await choose('department-chip-10');
        await choose('program-chip-2');
        await done();
        await openTimetable(tester);
        expect(find.byKey(const Key('timetable-group')), findsNothing);
        expect(find.byKey(const Key('slot-1-0-09:00'), skipOffstage: false), findsOneWidget);
        expect(find.byKey(const Key('slot-2-0-09:00'), skipOffstage: false), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }
}

void periodTests() {
  TimetableEntry entry(
    int day,
    String start,
    String end, [
    String code = 'X',
  ]) => TimetableEntry(
    day: day,
    start: start,
    end: end,
    kind: 'lecture',
    code: code,
    title: code,
  );

  test(
    'periods come from the meetings, and a long lab spans the periods inside it',
    () {
      final entries = [
        entry(6, '09:00', '10:30'),
        entry(6, '10:40', '12:10'),
        entry(0, '12:20', '13:50'),
        // معمل 3 ساعات بيغطي فترتين
        entry(1, '09:00', '12:10', 'LAB'),
      ];
      final periods = timetablePeriods(entries);
      expect(periods.map((p) => p.label), [
        '09:00 - 10:30',
        '10:40 - 12:10',
        '12:20 - 13:50',
      ]);
      expect(periodSpan(entries[3], periods), (0, 1));
      expect(periodSpan(entries[2], periods), (2, 2));
      // ميعاد مش مطابق بيروح لأقرب فترة بيتقاطع معاها
      expect(periodSpan(entry(2, '10:00', '11:00'), periods), (0, 0));
    },
  );
}
