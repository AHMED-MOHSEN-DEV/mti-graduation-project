import 'package:course_registration/core/errors/rejection_messages.dart';
import 'package:course_registration/core/files/file_gateway.dart';
import 'package:course_registration/core/files/xlsx.dart';
import 'package:course_registration/features/auth/data/user_role.dart';
import 'package:course_registration/features/manager/data/catalog_models.dart';
import 'package:course_registration/features/manager/data/import_file.dart';
import 'package:course_registration/features/manager/data/manager_models.dart';
import 'package:course_registration/features/manager/presentation/widgets/new_regulation_wizard.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'support/manager_harness.dart';
import 'support/nav.dart';

Future<ManagerEnv> openRegulations(
  WidgetTester tester, {
  Size size = desktop,
  String result = 'ok',
}) async {
  final env = await pumpManagerApp(tester, size: size, result: result);
  await openNavTab(tester, 'اللوائح');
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

Future<void> pickFromDropdown(
  WidgetTester tester,
  Key key,
  String label,
) async {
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

    final entry = PlanEntry.fromJson(
      planEntryJson(
        hum115,
        requirement: 'elective',
        groupId: 7,
        groupName: 'Humanity & Language',
      ),
    );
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
      20,
    );

    expect(CourseInfo.fromJson(math101).matches('math101'), isTrue);
    expect(CourseInfo.fromJson(math101).matches('physics'), isFalse);
  });

  test('every code returned by the catalog functions has a message', () {
    for (final code in [
      'invalid_code',
      'invalid_name',
      'invalid_value',
      'invalid_kind',
      'invalid_phase',
      'invalid_requirement',
      'invalid_slot',
      'group_required',
      'group_not_found',
      'regulation_not_found',
      'program_not_found',
      'has_programs',
      'has_students',
      'has_courses',
      'has_enrollments',
      'in_use',
      'code_exists',
      'not_allowed',
    ]) {
      expect(rejectionMessages[code], isNotNull, reason: code);
    }
  });

  testWidgets('desktop: regulations list with programs, plan opens beside it', (
    tester,
  ) async {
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

  testWidgets('adding a course to the plan picks it and places it', (
    tester,
  ) async {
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

    expect(env.catalog.calls, [
      'set_plan(1, 5, preparatory, compulsory, null, 2, 1)',
    ]);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('an elective course needs a group before it can be saved', (
    tester,
  ) async {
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

    expect(env.catalog.calls, [
      'set_plan(1, 1, preparatory, elective, 7, 0, 1)',
    ]);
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

  testWidgets('a rejection from the database is shown inside the dialog', (
    tester,
  ) async {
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

  testWidgets('creating a regulation sends the limits, and validates them', (
    tester,
  ) async {
    final env = await openRegulations(tester);

    await tester.tap(find.text('لائحة فاضية'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('reg-code')), 'R2');
    await tester.enterText(
      find.byKey(const Key('reg-name-ar')),
      'لائحة جديدة 2030',
    );
    await tester.enterText(find.byKey(const Key('reg-default')), '15');
    await tester.enterText(find.byKey(const Key('reg-threshold')), '5');
    await tester.tap(inDialog(find.text('حفظ')));
    await tester.pumpAndSettle();
    expect(find.text('رقم من 0 إلى 4'), findsOneWidget);
    expect(env.catalog.calls, isEmpty);

    await tester.enterText(find.byKey(const Key('reg-threshold')), '3.5');
    await tester.tap(inDialog(find.text('حفظ')));
    await tester.pumpAndSettle();
    expect(env.catalog.calls, [
      'save_regulation(null, R2, لائحة جديدة 2030, null, 15, 21, 3.5, 9, warning=2.0, levels=20/40/60/80)',
      'profile(99, credit_hours, null)',
      'grading(99, all, null, null)',
    ]);
  });

  testWidgets('a program can be created under a regulation and is selected', (
    tester,
  ) async {
    final env = await openRegulations(tester);

    await tester.tap(find.text('برنامج جديد'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('program-code')), 'ELEC');
    await tester.enterText(
      find.byKey(const Key('program-name-ar')),
      'هندسة القوى',
    );
    await tester.enterText(find.byKey(const Key('program-name-en')), 'Power');
    await tester.enterText(find.byKey(const Key('program-total')), '165');
    await tester.tap(inDialog(find.text('حفظ')));
    await tester.pumpAndSettle();

    expect(env.catalog.calls, [
      'save_program(null, 1, ELEC, هندسة القوى, 165, 20, null)',
      // قسم واحد بس = البرنامج الجديد بيتحط فيه
      'program_department(99, 1)',
    ]);
    expect(find.text('هندسة القوى'), findsWidgets);
  });

  testWidgets('departments are added from the program form, which picks one', (
    tester,
  ) async {
    final env = await openRegulations(tester);

    await tester.tap(find.text('برنامج جديد'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('manage-departments')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('department-ELEC')), findsOneWidget);
    expect(find.text('ELEC · 1 برنامج'), findsOneWidget);

    await tester.tap(find.byKey(const Key('new-department')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('department-code')), 'civil');
    await tester.enterText(find.byKey(const Key('department-name-ar')), 'الهندسة المدنية');
    await tester.enterText(find.byKey(const Key('department-name-en')), 'Civil Engineering');
    await tester.tap(inDialog(find.text('حفظ')).last);
    await tester.pumpAndSettle();
    expect(env.catalog.calls, ['department(null, civil, الهندسة المدنية, Civil Engineering)']);
    expect(find.byKey(const Key('department-CIVIL')), findsOneWidget);
    await tester.tap(find.text('إغلاق'));
    await tester.pumpAndSettle();

    // البرنامج بيتحط في القسم المختار بعد حفظه
    await tester.tap(find.byKey(const Key('program-department')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('CIVIL · الهندسة المدنية').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('program-code')), 'CIV22');
    await tester.enterText(find.byKey(const Key('program-name-ar')), 'هندسة مدنية');
    await tester.enterText(find.byKey(const Key('program-name-en')), 'Civil');
    await tester.enterText(find.byKey(const Key('program-total')), '160');
    await tester.tap(inDialog(find.text('حفظ')));
    await tester.pumpAndSettle();
    expect(env.catalog.calls.skip(1), [
      'save_program(null, 1, CIV22, هندسة مدنية, 160, 20, null)',
      'program_department(99, 9)',
    ]);
  });

  testWidgets('duplicating a program copies it into a regulation', (
    tester,
  ) async {
    final env = await openRegulations(tester);
    await selectProgram(tester);

    await tester.tap(find.text('نسخ البرنامج'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('duplicate-code')), 'COMM2');
    await tester.tap(inDialog(find.text('نسخ')));
    await tester.pumpAndSettle();

    expect(env.catalog.calls, [
      'duplicate_program(1, 1, COMM2, هندسة الاتصالات)',
    ]);
  });

  testWidgets('deleting the selected program clears the detail pane', (
    tester,
  ) async {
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

    expect(env.catalog.calls, [
      'save_group(null, 1, NEW_G, مجموعة جديدة, basic, 6)',
    ]);
  });

  testWidgets('manager can add and edit courses from the courses tab', (
    tester,
  ) async {
    final env = await pumpManagerApp(tester, size: desktop);
    await openNavTab(tester, 'المواد');

    await tester.tap(find.byTooltip('مادة جديدة'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('course-code')), 'zz 1');
    await tester.enterText(find.byKey(const Key('course-title')), 'New Course');
    await tester.enterText(find.byKey(const Key('course-credits')), '3');
    await tester.tap(inDialog(find.text('حفظ')));
    await tester.pumpAndSettle();
    expect(env.catalog.calls, [
      'save_course(null, zz 1, New Course, 3, 0/0/0, regular, true)',
    ]);

    await tester.tap(find.text('MATH 102').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('تعديل المادة'));
    await tester.pumpAndSettle();
    expect(find.text('تعديل مادة'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('course-title')), 'Maths 2');
    await tester.tap(inDialog(find.text('حفظ')));
    await tester.pumpAndSettle();
    expect(
      env.catalog.calls.last,
      'save_course(2, MATH 102, Maths 2, 3, 2/1/0, regular, true)',
    );

    // شرط الساعات المنجزة بيتحفظ بس لما يتغير
    await tester.tap(find.text('MATH 102').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('تعديل المادة'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('course-min-earned')), '115');
    await tester.tap(inDialog(find.text('حفظ')));
    await tester.pumpAndSettle();
    expect(env.catalog.calls.sublist(env.catalog.calls.length - 2), [
      'save_course(2, MATH 102, Mathematics (II), 3, 2/1/0, regular, true)',
      'min_credits(2, 115)',
    ]);
  });

  testWidgets('the grading rules of a regulation are saved with it', (
    tester,
  ) async {
    final env = await openRegulations(tester);
    await tester.tap(find.text('لائحة فاضية'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('reg-code')), 'R4');
    await tester.enterText(find.byKey(const Key('reg-name-ar')), 'لائحة 2031');
    await tester.enterText(find.byKey(const Key('reg-max-improvements')), '5');
    await tester.tap(inDialog(find.text('حفظ')));
    await tester.pumpAndSettle();
    expect(env.catalog.calls.last, 'grading(99, all, null, 5)');
  });

  test('a regulation reads its grading rules', () {
    final regulation = Regulation.fromJson(
      regulationJson()
        ..['grade_letters'] = ['A', 'B', 'F']
        ..['retake_max_grade'] = 'B+'
        ..['max_improvements'] = 5,
    );
    expect(regulation.gradeLetters, ['A', 'B', 'F']);
    expect(regulation.retakeMaxGrade, 'B+');
    expect(regulation.maxImprovements, 5);
    expect(regulation.gradingLabel, contains('B+'));
    expect(Regulation.fromJson(regulationJson()).gradeLetters, isNull);
  });

  testWidgets(
    'admin manages regulations and courses, but not accounts or data',
    (tester) async {
      final env = await pumpManagerApp(
        tester,
        size: desktop,
        role: UserRole.admin,
      );

      // اللوائح والمواد للأدمن، والحسابات ونقل البيانات لمسئول النظام بس
      expect(
        find.descendant(
          of: find.byType(NavigationRail),
          matching: find.text('اللوائح'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(NavigationRail),
          matching: find.text('الحسابات'),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: find.byType(NavigationRail),
          matching: find.text('البيانات'),
        ),
        findsNothing,
      );

      await openNavTab(tester, 'المواد');
      expect(find.byTooltip('مادة جديدة'), findsOneWidget);
      await tester.tap(find.text('MATH 102').first);
      await tester.pumpAndSettle();
      expect(find.text('تعديل المادة'), findsOneWidget);

      await openNavTab(tester, 'اللوائح');
      expect(find.byKey(const Key('new-regulation-wizard')), findsOneWidget);
      await tester.tap(find.byKey(const Key('publish-1')));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'إخفاء'));
      await tester.pumpAndSettle();
      expect(env.catalog.calls, ['publish(1, false)']);
    },
  );

  testWidgets('admin is sent away from the accounts and data screens', (
    tester,
  ) async {
    await pumpManagerApp(tester, size: desktop, role: UserRole.admin);
    final router = GoRouter.of(tester.element(find.byType(NavigationRail)));
    for (final path in ['/admin/manage/accounts', '/admin/manage/data']) {
      router.go(path);
      await tester.pumpAndSettle();
      expect(router.state.uri.path, isNot(path), reason: path);
    }
    router.go('/admin/manage/regulations');
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/admin/manage/regulations');
  });

  testWidgets('the academic rules of a regulation are sent and checked', (
    tester,
  ) async {
    final env = await openRegulations(tester);
    await tester.tap(find.text('لائحة فاضية'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('reg-code')), 'R3');
    await tester.enterText(find.byKey(const Key('reg-name-ar')), 'لائحة 2030');
    await tester.enterText(find.byKey(const Key('reg-warning')), '1.75');

    // نسب مش تصاعدية: الحفظ بيتوقف والرسالة بتظهر
    await tester.enterText(find.byKey(const Key('reg-level-2')), '15');
    await tester.pumpAndSettle();
    expect(find.text('النسب لازم تكون تصاعدية بين 1 و 99'), findsOneWidget);
    await tester.tap(inDialog(find.text('حفظ')));
    await tester.pumpAndSettle();
    expect(env.catalog.calls, isEmpty);

    await tester.enterText(find.byKey(const Key('reg-level-1')), '25');
    await tester.enterText(find.byKey(const Key('reg-level-2')), '50');
    await tester.enterText(find.byKey(const Key('reg-level-3')), '70');
    await tester.enterText(find.byKey(const Key('reg-level-4')), '85');
    await tester.pumpAndSettle();
    await tester.tap(inDialog(find.text('حفظ')));
    await tester.pumpAndSettle();
    expect(env.catalog.calls, [
      'save_regulation(null, R3, لائحة 2030, null, 18, 21, 3.0, 9, warning=1.75, levels=25/50/70/85)',
      'profile(99, credit_hours, null)',
      'grading(99, all, null, null)',
    ]);
  });

  test('a regulation reads its academic rules, with defaults for old rows', () {
    final regulation = Regulation.fromJson(
      regulationJson()
        ..['warning_gpa_threshold'] = 1.5
        ..['level_thresholds'] = [25, 50, 70, 85],
    );
    expect(regulation.warningGpaThreshold, 1.5);
    expect(regulation.levelThresholds, [25, 50, 70, 85]);
    expect(regulation.rulesLabel, contains('25/50/70/85'));
    final old = Regulation.fromJson(regulationJson());
    expect(old.warningGpaThreshold, 2.0);
    expect(old.levelThresholds, [20, 40, 60, 80]);
  });

  test('regulation limits parse the optional 2022 limits and publication', () {
    final json = regulationJson(published: false)
      ..['max_credits_low'] = 14
      ..['low_gpa_threshold'] = 2.0
      ..['max_credits_summer_low'] = 8;
    final regulation = Regulation.fromJson(json);
    expect(regulation.isPublished, isFalse);
    expect(regulation.limitsLabel, contains('14 لمعدل أقل من 2.00'));
    expect(regulation.limitsLabel, contains('8 لمعدل أقل من 3.00'));
    // صف قديم من غير الأعمدة الجديدة: منشورة وبالحدود العادية بس
    final old = Regulation.fromJson(regulationJson()..remove('is_published'));
    expect(old.isPublished, isTrue);
    expect(old.maxCreditsLow, isNull);
  });

  testWidgets('a regulation can be hidden from students and published again', (
    tester,
  ) async {
    final env = await openRegulations(tester);
    expect(find.byKey(const Key('chip-published')), findsOneWidget);

    await tester.tap(find.byKey(const Key('publish-1')));
    await tester.pumpAndSettle();
    expect(find.textContaining('مش هيشوفوا خطتهم'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'إخفاء'));
    await tester.pumpAndSettle();
    expect(env.catalog.calls, ['publish(1, false)']);
    expect(find.byKey(const Key('chip-draft')), findsOneWidget);

    await tester.tap(find.byKey(const Key('publish-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'نشر'));
    await tester.pumpAndSettle();
    expect(env.catalog.calls.last, 'publish(1, true)');
    expect(find.byKey(const Key('chip-published')), findsOneWidget);
  });

  testWidgets('publishing is refused for a regulation without a plan', (
    tester,
  ) async {
    await openRegulations(tester, result: 'empty_plan');
    await tester.tap(find.byKey(const Key('publish-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'إخفاء'));
    await tester.pumpAndSettle();
    expect(find.text(rejectionMessage('empty_plan')), findsOneWidget);
  });

  group('new regulation wizard', () {
    const sheet =
        'type,code,title,credits,year,term,prerequisites\n'
        'group,UR_EL,Electives,2,3,,\n'
        'course,ZZ 1,First,3,0,1,\n'
        'course,ZZ 2,Second,3,0,2,ZZ 1:C\n';

    Future<ManagerEnv> openWizard(
      WidgetTester tester, {
      String content = sheet,
    }) async {
      final env = await pumpManagerApp(
        tester,
        size: desktop,
        picked: PickedTextFile(name: 'plan.csv', content: content),
      );
      await openNavTab(tester, 'اللوائح');
      await tester.tap(find.byKey(const Key('new-regulation-wizard')));
      await tester.pumpAndSettle();
      return env;
    }

    Future<void> tapVisible(WidgetTester tester, Finder f) async {
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    Future<void> next(WidgetTester tester) =>
        tapVisible(tester, find.byKey(const Key('wiz-next')));

    /// الخطوة الأولى: رفع ورقة الخطة (بتتراجع على طول).
    Future<void> pickSheet(WidgetTester tester) =>
        tapVisible(tester, find.byKey(const Key('wiz-pick')));

    /// بعد الورقة: اللائحة (عدد المواد اتملى من الورقة)، الحدود بقيمها الجاهزة،
    /// البرنامج (الساعات اتملت من الورقة)، والوقوف عند المراجعة.
    Future<void> fillAfterSheet(WidgetTester tester) async {
      await next(tester);
      await tester.enterText(find.byKey(const Key('wiz-reg-code')), 'R2022');
      await tester.enterText(
        find.byKey(const Key('wiz-reg-name')),
        'لائحة 2022',
      );
      await next(tester);
      await next(tester);
      await tester.enterText(find.byKey(const Key('wiz-prog-code')), 'COMM22');
      await tester.enterText(
        find.byKey(const Key('wiz-prog-name-ar')),
        'اتصالات 2022',
      );
      await tester.enterText(
        find.byKey(const Key('wiz-prog-name-en')),
        'Comm 2022',
      );
      await next(tester);
    }

    /// كل الخطوات لحد المراجعة، بالملف.
    Future<void> fillToReview(WidgetTester tester) async {
      await pickSheet(tester);
      await fillAfterSheet(tester);
    }

    testWidgets('checks first, then creates the regulation, program and plan', (
      tester,
    ) async {
      final env = await openWizard(tester);
      await pickSheet(tester);
      // المراجعة على الجهاز: ملخص الورقة، والمجموعة الفاضية ملاحظة مش خطأ
      expect(find.byKey(const Key('wiz-sheet-review')), findsOneWidget);
      expect(
        find.textContaining('2 مادة · 1 مجموعة اختيارية · 8 ساعة تخرج'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('wiz-sheet-errors')), findsNothing);
      expect(find.byKey(const Key('wiz-sheet-warnings')), findsOneWidget);
      await fillAfterSheet(tester);

      await tapVisible(tester, find.byKey(const Key('wiz-check')));
      expect(env.catalog.packageCalls, hasLength(1));
      expect(env.catalog.packageCalls.single['dryRun'], isTrue);
      expect(find.byKey(const Key('wiz-valid')), findsOneWidget);
      expect(find.textContaining('مجموع الساعات 8 من 8'), findsOneWidget);

      await tapVisible(tester, find.byKey(const Key('wiz-create')));
      expect(env.catalog.packageCalls, hasLength(2));
      final call = env.catalog.packageCalls.last;
      expect(call['dryRun'], isFalse);
      expect((call['regulation'] as Map)['code'], 'R2022');
      expect((call['regulation'] as Map)['study_system'], 'credit_hours');
      expect((call['regulation'] as Map)['course_count'], 2);
      expect((call['regulation'] as Map)['max_credits_default'], 18);
      expect((call['regulation'] as Map)['max_credits_low'], isNull);
      expect((call['program'] as Map)['code'], 'COMM22');
      expect((call['program'] as Map)['total_credits'], 8);
      final rows = call['rows'] as List<Map<String, String>>;
      expect(rows.map((r) => r['code']), ['UR_EL', 'ZZ 1', 'ZZ 2']);
      expect(rows.last['prerequisites'], 'ZZ 1:C');
      expect(find.byType(NewRegulationWizard), findsNothing);
      expect(find.textContaining('تم إنشاء اللائحة كمسودة'), findsOneWidget);
    });

    testWidgets('a bad sheet shows the problems and cannot be created', (
      tester,
    ) async {
      final env = await openWizard(tester);
      env.catalog.packageReports.add(
        const ImportReport(
          result: 'ok',
          applied: false,
          dryRun: true,
          total: 3,
          failed: 2,
          planCredits: 6,
          programCredits: 8,
          rows: [
            ImportRowResult(
              row: 2,
              code: 'ZZ 1',
              name: 'First',
              result: 'course_differs',
            ),
            ImportRowResult(
              row: 0,
              code: 'COMM22',
              name: '6 / 8',
              result: 'credits_mismatch',
            ),
          ],
        ),
      );
      await fillToReview(tester);
      await tapVisible(tester, find.byKey(const Key('wiz-check')));

      expect(find.byKey(const Key('wiz-invalid')), findsOneWidget);
      expect(find.text(rejectionMessage('course_differs')), findsOneWidget);
      expect(find.text(rejectionMessage('credits_mismatch')), findsOneWidget);
      expect(find.byKey(const Key('wiz-create')), findsNothing);
      expect(env.catalog.packageCalls, hasLength(1));
    });

    testWidgets('editing a field after the check asks for a new check', (
      tester,
    ) async {
      await openWizard(tester);
      await fillToReview(tester);
      await tapVisible(tester, find.byKey(const Key('wiz-check')));
      expect(find.byKey(const Key('wiz-create')), findsOneWidget);

      // رجوع لخطوة البرنامج من الشريط فوق، وتعديل، وبعدين للمراجعة تاني
      await tapVisible(tester, find.byKey(const Key('wiz-step-3')));
      await tester.enterText(find.byKey(const Key('wiz-credits')), '9');
      await tester.pumpAndSettle();
      await tapVisible(tester, find.byKey(const Key('wiz-step-4')));
      expect(find.byKey(const Key('wiz-create')), findsNothing);
      expect(find.byKey(const Key('wiz-check')), findsOneWidget);
    });

    testWidgets('each step stops on missing fields or file before the server', (
      tester,
    ) async {
      final env = await openWizard(tester);
      // من غير ورقة مفيش تقدم
      await next(tester);
      expect(find.text('اختر ملف ورقة الخطة أولًا'), findsOneWidget);
      expect(find.byKey(const Key('wiz-reg-code')), findsNothing);

      await pickSheet(tester);
      await next(tester);
      await next(tester);
      expect(find.text('مطلوب'), findsWidgets);
      expect(find.byKey(const Key('wiz-reg-code')), findsOneWidget);
      // عدد المواد اتملى من الورقة
      expect(find.text('اتملى من الورقة، راجعه'), findsWidgets);
      expect(find.byKey(const Key('wiz-check')), findsNothing);
      expect(env.catalog.packageCalls, isEmpty);
    });

    testWidgets('the steps bar opens only steps already reached', (
      tester,
    ) async {
      await openWizard(tester);
      await tester.tap(find.byKey(const Key('wiz-step-3')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('wiz-pick')), findsOneWidget);
      expect(find.text('الخطوة 1 من 5'), findsOneWidget);
    });

    testWidgets(
      'a program with its plan under an existing regulation: sheet, program, review',
      (tester) async {
        final env = await pumpManagerApp(
          tester,
          size: desktop,
          picked: PickedTextFile(name: 'plan.csv', content: sheet),
        );
        await openNavTab(tester, 'اللوائح');
        await tapVisible(tester, find.byKey(const Key('program-wizard-1')));

        // 3 خطوات بس: الورقة ← البرنامج ← المراجعة، واسم اللائحة فوق
        expect(find.text('برنامج جديد بخطته'), findsWidgets);
        expect(find.textContaining('الخطوة 1 من 3'), findsOneWidget);
        expect(find.textContaining('تحت لائحة'), findsOneWidget);

        await pickSheet(tester);
        await next(tester);
        // مفيش خطوات اللائحة: على طول بيانات البرنامج، والساعات من الورقة
        expect(find.byKey(const Key('wiz-reg-code')), findsNothing);
        expect(find.byKey(const Key('wiz-prog-code')), findsOneWidget);
        await tester.enterText(find.byKey(const Key('wiz-prog-code')), 'ELEC');
        await tester.enterText(
          find.byKey(const Key('wiz-prog-name-ar')),
          'إلكترونيات',
        );
        await tester.enterText(
          find.byKey(const Key('wiz-prog-name-en')),
          'Electronics',
        );
        await next(tester);
        expect(find.textContaining('الخطوة 3 من 3'), findsOneWidget);

        await tapVisible(tester, find.byKey(const Key('wiz-check')));
        await tapVisible(tester, find.byKey(const Key('wiz-create')));
        expect(env.catalog.packageCalls, hasLength(2));
        final call = env.catalog.packageCalls.last;
        expect(call['regulationId'], 1);
        expect(call.containsKey('regulation'), isFalse);
        expect(call['dryRun'], isFalse);
        expect((call['program'] as Map)['code'], 'ELEC');
        expect((call['program'] as Map)['total_credits'], 8);
        expect(find.byType(NewRegulationWizard), findsNothing);
        expect(find.text('اتعمل البرنامج بخطته'), findsOneWidget);
      },
    );

    testWidgets('a sheet missing required columns is rejected on pick', (
      tester,
    ) async {
      await openWizard(tester, content: 'code,title\nZZ 1,First\n');
      await pickSheet(tester);
      expect(find.byKey(const Key('wiz-file-error')), findsOneWidget);
      expect(find.textContaining('credits'), findsWidgets);
    });

    testWidgets(
      'sheet errors are listed with their rows and block the next step',
      (tester) async {
        await openWizard(
          tester,
          content:
              'type,code,title,credits,year,term,group,prerequisites\n'
              'course,ZZ 1,First,3,0,1,,ZZ 2\n'
              'course,ZZ 2,Second,3,0,2,,ZZ 1\n'
              'course,ZZ 1,Again,3,0,2,NOPE,\n',
        );
        await pickSheet(tester);
        expect(find.byKey(const Key('wiz-sheet-errors')), findsOneWidget);
        expect(find.textContaining('متطلبات دائرية'), findsOneWidget);
        expect(find.textContaining('ZZ 1 متكرر'), findsOneWidget);
        expect(find.text('صف 4'), findsWidgets);
        await next(tester);
        expect(find.byKey(const Key('wiz-reg-code')), findsNothing);
      },
    );

    testWidgets('the template can be downloaded and parses back', (
      tester,
    ) async {
      final env = await openWizard(tester);
      await tapVisible(tester, find.byKey(const Key('wiz-template')));
      final saved = env.files.savedBytes['regulation-plan-template.xlsx'];
      expect(saved, isNotNull);
      expect(
        parseTableWithSpec(planSheetSpec, readXlsx(saved!).single.rows).ok,
        isTrue,
      );
    });
  });
}
