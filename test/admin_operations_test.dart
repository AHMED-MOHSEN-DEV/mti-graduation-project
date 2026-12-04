import 'package:course_registration/core/files/file_gateway.dart';
import 'package:course_registration/features/admin/data/semester_models.dart';
import 'package:course_registration/features/auth/data/user_role.dart';
import 'package:course_registration/features/coordination/presentation/widgets/approval_detail_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/manager_harness.dart';
import 'support/nav.dart';

Future<ManagerEnv> pumpAdmin(
  WidgetTester tester, {
  Size size = desktop,
  String result = 'ok',
}) =>
    pumpManagerApp(tester, size: size, role: UserRole.admin, result: result);

/// الـ fakes بتاخد كود النتيجة من الـ env، فبنغيره بعد ما التطبيق يفتح.
Future<ManagerEnv> pumpAdminWith(
  WidgetTester tester, {
  Size size = desktop,
  String? operationsResult,
  String? meetingsResult,
}) async {
  final env = await pumpAdmin(tester, size: size);
  if (operationsResult != null) env.operations.result = operationsResult;
  if (meetingsResult != null) env.operations.meetingsResult = meetingsResult;
  return env;
}

/// الزرار ممكن يكون لسه مابتبنيش (ListView كسول)، فبنسكرول لحد ما يظهر.
Future<void> showKey(WidgetTester tester, String key) async {
  await tester.scrollUntilVisible(find.byKey(Key(key)), 200,
      scrollable: find.descendant(of: find.byType(ApprovalDetailView), matching: find.byType(Scrollable)).first);
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

void main() {
  test('suggested semester dates follow the regulation offsets, by calendar days', () {
    final fall = suggestedSemesterDates('fall', DateTime(2027, 10, 1));
    expect(isoDate(fall.registrationOpens), '2027-09-10');
    expect(isoDate(fall.addDeadline), '2027-10-07');
    expect(isoDate(fall.dropDeadline), '2027-10-14');
    expect(isoDate(fall.withdrawDeadline), '2027-12-09');
    expect(isoDate(fall.endsOn), '2028-02-04');

    final spring = suggestedSemesterDates('spring', DateTime(2028, 2, 15));
    expect(isoDate(spring.registrationOpens), '2028-02-08');

    final summer = suggestedSemesterDates('summer', DateTime(2028, 7, 1));
    expect(isoDate(summer.addDeadline), '2028-07-03');
    expect(isoDate(summer.withdrawDeadline), '2028-08-04');
    expect(isoDate(summer.endsOn), '2028-08-26');
    // الأيام بتتحسب بالتقويم، فتغيير التوقيت الصيفي ميأثرش
    for (final start in [DateTime(2028, 3, 20), DateTime(2028, 10, 20)]) {
      final s = suggestedSemesterDates('fall', start);
      expect(s.endsOn.hour, 0);
      expect(s.endsOn.difference(DateTime.utc(start.year, start.month, start.day)).inDays,
          greaterThan(100));
    }
  });

  test('MeetingInput validates 24-hour times', () {
    expect(MeetingInput.validTime('09:00'), isTrue);
    expect(MeetingInput.validTime('23:59'), isTrue);
    expect(MeetingInput.validTime('24:00'), isFalse);
    expect(MeetingInput.validTime('9:00'), isFalse);
    expect(MeetingInput.validTime('09:60'), isFalse);
  });

  group('overview and navigation', () {
    for (final (name, size) in [('mobile', mobile), ('desktop', desktop)]) {
      testWidgets('$name: admin lands on the overview and reaches every tab',
          (tester) async {
        await pumpAdmin(tester, size: size);

        expect(find.text('فصل الخريف 2026/2027'), findsOneWidget);
        for (final tab in ['الاعتماد', 'الفصول', 'الشعب', 'الإنذارات', 'اللوائح', 'المواد', 'الدرجات']) {
          await openNavTab(tester, tab);
          expect(find.byType(Scaffold), findsWidgets, reason: tab);
        }
        await openNavTab(tester, 'نظرة عامة');
        expect(find.text('فصل الخريف 2026/2027'), findsOneWidget);
      });
    }

    testWidgets('the students card opens the students list', (tester) async {
      await pumpAdmin(tester);

      await tester.tap(find.byKey(const Key('stat-students')));
      await tester.pumpAndSettle();
      expect(find.text('20260001'), findsOneWidget);
    });

    testWidgets('the pending approvals count is a badge on the tab', (tester) async {
      await pumpAdmin(tester);
      expect(
          find.descendant(
              of: find.byType(NavigationRail), matching: find.byType(Badge)),
          findsOneWidget);
    });
  });

  group('approvals as admin', () {
    testWidgets('the admin can approve a request', (tester) async {
      final env = await pumpAdmin(tester);
      await openNavTab(tester, 'الاعتماد');

      await tester.tap(find.text('أحمد محسن'));
      await tester.pumpAndSettle();
      await showKey(tester, 'approve');
      await tester.tap(find.byKey(const Key('approve')));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'اعتماد').last);
      await tester.pumpAndSettle();

      expect(env.coordination.calls, ['decide(1, true, null)']);
    });

    testWidgets('mobile: the request opens as a page under the admin path',
        (tester) async {
      final env = await pumpAdmin(tester, size: mobile);
      await openNavTab(tester, 'الاعتماد');

      await tester.tap(find.text('أحمد محسن'));
      await tester.pumpAndSettle();
      expect(find.text('مراجعة الطلب'), findsOneWidget);

      await showKey(tester, 'open-student');
      await tester.tap(find.byKey(const Key('open-student')));
      await tester.pumpAndSettle();
      expect(env.coordination.calls, ['plan(stu-1)']);
    });
  });

  group('warnings', () {
    testWidgets('the admin can record the semester warnings', (tester) async {
      final env = await pumpAdmin(tester);
      await openNavTab(tester, 'الإنذارات');

      expect(find.text('20260001'), findsOneWidget);
      await tester.tap(find.byKey(const Key('record-warnings')));
      await tester.pumpAndSettle();
      expect(env.coordination.calls, isEmpty);
      await tester.tap(find.widgetWithText(FilledButton, 'تسجيل'));
      await tester.pumpAndSettle();

      expect(env.coordination.calls, ['record_warnings(1)']);
      expect(find.text('تم تسجيل 3 إنذار جديد'), findsOneWidget);
    });
  });

  group('semesters', () {
    testWidgets('lists the semesters and marks the current one', (tester) async {
      await pumpAdmin(tester);
      await openNavTab(tester, 'الفصول');

      expect(find.text('فصل الخريف 2026/2027'), findsOneWidget);
      expect(find.text('فصل الربيع 2025/2026'), findsOneWidget);
      expect(find.text('الحالي'), findsOneWidget);
      expect(find.textContaining('آخر موعد للإضافة: 16 أكتوبر 2026'), findsNWidgets(2));
    });

    testWidgets('a new semester gets suggested dates and is saved', (tester) async {
      final env = await pumpAdmin(tester);
      await openNavTab(tester, 'الفصول');

      await tester.tap(find.byKey(const Key('new-semester')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('semester-year')), '2027/2028');
      await tester.enterText(find.byKey(const Key('semester-starts')), '2027-10-01');
      await tester.ensureVisible(find.byKey(const Key('suggest-dates')));
      await tester.tap(find.byKey(const Key('suggest-dates')));
      await tester.pumpAndSettle();
      await tester.tap(inDialog(find.text('حفظ')));
      await tester.pumpAndSettle();

      expect(env.operations.calls, [
        'save_semester(null, 2027/2028, fall, 2027-10-01, 2027-09-10, '
            '2027-10-07, 2027-10-14, 2027-12-09, 2028-02-04, false)',
      ]);
    });

    testWidgets('dates are required and must look like dates', (tester) async {
      final env = await pumpAdmin(tester);
      await openNavTab(tester, 'الفصول');

      await tester.tap(find.byKey(const Key('new-semester')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('semester-year')), '2027/2028');
      await tester.enterText(find.byKey(const Key('semester-starts')), '1/10/2027');
      await tester.tap(inDialog(find.text('حفظ')));
      await tester.pumpAndSettle();

      expect(find.text('التاريخ بصيغة 2026-10-10'), findsWidgets);
      expect(env.operations.calls, isEmpty);
    });

    testWidgets('an existing semester can be made current', (tester) async {
      final env = await pumpAdmin(tester);
      await openNavTab(tester, 'الفصول');

      await tester.tap(find.text('فصل الربيع 2025/2026'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('semester-current')));
      await tester.tap(find.byKey(const Key('semester-current')));
      await tester.pumpAndSettle();
      await tester.tap(inDialog(find.text('حفظ')));
      await tester.pumpAndSettle();

      expect(env.operations.calls.single, startsWith('save_semester(12, 2025/2026, spring,'));
      expect(env.operations.calls.single, endsWith(', true)'));
    });

    testWidgets('invalid dates from the database are explained', (tester) async {
      final env = await pumpAdminWith(tester, operationsResult: 'invalid_dates');
      await openNavTab(tester, 'الفصول');

      await tester.tap(find.text('فصل الربيع 2025/2026'));
      await tester.pumpAndSettle();
      await tester.tap(inDialog(find.text('حفظ')));
      await tester.pumpAndSettle();

      expect(find.textContaining('ترتيب المواعيد غير صحيح'), findsOneWidget);
      expect(env.operations.calls, hasLength(1));
    });

    testWidgets('deleting a semester asks first and explains when it is in use',
        (tester) async {
      final env = await pumpAdminWith(tester, operationsResult: 'in_use');
      await openNavTab(tester, 'الفصول');

      await tester.tap(find.text('فصل الربيع 2025/2026'));
      await tester.pumpAndSettle();
      await tester.tap(inDialog(find.text('حذف')));
      await tester.pumpAndSettle();
      expect(env.operations.calls, isEmpty);
      await tester.tap(find.widgetWithText(FilledButton, 'حذف'));
      await tester.pumpAndSettle();

      expect(env.operations.calls, ['delete_semester(12)']);
      expect(find.textContaining('لا يمكن حذف فصل عليه شعب'), findsOneWidget);
    });
  });

  group('sections', () {
    testWidgets('the semester picker and the capacity list', (tester) async {
      await pumpAdmin(tester);
      await openNavTab(tester, 'الشعب');

      expect(find.byKey(const Key('sections-semester')), findsOneWidget);
      expect(find.text('40 من 40'), findsOneWidget);
      expect(find.text('MATH 101'), findsOneWidget);
    });

    testWidgets('editing a section sends the section, then its meetings',
        (tester) async {
      final env = await pumpAdmin(tester);
      await openNavTab(tester, 'الشعب');

      await tester.tap(find.text('MATH 101'));
      await tester.pumpAndSettle();
      expect(find.text('تعديل شعبة'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('section-capacity')), '45');
      await tester.tap(inDialog(find.text('حفظ')));
      await tester.pumpAndSettle();

      expect(env.operations.calls, [
        'save_section(1, 1, 101, 1, 45, ins-1)',
        'meetings(1, 0 09:00-10:40 lecture A101)',
      ]);
    });

    testWidgets('a new section needs a course, then saves with its meetings',
        (tester) async {
      final env = await pumpAdmin(tester);
      await openNavTab(tester, 'الشعب');

      await tester.tap(find.byKey(const Key('new-section')));
      await tester.pumpAndSettle();
      await tester.tap(inDialog(find.text('حفظ')));
      await tester.pumpAndSettle();
      expect(find.text('اختر المادة'), findsOneWidget);
      expect(env.operations.calls, isEmpty);

      await tester.tap(find.byKey(const Key('pick-course')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('MATH 102'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('section-no')), '2');
      await tester.enterText(find.byKey(const Key('section-capacity')), '30');
      await tester.tap(find.byKey(const Key('add-meeting')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('meeting-start-0')), '09:00');
      await tester.enterText(find.byKey(const Key('meeting-end-0')), '10:40');
      await tester.enterText(find.byKey(const Key('meeting-room-0')), 'B1');
      await tester.tap(inDialog(find.text('حفظ')));
      await tester.pumpAndSettle();

      expect(env.operations.calls, [
        'save_section(null, 1, 2, 2, 30, null)',
        'meetings(77, 0 09:00-10:40 lecture B1)',
      ]);
    });

    testWidgets('an invalid time is rejected before anything is sent',
        (tester) async {
      final env = await pumpAdmin(tester);
      await openNavTab(tester, 'الشعب');

      await tester.tap(find.text('MATH 101'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('meeting-start-0')), '25:00');
      await tester.tap(inDialog(find.text('حفظ')));
      await tester.pumpAndSettle();

      expect(find.text('HH:mm'), findsOneWidget);
      expect(env.operations.calls, isEmpty);
    });

    testWidgets('rejected meetings keep the dialog open; saving again edits the same section',
        (tester) async {
      final env = await pumpAdminWith(tester, meetingsResult: 'room_conflict');
      await openNavTab(tester, 'الشعب');

      await tester.tap(find.byKey(const Key('new-section')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('pick-course')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('MATH 102'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('add-meeting')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('meeting-start-0')), '09:00');
      await tester.enterText(find.byKey(const Key('meeting-end-0')), '10:40');
      await tester.tap(inDialog(find.text('حفظ')));
      await tester.pumpAndSettle();

      expect(find.text('القاعة محجوزة في نفس الوقت لشعبة أخرى'), findsOneWidget);
      expect(find.byType(AlertDialog), findsOneWidget);

      env.operations.meetingsResult = 'ok';
      await tester.tap(inDialog(find.text('حفظ')));
      await tester.pumpAndSettle();

      expect(env.operations.calls, [
        'save_section(null, 1, 2, 1, 40, null)',
        'meetings(77, 0 09:00-10:40 lecture )',
        'save_section(77, 1, 2, 1, 40, null)',
        'meetings(77, 0 09:00-10:40 lecture )',
      ]);
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('a meeting can be removed', (tester) async {
      final env = await pumpAdmin(tester);
      await openNavTab(tester, 'الشعب');

      await tester.tap(find.text('MATH 101'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('meeting-remove-0')));
      await tester.pumpAndSettle();
      await tester.tap(inDialog(find.text('حفظ')));
      await tester.pumpAndSettle();

      expect(env.operations.calls.last, 'meetings(1, )');
    });

    testWidgets('deleting a section asks first', (tester) async {
      final env = await pumpAdminWith(tester, operationsResult: 'has_enrollments');
      await openNavTab(tester, 'الشعب');

      await tester.tap(find.text('MATH 101'));
      await tester.pumpAndSettle();
      await tester.tap(inDialog(find.text('حذف')));
      await tester.pumpAndSettle();
      expect(env.operations.calls, isEmpty);
      await tester.tap(find.widgetWithText(FilledButton, 'حذف'));
      await tester.pumpAndSettle();

      expect(env.operations.calls, ['delete_section(1)']);
      expect(find.textContaining('لا يمكن حذف شعبة فيها طلاب'), findsOneWidget);
    });
  });

  testWidgets('the timetable sheet is checked, then imported into the chosen semester',
      (tester) async {
    final env = await pumpAdmin(tester);
    env.files.picked = const PickedTextFile(
      name: 'electrical_fall_2026.csv',
      content: 'المجموعة,المادة,النوع,اليوم,الوقت,القاعة,المحاضر\n'
          'Phase 1-A,MATH 101,محاضرة,الأحد,09:00 - 10:30,H101,Dr. X\n'
          'Phase 1-A,Engineering Drawng,سكشن,الاثنين,10:45 - 12:15,S201,Eng. Y\n',
    );
    await openNavTab(tester, 'الشعب');

    await tester.tap(find.byKey(const Key('import-timetable')));
    await tester.pumpAndSettle();
    expect(find.text('رفع جدول المحاضرات والسكاشن'), findsOneWidget);
    await tester.tap(find.byKey(const Key('import-toggle')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('اختيار ملف'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('فحص الملف'));
    await tester.pumpAndSettle();

    expect(env.operations.calls,
        ['timetable(1, 2, dry=true, skip=true, MATH 101 الأحد 09:00 - 10:30)']);
    expect(find.byKey(const Key('import-valid')), findsOneWidget);
    expect(find.byKey(const Key('import-notes')), findsOneWidget);
    expect(find.textContaining('اتعرف بالأقرب'), findsOneWidget);
    expect(find.text('شعب جديدة: 1'), findsOneWidget);

    await tester.tap(find.text('استيراد 2 ميعاد'));
    await tester.pumpAndSettle();
    expect(env.operations.calls.last,
        'timetable(1, 2, dry=false, skip=true, MATH 101 الأحد 09:00 - 10:30)');
    expect(find.byKey(const Key('import-applied')), findsOneWidget);
  });

  testWidgets('a course that is not in the system offers to skip its rows and check again',
      (tester) async {
    final env = await pumpAdmin(tester);
    env.files.picked = const PickedTextFile(
      name: 'bio.csv',
      content: 'group,course,day,start,end\n'
          'Bio Phase 1-C,MATH 101,Sunday,09:00,10:30\n'
          'Bio Phase 1-C,Biology,Monday,09:00,10:30\n',
    );
    await openNavTab(tester, 'الشعب');
    await tester.tap(find.byKey(const Key('import-timetable')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('اختيار ملف'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('فحص الملف'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('import-invalid')), findsOneWidget);
    expect(find.text('هذه المادة غير موجودة في الكتالوج'), findsOneWidget);
    await tester.tap(find.byKey(const Key('import-fix-toggle')));
    await tester.pumpAndSettle();

    expect(env.operations.calls, [
      'timetable(1, 2, dry=true, skip=false, MATH 101 Sunday 09:00)',
      'timetable(1, 2, dry=true, skip=true, MATH 101 Sunday 09:00)',
    ]);
    expect(find.byKey(const Key('import-valid')), findsOneWidget);
    expect(find.byKey(const Key('import-fix-toggle')), findsNothing);
  });

  group('editing a meeting from the timetable', () {
    /// الشعب جاية من رفع جدول: MATH 101 و PHY 107 في نفس المجموعة.
    Future<ManagerEnv> openTimetable(WidgetTester tester) async {
      final env = await pumpAdmin(tester);
      for (final i in [0, 1]) {
        env.coordination.sections[i] = {
          ...env.coordination.sections[i],
          'group_name': 'Electrical Phase 1-A',
        };
      }
      await openNavTab(tester, 'الشعب');
      await tester.tap(find.text('الجدول الأسبوعي'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('slot-1-0-09:00')));
      await tester.pumpAndSettle();
      expect(find.text('تعديل الميعاد'), findsOneWidget);
      return env;
    }

    testWidgets('warnings are shown first, then "save anyway" saves', (tester) async {
      final env = await openTimetable(tester);
      await tester.enterText(find.byKey(const Key('meeting-start')), '10:00');
      await tester.enterText(find.byKey(const Key('meeting-end')), '11:30');
      await tester.enterText(find.byKey(const Key('meeting-staff')), 'Dr. X');
      await tester.tap(inDialog(find.text('حفظ')));
      await tester.pumpAndSettle();

      expect(env.operations.calls, ['edit(1 0 09:00 -> course null, 0 10:00-11:30 lecture A101 Dr. X)']);
      expect(find.byKey(const Key('meeting-warnings')), findsOneWidget);
      expect(find.textContaining('متداخل مع PHY 107 في نفس المجموعة'), findsOneWidget);

      await tester.tap(inDialog(find.text('احفظ برضه')));
      await tester.pumpAndSettle();
      expect(env.operations.calls.last,
          'edit(1 0 09:00 -> course null, 0 10:00-11:30 lecture A101 Dr. X, force)');
      expect(find.text('تعديل الميعاد'), findsNothing);
    });

    testWidgets('changing a field after the warnings checks again', (tester) async {
      final env = await openTimetable(tester);
      await tester.tap(inDialog(find.text('حفظ')));
      await tester.pumpAndSettle();
      expect(find.text('احفظ برضه'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('meeting-room')), 'B7');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('meeting-warnings')), findsNothing);
      await tester.tap(inDialog(find.text('حفظ')));
      await tester.pumpAndSettle();
      expect(env.operations.calls.last, isNot(contains('force')));
    });

    testWidgets('a taken room is refused with the course that has it', (tester) async {
      final env = await openTimetable(tester);
      env.operations.editResult =
          const MeetingEditResult(result: 'room_conflict', codes: ['ELE 311']);
      await tester.tap(inDialog(find.text('حفظ')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('form-error')), findsOneWidget);
      expect(find.text('واخدها: ELE 311'), findsOneWidget);
      expect(find.text('تعديل الميعاد'), findsOneWidget);
    });

    testWidgets('an end before the start is caught before sending', (tester) async {
      final env = await openTimetable(tester);
      await tester.enterText(find.byKey(const Key('meeting-end')), '08:00');
      await tester.tap(inDialog(find.text('حفظ')));
      await tester.pumpAndSettle();
      expect(env.operations.calls, isEmpty);
    });

    testWidgets('a lecture shared by several groups is edited for all of them', (tester) async {
      final env = await pumpAdmin(tester);
      final math = env.coordination.sections[0];
      env.coordination.sections[0] = {...math, 'group_name': 'Electrical Phase 1-A'};
      // نفس المحاضرة (نفس المادة والميعاد والقاعة) في مجموعة تانية
      env.coordination.sections.add({
        ...math,
        'section_id': 99,
        'section_no': 2,
        'group_name': 'Electrical Phase 2-A',
      });
      await openNavTab(tester, 'الشعب');
      await tester.tap(find.text('الجدول الأسبوعي'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('slot-1-0-09:00')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('meeting-shared-groups')), findsOneWidget);
      expect(find.textContaining('Electrical Phase 1-A، Electrical Phase 2-A'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('meeting-start')), '10:00');
      await tester.enterText(find.byKey(const Key('meeting-end')), '11:30');
      await tester.tap(inDialog(find.text('حفظ')));
      await tester.pumpAndSettle();
      expect(env.operations.calls.last, endsWith(', shared [99])'));
    });

    testWidgets('"edit the whole section" opens the section form', (tester) async {
      await openTimetable(tester);
      await tester.tap(find.byKey(const Key('meeting-whole-section')));
      await tester.pumpAndSettle();
      expect(find.text('تعديل شعبة'), findsOneWidget);
    });
  });

  group('course equivalents (one timetable for every regulation)', () {
    testWidgets('a suggestion is linked, then unlinked', (tester) async {
      final env = await pumpAdmin(tester);
      await openNavTab(tester, 'الشعب');
      await tester.tap(find.byKey(const Key('course-equivalents')));
      await tester.pumpAndSettle();

      expect(find.text('مفيش مواد مربوطة لسه'), findsOneWidget);
      expect(find.byKey(const Key('suggestion-501')), findsOneWidget);
      expect(find.text('تشابه 91%'), findsOneWidget);
      await tester.tap(find.byKey(const Key('link-501')));
      await tester.pumpAndSettle();

      expect(env.operations.calls, ['equivalent(501, 101)']);
      expect(find.byKey(const Key('linked-501')), findsOneWidget);
      expect(find.byKey(const Key('suggestion-501')), findsNothing);

      await tester.tap(find.byKey(const Key('unlink-501')));
      await tester.pumpAndSettle();
      expect(env.operations.calls.last, 'equivalent(501, null)');
      expect(find.byKey(const Key('linked-501')), findsNothing);
    });

    testWidgets('a refused link is explained', (tester) async {
      final env = await pumpAdmin(tester);
      env.operations.equivalentResult = 'chained';
      await openNavTab(tester, 'الشعب');
      await tester.tap(find.byKey(const Key('course-equivalents')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('link-501')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('equivalents-error')), findsOneWidget);
      expect(find.textContaining('المادة الأصل تابعة لمادة تانية'), findsOneWidget);
    });

    testWidgets('a linked section shows once in its group, under the original', (tester) async {
      final env = await pumpAdmin(tester);
      final sections = env.coordination.sections;
      sections[0] = {
        ...sections[0],
        'group_name': 'Electrical Phase 1-A',
        'linked_codes': ['COMP 113'],
      };
      // شعبة المادة القديمة: نفس الميعاد بالظبط، مربوطة بالأصل
      sections.add({
        ...sections[0],
        'section_id': 9,
        'course_id': 501,
        'code': 'COMP 113',
        'title': 'Computer Programming',
        'linked_to': 1,
        'linked_codes': ['MATH 101'],
      });
      await openNavTab(tester, 'الشعب');
      expect(find.textContaining('بتحضر مع MATH 101'), findsOneWidget);

      await tester.tap(find.text('الجدول الأسبوعي'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('slot-1-0-09:00')), findsOneWidget);
      expect(find.byKey(const Key('slot-9-0-09:00')), findsNothing);
      expect(find.text('ومعاها: COMP 113'), findsOneWidget);
      expect(find.byKey(const Key('timetable-conflicts')), findsNothing);
    });
  });
}
