import 'dart:convert';

import 'package:course_registration/core/errors/rejection_messages.dart';
import 'package:course_registration/core/files/file_gateway.dart';
import 'package:course_registration/core/files/xlsx.dart';
import 'package:course_registration/features/auth/data/user_role.dart';
import 'package:course_registration/features/manager/data/export_file.dart';
import 'package:course_registration/features/manager/data/import_file.dart';
import 'package:course_registration/features/manager/data/manager_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/manager_harness.dart';
import 'support/nav.dart';

Future<ManagerEnv> openData(
  WidgetTester tester, {
  Size size = desktop,
  PickedTextFile? picked,
}) async {
  final env = await pumpManagerApp(tester, size: size, picked: picked);
  await openNavTab(tester, 'البيانات');
  return env;
}

Future<void> pickAndCheck(WidgetTester tester) async {
  await tester.tap(find.text('اختيار ملف'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('فحص الملف'));
  await tester.pumpAndSettle();
}

void main() {
  group('csv specs', () {
    test('Arabic headers and values are translated to the database values', () {
      final courses = parseCsvWithSpec(coursesSpec,
          'الكود,الاسم,الساعات,النوع,يدخل في المعدل\nGRD 1,مشروع,6,مشروع تخرج,لا\n');
      expect(courses.rows.single, {
        'code': 'GRD 1',
        'title': 'مشروع',
        'credits': '6',
        'kind': 'project',
        'counts_in_gpa': 'false',
      });

      final plan = parseCsvWithSpec(planSpec,
          'البرنامج,المادة,السنة,الترم,المرحلة,النوع,المجموعة\nCOMM,HUM 115,0,1,إعدادية,اختيارية,PREP_HUM\n');
      expect(plan.rows.single['phase'], 'preparatory');
      expect(plan.rows.single['requirement'], 'elective');

      final grades = parseCsvWithSpec(gradesSpec,
          'الطالب,المادة,السنة,الترم,التقدير\n20260001,MATH 101,2025/2026,خريف,B+\n');
      expect(grades.rows.single['term'], 'fall');
    });

    test('missing required columns are named in the error', () {
      final parsed = parseCsvWithSpec(gradesSpec, 'student,course\n1,2\n');
      expect(parsed.error, contains('year'));
      expect(parsed.error, contains('term'));
      expect(parsed.error, contains('grade'));
      expect(parseCsvWithSpec(coursesSpec, '').error, isNotNull);
      expect(parseCsvWithSpec(coursesSpec, 'code,title,credits\n').error, isNotNull);
    });

    test('every template parses back into its own example rows', () {
      for (final spec in [usersSpec, coursesSpec, planSpec, prerequisitesSpec, gradesSpec]) {
        final parsed = parseCsvWithSpec(spec, spec.templateCsv);
        expect(parsed.ok, isTrue, reason: spec.kind);
        expect(parsed.rows.length, spec.template.length - 1, reason: spec.kind);
      }
    });
  });

  group('csv export', () {
    test('cells with commas and quotes are escaped and null is empty', () {
      final text = exportCourses.toCsvText(samplePackage['courses']!);
      expect(text, startsWith('code,title,credits,lecture,exercise,lab,kind,counts_in_gpa'));
      expect(text, contains('"Summer, ""Training"""'));
      expect(text, contains('STR 1,'));

      final plan = exportPlan.toCsvText(samplePackage['plan']!);
      expect(plan, contains('COMM,MATH 101,0,1,preparatory,compulsory,\r\n'));
    });

    test('an exported file can be imported again unchanged', () {
      final courses = parseCsvWithSpec(
          coursesSpec, exportCourses.toCsvText(samplePackage['courses']!));
      expect(courses.ok, isTrue);
      expect(courses.rows.last['title'], 'Summer, "Training"');
      expect(courses.rows.last['lab'], '60');
      expect(courses.rows.last['counts_in_gpa'], 'false');

      final grades = parseCsvWithSpec(
          gradesSpec, exportGrades.toCsvText(samplePackage['grades']!));
      expect(grades.rows.single['grade'], 'B+');

      final users = parseCsvWithSpec(
          usersSpec, exportUsers.toCsvText(samplePackage['users']!));
      expect(users.rows.single['program'], 'COMM');
      expect(users.rows.single['advisor'], '90001');
    });

    test('every exported column set matches its import columns', () {
      final specFor = {
        'users': usersSpec,
        'grades': gradesSpec,
        'courses': coursesSpec,
        'plan': planSpec,
        'prerequisites': prerequisitesSpec,
      };
      for (final section in csvExportSections) {
        final spec = specFor[section.id]!;
        for (final column in section.columns) {
          // أعمدة زيادة (زي status) مسموحة، بس الأساسية لازم الاستيراد يعرفها
          if (spec.required.contains(column)) {
            expect(spec.aliases.containsValue(column), isTrue, reason: '${section.id}.$column');
          }
        }
        expect(section.columns.toSet().containsAll(spec.required), isTrue, reason: section.id);
      }
    });
  });

  test('every code returned by the import functions has a message', () {
    for (final code in [
      'course_not_found', 'invalid_semester', 'invalid_package', 'error',
      'not_in_study_plan', 'student_not_found', 'invalid_grade', 'cycle_detected',
    ]) {
      expect(rejectionMessages[code], isNotNull, reason: code);
    }
  });

  testWidgets('admin does not get the data tab', (tester) async {
    await pumpManagerApp(tester, size: desktop, role: UserRole.admin);
    expect(find.text('البيانات'), findsNothing);
  });

  testWidgets('full export saves one JSON file without a BOM', (tester) async {
    final env = await openData(tester);

    await tester.tap(find.byKey(const Key('export-all')));
    await tester.pumpAndSettle();

    expect(env.repo.calls, ['export(catalog+users+grades)']);
    final name = env.files.saved.keys.single;
    expect(name, matches(RegExp(r'^registration-export-\d{4}-\d{2}-\d{2}\.json$')));
    expect(env.files.savedWithBom[name], isFalse);
    final json = jsonDecode(env.files.saved[name]!) as Map<String, dynamic>;
    expect(json['format'], 'mti-registration-export');
    expect((json['courses'] as List), hasLength(2));
    expect((json['users'] as List), hasLength(1));
    expect(find.textContaining('تم حفظ registration-export'), findsOneWidget);
  });

  testWidgets('CSV exports ask only for their own section', (tester) async {
    final env = await openData(tester);

    await tester.tap(find.byKey(const Key('export-grades')));
    await tester.pumpAndSettle();
    expect(env.repo.calls.last, 'export(grades)');
    expect(env.files.saved['grades.csv'],
        startsWith('student,course,year,term,grade,percent\r\n20260001,MATH 101,2025/2026,fall,B+,'));
    expect(env.files.savedWithBom['grades.csv'], isTrue);

    await tester.tap(find.byKey(const Key('export-courses')));
    await tester.pumpAndSettle();
    expect(env.repo.calls.last, 'export(catalog)');
    expect(env.files.saved['courses.csv'], contains('MATH 101,Mathematics (I),3,2,2,0,regular,true'));
  });

  for (final (name, size) in [('mobile', mobile), ('desktop', desktop)]) {
    testWidgets('$name: all export and import buttons are reachable',
        (tester) async {
      await openData(tester, size: size);

      for (final key in [
        'export-all', 'export-users', 'export-grades', 'export-courses',
        'export-plan', 'export-prerequisites', 'import-package', 'import-users',
        'import-courses', 'import-plan', 'import-prerequisites', 'import-grades',
      ]) {
        await tester.ensureVisible(find.byKey(Key(key)));
        expect(find.byKey(Key(key)), findsOneWidget, reason: key);
      }
    });
  }

  testWidgets('package import: check, apply, then save the new passwords',
      (tester) async {
    final env = await openData(
      tester,
      picked: PickedTextFile(
        name: 'export.json',
        content: jsonEncode({
          'format': 'mti-registration-export',
          'version': 1,
          'courses': samplePackage['courses'],
          'users': samplePackage['users'],
        }),
      ),
    );

    await tester.tap(find.byKey(const Key('import-package')));
    await tester.pumpAndSettle();
    await pickAndCheck(tester);
    expect(find.text('3 صف'), findsOneWidget);
    expect(find.byKey(const Key('import-valid')), findsOneWidget);
    expect(find.text('المواد: 2'), findsOneWidget);
    expect(env.repo.calls, ['import_package(dryRun: true)']);

    await tester.tap(find.text('استيراد 3 صف'));
    await tester.pumpAndSettle();
    expect(env.repo.calls.last, 'import_package(dryRun: false)');
    expect(find.byKey(const Key('import-applied')), findsOneWidget);
    expect(find.text('NewPass1234'), findsOneWidget);

    await tester.tap(find.text('حفظ بيانات الدخول'));
    await tester.pumpAndSettle();
    expect(env.files.saved['credentials.csv'], contains('20270001,أحمد,NewPass1234'));
  });

  testWidgets('package import rejects files that are not a package',
      (tester) async {
    for (final (content, message) in [
      ('not json at all', 'الملف مش JSON صالح'),
      ('{"format": "other", "version": 1}', 'ده مش ملف نسخة كاملة من النظام'),
      ('{"format": "mti-registration-export", "version": 1}', 'الملف لا يحتوي على أي بيانات'),
    ]) {
      await openData(tester, picked: PickedTextFile(name: 'x.json', content: content));
      await tester.tap(find.byKey(const Key('import-package')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('اختيار ملف'));
      await tester.pumpAndSettle();

      expect(tester.widget<Text>(find.byKey(const Key('import-file-error'))).data, message);
      expect(find.text('فحص الملف'), findsNothing);

      await tester.tap(find.text('إلغاء'));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('package import with problems lists them and applies nothing',
      (tester) async {
    final env = await openData(
      tester,
      picked: PickedTextFile(
        name: 'export.json',
        content: jsonEncode({
          'format': 'mti-registration-export',
          'version': 1,
          'grades': samplePackage['grades'],
        }),
      ),
    );
    env.repo.packageReport = const ImportReport(
      result: 'ok',
      applied: false,
      dryRun: true,
      total: 1,
      failed: 1,
      sections: {'grades': SectionCount(total: 1, failed: 1)},
      rows: [
        ImportRowResult(
            row: 1,
            code: 'grades · 20260001 / MATH 101',
            name: '2025/2026 fall',
            result: 'not_in_study_plan'),
      ],
    );

    await tester.tap(find.byKey(const Key('import-package')));
    await tester.pumpAndSettle();
    await pickAndCheck(tester);

    expect(find.byKey(const Key('import-invalid')), findsOneWidget);
    expect(find.text('هذه المادة ليست ضمن الخطة الدراسية لبرنامجك'), findsOneWidget);
    expect(find.text('الدرجات: 1 (1 فيها مشاكل)'), findsOneWidget);
    expect(find.textContaining('استيراد 1'), findsNothing);
    expect(env.repo.calls, ['import_package(dryRun: true)']);
  });

  testWidgets('a grades CSV is checked, then imported', (tester) async {
    final env = await openData(
      tester,
      picked: const PickedTextFile(
        name: 'grades.csv',
        content: 'الطالب,المادة,السنة,الترم,التقدير\n'
            '20260001,MATH 101,2025/2026,خريف,B+\n'
            '20260001,PHY 107,2025/2026,خريف,A\n',
      ),
    );

    await tester.tap(find.byKey(const Key('import-grades')));
    await tester.pumpAndSettle();
    await pickAndCheck(tester);
    expect(find.text('2 درجة'), findsOneWidget);
    expect(env.repo.calls, ['import_rows(grades, 2, dryRun: true)']);

    await tester.tap(find.text('استيراد 2 درجة'));
    await tester.pumpAndSettle();
    expect(env.repo.calls.last, 'import_rows(grades, 2, dryRun: false)');
    expect(find.byKey(const Key('import-applied')), findsOneWidget);
    // مفيش كلمات سر هنا، فمفيش زرار حفظ بيانات الدخول
    expect(find.text('حفظ بيانات الدخول'), findsNothing);
  });

  testWidgets('a courses CSV with a bad row shows its number and reason',
      (tester) async {
    final env = await openData(
      tester,
      picked: const PickedTextFile(
        name: 'courses.csv',
        content: 'code,title,credits\nA 1,One,3\nB 2,Two,x\n',
      ),
    );
    env.repo.rowsReport = const ImportReport(
      result: 'ok',
      applied: false,
      dryRun: true,
      total: 2,
      failed: 1,
      rows: [
        ImportRowResult(row: 2, code: 'B 2', name: 'Two', result: 'invalid_value'),
      ],
    );

    await tester.tap(find.byKey(const Key('import-courses')));
    await tester.pumpAndSettle();
    await pickAndCheck(tester);

    expect(find.byKey(const Key('import-invalid')), findsOneWidget);
    expect(inDialog(find.text('2')), findsOneWidget);
    expect(find.text('إحدى القيم المُدخلة غير صالحة'), findsOneWidget);
    expect(find.text('B 2 · Two'), findsOneWidget);
  });

  testWidgets('the template of an import can be downloaded', (tester) async {
    final env = await openData(tester);

    await tester.tap(find.byKey(const Key('import-plan')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('import-template')));
    await tester.pumpAndSettle();

    final sheets = readXlsx(env.files.savedBytes['plan-template.xlsx']!);
    expect(sheets.single.rows.first,
        ['program', 'course', 'year', 'term', 'phase', 'requirement', 'group']);
  });
}
