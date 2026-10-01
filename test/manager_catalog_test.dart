import 'package:course_registration/core/errors/rejection_messages.dart';
import 'package:course_registration/features/auth/data/user_role.dart';
import 'package:course_registration/features/manager/data/catalog_models.dart';
import 'package:course_registration/features/manager/data/manager_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/manager_harness.dart';

Future<ManagerEnv> openRegulations(
  WidgetTester tester, {
  Size size = desktop,
  String result = 'ok',
}) async {
  final env = await pumpManagerApp(tester, size: size, result: result);
  await tester.tap(find.text('اللوائح'));
  await tester.pumpAndSettle();
  return env;
}

Future<void> selectProgram(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('program-1')));
  await tester.pumpAndSettle();
}

Future<void> openPlanCourse(WidgetTester tester, String code) async {
  await tester.tap(find.text(code));
  await tester.pumpAndSettle();
}

Future<void> pickFromDropdown(WidgetTester tester, Key key, String label) async {
  await tester.tap(find.byKey(key));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

void main() {
  test('catalog models parse the rows of their tables', () {
    final regulation = Regulation.fromJson(regulationJson());
    expect(regulation.limitsLabel, contains('18'));
    expect(regulation.limitsLabel, contains('21'));
    expect(regulation.highGpaThreshold, 3.0);

    final entry = PlanEntry.fromJson(planEntryJson(hum115,
        requirement: 'elective', groupId: 7, groupName: 'Humanity & Language'));
    expect(entry.course.code, 'HUM 115');
    expect(entry.isElective, isTrue);
    expect(entry.groupName, 'Humanity & Language');
    expect(entry.planYear, isNull);

    final program = ProgramOption.fromJson(programJson());
    expect(program.regulationId, 1);
    expect(program.minCreditsPerTerm, isNull);
    // الصف القديم من غير الأعمدة الجديدة لسه بيتقرا
    expect(
        ProgramOption.fromJson(const {
          'id': 2,
          'code': 'X',
          'name_ar': 'x',
          'total_credits': 10,
        }).maxMainTerms,
        20);

    expect(CourseInfo.fromJson(math101).matches('math101'), isTrue);
    expect(CourseInfo.fromJson(math101).matches('physics'), isFalse);
  });

  test('every code returned by the catalog functions has a message', () {
    for (final code in [
      'invalid_code', 'invalid_name', 'invalid_value', 'invalid_kind',
      'invalid_phase', 'invalid_requirement', 'invalid_slot', 'group_required',
      'group_not_found', 'regulation_not_found', 'program_not_found',
      'has_programs', 'has_students', 'has_courses', 'has_enrollments',
      'in_use', 'code_exists', 'not_allowed',
    ]) {
      expect(rejectionMessagesAr[code], isNotNull, reason: code);
    }
  });

  testWidgets('desktop: regulations list with programs, plan opens beside it',
      (tester) async {
    await openRegulations(tester);

    expect(find.text('لائحة 2007'), findsOneWidget);
    expect(find.textContaining('الحد الأقصى 18'), findsOneWidget);
    expect(find.text('هندسة الاتصالات'), findsOneWidget);
    expect(find.text('اختر برنامجًا لتعديل خطته'), findsOneWidget);

    await selectProgram(tester);
    // القائمة لسه ظاهرة والخطة جنبها: سنة وترم، ومواد من غير ترم في آخر عمود
    expect(find.byKey(const Key('regulations-list')), findsOneWidget);
    expect(find.text('الإعدادي'), findsOneWidget);
    expect(find.text('أولى تخصص'), findsOneWidget);
    expect(find.text('مواد أخرى'), findsOneWidget);
    expect(find.text('MATH 101'), findsOneWidget);
    expect(find.text('ELTE 201'), findsOneWidget);
    expect(find.text('HUM 115'), findsOneWidget);
    expect(find.text('Humanity & Language'), findsWidgets);
  });

  testWidgets('mobile: the plan opens as its own page', (tester) async {
    await openRegulations(tester, size: mobile);

    await selectProgram(tester);
    expect(find.text('خطة البرنامج'), findsOneWidget);
    expect(find.byKey(const Key('regulations-list')), findsNothing);
    expect(find.text('MATH 101'), findsOneWidget);
    // سنة واحدة في المرة على الموبايل
    expect(find.text('ELTE 201'), findsNothing);
    await tester.tap(find.text('أولى تخصص'));
    await tester.pumpAndSettle();
    expect(find.text('ELTE 201'), findsOneWidget);
  });

  testWidgets('adding a course to the plan picks it and places it',
      (tester) async {
    final env = await openRegulations(tester);
    await selectProgram(tester);

    await tester.tap(find.text('إضافة مادة للخطة'));
    await tester.pumpAndSettle();
    // المواد اللي في الخطة بالفعل مش بتظهر
    expect(inDialog(find.text('ZZ 900')), findsOneWidget);
    expect(inDialog(find.text('MATH 101')), findsNothing);

    await tester.tap(inDialog(find.text('ZZ 900')));
    await tester.pumpAndSettle();
    expect(find.text('إضافة ZZ 900'), findsOneWidget);

    await pickFromDropdown(tester, const Key('plan-year'), 'ثانية تخصص');
    await tester.tap(inDialog(find.text('حفظ')));
    await tester.pumpAndSettle();

    expect(env.catalog.calls,
        ['set_plan(1, 5, preparatory, compulsory, null, 2, 1)']);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('an elective course needs a group before it can be saved',
      (tester) async {
    final env = await openRegulations(tester);
    await selectProgram(tester);

    await openPlanCourse(tester, 'MATH 101');
    expect(find.text('مكان المادة في الخطة'), findsOneWidget);
    await pickFromDropdown(tester, const Key('plan-requirement'), 'اختيارية');

    await tester.tap(inDialog(find.text('حفظ')));
    await tester.pumpAndSettle();
    expect(find.text('اختر المجموعة'), findsOneWidget);
    expect(env.catalog.calls, isEmpty);

    await tester.tap(find.byKey(const Key('plan-group')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('PREP_HUM · Humanity & Language').last);
    await tester.pumpAndSettle();
    await tester.tap(inDialog(find.text('حفظ')));
    await tester.pumpAndSettle();

    expect(env.catalog.calls,
        ['set_plan(1, 1, preparatory, elective, 7, 0, 1)']);
  });

  testWidgets('removing a course from the plan asks first', (tester) async {
    final env = await openRegulations(tester);
    await selectProgram(tester);

    await openPlanCourse(tester, 'MATH 102');
    await tester.tap(inDialog(find.text('حذف')));
    await tester.pumpAndSettle();
    expect(find.text('إزالة من الخطة'), findsOneWidget);
    expect(env.catalog.calls, isEmpty);

    await tester.tap(find.widgetWithText(FilledButton, 'حذف'));
    await tester.pumpAndSettle();
    expect(env.catalog.calls, ['remove_plan(1, 2)']);
  });

  testWidgets('a rejection from the database is shown inside the dialog',
      (tester) async {
    await openRegulations(tester, result: 'has_enrollments');
    await selectProgram(tester);

    await openPlanCourse(tester, 'MATH 102');
    await tester.tap(inDialog(find.text('حذف')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'حذف'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('form-error')), findsOneWidget);
    expect(find.textContaining('مسجلينها'), findsOneWidget);
    expect(find.text('مكان المادة في الخطة'), findsOneWidget);
  });

  testWidgets('creating a regulation sends the limits, and validates them',
      (tester) async {
    final env = await openRegulations(tester);

    await tester.tap(find.text('لائحة جديدة'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('reg-code')), 'R2');
    await tester.enterText(find.byKey(const Key('reg-name-ar')), 'لائحة جديدة 2030');
    await tester.enterText(find.byKey(const Key('reg-default')), '15');
    await tester.enterText(find.byKey(const Key('reg-threshold')), '5');
    await tester.tap(inDialog(find.text('حفظ')));
    await tester.pumpAndSettle();
    expect(find.text('رقم من 0 إلى 4'), findsOneWidget);
    expect(env.catalog.calls, isEmpty);

    await tester.enterText(find.byKey(const Key('reg-threshold')), '3.5');
    await tester.tap(inDialog(find.text('حفظ')));
    await tester.pumpAndSettle();
    expect(env.catalog.calls,
        ['save_regulation(null, R2, لائحة جديدة 2030, null, 15, 21, 3.5, 9)']);
  });

  testWidgets('a program can be created under a regulation and is selected',
      (tester) async {
    final env = await openRegulations(tester);

    await tester.tap(find.text('برنامج جديد'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('program-code')), 'ELEC');
    await tester.enterText(find.byKey(const Key('program-name-ar')), 'هندسة القوى');
    await tester.enterText(find.byKey(const Key('program-name-en')), 'Power');
    await tester.enterText(find.byKey(const Key('program-total')), '165');
    await tester.tap(inDialog(find.text('حفظ')));
    await tester.pumpAndSettle();

    expect(env.catalog.calls, ['save_program(null, 1, ELEC, هندسة القوى, 165, 20, null)']);
    expect(find.text('هندسة القوى'), findsWidgets);
  });

  testWidgets('duplicating a program copies it into a regulation', (tester) async {
    final env = await openRegulations(tester);
    await selectProgram(tester);

    await tester.tap(find.text('نسخ البرنامج'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('duplicate-code')), 'COMM2');
    await tester.tap(inDialog(find.text('نسخ')));
    await tester.pumpAndSettle();

    expect(env.catalog.calls, ['duplicate_program(1, 1, COMM2, هندسة الاتصالات)']);
  });

  testWidgets('deleting the selected program clears the detail pane',
      (tester) async {
    final env = await openRegulations(tester);
    await selectProgram(tester);

    await tester.tap(find.text('تعديل البرنامج'));
    await tester.pumpAndSettle();
    await tester.tap(inDialog(find.text('حذف')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'حذف'));
    await tester.pumpAndSettle();

    expect(env.catalog.calls, ['delete_program(1)']);
    expect(find.text('اختر برنامجًا لتعديل خطته'), findsOneWidget);
    expect(find.byKey(const Key('program-1')), findsNothing);
  });

  testWidgets('elective groups can be listed and added', (tester) async {
    final env = await openRegulations(tester);
    await selectProgram(tester);

    await tester.tap(find.text('المجموعات الاختيارية'));
    await tester.pumpAndSettle();
    expect(inDialog(find.text('Humanity & Language')), findsOneWidget);
    expect(inDialog(find.textContaining('PREP_HUM')), findsOneWidget);

    await tester.tap(find.text('مجموعة جديدة'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('group-code')), 'NEW_G');
    await tester.enterText(find.byKey(const Key('group-name')), 'مجموعة جديدة');
    await tester.enterText(find.byKey(const Key('group-min')), '6');
    await tester.tap(find.widgetWithText(FilledButton, 'حفظ'));
    await tester.pumpAndSettle();

    expect(env.catalog.calls, ['save_group(null, 1, NEW_G, مجموعة جديدة, basic, 6)']);
  });

  testWidgets('manager can add and edit courses from the courses tab',
      (tester) async {
    final env = await pumpManagerApp(tester, size: desktop);
    await tester.tap(find.text('المواد'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('مادة جديدة'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('course-code')), 'zz 1');
    await tester.enterText(find.byKey(const Key('course-title')), 'New Course');
    await tester.enterText(find.byKey(const Key('course-credits')), '3');
    await tester.tap(inDialog(find.text('حفظ')));
    await tester.pumpAndSettle();
    expect(env.catalog.calls, ['save_course(null, zz 1, New Course, 3, 0/0/0, regular, true)']);

    await tester.tap(find.text('MATH 102').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('تعديل المادة'));
    await tester.pumpAndSettle();
    expect(find.text('تعديل مادة'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('course-title')), 'Maths 2');
    await tester.tap(inDialog(find.text('حفظ')));
    await tester.pumpAndSettle();
    expect(env.catalog.calls.last,
        'save_course(2, MATH 102, Maths 2, 3, 2/1/0, regular, true)');
  });

  testWidgets('admin can not add or edit courses, or open the regulations',
      (tester) async {
    await pumpManagerApp(tester, size: desktop, role: UserRole.admin);

    expect(find.text('اللوائح'), findsNothing);
    expect(find.byTooltip('مادة جديدة'), findsNothing);
    await tester.tap(find.text('MATH 102').first);
    await tester.pumpAndSettle();
    expect(find.text('تعديل المادة'), findsNothing);
  });
}
