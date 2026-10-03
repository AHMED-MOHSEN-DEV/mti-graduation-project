import '../../../core/files/csv.dart';
import '../../auth/data/user_role.dart';

/// وصف ملف CSV لنوع بيانات: أسماء الأعمدة (إنجليزي وعربي)، المطلوب منها،
/// وترجمة القيم العربي لقيم الداتابيز، ونموذج الملف. القواعد نفسها في الداتابيز؛
/// هنا بس بنوحّد أسماء الأعمدة والقيم.
class ImportSpec {
  const ImportSpec({
    required this.kind,
    required this.title,
    required this.unit,
    required this.help,
    required this.templateFile,
    required this.template,
    required this.aliases,
    required this.required,
    this.valueMaps = const {},
  });

  /// نوع `sm_import_rows`.
  final String kind;
  final String title;

  /// "حساب" / "مادة" / "صف"... بيظهر جنب الأرقام.
  final String unit;
  final String help;
  final String templateFile;
  final List<List<String>> template;

  /// اسم العمود في الملف (lowercase) ← اسمه في الداتابيز.
  final Map<String, String> aliases;
  final List<String> required;

  /// ترجمة قيم أعمدة معينة (العمود ← {قيمة عربي ← قيمة الداتابيز}).
  final Map<String, Map<String, String>> valueMaps;

  String get templateCsv => toCsv(template);
}

/// الصفوف جاهزة تتبعت للداتابيز، أو سبب إن الملف مش صالح.
class ParsedImport {
  const ParsedImport({this.rows = const [], this.error});

  final List<Map<String, String>> rows;
  final String? error;

  bool get ok => error == null && rows.isNotEmpty;
}

ParsedImport parseCsvWithSpec(ImportSpec spec, String text) {
  final table = parseCsv(text);
  if (table.isEmpty) return const ParsedImport(error: 'الملف فارغ');

  final header = [
    for (final h in table.first) spec.aliases[h.trim().toLowerCase()] ?? '',
  ];
  final missing = [
    for (final c in spec.required)
      if (!header.contains(c)) c,
  ];
  if (missing.isNotEmpty) {
    return ParsedImport(
        error: 'الملف ناقص أعمدة مطلوبة: ${missing.join(' و ')}');
  }

  final rows = <Map<String, String>>[];
  for (final raw in table.skip(1)) {
    final row = <String, String>{};
    for (var i = 0; i < header.length; i++) {
      if (header[i].isEmpty) continue;
      var value = i < raw.length ? raw[i].trim() : '';
      value = spec.valueMaps[header[i]]?[value] ?? value;
      row[header[i]] = value;
    }
    if (row.values.every((v) => v.isEmpty)) continue;
    rows.add(row);
  }
  if (rows.isEmpty) {
    return const ParsedImport(error: 'الملف لا يحتوي على أي صفوف بعد الـ header');
  }
  return ParsedImport(rows: rows);
}

const _roleValues = {
  'طالب': 'student',
  'مرشد': 'advisor',
  'منسق': 'coordinator',
  'أدمن': 'admin',
  'ادمن': 'admin',
  'مدير': 'admin',
  'دكتور': 'instructor',
  'عضو هيئة تدريس': 'instructor',
};

const _phaseValues = {
  'إعدادية': 'preparatory',
  'اعدادية': 'preparatory',
  'إعدادي': 'preparatory',
  'أساسية': 'basic',
  'اساسية': 'basic',
  'تخصص': 'specialized',
  'تخصصية': 'specialized',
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
};

const _kindValues = {
  'عادية': 'regular',
  'مشروع تخرج': 'project',
  'تدريب': 'training',
  'صفر ساعات': 'zero_credit',
};

const _boolValues = {'نعم': 'true', 'لا': 'false'};

const usersSpec = ImportSpec(
  kind: 'users',
  title: 'استيراد حسابات من ملف',
  unit: 'حساب',
  help: 'ملف CSV (يمكن حفظه من Excel) أول صف فيه أسماء الأعمدة: '
      'code (الكود) و name (الاسم) مطلوبين، و program (كود البرنامج) '
      'و advisor (كود المرشد) و phone و role و password اختيارية. '
      'الطالب لازم يكون له program. لو سيبت password بتتولّد لكل حساب كلمة سر عشوائية.',
  templateFile: 'users-template.csv',
  template: [
    ['code', 'name', 'program', 'advisor', 'phone'],
    ['20270001', 'أحمد محمد علي', 'COMM', '90001', '01000000000'],
    ['20270002', 'منى حسن إبراهيم', 'COMM', '', ''],
  ],
  aliases: {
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
  title: 'استيراد مواد من ملف',
  unit: 'مادة',
  help: 'أعمدة مطلوبة: code (الكود) و title (الاسم) و credits (الساعات). '
      'اختيارية: lecture و exercise و lab (ساعات المحاضرة والتمارين والمعمل) '
      'و kind (regular / project / training / zero_credit) و counts_in_gpa (true / false). '
      'المادة الموجودة بنفس الكود بتتحدّث بياناتها.',
  templateFile: 'courses-template.csv',
  template: [
    ['code', 'title', 'credits', 'lecture', 'exercise', 'lab', 'kind', 'counts_in_gpa'],
    ['MATH 101', 'Mathematics (I)', '3', '2', '2', '0', 'regular', 'true'],
    ['STR 1', 'Summer Training (I)', '5', '0', '0', '60', 'training', 'false'],
  ],
  aliases: {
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
  title: 'استيراد خطة برنامج من ملف',
  unit: 'مادة',
  help: 'أعمدة مطلوبة: program (كود البرنامج) و course (كود المادة، لازم تكون موجودة). '
      'اختيارية: year (0 = إعدادي، 1 إلى 4 = سنين التخصص) و term (1 أو 2)، لازم يتحددوا مع بعض. '
      'phase (preparatory / basic / specialized) و requirement (compulsory / elective) '
      'و group (كود المجموعة الاختيارية، لازم تكون موجودة). '
      'لو phase فاضي بيتحدد من السنة، و requirement بيبقى elective لو فيه group.',
  templateFile: 'plan-template.csv',
  template: [
    ['program', 'course', 'year', 'term', 'phase', 'requirement', 'group'],
    ['COMM', 'MATH 101', '0', '1', 'preparatory', 'compulsory', ''],
    ['COMM', 'HUM 115', '0', '1', 'preparatory', 'elective', 'PREP_HUM'],
  ],
  aliases: {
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
  title: 'استيراد متطلبات سابقة من ملف',
  unit: 'متطلب',
  help: 'أعمدة مطلوبة: course (المادة) و prerequisite (المتطلب السابق ليها). '
      'اختياري: min_grade (أقل تقدير للنجاح في المتطلب، الافتراضي D). '
      'الداتابيز بترفض أي متطلب دائري.',
  templateFile: 'prerequisites-template.csv',
  template: [
    ['course', 'prerequisite', 'min_grade'],
    ['MATH 102', 'MATH 101', 'D'],
    ['ELTE 202', 'ELTE 201', 'C'],
  ],
  aliases: {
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
  title: 'استيراد درجات الطلاب من ملف',
  unit: 'درجة',
  help: 'أعمدة مطلوبة: student (الكود الجامعي) و course (كود المادة) '
      'و year (السنة الدراسية مثل 2024/2025) و term (fall / spring / summer) '
      'و grade (التقدير مثل A أو B+ أو F). اختياري: percent. '
      'المادة لازم تكون في خطة برنامج الطالب، والفصل بيتعمل لو مش موجود. '
      'المعدل والساعات بيتحسبوا تلقائيًا من الدرجات.',
  templateFile: 'grades-template.csv',
  template: [
    ['student', 'course', 'year', 'term', 'grade', 'percent'],
    ['20260001', 'MATH 101', '2025/2026', 'fall', 'B+', '79'],
    ['20260001', 'PHY 107', '2025/2026', 'fall', 'A', ''],
  ],
  aliases: {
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
);

/// ورقة خطة لائحة كاملة (معالج اللائحة الجديدة): مواد ومجموعات اختيارية ومكان كل مادة ومتطلباتها.
const planSheetSpec = ImportSpec(
  kind: 'plan_sheet',
  title: 'ورقة خطة اللائحة',
  unit: 'صف',
  help: 'ملف CSV فيه صف لكل مادة، وأول صف أسماء الأعمدة. مطلوب: code و title و credits. '
      'year (0 = إعدادي، 1 إلى 4) و term (1 أو 2) مكان المادة في الخطة. '
      'kind (regular / project / training / zero_credit). '
      'prerequisites متطلبات المادة مفصولة بـ ; مع تقدير اختياري بعد : مثل ELE 111;EMP 012:C. '
      'min_earned_credits الحد الأدنى من الساعات المنجزة لتسجيل المادة (مثل مشروع التخرج). '
      'المجموعة الاختيارية صف type = group: code كودها و title اسمها و credits أقل ساعات مطلوبة منها، '
      'والمادة تنتمي لمجموعة بعمود group.',
  templateFile: 'regulation-plan-template.csv',
  template: [
    [
      'type', 'code', 'title', 'credits', 'lecture', 'exercise', 'lab', 'kind',
      'year', 'term', 'group', 'prerequisites', 'min_earned_credits',
    ],
    ['group', 'HUM_EL', 'Humanities Electives', '4', '', '', '', '', '3', '', '', '', ''],
    ['course', 'MATH 101', 'Mathematics I', '3', '2', '2', '0', 'regular', '0', '1', '', '', ''],
    ['course', 'MATH 102', 'Mathematics II', '3', '2', '2', '0', 'regular', '0', '2', '', 'MATH 101', ''],
    ['course', 'GP 401', 'Graduation Project', '3', '', '', '', 'project', '4', '1', '', '', '115'],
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
  },
  required: ['code', 'title', 'credits'],
  valueMaps: {
    'type': {'مجموعة': 'group', 'مادة': 'course'},
    'kind': _kindValues,
  },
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
  UserRole.coordinator,
  UserRole.admin,
  UserRole.instructor,
  UserRole.systemManager,
];
