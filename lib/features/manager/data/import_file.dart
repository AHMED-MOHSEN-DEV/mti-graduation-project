import '../../../core/files/csv.dart';
import '../../auth/data/user_role.dart';

/// أعمدة ملف الحسابات (الاسم العربي والإنجليزي بيتقبلوا).
const _aliases = {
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
};

const _roleAliases = {
  'طالب': 'student',
  'مرشد': 'advisor',
  'منسق': 'coordinator',
  'أدمن': 'admin',
  'ادمن': 'admin',
  'مدير': 'admin',
  'دكتور': 'instructor',
  'عضو هيئة تدريس': 'instructor',
};

/// الصفوف جاهزة تتبعت لـ `sm_import_users`، أو سبب إن الملف مش صالح.
class ParsedImport {
  const ParsedImport({this.rows = const [], this.error});

  final List<Map<String, String>> rows;
  final String? error;

  bool get ok => error == null && rows.isNotEmpty;
}

ParsedImport parseUsersCsv(String text) {
  final table = parseCsv(text);
  if (table.isEmpty) return const ParsedImport(error: 'الملف فارغ');

  final header = [
    for (final h in table.first) _aliases[h.trim().toLowerCase()] ?? '',
  ];
  if (!header.contains('code') || !header.contains('name')) {
    return const ParsedImport(
        error: 'الملف لازم يكون فيه عمودين على الأقل: code (الكود) و name (الاسم)');
  }

  final rows = <Map<String, String>>[];
  for (final raw in table.skip(1)) {
    final row = <String, String>{};
    for (var i = 0; i < header.length; i++) {
      if (header[i].isEmpty) continue;
      var value = i < raw.length ? raw[i].trim() : '';
      if (header[i] == 'role') value = _roleAliases[value] ?? value;
      row[header[i]] = value;
    }
    if (row.values.every((v) => v.isEmpty)) continue;
    rows.add(row);
  }
  if (rows.isEmpty) return const ParsedImport(error: 'الملف لا يحتوي على أي صفوف بعد الـ header');
  return ParsedImport(rows: rows);
}

/// نموذج الملف اللي المسئول بينزّله ويملاه.
String usersTemplateCsv() => toCsv([
      ['code', 'name', 'program', 'advisor', 'phone'],
      ['20270001', 'أحمد محمد علي', 'COMM', '90001', '01000000000'],
      ['20270002', 'منى حسن إبراهيم', 'COMM', '', ''],
    ]);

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
