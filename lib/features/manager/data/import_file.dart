import 'dart:typed_data';

import '../../../core/files/csv.dart';
import '../../../core/files/xlsx.dart';
import '../../../core/l10n/l10n.dart';
import '../../auth/data/user_role.dart';

/// وصف ملف CSV لنوع بيانات: أسماء الأعمدة (إنجليزي وعربي)، المطلوب منها،
/// وترجمة القيم العربي لقيم الداتابيز، ونموذج الملف. القواعد نفسها في الداتابيز؛
/// هنا بس بنوحّد أسماء الأعمدة والقيم.
class ImportSpec {
  const ImportSpec({
    required this.kind,
    required this.templateFile,
    required this.template,
    required this.aliases,
    required this.required,
    this.valueMaps = const {},
    this.normalize = const {},
  });

  /// نوع `sm_import_rows`.
  final String kind;
  /// العنوان والوحدة ("حساب" / "مادة" / "صف"...) والشرح بلغة التطبيق الحالية.
  String get title => switch (kind) {
        'users' => tr.importUsersTitle,
        'courses' => tr.importCoursesTitle,
        'plan' => tr.importPlanTitle,
        'prerequisites' => tr.importPrerequisitesTitle,
        'grades' => tr.importGradesTitle,
        'plan_sheet' => tr.importPlanSheetTitle,
        'timetable' => tr.importTimetableTitle,
        _ => kind,
      };

  String get unit => switch (kind) {
        'users' => tr.importUsersUnit,
        'courses' => tr.importCoursesUnit,
        'plan' => tr.importPlanUnit,
        'prerequisites' => tr.importPrerequisitesUnit,
        'grades' => tr.importGradesUnit,
        'plan_sheet' => tr.importPlanSheetUnit,
        'timetable' => tr.importTimetableUnit,
        _ => kind,
      };

  String get help => switch (kind) {
        'users' => tr.importUsersHelp,
        'courses' => tr.importCoursesHelp,
        'plan' => tr.importPlanHelp,
        'prerequisites' => tr.importPrerequisitesHelp,
        'grades' => tr.importGradesHelp,
        'plan_sheet' => tr.importPlanSheetHelp,
        'timetable' => tr.importTimetableHelp,
        _ => kind,
      };
  final String templateFile;
  final List<List<String>> template;

  /// اسم العمود في الملف (lowercase) ← اسمه في الداتابيز.
  final Map<String, String> aliases;
  final List<String> required;

  /// ترجمة قيم أعمدة معينة (العمود ← {قيمة عربي ← قيمة الداتابيز}).
  final Map<String, Map<String, String>> valueMaps;

  /// تنظيف قيم أعمدة معينة قبل الإرسال (زي السنة 2025-2026 ← 2025/2026).
  final Map<String, String Function(String)> normalize;

  String get templateCsv => toCsv(template);

  /// نفس النموذج كملف Excel.
  String get excelTemplateFile => templateFile.replaceFirst(RegExp(r'\.csv$'), '.xlsx');
  Uint8List get templateXlsx => writeXlsx(template, sheetName: kind);
}

/// الصفوف جاهزة تتبعت للداتابيز، أو سبب إن الملف مش صالح.
class ParsedImport {
  const ParsedImport({this.rows = const [], this.error});

  final List<Map<String, String>> rows;
  final String? error;

  bool get ok => error == null && rows.isNotEmpty;
}

ParsedImport parseCsvWithSpec(ImportSpec spec, String text) =>
    parseTableWithSpec(spec, parseCsv(text));

/// كل الحقول اللي الملف ممكن يحتويها، المطلوب منها الأول.
List<String> specFields(ImportSpec spec) {
  final fields = <String>[...spec.required];
  for (final f in spec.aliases.values) {
    if (!fields.contains(f)) fields.add(f);
  }
  return fields;
}

/// أقصر اسم عربي للحقل في الـ aliases (زي "الكود")، عشان شاشة مطابقة الأعمدة توضح الحقل بالعربي.
String? fieldArabicHint(ImportSpec spec, String field) {
  final arabic = RegExp('[\u0600-\u06FF]');
  String? best;
  for (final e in spec.aliases.entries) {
    if (e.value != field || !arabic.hasMatch(e.key)) continue;
    if (best == null || e.key.length < best.length) best = e.key;
  }
  return best;
}

/// تخمين أي عمود في الملف يقابل أي حقل، من أسماء الأعمدة (إنجليزي أو عربي، كابيتال أو سمول).
Map<String, int> autoMapColumns(ImportSpec spec, List<String> headers) {
  final mapping = <String, int>{};
  for (var i = 0; i < headers.length; i++) {
    final field = spec.aliases[headers[i].trim().toLowerCase()];
    if (field != null && !mapping.containsKey(field)) mapping[field] = i;
  }
  return mapping;
}

/// الحقول المطلوبة اللي ملهاش عمود في [mapping].
List<String> missingFields(ImportSpec spec, Map<String, int> mapping) =>
    [for (final c in spec.required) if (!mapping.containsKey(c)) c];

/// جدول (من CSV أو Excel) أول صف فيه أسماء الأعمدة ← صفوف جاهزة تتبعت للداتابيز.
/// [mapping] (حقل ← رقم العمود) بيتخمن من أسماء الأعمدة لو متحددش.
ParsedImport parseTableWithSpec(
  ImportSpec spec,
  List<List<String>> table, {
  Map<String, int>? mapping,
}) {
  if (table.isEmpty) return ParsedImport(error: tr.csvEmpty);

  final columns = mapping ?? autoMapColumns(spec, table.first);
  final missing = missingFields(spec, columns);
  if (missing.isNotEmpty) {
    return ParsedImport(error: tr.csvMissingColumns(missing.join(tr.csvListJoin)));
  }

  final rows = <Map<String, String>>[];
  for (final raw in table.skip(1)) {
    final row = <String, String>{};
    for (final entry in columns.entries) {
      final i = entry.value;
      var value = i >= 0 && i < raw.length ? raw[i].trim() : '';
      final map = spec.valueMaps[entry.key];
      value = map?[value] ?? map?[value.toLowerCase()] ?? value;
      value = spec.normalize[entry.key]?.call(value) ?? value;
      row[entry.key] = value;
    }
    if (row.values.every((v) => v.isEmpty)) continue;
    rows.add(row);
  }
  if (rows.isEmpty) {
    return ParsedImport(error: tr.csvNoRows);
  }
  return ParsedImport(rows: rows);
}

const _roleValues = {
  'طالب': 'student',
  'مرشد': 'advisor',
  'أدمن': 'admin',
  'ادمن': 'admin',
  'مدير': 'admin',
  'كنترول': 'admin',
  'الكنترول': 'admin',
  'control': 'admin',
  'مرشد أكاديمي': 'advisor',
  'دكتور': 'advisor',
  'معيد': 'assistant',
  'مدرس مساعد': 'assistant',
  'عضو هيئة تدريس': 'advisor',
};

const _phaseValues = {
  'إعدادية': 'preparatory',
  'اعدادية': 'preparatory',
  'إعدادي': 'preparatory',
  'أساسية': 'basic',
  'اساسية': 'basic',
  'أساسي': 'basic',
  'اساسي': 'basic',
  'تخصص': 'specialized',
  'تخصصية': 'specialized',
  'تخصصي': 'specialized',
};

const _requirementValues = {
  'إجبارية': 'compulsory',
  'اجبارية': 'compulsory',
  'اختيارية': 'elective',
};

const _termValues = {
  'خريف': 'fall',
  'ربيع': 'spring',
  'صيف': 'summer',
  'الأول': 'fall',
  'الاول': 'fall',
  'الثاني': 'spring',
  'الصيفي': 'summer',
  'fall': 'fall',
  'spring': 'spring',
  'summer': 'summer',
  // أنظمة كتير بتخزن الترم كرقم: 1 خريف، 2 ربيع، 3 صيف
  '1': 'fall',
  '2': 'spring',
  '3': 'summer',
};

/// 2025-2026 أو 20256 ← 2025/2026، وسنة واحدة 2025 ← 2025/2026.
String normalizeAcademicYear(String v) {
  final t = v.trim().replaceAll(RegExp(r'\s*[-\\_/]\s*'), '/');
  final single = int.tryParse(t);
  if (single != null && t.length == 4) return '$single/${single + 1}';
  return t;
}

const _kindValues = {
  'عادية': 'regular',
  'مشروع تخرج': 'project',
  'تدريب': 'training',
  'صفر ساعات': 'zero_credit',
};

const _boolValues = {'نعم': 'true', 'لا': 'false'};

const usersSpec = ImportSpec(
  kind: 'users',
  templateFile: 'users-template.csv',
  template: [
    ['code', 'name', 'program', 'advisor', 'phone'],
    ['20270001', 'أحمد محمد علي', 'COMM', '90001', '01000000000'],
    ['20270002', 'منى حسن إبراهيم', 'COMM', '', ''],
  ],
  aliases: {
    'student_code': 'code',
    'university_code': 'code',
    'stud_code': 'code',
    'student_id': 'code',
    'user_code': 'code',
    'كود الطالب': 'code',
    'رقم الطالب': 'code',
    'student_name': 'name',
    'stud_name': 'name',
    'name_ar': 'name',
    'arabic_name': 'name',
    'اسم الطالب': 'name',
    'program_code': 'program',
    'major': 'program',
    'major_code': 'program',
    'advisor_code': 'advisor',
    'mobile': 'phone',
    'mobile_no': 'phone',
    'phone_no': 'phone',
    'code': 'code',
    'الكود': 'code',
    'الكود الجامعي': 'code',
    'name': 'name',
    'full_name': 'name',
    'الاسم': 'name',
    'program': 'program',
    'البرنامج': 'program',
    'advisor': 'advisor',
    'المرشد': 'advisor',
    'phone': 'phone',
    'الهاتف': 'phone',
    'الموبايل': 'phone',
    'role': 'role',
    'الدور': 'role',
    'password': 'password',
    'كلمة السر': 'password',
  },
  required: ['code', 'name'],
  valueMaps: {'role': _roleValues},
);

const coursesSpec = ImportSpec(
  kind: 'courses',
  templateFile: 'courses-template.csv',
  template: [
    ['code', 'title', 'credits', 'lecture', 'exercise', 'lab', 'kind', 'counts_in_gpa'],
    ['MATH 101', 'Mathematics (I)', '3', '2', '2', '0', 'regular', 'true'],
    ['STR 1', 'Summer Training (I)', '5', '0', '0', '60', 'training', 'false'],
  ],
  aliases: {
    'course_code': 'code',
    'crs_code': 'code',
    'subject_code': 'code',
    'كود المادة': 'code',
    'كود المقرر': 'code',
    'course_name': 'title',
    'course_title': 'title',
    'crs_name': 'title',
    'اسم المقرر': 'title',
    'credit_hours': 'credits',
    'cr_hrs': 'credits',
    'hours': 'credits',
    'الساعات المعتمدة': 'credits',
    'lecture_hours': 'lecture',
    'lab_hours': 'lab',
    'code': 'code',
    'الكود': 'code',
    'title': 'title',
    'name': 'title',
    'الاسم': 'title',
    'اسم المادة': 'title',
    'credits': 'credits',
    'الساعات': 'credits',
    'lecture': 'lecture',
    'محاضرة': 'lecture',
    'exercise': 'exercise',
    'تمارين': 'exercise',
    'lab': 'lab',
    'معمل': 'lab',
    'kind': 'kind',
    'النوع': 'kind',
    'counts_in_gpa': 'counts_in_gpa',
    'يدخل في المعدل': 'counts_in_gpa',
  },
  required: ['code', 'title', 'credits'],
  valueMaps: {'kind': _kindValues, 'counts_in_gpa': _boolValues},
);

const planSpec = ImportSpec(
  kind: 'plan',
  templateFile: 'plan-template.csv',
  template: [
    ['program', 'course', 'year', 'term', 'phase', 'requirement', 'group'],
    ['COMM', 'MATH 101', '0', '1', 'preparatory', 'compulsory', ''],
    ['COMM', 'HUM 115', '0', '1', 'preparatory', 'elective', 'PREP_HUM'],
  ],
  aliases: {
    'program_code': 'program',
    'course_code': 'course',
    'plan_year': 'year',
    'plan_term': 'term',
    'program': 'program',
    'البرنامج': 'program',
    'course': 'course',
    'المادة': 'course',
    'year': 'year',
    'السنة': 'year',
    'term': 'term',
    'الترم': 'term',
    'phase': 'phase',
    'المرحلة': 'phase',
    'requirement': 'requirement',
    'النوع': 'requirement',
    'group': 'group',
    'المجموعة': 'group',
  },
  required: ['program', 'course'],
  valueMaps: {'phase': _phaseValues, 'requirement': _requirementValues},
);

const prerequisitesSpec = ImportSpec(
  kind: 'prerequisites',
  templateFile: 'prerequisites-template.csv',
  template: [
    // program اختياري: المتطلب لبرنامج معين (فاضي = لكل البرامج اللي المادة فيها)
    ['course', 'prerequisite', 'min_grade', 'program'],
    ['MATH 102', 'MATH 101', 'D', ''],
    ['ELTE 202', 'ELTE 201', 'C', 'COMM'],
  ],
  aliases: {
    'program': 'program',
    'program_code': 'program',
    'البرنامج': 'program',
    'course_code': 'course',
    'prerequisite_code': 'prerequisite',
    'prereq_code': 'prerequisite',
    'pre_course': 'prerequisite',
    'course': 'course',
    'المادة': 'course',
    'prerequisite': 'prerequisite',
    'المتطلب': 'prerequisite',
    'المتطلب السابق': 'prerequisite',
    'min_grade': 'min_grade',
    'التقدير': 'min_grade',
  },
  required: ['course', 'prerequisite'],
);

const gradesSpec = ImportSpec(
  kind: 'grades',
  templateFile: 'grades-template.csv',
  template: [
    ['student', 'course', 'year', 'term', 'grade', 'percent'],
    ['20260001', 'MATH 101', '2025/2026', 'fall', 'B+', '79'],
    ['20260001', 'PHY 107', '2025/2026', 'fall', 'A', ''],
  ],
  aliases: {
    'student_code': 'student',
    'university_code': 'student',
    'stud_code': 'student',
    'كود الطالب': 'student',
    'course_code': 'course',
    'crs_code': 'course',
    'كود المادة': 'course',
    'academic_year': 'year',
    'acad_year': 'year',
    'semester': 'term',
    'term_name': 'term',
    'grade_letter': 'grade',
    'letter_grade': 'grade',
    'mark': 'percent',
    'score': 'percent',
    'الدرجة': 'percent',
    'student': 'student',
    'الطالب': 'student',
    'الكود الجامعي': 'student',
    'course': 'course',
    'المادة': 'course',
    'year': 'year',
    'السنة': 'year',
    'السنة الدراسية': 'year',
    'term': 'term',
    'الترم': 'term',
    'الفصل': 'term',
    'grade': 'grade',
    'التقدير': 'grade',
    'percent': 'percent',
    'النسبة': 'percent',
  },
  required: ['student', 'course', 'year', 'term', 'grade'],
  valueMaps: {'term': _termValues},
  normalize: {'year': normalizeAcademicYear},
);

/// ورقة خطة لائحة كاملة (معالج اللائحة الجديدة): مواد ومجموعات اختيارية ومكان كل مادة ومتطلباتها.
const planSheetSpec = ImportSpec(
  kind: 'plan_sheet',
  templateFile: 'regulation-plan-template.csv',
  template: [
    [
      'type', 'code', 'title', 'credits', 'lecture', 'exercise', 'lab', 'kind',
      'year', 'term', 'group', 'prerequisites', 'min_earned_credits', 'phase',
    ],
    ['group', 'HUM_EL', 'Humanities Electives', '4', '', '', '', '', '', '', '', '', '', 'basic'],
    ['course', 'MATH 101', 'Mathematics I', '3', '2', '2', '0', 'regular', '0', '1', '', '', '', ''],
    ['course', 'MATH 102', 'Mathematics II', '3', '2', '2', '0', 'regular', '0', '2', '', 'MATH 101', '', ''],
    ['course', 'HUM 101', 'Technical Writing', '2', '2', '0', '0', 'regular', '1', '1', 'HUM_EL', '', '', ''],
    ['course', 'HUM 102', 'Ethics', '2', '2', '0', '0', 'regular', '1', '2', 'HUM_EL', '', '', ''],
    ['course', 'GP 401', 'Graduation Project', '3', '', '', '', 'project', '4', '1', '', 'MATH 102', '115', ''],
  ],
  aliases: {
    'type': 'type',
    'النوع': 'type',
    'code': 'code',
    'الكود': 'code',
    'title': 'title',
    'name': 'title',
    'الاسم': 'title',
    'credits': 'credits',
    'الساعات': 'credits',
    'lecture': 'lecture',
    'exercise': 'exercise',
    'lab': 'lab',
    'kind': 'kind',
    'year': 'year',
    'السنة': 'year',
    'term': 'term',
    'الترم': 'term',
    'group': 'group',
    'المجموعة': 'group',
    'prerequisites': 'prerequisites',
    'المتطلبات': 'prerequisites',
    'min_earned_credits': 'min_earned_credits',
    'الساعات المنجزة': 'min_earned_credits',
    'phase': 'phase',
    'المرحلة': 'phase',
  },
  required: ['code', 'title', 'credits'],
  valueMaps: {
    'type': {'مجموعة': 'group', 'مادة': 'course'},
    'kind': _kindValues,
  },
);

/// جدول المحاضرات والسكاشن (الأدمن): صف لكل ميعاد. المجموعة بتبقى شعبة للمادة في الفصل المختار.
/// اليوم والنوع بالعربي أو الإنجليزي بيتفهموا في الداتابيز (`admin_import_timetable`)،
/// والوقت ممكن يبقى في عمود واحد "09:00 - 10:30".
const timetableSpec = ImportSpec(
  kind: 'timetable',
  templateFile: 'timetable-template.csv',
  template: [
    ['group', 'course', 'kind', 'day', 'start', 'end', 'room', 'staff', 'program', 'capacity'],
    ['Communication Phase 3-D', 'ELTE 301', 'lecture', 'Sunday', '09:00', '10:30', 'H101', 'Dr. Ahmed Ali', 'COMM', '60'],
    ['Communication Phase 3-D', 'ELTE 301', 'section', 'Monday', '10:45', '12:15', 'S201', 'Eng. Mona Hassan', 'COMM', ''],
    ['Communication Phase 3-D', 'ELTE 305', 'lab', 'Tuesday', '12:30', '14:00', 'C1 Lab', 'Eng. Omar Adel', 'COMM', ''],
  ],
  aliases: {
    'group': 'group',
    'group_name': 'group',
    'class': 'group',
    'level': 'group',
    'المجموعة': 'group',
    'الدفعة': 'group',
    'course': 'course',
    'course_code': 'course',
    'course_name': 'course',
    'subject': 'course',
    'code': 'course',
    'المادة': 'course',
    'كود المادة': 'course',
    'اسم المادة': 'course',
    'المقرر': 'course',
    'kind': 'kind',
    'type': 'kind',
    'النوع': 'kind',
    'day': 'day',
    'اليوم': 'day',
    'start': 'start',
    'from': 'start',
    'start_time': 'start',
    'time': 'start',
    'من': 'start',
    'البداية': 'start',
    'الوقت': 'start',
    'end': 'end',
    'to': 'end',
    'end_time': 'end',
    'إلى': 'end',
    'الى': 'end',
    'النهاية': 'end',
    'room': 'room',
    'hall': 'room',
    'location': 'room',
    'القاعة': 'room',
    'المكان': 'room',
    'staff': 'staff',
    'instructor': 'staff',
    'doctor': 'staff',
    'lecturer': 'staff',
    'المحاضر': 'staff',
    'الدكتور': 'staff',
    'المدرس': 'staff',
    'program': 'program',
    'program_code': 'program',
    'البرنامج': 'program',
    'section': 'section',
    'section_no': 'section',
    'الشعبة': 'section',
    'capacity': 'capacity',
    'السعة': 'capacity',
  },
  required: ['course', 'day', 'start'],
);

ParsedImport parseUsersCsv(String text) => parseCsvWithSpec(usersSpec, text);

/// نموذج الملف اللي المسئول بينزّله ويملاه.
String usersTemplateCsv() => usersSpec.templateCsv;

/// بيانات الدخول بعد الاستيراد، عشان تتوزع على الطلاب.
String credentialsCsv(Iterable<({String code, String name, String password})> rows) =>
    toCsv([
      ['code', 'name', 'password'],
      for (final r in rows) [r.code, r.name, r.password],
    ]);

/// أدوار الموظفين اللي ممكن تتضاف من التطبيق.
const staffRoles = [
  UserRole.advisor,
  UserRole.assistant,
  UserRole.admin,
  UserRole.systemManager,
];
