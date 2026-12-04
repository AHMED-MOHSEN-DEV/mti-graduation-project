import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:course_registration/core/files/file_gateway.dart';
import 'package:course_registration/core/files/spreadsheet.dart';
import 'package:course_registration/core/files/xlsx.dart';
import 'package:course_registration/features/manager/data/import_file.dart';
import 'package:course_registration/features/manager/presentation/widgets/sheet_mapping.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/manager_harness.dart';
import 'support/nav.dart';

/// ملف بالشكل اللي Excel بيحفظه فعلًا: shared strings، أرقام، خلايا فاضية في النص، وأكتر من ورقة.
Uint8List excelLikeWorkbook(Map<String, List<List<Object>>> sheets) {
  final shared = <String>[];
  int sharedIndex(String s) {
    final i = shared.indexOf(s);
    if (i >= 0) return i;
    shared.add(s);
    return shared.length - 1;
  }

  String col(int i) => String.fromCharCode(65 + i);
  final sheetXml = <String>[];
  for (final rows in sheets.values) {
    final b = StringBuffer(
        '<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"><sheetData>');
    for (var r = 0; r < rows.length; r++) {
      b.write('<row r="${r + 1}">');
      for (var c = 0; c < rows[r].length; c++) {
        final v = rows[r][c];
        final ref = '${col(c)}${r + 1}';
        if (v is num) {
          b.write('<c r="$ref"><v>$v</v></c>');
        } else if ((v as String).isNotEmpty) {
          b.write('<c r="$ref" t="s"><v>${sharedIndex(v)}</v></c>');
        }
      }
      b.write('</row>');
    }
    b.write('</sheetData></worksheet>');
    sheetXml.add(b.toString());
  }

  final names = sheets.keys.toList();
  final workbook = StringBuffer(
      '<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" '
      'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"><sheets>');
  final rels = StringBuffer(
      '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">');
  for (var i = 0; i < names.length; i++) {
    // Excel مش لازم يرتب الملفات زي الأوراق، فالترتيب هنا معكوس عشان نتأكد إننا ماشيين بالـ rels
    final file = 'sheet${names.length - i}.xml';
    workbook.write('<sheet name="${names[i]}" sheetId="${i + 1}" r:id="rId${i + 1}"/>');
    rels.write('<Relationship Id="rId${i + 1}" Type="worksheet" Target="worksheets/$file"/>');
  }
  workbook.write('</sheets></workbook>');
  rels.write('</Relationships>');

  final strings = StringBuffer('<sst xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">');
  for (final s in shared) {
    // نص مقسوم على runs بتنسيقين
    final half = s.length ~/ 2;
    strings.write('<si><r><t>${s.substring(0, half)}</t></r><r><t>${s.substring(half)}</t></r></si>');
  }
  strings.write('</sst>');

  ArchiveFile file(String name, String content) {
    final data = utf8.encode(content);
    return ArchiveFile(name, data.length, data);
  }

  final archive = Archive()
    ..addFile(file('xl/workbook.xml', workbook.toString()))
    ..addFile(file('xl/_rels/workbook.xml.rels', rels.toString()))
    ..addFile(file('xl/sharedStrings.xml', strings.toString()));
  for (var i = 0; i < names.length; i++) {
    archive.addFile(file('xl/worksheets/sheet${names.length - i}.xml', sheetXml[i]));
  }
  return Uint8List.fromList(ZipEncoder().encode(archive));
}

PickedTextFile xlsxFile(String name, Uint8List bytes) =>
    PickedTextFile(name: name, content: '', bytes: bytes);

Future<void> chooseColumn(WidgetTester tester, String field, String column) async {
  final dropdown = find.byKey(Key('import-map-$field'));
  await tester.ensureVisible(dropdown);
  await tester.pumpAndSettle();
  await tester.tap(dropdown);
  await tester.pumpAndSettle();
  await tester.tap(find.text(column).last);
  await tester.pumpAndSettle();
}

void main() {
  group('xlsx', () {
    test('what we write reads back the same, Arabic included', () {
      final rows = [
        ['code', 'name', 'program'],
        ['20270001', 'أحمد محمد <علي> & co', 'COMM'],
        ['20270002', '', 'COMM'],
      ];
      final sheets = readXlsx(writeXlsx(rows, sheetName: 'users', rtl: true));
      expect(sheets.single.name, 'users');
      expect(sheets.single.rows, rows);
    });

    test('a workbook with several sheets keeps their order and names', () {
      final sheets = readXlsx(writeWorkbook(const [
        SheetData('الطلاب', [
          ['code', 'name'],
          ['1', 'أ'],
        ]),
        SheetData('courses', [
          ['code'],
          ['MATH 101'],
        ]),
      ]));
      expect(sheets.map((s) => s.name), ['الطلاب', 'courses']);
      expect(sheets[1].rows.last, ['MATH 101']);
    });

    test('a workbook saved by Excel: shared strings, numbers, gaps and several sheets', () {
      final sheets = readXlsx(excelLikeWorkbook({
        'ملاحظات': [
          ['اقرأ الأول'],
        ],
        'STUDENTS': [
          ['STUDENT_CODE', 'STUDENT_NAME', '', 'GPA'],
          [20270001, 'أحمد علي', '', 3.25],
          ['', '', '', ''],
          [20270002.0, 'منى', 'x', 2],
        ],
      }));
      expect(sheets.map((s) => s.name), ['ملاحظات', 'STUDENTS']);
      expect(sheets[0].rows, [
        ['اقرأ الأول'],
      ]);
      expect(sheets[1].rows, [
        ['STUDENT_CODE', 'STUDENT_NAME', '', 'GPA'],
        ['20270001', 'أحمد علي', '', '3.25'],
        ['20270002', 'منى', 'x', '2'],
      ]);
    });

    test('a file that is not a workbook is rejected with a clear message', () {
      expect(() => readXlsx(Uint8List.fromList(utf8.encode('code,name'))),
          throwsA(isA<XlsxFormatException>()));
      expect(
        () => readSheets(xlsxFile('broken.xlsx', Uint8List.fromList([1, 2, 3]))),
        throwsA(isA<SpreadsheetException>()
            .having((e) => e.message, 'message', contains('.xlsx'))),
      );
      expect(
        () => readSheets(const PickedTextFile(name: 'old.XLS', content: '')),
        throwsA(isA<SpreadsheetException>()
            .having((e) => e.message, 'message', contains('.xls'))),
      );
    });

    test('a CSV file is one sheet named after the file', () {
      final sheets = readSheets(
          const PickedTextFile(name: 'a.csv', content: 'code,name\n1,x\n'));
      expect(sheets.single.name, 'a.csv');
      expect(sheets.single.rows, [
        ['code', 'name'],
        ['1', 'x'],
      ]);
    });
  });

  test('the Electrical timetable sheet (from the faculty PDF) reads with every column', () {
    final bytes = File('docs/timetables/electrical_fall_2026.xlsx').readAsBytesSync();
    final sheet = readSheets(xlsxFile('electrical_fall_2026.xlsx', bytes)).first;
    final parsed = parseTableWithSpec(timetableSpec, sheet.rows);
    expect(parsed.error, isNull);
    expect(parsed.rows, hasLength(308));
    expect(parsed.rows.first.keys,
        containsAll(['group', 'program', 'course', 'kind', 'day', 'start', 'end', 'room', 'staff']));
    expect(parsed.rows.map((r) => r['group']).toSet(), hasLength(21));
  });

  test('a timetable with Arabic headers and one time column maps to the same fields', () {
    final parsed = parseTableWithSpec(timetableSpec, [
      ['المجموعة', 'المادة', 'النوع', 'اليوم', 'الوقت', 'القاعة', 'المحاضر'],
      ['Phase 1-A', 'MATH 101', 'محاضرة', 'الأحد', '09:00 - 10:30', 'H101', 'Dr. X'],
    ]);
    expect(parsed.error, isNull);
    expect(parsed.rows.single, {
      'group': 'Phase 1-A', 'course': 'MATH 101', 'kind': 'محاضرة', 'day': 'الأحد',
      'start': '09:00 - 10:30', 'room': 'H101', 'staff': 'Dr. X',
    });
  });

  group('column matching', () {
    test('columns exported from Oracle are recognised without matching', () {
      final parsed = parseTableWithSpec(usersSpec, [
        ['STUDENT_CODE', 'STUDENT_NAME', 'PROGRAM_CODE', 'MOBILE_NO'],
        ['20270001', 'أحمد', 'COMM', '0100'],
      ]);
      expect(parsed.ok, isTrue);
      expect(parsed.rows.single,
          {'code': '20270001', 'name': 'أحمد', 'program': 'COMM', 'phone': '0100'});

      final courses = parseTableWithSpec(coursesSpec, [
        ['COURSE_CODE', 'COURSE_NAME', 'CREDIT_HOURS'],
        ['MATH 101', 'Math', '3'],
      ]);
      expect(courses.rows.single, {'code': 'MATH 101', 'title': 'Math', 'credits': '3'});
    });

    test('grades: years and term numbers are normalised', () {
      final parsed = parseTableWithSpec(gradesSpec, [
        ['STUDENT_CODE', 'COURSE_CODE', 'ACADEMIC_YEAR', 'SEMESTER', 'GRADE_LETTER'],
        ['1', 'MATH 101', '2024-2025', '1', 'A'],
        ['1', 'MATH 102', '2024 / 2025', 'Spring', 'B'],
        ['1', 'PHY 107', '2025', '3', 'C'],
      ]);
      expect([for (final r in parsed.rows) '${r['year']} ${r['term']}'],
          ['2024/2025 fall', '2024/2025 spring', '2025/2026 summer']);
    });

    test('an explicit mapping wins over the headers', () {
      final table = [
        ['STD_NO', 'FULL_NAME_AR', 'X'],
        ['20270001', 'أحمد', 'COMM'],
      ];
      expect(parseTableWithSpec(usersSpec, table).error, contains('code'));
      final parsed = parseTableWithSpec(usersSpec, table,
          mapping: {'code': 0, 'name': 1, 'program': 2});
      expect(parsed.rows.single, {'code': '20270001', 'name': 'أحمد', 'program': 'COMM'});
    });

    test('the sheet whose columns fit is chosen, otherwise matching opens', () {
      final fits = SheetSelection(usersSpec, const [
        SheetData('notes', [
          ['hello'],
        ]),
        SheetData('data', [
          ['code', 'name'],
          ['1', 'x'],
        ]),
      ]);
      expect(fits.sheet, 1);
      expect(fits.showMapping, isFalse);
      expect(fits.parsed.rows, hasLength(1));

      final unknown = SheetSelection(usersSpec, const [
        SheetData('data', [
          ['a', 'b'],
          ['1', 'x'],
        ]),
      ]);
      expect(unknown.showMapping, isTrue);
      unknown
        ..setColumn('code', 0)
        ..setColumn('name', 1);
      expect(unknown.parsed.rows.single, {'code': '1', 'name': 'x'});
      unknown.setColumn('name', -1);
      expect(unknown.parsed.ok, isFalse);
    });

    test('every field lists the required ones first, with an Arabic hint', () {
      expect(specFields(gradesSpec).take(5), gradesSpec.required);
      expect(fieldArabicHint(usersSpec, 'code'), 'الكود');
      expect(fieldArabicHint(coursesSpec, 'credits'), 'الساعات');
    });

    test('every Excel template reads back into its own example rows', () {
      for (final spec in [usersSpec, coursesSpec, planSpec, prerequisitesSpec, gradesSpec, planSheetSpec]) {
        final sheet = readXlsx(spec.templateXlsx).single;
        expect(spec.excelTemplateFile, endsWith('.xlsx'));
        expect(parseTableWithSpec(spec, sheet.rows).rows.length, spec.template.length - 1,
            reason: spec.kind);
      }
    });
  });

  testWidgets('accounts: an Excel sheet with unknown columns is matched by hand, then imported',
      (tester) async {
    final env = await pumpManagerApp(
      tester,
      size: desktop,
      picked: xlsxFile(
        'students.xlsx',
        excelLikeWorkbook({
          'Sheet1': [
            ['STD_NO', 'FULL_NAME_AR', 'DEPT'],
            [20270001, 'أحمد', 'COMM'],
            [20270002, 'منى', 'COMM'],
          ],
        }),
      ),
    );

    await tester.tap(find.text('استيراد من ملف'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('اختيار ملف'));
    await tester.pumpAndSettle();

    // الأعمدة مش معروفة: المطابقة مفتوحة، ومفيش فحص لحد ما المطلوب يتحدد
    expect(find.byKey(const Key('import-map-code')), findsOneWidget);
    expect(find.byKey(const Key('import-file-error')), findsOneWidget);
    expect(find.byKey(const Key('import-sheet')), findsNothing);
    expect(find.text('فحص الملف'), findsNothing);

    await chooseColumn(tester, 'code', 'STD_NO');
    await chooseColumn(tester, 'name', 'FULL_NAME_AR');
    await chooseColumn(tester, 'program', 'DEPT');
    expect(find.byKey(const Key('import-file-error')), findsNothing);
    expect(find.text('2 حساب'), findsOneWidget);

    await tester.ensureVisible(find.text('فحص الملف'));
    await tester.tap(find.text('فحص الملف'));
    await tester.pumpAndSettle();
    expect(env.repo.calls, ['import(2, dryRun: true)']);
    expect(env.repo.lastRows.first,
        {'code': '20270001', 'name': 'أحمد', 'program': 'COMM'});
  });

  testWidgets('data: the right sheet of an Oracle export is picked, and another can be chosen',
      (tester) async {
    final env = await pumpManagerApp(
      tester,
      size: desktop,
      picked: xlsxFile(
        'oracle_grades.xlsx',
        excelLikeWorkbook({
          'SQL': [
            ['select * from grades'],
          ],
          'Export Worksheet': [
            ['STUDENT_CODE', 'COURSE_CODE', 'ACADEMIC_YEAR', 'SEMESTER', 'GRADE_LETTER'],
            [20260001, 'MATH 101', '2025-2026', 1, 'B+'],
            [20260001, 'PHY 107', '2025-2026', 2, 'A'],
          ],
        }),
      ),
    );
    await openNavTab(tester, 'البيانات');

    await tester.tap(find.byKey(const Key('import-grades')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('اختيار ملف'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('import-sheet')), findsOneWidget);
    expect(find.text('Export Worksheet (2 صف)'), findsOneWidget);
    expect(find.byKey(const Key('import-map-student')), findsNothing);
    expect(find.byKey(const Key('import-file-error')), findsNothing);

    await tester.tap(find.text('فحص الملف'));
    await tester.pumpAndSettle();
    expect(env.repo.calls.last, 'import_rows(grades, 2, dryRun: true)');
    expect(env.repo.lastRows.first, {
      'student': '20260001',
      'course': 'MATH 101',
      'year': '2025/2026',
      'term': 'fall',
      'grade': 'B+',
    });

    // ورقة تانية مش مناسبة: النتيجة القديمة بتتلغي والمطابقة بتتفتح
    await tester.tap(find.byKey(const Key('import-sheet')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('SQL (0 صف)').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('import-valid')), findsNothing);
    expect(find.byKey(const Key('import-map-student')), findsOneWidget);
    expect(find.byKey(const Key('import-file-error')), findsOneWidget);
  });
}
