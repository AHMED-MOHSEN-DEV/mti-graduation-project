import '../../../core/l10n/l10n.dart';

/// برنامج واحد في نطاق الحساب، ولائحته وهل هي منشورة للطلاب.
class ScopeProgram {
  const ScopeProgram({
    required this.id,
    required this.code,
    required this.name,
    required this.regulationCode,
    required this.regulationName,
    required this.published,
    this.departmentId,
    this.departmentCode,
    this.departmentName,
  });

  factory ScopeProgram.fromJson(Map<String, dynamic> json) => ScopeProgram(
        id: json['id'] as int,
        code: json['code'] as String,
        name: json['name'] as String,
        regulationCode: json['regulation_code'] as String,
        regulationName: json['regulation_name'] as String,
        published: json['published'] as bool? ?? true,
        departmentId: json['department_id'] as int?,
        departmentCode: json['department_code'] as String?,
        departmentName: json['department_name'] as String?,
      );

  final int id;
  final String code;
  final String name;
  final String regulationCode;
  final String regulationName;

  /// اللائحة ظاهرة للطلاب؟ (غير منشورة = مسودة عند مسئول النظام).
  final bool published;

  /// القسم (التخصص الرئيسي) اللي البرنامج تبعه؛ null = من غير قسم.
  final int? departmentId;
  final String? departmentCode;
  final String? departmentName;

  String get label => '$code ($regulationCode)';
}

/// البرامج واللوائح اللي الحساب بيشتغل عليها (`my_scope()`): الطالب برنامجه،
/// والمرشد برامج طلابه، والمدرس برامج مواده، والمنسق البرامج المعيّنة له،
/// والأدمن ومسئول النظام كلها ([all]).
class AccountScope {
  const AccountScope({required this.all, required this.programs});

  factory AccountScope.fromJson(Map<String, dynamic> json) => AccountScope(
        all: json['all'] as bool? ?? false,
        programs: [
          for (final p in json['programs'] as List? ?? const [])
            ScopeProgram.fromJson(Map<String, dynamic>.from(p as Map)),
        ],
      );

  final bool all;
  final List<ScopeProgram> programs;

  /// وصف مختصر للنطاق: "كل البرامج" أو أكواد البرامج بلوائحها.
  String get summary => all
      ? tr.allProgramsAndRegulations
      : programs.isEmpty
          ? tr.noPrograms
          : programs.map((p) => p.label).join(' + ');
}
