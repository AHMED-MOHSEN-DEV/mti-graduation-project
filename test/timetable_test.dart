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

StaffSection section(
  int id,
  String code,
  List<Map<String, dynamic>> meetings, {
  int? course,
}) => StaffSection.fromJson({
  ...sectionJson2(id: id, code: code, title: code),
  'course_id': course ?? id + 100,
  'meetings': meetings,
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
      await tester.tap(find.text('الشعب').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('الجدول الأسبوعي'));
      await tester.pumpAndSettle();

      // برنامج واحد بيتختار لوحده، والميعادين المتداخلين في نفس الترم بيتعلموا
      expect(find.byKey(const Key('slot-1-0-09:00')), findsOneWidget);
      expect(
        find.byKey(const Key('slot-2-0-10:00'), skipOffstage: false),
        findsOneWidget,
      );
      expect(find.byKey(const Key('timetable-conflicts')), findsOneWidget);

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
        await tester.tap(find.text('الشعب').last);
        await tester.pumpAndSettle();
        await tester.tap(find.text('الجدول الأسبوعي'));
        await tester.pumpAndSettle();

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

        // حسب البرنامج: محتاج يختار برنامج
        await tester.tap(find.text('حسب البرنامج'));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('timetable-program')), findsOneWidget);
        expect(find.byKey(const Key('timetable-group')), findsNothing);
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
