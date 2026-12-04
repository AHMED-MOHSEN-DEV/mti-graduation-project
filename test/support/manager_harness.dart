import 'dart:typed_data';

import 'package:course_registration/app.dart';
import 'package:course_registration/core/files/file_gateway.dart';
import 'package:course_registration/features/admin/data/operations_repository.dart';
import 'package:course_registration/features/admin/data/semester_models.dart';
import 'package:course_registration/features/admin/providers/admin_providers.dart';
import 'package:course_registration/features/admin/providers/operations_providers.dart';
import 'package:course_registration/features/auth/data/account_scope.dart';
import 'package:course_registration/features/auth/data/user_role.dart';
import 'package:course_registration/features/auth/providers/auth_providers.dart';
import 'package:course_registration/features/coordination/providers/coordination_providers.dart';
import 'package:course_registration/features/courses/providers/courses_providers.dart'
    show ValueController;
import 'package:course_registration/features/manager/data/catalog_models.dart';
import 'package:course_registration/features/manager/data/catalog_repository.dart';
import 'package:course_registration/features/manager/data/manager_models.dart';
import 'package:course_registration/features/manager/data/manager_repository.dart';
import 'package:course_registration/features/manager/providers/catalog_providers.dart';
import 'package:course_registration/features/manager/providers/manager_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../admin_prerequisites_test.dart' show FakeAdminRepository;
import 'coordination_harness.dart' show FakeCoordinationRepository;

const mobile = Size(400, 800);
// ديسكتوب عريض: القائمة والتفاصيل جنب بعض (الأضيق بيعرض لوح واحد، اختباره في list_detail_layout_test)
const desktop = Size(1800, 1000);

Map<String, dynamic> userJson({
  required String id,
  required String code,
  required String name,
  String role = 'student',
  String? status = 'active',
  int? programId = 1,
  String? advisorId,
  String? advisorName,
  int records = 0,
  String? regulationCode,
  List<int> staffPrograms = const [],
}) => {
  'id': id,
  'university_code': code,
  'full_name': name,
  'role': role,
  'phone': null,
  'status': role == 'student' ? status : null,
  'program_id': role == 'student' ? programId : null,
  'program_code': role == 'student' ? 'COMM' : null,
  'advisor_id': advisorId,
  'advisor_name': advisorName,
  'admission_semester': role == 'student' ? 1 : null,
  'record_count': records,
  'regulation_code': regulationCode,
  'staff_program_ids': staffPrograms,
};

/// نسخة صغيرة بنفس شكل اللي بترجعه `sm_export_data`.
final samplePackage = <String, List<Map<String, dynamic>>>{
  'courses': [
    {
      'code': 'MATH 101',
      'title': 'Mathematics (I)',
      'credits': 3,
      'lecture': 2,
      'exercise': 2,
      'lab': 0,
      'kind': 'regular',
      'counts_in_gpa': true,
    },
    {
      'code': 'STR 1',
      'title': 'Summer, "Training"',
      'credits': 5,
      'lecture': 0,
      'exercise': 0,
      'lab': 60,
      'kind': 'training',
      'counts_in_gpa': false,
    },
  ],
  'plan': [
    {
      'program': 'COMM',
      'course': 'MATH 101',
      'year': 0,
      'term': 1,
      'phase': 'preparatory',
      'requirement': 'compulsory',
      'group': null,
    },
  ],
  'prerequisites': [
    {'course': 'MATH 102', 'prerequisite': 'MATH 101', 'min_grade': 'D'},
  ],
  'users': [
    {
      'code': '20260001',
      'name': 'طالب تجريبي 1',
      'role': 'student',
      'program': 'COMM',
      'advisor': '90001',
      'phone': null,
      'status': 'active',
      'admission_year': '2026/2027',
      'admission_term': 'fall',
    },
  ],
  'grades': [
    {
      'student': '20260001',
      'course': 'MATH 101',
      'year': '2025/2026',
      'term': 'fall',
      'grade': 'B+',
      'percent': null,
    },
  ],
};

class FakeManagerRepository implements ManagerRepository {
  /// آخر صفوف اتبعتت للاستيراد (حسابات أو أي نوع تاني).
  List<Map<String, String>> lastRows = const [];

  FakeManagerRepository({this.result = 'ok', this.report});

  /// كود النتيجة اللي بترجعه عمليات الكتابة.
  String result;
  ImportReport? report;
  final calls = <String>[];

  final users = [
    userJson(id: 'adv-1', code: '90001', name: 'مرشد تجريبي', role: 'advisor'),
    userJson(id: 'stu-1', code: '20260001', name: 'طالب تجريبي 1', records: 5),
    userJson(id: 'stu-2', code: '20260002', name: 'طالب تجريبي 2'),
  ];

  @override
  Future<List<ManagedUser>> fetchUsers() async => [
    for (final u in users) ManagedUser.fromJson(u),
  ];

  @override
  Future<AccountResult> createUser({
    required String code,
    required String name,
    required UserRole role,
    int? programId,
    String? advisorId,
    String? phone,
    String? password,
  }) async {
    calls.add(
      'create($code, $name, ${role.dbValue}, $programId, $advisorId, $phone, $password)',
    );
    if (result != 'ok') return AccountResult(result: result);
    users.add(
      userJson(id: 'new-1', code: code, name: name, role: role.dbValue),
    );
    return const AccountResult(
      result: 'ok',
      id: 'new-1',
      password: 'Zx9mK2pQ7w',
    );
  }

  @override
  Future<String> updateUser(
    String userId, {
    String? name,
    String? phone,
    int? programId,
    String? advisorId,
    bool clearAdvisor = false,
    String? status,
  }) async {
    calls.add(
      'update($userId, $name, $phone, $programId, $advisorId, $clearAdvisor, $status)',
    );
    return result;
  }

  @override
  Future<String> setStaffPrograms(String userId, List<int> programIds) async {
    calls.add('staff_programs($userId, ${programIds.join('+')})');
    return result;
  }

  int? advisorCapacity = 2;
  int advisorStudents = 1;

  @override
  Future<List<AdvisorLoad>> fetchAdvisorLoads() async => [
    AdvisorLoad(
      advisorId: 'adv-1',
      universityCode: '90001',
      fullName: 'مرشد تجريبي',
      students: advisorStudents,
      capacity: advisorCapacity,
      programs: const ['COMM'],
    ),
  ];

  @override
  Future<String> setAdvisorCapacity(String userId, int? capacity) async {
    calls.add('capacity($userId, $capacity)');
    if (result == 'ok') advisorCapacity = capacity;
    return result;
  }

  @override
  Future<AssignReport> assignAdvisees(
    String? advisorId,
    List<String> codes, {
    required bool dryRun,
  }) async {
    calls.add('assign($advisorId, ${codes.join('+')}, $dryRun)');
    final rows = [
      for (final c in codes)
        users.where((u) => u['university_code'] == c).firstOrNull,
    ];
    final unknown = [
      for (var i = 0; i < codes.length; i++)
        if (rows[i] == null) codes[i],
    ];
    if (unknown.isNotEmpty) {
      return AssignReport(result: 'unknown_codes', unknown: unknown);
    }
    final fresh = rows.where((u) => u!['advisor_id'] != advisorId).toList();
    final load = advisorStudents + (advisorId == null ? 0 : fresh.length);
    if (advisorId != null &&
        advisorCapacity != null &&
        load > advisorCapacity!) {
      return AssignReport(
        result: 'advisor_full',
        assigned: fresh.length,
        load: load,
        capacity: advisorCapacity,
      );
    }
    if (!dryRun) {
      for (final u in fresh) {
        if (u!['advisor_id'] == 'adv-1') advisorStudents--;
        u['advisor_id'] = advisorId;
        u['advisor_name'] = advisorId == null ? null : 'مرشد تجريبي';
      }
      if (advisorId == 'adv-1') advisorStudents += fresh.length;
    }
    return AssignReport(
      result: 'ok',
      assigned: fresh.length,
      already: rows.length - fresh.length,
      load: load,
      capacity: advisorCapacity,
    );
  }

  @override
  Future<DistributionReport> distributeAdvisees({
    int? programId,
    required bool dryRun,
  }) async {
    calls.add('distribute($dryRun)');
    if (!dryRun) advisorStudents++;
    return DistributionReport(
      result: 'ok',
      dryRun: dryRun,
      assigned: 1,
      remaining: 0,
      rows: const [
        (student: '20260002 طالب تجريبي 2', advisor: '90001 مرشد تجريبي'),
      ],
    );
  }

  /// نتيجة فحص الحذف، وكلمة السر المحفوظة (null = مفيش نسخة).
  String impactResult = 'ok';
  String? savedPassword = 'S4vedPw01';

  @override
  Future<DeleteImpact> fetchDeleteImpact(String userId) async => DeleteImpact(
    result: impactResult,
    grades: 5,
    enrollments: 2,
    advisees: userId == 'adv-1' ? 3 : 0,
  );

  @override
  Future<String> deleteUser(String userId, String confirm) async {
    calls.add('delete($userId, $confirm)');
    if (result == 'ok') users.removeWhere((u) => u['id'] == userId);
    return result;
  }

  @override
  Future<RevealedPassword> revealPassword(String userId) async {
    calls.add('reveal($userId)');
    return savedPassword == null
        ? const RevealedPassword(result: 'no_copy')
        : RevealedPassword(result: 'ok', password: savedPassword);
  }

  @override
  Future<AccountResult> resetPassword(String userId, {String? password}) async {
    calls.add('reset($userId)');
    return result == 'ok'
        ? const AccountResult(result: 'ok', password: 'Rs3tPw0rd9')
        : AccountResult(result: result);
  }

  /// نتيجة ثابتة للاستيراد (بدل النتيجة الافتراضية "كله سليم").
  ImportReport? rowsReport;
  ImportReport? packageReport;

  @override
  Future<Map<String, dynamic>> exportData(List<String> sections) async {
    calls.add('export(${sections.join('+')})');
    const catalog = [
      'regulations',
      'programs',
      'elective_groups',
      'courses',
      'plan',
      'prerequisites',
      'semesters',
    ];
    final keys = {
      for (final s in sections) ...(s == 'catalog' ? catalog : [s]),
    };
    return {
      'format': 'mti-registration-export',
      'version': 1,
      for (final k in keys) k: samplePackage[k] ?? const [],
    };
  }

  @override
  Future<ImportReport> importRows(
    String kind,
    List<Map<String, String>> rows, {
    required bool dryRun,
  }) async {
    lastRows = rows;
    calls.add('import_rows($kind, ${rows.length}, dryRun: $dryRun)');
    return rowsReport ?? _okReport(rows.length, dryRun);
  }

  @override
  Future<ImportReport> importPackage(
    Map<String, dynamic> payload, {
    required bool dryRun,
  }) async {
    calls.add('import_package(dryRun: $dryRun)');
    return packageReport ??
        ImportReport(
          result: 'ok',
          applied: !dryRun,
          dryRun: dryRun,
          total: 3,
          failed: 0,
          sections: const {
            'courses': SectionCount(total: 2, failed: 0),
            'users': SectionCount(total: 1, failed: 0),
          },
          rows: [
            if (!dryRun)
              const ImportRowResult(
                row: 1,
                code: 'users · 20270001',
                name: 'أحمد',
                result: 'ok',
                password: 'NewPass1234',
              ),
          ],
        );
  }

  ImportReport _okReport(int total, bool dryRun) => ImportReport(
    result: 'ok',
    applied: !dryRun,
    dryRun: dryRun,
    total: total,
    failed: 0,
    rows: const [],
  );

  @override
  Future<ImportReport> importUsers(
    List<Map<String, String>> rows, {
    required bool dryRun,
  }) async {
    lastRows = rows;
    calls.add('import(${rows.length}, dryRun: $dryRun)');
    return report ??
        ImportReport(
          result: 'ok',
          applied: !dryRun,
          dryRun: dryRun,
          total: rows.length,
          failed: 0,
          rows: [
            for (final (i, r) in rows.indexed)
              ImportRowResult(
                row: i + 1,
                code: r['code']!,
                name: r['name']!,
                result: 'ok',
                password: dryRun ? null : 'Pw${i}abcdefgh',
              ),
          ],
        );
  }
}

class FakeFileGateway implements FileGateway {
  FakeFileGateway({this.picked});

  PickedTextFile? picked;
  final saved = <String, String>{};

  @override
  Future<PickedTextFile?> pickTextFile({
    required List<String> extensions,
  }) async => picked;

  @override
  Future<bool> saveTextFile({
    required String fileName,
    required String content,
    String mimeType = 'text/csv',
    bool bom = true,
  }) async {
    saved[fileName] = content;
    savedWithBom[fileName] = bom;
    return true;
  }

  final savedWithBom = <String, bool>{};

  /// الملفات الثنائية اللي اتحفظت (نماذج Excel مثلًا).
  final savedBytes = <String, Uint8List>{};

  @override
  Future<bool> saveBinaryFile({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
  }) async {
    savedBytes[fileName] = bytes;
    return true;
  }
}

final _session = Session(
  accessToken: 'test',
  tokenType: 'bearer',
  user: const User(
    id: 'mgr-1',
    appMetadata: {},
    userMetadata: {},
    aud: 'authenticated',
    createdAt: '2026-01-01T00:00:00Z',
  ),
);

/// لائحة وبرنامجين وخطة صغيرة، بنفس شكل اللي بيرجع من الجداول بالظبط.
Map<String, dynamic> regulationJson({
  int id = 1,
  String code = 'R2007',
  String nameAr = 'لائحة 2007',
  bool published = true,
}) => {
  'id': id,
  'code': code,
  'name_ar': nameAr,
  'name_en': null,
  'effective_year': 2007,
  'max_credits_default': 18,
  'max_credits_high': 21,
  'high_gpa_threshold': 3.0,
  'max_credits_summer': 9,
  'is_published': published,
};

Map<String, dynamic> programJson({
  int id = 1,
  int regulationId = 1,
  String code = 'COMM',
  String nameAr = 'هندسة الاتصالات',
  int? departmentId = 1,
}) => {
  'id': id,
  'regulation_id': regulationId,
  'code': code,
  'name_ar': nameAr,
  'name_en': 'Communications',
  'total_credits': 171,
  'max_main_terms': 20,
  'min_credits_per_term': null,
  'department_id': departmentId,
};

Map<String, dynamic> courseJson(
  int id,
  String code,
  String title, {
  int credits = 3,
}) => {
  'id': id,
  'code': code,
  'title': title,
  'credits': credits,
  'lecture_hours': 2,
  'exercise_hours': 1,
  'lab_hours': 0,
  'kind': 'regular',
  'counts_in_gpa': true,
};

Map<String, dynamic> planEntryJson(
  Map<String, dynamic> course, {
  int programId = 1,
  String phase = 'preparatory',
  String requirement = 'compulsory',
  int? groupId,
  String? groupName,
  int? year,
  int? term,
}) => {
  'program_id': programId,
  'course_id': course['id'],
  'phase': phase,
  'requirement': requirement,
  'elective_group_id': groupId,
  'plan_year': year,
  'plan_term': term,
  'courses': course,
  'elective_groups': groupName == null ? null : {'name': groupName},
};

final math101 = courseJson(1, 'MATH 101', 'Mathematics (I)');
final math102 = courseJson(2, 'MATH 102', 'Mathematics (II)');
final elte201 = courseJson(3, 'ELTE 201', 'Mathematics (III)');
final hum115 = courseJson(4, 'HUM 115', 'History of Engineering', credits: 2);
final spare = courseJson(5, 'ZZ 900', 'Spare Course');

class FakeCatalogRepository implements CatalogRepository {
  FakeCatalogRepository({this.result = 'ok'});

  /// كود النتيجة اللي بترجعه عمليات الكتابة.
  String result;
  final calls = <String>[];

  final regulations = [regulationJson()];
  final programs = [programJson()];
  final departments = [
    {'id': 1, 'code': 'ELEC', 'name_ar': 'الهندسة الكهربائية', 'name_en': 'Electrical Engineering'},
  ];
  final courses = [math101, math102, elte201, hum115, spare];
  final groups = [
    {
      'id': 7,
      'program_id': 1,
      'code': 'PREP_HUM',
      'name': 'Humanity & Language',
      'phase': 'preparatory',
      'min_credits': 4,
    },
  ];
  late final plan = [
    planEntryJson(math101, year: 0, term: 1),
    planEntryJson(math102, year: 0, term: 2),
    planEntryJson(elte201, phase: 'basic', year: 1, term: 1),
    planEntryJson(
      hum115,
      requirement: 'elective',
      groupId: 7,
      groupName: 'Humanity & Language',
    ),
  ];

  @override
  Future<List<Regulation>> fetchRegulations() async => [
    for (final r in regulations) Regulation.fromJson(r),
  ];

  @override
  Future<List<ProgramOption>> fetchPrograms() async => [
    for (final p in programs) ProgramOption.fromJson(p),
  ];

  @override
  Future<List<Department>> fetchDepartments() async => [
    for (final d in departments) Department.fromJson(d),
  ];

  @override
  Future<SaveResult> saveDepartment({
    int? id,
    required String code,
    required String nameAr,
    required String nameEn,
  }) async {
    calls.add('department($id, $code, $nameAr, $nameEn)');
    if (result == 'ok' && id == null) {
      departments.add({'id': 9, 'code': code.toUpperCase(), 'name_ar': nameAr, 'name_en': nameEn});
    }
    return SaveResult(result: result, id: result == 'ok' ? (id ?? 9) : null);
  }

  @override
  Future<String> deleteDepartment(int id) async {
    calls.add('delete_department($id)');
    return result;
  }

  @override
  Future<String> setProgramDepartment(int programId, int? departmentId) async {
    calls.add('program_department($programId, $departmentId)');
    if (result == 'ok') {
      for (final p in programs) {
        if (p['id'] == programId) p['department_id'] = departmentId;
      }
    }
    return result;
  }

  @override
  Future<List<CourseInfo>> fetchCourses() async => [
    for (final c in courses) CourseInfo.fromJson(c),
  ];

  @override
  Future<List<ElectiveGroup>> fetchGroups(int programId) async => [
    for (final g in groups)
      if (g['program_id'] == programId) ElectiveGroup.fromJson(g),
  ];

  @override
  Future<List<PlanEntry>> fetchPlan(int programId) async => [
    for (final e in plan)
      if (e['program_id'] == programId) PlanEntry.fromJson(e),
  ];

  SaveResult _saved(String call, [int id = 99]) {
    calls.add(call);
    return result == 'ok'
        ? SaveResult(result: 'ok', id: id)
        : SaveResult(result: result);
  }

  @override
  Future<SaveResult> saveRegulation({
    int? id,
    required String code,
    required String nameAr,
    String? nameEn,
    int? year,
    required int maxDefault,
    required int maxHigh,
    required double threshold,
    required int maxSummer,
    int? maxLow,
    double lowThreshold = 2.0,
    int? maxSummerLow,
    double? warningThreshold,
    List<int>? levelThresholds,
  }) async => _saved(
    'save_regulation($id, $code, $nameAr, $year, $maxDefault, $maxHigh, $threshold, $maxSummer'
    '${maxLow != null || maxSummerLow != null ? ', low=$maxLow@$lowThreshold, summerLow=$maxSummerLow' : ''}'
    '${warningThreshold != null ? ', warning=$warningThreshold' : ''}'
    '${levelThresholds != null ? ', levels=${levelThresholds.join('/')}' : ''})',
  );

  @override
  Future<String> setRegulationGrading(
    int id, {
    List<String>? gradeLetters,
    String? retakeMaxGrade,
    int? maxImprovements,
  }) async {
    calls.add(
      'grading($id, ${gradeLetters?.join('/') ?? 'all'}, $retakeMaxGrade, $maxImprovements)',
    );
    return result;
  }

  @override
  Future<String> setRegulationProfile(
    int id, {
    required String studySystem,
    int? courseCount,
  }) async {
    calls.add('profile($id, $studySystem, $courseCount)');
    return result;
  }

  @override
  Future<List<String>> fetchCoursePrograms(int courseId) async => [
    for (final e in plan)
      if (e['course_id'] == courseId)
        for (final p in programs)
          if (p['id'] == e['program_id']) p['code'] as String,
  ]..sort();

  @override
  Future<String> setCourseMinCredits(int id, int? minCredits) async {
    calls.add('min_credits($id, $minCredits)');
    return result;
  }

  @override
  Future<String> setRegulationPublished(int id, bool published) async {
    calls.add('publish($id, $published)');
    if (result == 'ok') {
      for (final r in regulations) {
        if (r['id'] == id) r['is_published'] = published;
      }
    }
    return result;
  }

  /// ردود معالج اللائحة بالترتيب (الفحص ثم الإنشاء). لو فاضية بيرجّع "سليم".
  final packageReports = <ImportReport>[];
  final packageCalls = <Map<String, dynamic>>[];

  @override
  Future<ImportReport> createRegulationPackage({
    required Map<String, dynamic> regulation,
    required Map<String, dynamic> program,
    required List<Map<String, String>> rows,
    required bool dryRun,
  }) async {
    packageCalls.add({
      'regulation': regulation,
      'program': program,
      'rows': rows,
      'dryRun': dryRun,
    });
    if (packageReports.isNotEmpty) return packageReports.removeAt(0);
    return ImportReport(
      result: 'ok',
      applied: !dryRun,
      dryRun: dryRun,
      total: rows.length,
      failed: 0,
      rows: const [],
      planCredits: program['total_credits'] as int?,
      programCredits: program['total_credits'] as int?,
    );
  }

  @override
  Future<ImportReport> addProgramPackage({
    required int regulationId,
    required Map<String, dynamic> program,
    required List<Map<String, String>> rows,
    required bool dryRun,
  }) async {
    packageCalls.add({
      'regulationId': regulationId,
      'program': program,
      'rows': rows,
      'dryRun': dryRun,
    });
    if (packageReports.isNotEmpty) return packageReports.removeAt(0);
    return ImportReport(
      result: 'ok',
      applied: !dryRun,
      dryRun: dryRun,
      total: rows.length,
      failed: 0,
      rows: const [],
      planCredits: program['total_credits'] as int?,
      programCredits: program['total_credits'] as int?,
    );
  }

  @override
  Future<String> deleteRegulation(int id) async {
    calls.add('delete_regulation($id)');
    return result;
  }

  @override
  Future<SaveResult> saveProgram({
    int? id,
    required int regulationId,
    required String code,
    required String nameAr,
    required String nameEn,
    required int totalCredits,
    required int maxTerms,
    int? minCredits,
  }) async {
    final saved = _saved(
      'save_program($id, $regulationId, $code, $nameAr, $totalCredits, $maxTerms, $minCredits)',
    );
    if (saved.ok && id == null) {
      programs.add(
        programJson(
          id: 99,
          regulationId: regulationId,
          code: code,
          nameAr: nameAr,
        ),
      );
    }
    return saved;
  }

  @override
  Future<String> deleteProgram(int id) async {
    calls.add('delete_program($id)');
    if (result == 'ok') programs.removeWhere((p) => p['id'] == id);
    return result;
  }

  @override
  Future<SaveResult> duplicateProgram({
    required int id,
    required int regulationId,
    required String code,
    required String nameAr,
    required String nameEn,
  }) async => _saved('duplicate_program($id, $regulationId, $code, $nameAr)');

  @override
  Future<SaveResult> saveCourse({
    int? id,
    required String code,
    required String title,
    required int credits,
    required int lectureHours,
    required int exerciseHours,
    required int labHours,
    required String kind,
    required bool countsInGpa,
  }) async {
    final saved = _saved(
      'save_course($id, $code, $title, $credits, $lectureHours/$exerciseHours/$labHours, $kind, $countsInGpa)',
      id ?? 98,
    );
    if (saved.ok && id == null) {
      courses.add(courseJson(98, code, title, credits: credits));
    }
    return saved;
  }

  @override
  Future<String> deleteCourse(int id) async {
    calls.add('delete_course($id)');
    return result;
  }

  @override
  Future<SaveResult> saveGroup({
    int? id,
    required int programId,
    required String code,
    required String name,
    required String phase,
    required int minCredits,
  }) async =>
      _saved('save_group($id, $programId, $code, $name, $phase, $minCredits)');

  @override
  Future<String> deleteGroup(int id) async {
    calls.add('delete_group($id)');
    return result;
  }

  @override
  Future<String> setPlanCourse({
    required int programId,
    required int courseId,
    required String phase,
    required String requirement,
    int? groupId,
    int? year,
    int? term,
  }) async {
    calls.add(
      'set_plan($programId, $courseId, $phase, $requirement, $groupId, $year, $term)',
    );
    return result;
  }

  @override
  Future<String> removePlanCourse(int programId, int courseId) async {
    calls.add('remove_plan($programId, $courseId)');
    return result;
  }
}

Map<String, dynamic> semesterJson({
  int id = 1,
  String year = '2026/2027',
  String term = 'fall',
  bool current = true,
  String starts = '2026-10-10',
}) => {
  'id': id,
  'academic_year': year,
  'term': term,
  'starts_on': starts,
  'ends_on': '2027-02-13',
  'registration_opens': '2026-09-19',
  'late_registration_end': '2026-10-10',
  'add_deadline': '2026-10-16',
  'drop_deadline': '2026-10-23',
  'withdraw_deadline': '2026-12-18',
  'is_current': current,
};

class FakeOperationsRepository implements OperationsRepository {
  FakeOperationsRepository({this.result = 'ok', this.meetingsResult = 'ok'});

  /// كود نتيجة الحفظ والحذف، وكود نتيجة تعديل المواعيد لوحده.
  String result;
  String meetingsResult;
  final calls = <String>[];

  final semesters = [
    semesterJson(),
    semesterJson(
      id: 12,
      year: '2025/2026',
      term: 'spring',
      current: false,
      starts: '2026-02-15',
    ),
  ];

  @override
  Future<List<SemesterRow>> fetchSemesters() async => [
    for (final s in semesters) SemesterRow.fromJson(s),
  ];

  @override
  Future<List<InstructorOption>> fetchInstructors() async => [
    InstructorOption.fromJson(const {
      'id': 'ins-1',
      'university_code': '90005',
      'full_name': 'د. أحمد',
    }),
  ];

  SaveResult _saved(String call, int id) {
    calls.add(call);
    return result == 'ok'
        ? SaveResult(result: 'ok', id: id)
        : SaveResult(result: result);
  }

  @override
  Future<SaveResult> saveSemester({
    int? id,
    required String academicYear,
    required String term,
    required DateTime startsOn,
    required DateTime endsOn,
    required DateTime registrationOpens,
    required DateTime lateRegistrationEnd,
    required DateTime addDeadline,
    required DateTime dropDeadline,
    required DateTime withdrawDeadline,
    required bool isCurrent,
  }) async => _saved(
    'save_semester($id, $academicYear, $term, ${isoDate(startsOn)}, ${isoDate(registrationOpens)}, '
    '${isoDate(addDeadline)}, ${isoDate(dropDeadline)}, ${isoDate(withdrawDeadline)}, ${isoDate(endsOn)}, $isCurrent)',
    id ?? 50,
  );

  @override
  Future<String> deleteSemester(int id) async {
    calls.add('delete_semester($id)');
    return result;
  }

  @override
  Future<SaveResult> saveSection({
    int? id,
    required int semesterId,
    required int courseId,
    required int sectionNo,
    required int capacity,
    String? instructorId,
  }) async => _saved(
    'save_section($id, $semesterId, $courseId, $sectionNo, $capacity, $instructorId)',
    id ?? 77,
  );

  @override
  Future<String> deleteSection(int id) async {
    calls.add('delete_section($id)');
    return result;
  }

  @override
  Future<String> setSectionMeetings(
    int sectionId,
    List<MeetingInput> meetings,
  ) async {
    calls.add(
      'meetings($sectionId, ${[for (final m in meetings) '${m.day} ${m.start}-${m.end} ${m.kind} ${m.room}'].join(' | ')})',
    );
    return meetingsResult;
  }

  final equivalents = <CourseEquivalent>[];
  final suggestions = <CourseEquivalent>[
    const CourseEquivalent(
      courseId: 501,
      code: 'COMP 113',
      title: 'Computer Programming',
      regulations: 'R2007',
      taughtWith: 101,
      withCode: 'MATH 101',
      withTitle: 'Mathematics (I)',
      withRegulations: 'R2022',
      score: 0.91,
    ),
  ];
  String equivalentResult = 'ok';

  @override
  Future<List<CourseEquivalent>> fetchCourseEquivalents() async =>
      List.of(equivalents);

  @override
  Future<List<CourseEquivalent>> fetchEquivalenceSuggestions() async =>
      List.of(suggestions);

  @override
  Future<String> setCourseEquivalent(int courseId, int? taughtWith) async {
    calls.add('equivalent($courseId, $taughtWith)');
    if (equivalentResult != 'ok') return equivalentResult;
    if (taughtWith == null) {
      equivalents.removeWhere((e) => e.courseId == courseId);
    } else {
      final s = suggestions.firstWhere((e) => e.courseId == courseId);
      suggestions.remove(s);
      equivalents.add(s);
    }
    return 'ok';
  }

  /// بيرجع ده من editMeeting لو مش null، وغير كده: تحذير group_conflict لو مفيش force، وok بعده.
  MeetingEditResult? editResult;

  @override
  Future<MeetingEditResult> editMeeting({
    required int sectionId,
    required int day,
    required String start,
    int? courseId,
    required MeetingInput meeting,
    bool force = false,
    List<int> shared = const [],
  }) async {
    calls.add(
      'edit($sectionId $day $start -> course $courseId, ${meeting.day} ${meeting.start}-${meeting.end} ${meeting.kind} ${meeting.room} ${meeting.staff}${force ? ', force' : ''}${shared.isEmpty ? '' : ', shared $shared'})',
    );
    if (editResult != null) return editResult!;
    return force
        ? const MeetingEditResult(result: 'ok', applied: true)
        : const MeetingEditResult(
            result: 'ok',
            warnings: [
              MeetingWarning(kind: 'group_conflict', codes: ['PHY 107']),
            ],
          );
  }

  @override
  Future<ImportReport> importTimetable(
    int semesterId,
    List<Map<String, String>> rows, {
    required bool dryRun,
    bool skipUnknown = false,
  }) async {
    calls.add(
      'timetable($semesterId, ${rows.length}, dry=$dryRun, skip=$skipUnknown, '
      '${rows.first['course']} ${rows.first['day']} ${rows.first['start']})',
    );
    if (!skipUnknown && rows.any((r) => r['course'] == 'Biology')) {
      return ImportReport(
        result: 'ok',
        applied: false,
        dryRun: dryRun,
        total: rows.length,
        failed: 1,
        rows: [
          ImportRowResult(
            row: rows.indexWhere((r) => r['course'] == 'Biology') + 1,
            code: 'Biology',
            name: 'Bio Phase 1-C',
            result: 'course_not_found',
          ),
        ],
      );
    }
    return ImportReport(
      result: 'ok',
      applied: !dryRun,
      dryRun: dryRun,
      total: rows.length,
      failed: 0,
      rows: const [],
      notes: const [
        ImportRowResult(
          row: 2,
          code: 'BENG 110',
          name: 'Engineering Drawng',
          result: 'course_guessed',
        ),
      ],
      sections: const {
        'new_sections': SectionCount(total: 1, failed: 0),
        'meetings': SectionCount(total: 2, failed: 0),
      },
    );
  }
}

typedef ManagerEnv = ({
  FakeManagerRepository repo,
  FakeCatalogRepository catalog,
  FakeFileGateway files,
  FakeCoordinationRepository coordination,
  FakeOperationsRepository operations,
});

Future<ManagerEnv> pumpManagerApp(
  WidgetTester tester, {
  required Size size,
  UserRole role = UserRole.systemManager,
  String result = 'ok',
  ImportReport? report,
  PickedTextFile? picked,
  List<Map<String, dynamic>> extraUsers = const [],
  AccountScope? scope,
  // خطة البرنامج: أغلب الاختبارات بتضغط على كروت الجدول، والشجرة ليها اختبارها
  bool planTree = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final repo = FakeManagerRepository(result: result, report: report);
  repo.users.addAll(extraUsers);
  final catalog = FakeCatalogRepository(result: result);
  final files = FakeFileGateway(picked: picked);
  final coordination = FakeCoordinationRepository();
  final operations = FakeOperationsRepository();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sessionProvider.overrideWithValue(_session),
        userRoleProvider.overrideWith((ref) => role),
        managerRepositoryProvider.overrideWithValue(repo),
        catalogRepositoryProvider.overrideWithValue(catalog),
        adminRepositoryProvider.overrideWithValue(FakeAdminRepository()),
        coordinationRepositoryProvider.overrideWithValue(coordination),
        operationsRepositoryProvider.overrideWithValue(operations),
        fileGatewayProvider.overrideWithValue(files),
        if (scope != null) accountScopeProvider.overrideWith((ref) => scope),
        planEditorTreeViewProvider.overrideWith(
          () => ValueController(planTree),
        ),
      ],
      child: const App(),
    ),
  );
  await tester.pumpAndSettle();
  return (
    repo: repo,
    catalog: catalog,
    files: files,
    coordination: coordination,
    operations: operations,
  );
}

Finder inDialog(Finder f) =>
    find.descendant(of: find.byType(AlertDialog), matching: f);
