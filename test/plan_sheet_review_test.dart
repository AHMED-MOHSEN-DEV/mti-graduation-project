import 'dart:io';

import 'package:course_registration/core/files/xlsx.dart';
import 'package:course_registration/features/manager/data/import_file.dart';
import 'package:course_registration/features/manager/data/plan_sheet_review.dart';
import 'package:flutter_test/flutter_test.dart';

List<Map<String, String>> _sheet(String name) {
  final file = File(
    name.contains('_')
        ? 'docs/regulations/regulation_${name}_plan.xlsx'
        : 'docs/regulations/regulation_${name}_communications_plan.xlsx',
  );
  final parsed = parseTableWithSpec(
    planSheetSpec,
    readXlsx(file.readAsBytesSync()).first.rows,
  );
  expect(parsed.error, isNull);
  return parsed.rows;
}

Map<String, String> _course(
  String code, {
  String credits = '3',
  String year = '1',
  String term = '1',
  String group = '',
  String prerequisites = '',
  String kind = 'regular',
}) => {
  'type': 'course',
  'code': code,
  'title': 'T $code',
  'credits': credits,
  'year': year,
  'term': term,
  'group': group,
  'prerequisites': prerequisites,
  'kind': kind,
};

void main() {
  test('the 2007 communications sheet: 77 courses, 171 credits, no errors', () {
    final r = reviewPlanSheet(
      _sheet('2007'),
      fileName: 'regulation_2007_communications_plan.xlsx',
    );
    expect(r.courses, 77);
    expect(r.groups, 6);
    expect(r.planCredits, 171);
    expect(r.trainings, 4);
    expect(r.errors, isEmpty);
    expect(r.guessedYear, 2007);
  });

  test(
    'the 2022 sheet: 160 credits, flags placeholder codes and empty groups',
    () {
      final r = reviewPlanSheet(_sheet('2022'));
      expect(r.courses, 51);
      expect(r.planCredits, 160);
      expect(r.errors, isEmpty);
      final kinds = r.warnings.map((w) => (w.kind, w.code)).toSet();
      expect(kinds, contains((SheetIssueKind.placeholderCode, 'TRN X11')));
      expect(kinds, contains((SheetIssueKind.placeholderCode, 'HUM X41')));
      expect(
        r.warnings.where((w) => w.kind == SheetIssueKind.emptyGroup).length,
        3,
      );
    },
  );

  for (final (file, courses, credits, trainings) in [
    ('2007_control', 77, 171, 4),
    ('2007_bioelectronics', 84, 171, 4),
    ('2022_control', 79, 160, 2),
    ('2022_bioelectronics', 81, 160, 2),
  ]) {
    test('the $file sheet: $courses courses, $credits credits, no errors', () {
      final r = reviewPlanSheet(
        _sheet(file),
        fileName: 'regulation_${file}_plan.xlsx',
      );
      expect(r.courses, courses);
      expect(r.groups, 6);
      expect(r.planCredits, credits);
      expect(r.trainings, trainings);
      expect(r.errors, isEmpty);
      expect(r.guessedYear, int.parse(file.substring(0, 4)));
    });
  }

  test('finds duplicates, unknown groups, cycles and short groups', () {
    final r = reviewPlanSheet([
      {'type': 'group', 'code': 'EL', 'title': 'Electives', 'credits': '6'},
      _course('AB 101', prerequisites: 'AB 103'),
      _course('AB 102', prerequisites: 'AB 101'),
      _course('AB 103', prerequisites: 'AB 102'),
      _course('ab101'),
      _course('AB 104', group: 'NOPE'),
      _course('AB 105', group: 'EL'),
      _course('AB 106', year: '9', credits: 'x'),
      _course('AB 107', prerequisites: 'ZZ 999'),
    ]);
    final errors = r.errors.map((e) => e.kind).toSet();
    expect(
      errors,
      containsAll({
        SheetIssueKind.duplicateCode,
        SheetIssueKind.unknownGroup,
        SheetIssueKind.cycle,
        SheetIssueKind.groupShort,
        SheetIssueKind.badYear,
        SheetIssueKind.badCredits,
      }),
    );
    expect(r.hasErrors, isTrue);
    // متطلب برا الورقة: ملاحظة مش خطأ (ممكن يكون موجود في النظام)
    expect(
      r.warnings.map((w) => w.kind),
      contains(SheetIssueKind.prerequisiteOutside),
    );
    // الدائرة بتتعرض كسلسلة
    expect(
      r.errors.firstWhere((e) => e.kind == SheetIssueKind.cycle).other,
      contains('←'),
    );
  });

  test('a prerequisite placed in the same term or later is flagged', () {
    final r = reviewPlanSheet([
      _course('AB 201', year: '2', term: '1'),
      _course('AB 202', year: '1', term: '2', prerequisites: 'AB 201'),
    ]);
    expect(r.errors, isEmpty);
    expect(r.warnings.single.kind, SheetIssueKind.prerequisiteNotEarlier);
  });

  test(
    'uploading the sample template says so, and the template itself is valid',
    () {
      final parsed = parseTableWithSpec(planSheetSpec, planSheetSpec.template);
      final r = reviewPlanSheet(parsed.rows);
      expect(r.errors.map((e) => e.kind), [SheetIssueKind.sampleTemplate]);
      expect(r.courses, 5);

      // ورقة حقيقية فيها نفس المواد ومعاها غيرها مش نموذج
      final real = reviewPlanSheet([...parsed.rows, _course('ELE 999')]);
      expect(real.errors, isEmpty);
    },
  );
}
