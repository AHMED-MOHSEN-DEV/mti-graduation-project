import 'dart:typed_data';

import '../../../core/files/csv.dart';
import '../../../core/files/xlsx.dart';

/// تصدير التسجيل المعتمد لسيرفر الجامعة (`admin_export_registrations`): صف لكل مادة.
/// أسماء الأعمدة ثابتة بالإنجليزي بشكل Oracle (مش نص واجهة) عشان النظام التاني يقراها من غير تغيير،
/// ونفس الأسماء بتتقبل في استيراد الملفات عندنا.
const registrationExportColumns = [
  ('STUDENT_CODE', 'student_code'),
  ('STUDENT_NAME', 'student_name'),
  ('PROGRAM_CODE', 'program_code'),
  ('REGULATION_CODE', 'regulation_code'),
  ('ACADEMIC_YEAR', 'academic_year'),
  ('TERM', 'term'),
  ('COURSE_CODE', 'course_code'),
  ('COURSE_TITLE', 'course_title'),
  ('CREDITS', 'credits'),
  ('SECTION_NO', 'section_no'),
  ('GROUP_NAME', 'group_name'),
  ('IS_IMPROVEMENT', 'is_improvement'),
  ('STATUS', 'status'),
  ('ADVISOR_CODE', 'advisor_code'),
  ('APPROVED_BY', 'approved_by'),
  ('APPROVED_AT', 'approved_at'),
];

String _cell(String key, Object? value) => switch (value) {
  null => '',
  bool b => b ? 'Y' : 'N',
  _ when key == 'status' => value.toString().toUpperCase(),
  // التاريخ والوقت بتوقيت القاهرة مش مهم هنا: ISO من غير كسور الثانية
  _ when key == 'approved_at' =>
    DateTime.tryParse(value.toString())?.toUtc().toIso8601String().split('.').first ??
        value.toString(),
  _ => value.toString(),
};

/// الجدول: الهيدر وبعده صف لكل مادة.
List<List<String>> registrationExportTable(List<Map<String, dynamic>> rows) => [
  [for (final c in registrationExportColumns) c.$1],
  for (final r in rows)
    [for (final c in registrationExportColumns) _cell(c.$2, r[c.$2])],
];

/// `registrations_2026-2027_term1.xlsx` من أول صف (كلهم نفس الفصل).
String registrationExportFileName(
  List<Map<String, dynamic>> rows,
  String extension,
) {
  final first = rows.firstOrNull;
  final year = (first?['academic_year'] ?? '').toString().replaceAll('/', '-');
  final term = first?['term'];
  final name = [
    'registrations',
    if (year.isNotEmpty) year,
    if (term != null) 'term$term',
  ].join('_');
  return '$name.$extension';
}

Uint8List registrationExportXlsx(List<Map<String, dynamic>> rows) =>
    writeXlsx(registrationExportTable(rows), sheetName: 'REGISTRATIONS');

String registrationExportCsv(List<Map<String, dynamic>> rows) =>
    toCsv(registrationExportTable(rows));
