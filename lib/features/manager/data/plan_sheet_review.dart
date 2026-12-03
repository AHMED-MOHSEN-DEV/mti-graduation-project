/// مراجعة ورقة خطة اللائحة قبل أي حاجة تانية (أول خطوة في المعالج):
/// بتطلع ملخص (عدد المواد، الساعات، المجموعات) بيتملى بيه باقي المعالج،
/// وقائمة مشاكل: أخطاء بتمنع تكمل، وملاحظات للمراجعة (لبس محتمل في البيانات).
///
/// الفحص النهائي الحقيقي في الداتابيز (`sm_create_regulation_package`)؛ دي مراجعة سريعة
/// على الجهاز عشان المسئول يشوف المشاكل وهو لسه فاكر الورقة، مش بعد ما يملى كل البيانات.
library;

enum SheetIssueLevel { error, warning }

/// أكواد مواد ملف النموذج (`planSheetSpec.template`): لو الورقة كلها منهم يبقى اللي اترفع هو النموذج.
const samplePlanCodes = {
  'MATH 101',
  'MATH 102',
  'HUM 101',
  'HUM 102',
  'GP 401',
};

enum SheetIssueKind {
  missingCode,
  missingTitle,
  duplicateCode,
  duplicateGroup,
  badCredits,
  badYear,
  badTerm,
  badPhase,
  unknownGroup,
  selfPrerequisite,
  cycle,
  prerequisiteOutside,
  prerequisiteNotEarlier,
  emptyGroup,
  groupShort,
  sampleTemplate,
  placeholderCode,
  noPlace,
}

class SheetIssue {
  const SheetIssue(
    this.kind,
    this.level, {
    this.row,
    this.code,
    this.other,
    this.a,
    this.b,
  });

  final SheetIssueKind kind;
  final SheetIssueLevel level;

  /// رقم الصف في الملف (أول صف بيانات = 2، بعد صف العناوين).
  final int? row;
  final String? code;

  /// كود تاني (المتطلب، المجموعة، أو السلسلة في حالة الدائرة).
  final String? other;
  final int? a;
  final int? b;
}

class PlanSheetReview {
  const PlanSheetReview({
    required this.courses,
    required this.groups,
    required this.planCredits,
    required this.electiveCredits,
    required this.trainings,
    required this.issues,
    this.guessedYear,
  });

  /// عدد صفوف المواد (اللي المعالج بيقارنه بـ "عدد مواد اللائحة").
  final int courses;
  final int groups;

  /// ساعات التخرج: الإجباري (من غير التدريب والصفر ساعات) + الحد الأدنى لكل مجموعة اختيارية.
  final int planCredits;
  final int electiveCredits;
  final int trainings;
  final List<SheetIssue> issues;

  /// سنة من اسم الملف (زي regulation_2022_plan.xlsx).
  final int? guessedYear;

  List<SheetIssue> get errors => [
    for (final i in issues)
      if (i.level == SheetIssueLevel.error) i,
  ];
  List<SheetIssue> get warnings => [
    for (final i in issues)
      if (i.level == SheetIssueLevel.warning) i,
  ];
  bool get hasErrors => issues.any((i) => i.level == SheetIssueLevel.error);
}

/// نفس فكرة `_norm_course_code` في الداتابيز: حروف كبيرة ومسافة واحدة بين الحروف والأرقام.
String normalizeCourseCode(String raw) {
  var s = raw.trim().toUpperCase().replaceAll(RegExp(r'\s+'), ' ');
  s = s.replaceAllMapped(RegExp(r'^([A-Z]+)(\d)'), (m) => '${m[1]} ${m[2]}');
  return s;
}

const _phases = {'preparatory', 'basic', 'specialized'};
const _offPlanKinds = {'training', 'zero_credit'};

PlanSheetReview reviewPlanSheet(
  List<Map<String, String>> rows, {
  String? fileName,
}) {
  final issues = <SheetIssue>[];
  String v(Map<String, String> r, String k) => (r[k] ?? '').trim();
  bool isGroup(Map<String, String> r) => v(r, 'type').toLowerCase() == 'group';

  // ---- المجموعات ----
  final groupMin = <String, int>{};
  final groupRow = <String, int>{};
  for (var i = 0; i < rows.length; i++) {
    final r = rows[i];
    if (!isGroup(r)) continue;
    final row = i + 2;
    final code = v(r, 'code').toUpperCase();
    if (code.isEmpty) {
      issues.add(
        SheetIssue(SheetIssueKind.missingCode, SheetIssueLevel.error, row: row),
      );
      continue;
    }
    if (groupMin.containsKey(code)) {
      issues.add(
        SheetIssue(
          SheetIssueKind.duplicateGroup,
          SheetIssueLevel.error,
          row: row,
          code: code,
        ),
      );
      continue;
    }
    final credits = int.tryParse(v(r, 'credits'));
    if (credits == null || credits < 0) {
      issues.add(
        SheetIssue(
          SheetIssueKind.badCredits,
          SheetIssueLevel.error,
          row: row,
          code: code,
        ),
      );
    }
    groupMin[code] = credits ?? 0;
    groupRow[code] = row;
    final phase = v(r, 'phase').toLowerCase();
    if (phase.isNotEmpty && !_phases.contains(phase)) {
      issues.add(
        SheetIssue(
          SheetIssueKind.badPhase,
          SheetIssueLevel.error,
          row: row,
          code: code,
        ),
      );
    }
  }

  // ---- المواد ----
  final courseRow = <String, int>{};
  final place = <String, (int?, int?)>{};
  final prereqs = <String, List<String>>{};
  final groupOptions = <String, int>{};
  var compulsory = 0;
  var trainings = 0;
  var courses = 0;
  final noPlace = <String>[];

  for (var i = 0; i < rows.length; i++) {
    final r = rows[i];
    if (isGroup(r)) continue;
    final row = i + 2;
    courses++;
    final raw = v(r, 'code');
    if (raw.isEmpty) {
      issues.add(
        SheetIssue(SheetIssueKind.missingCode, SheetIssueLevel.error, row: row),
      );
      continue;
    }
    final code = normalizeCourseCode(raw);
    if (courseRow.containsKey(code)) {
      issues.add(
        SheetIssue(
          SheetIssueKind.duplicateCode,
          SheetIssueLevel.error,
          row: row,
          code: code,
          a: courseRow[code],
        ),
      );
      continue;
    }
    courseRow[code] = row;
    if (v(r, 'title').isEmpty) {
      issues.add(
        SheetIssue(
          SheetIssueKind.missingTitle,
          SheetIssueLevel.error,
          row: row,
          code: code,
        ),
      );
    }
    if (RegExp(r'\bX\d|\dX\b|X{2,}|\?').hasMatch(code)) {
      issues.add(
        SheetIssue(
          SheetIssueKind.placeholderCode,
          SheetIssueLevel.warning,
          row: row,
          code: code,
        ),
      );
    }
    final credits = int.tryParse(v(r, 'credits'));
    if (credits == null || credits < 0 || credits > 30) {
      issues.add(
        SheetIssue(
          SheetIssueKind.badCredits,
          SheetIssueLevel.error,
          row: row,
          code: code,
        ),
      );
    }
    final yearText = v(r, 'year');
    final termText = v(r, 'term');
    final year = int.tryParse(yearText);
    final term = int.tryParse(termText);
    if (yearText.isNotEmpty && (year == null || year < 0 || year > 6)) {
      issues.add(
        SheetIssue(
          SheetIssueKind.badYear,
          SheetIssueLevel.error,
          row: row,
          code: code,
        ),
      );
    }
    if (termText.isNotEmpty && (term == null || term < 1 || term > 3)) {
      issues.add(
        SheetIssue(
          SheetIssueKind.badTerm,
          SheetIssueLevel.error,
          row: row,
          code: code,
        ),
      );
    }
    place[code] = (year, term);
    final phase = v(r, 'phase').toLowerCase();
    if (phase.isNotEmpty && !_phases.contains(phase)) {
      issues.add(
        SheetIssue(
          SheetIssueKind.badPhase,
          SheetIssueLevel.error,
          row: row,
          code: code,
        ),
      );
    }
    final kind = v(r, 'kind').toLowerCase();
    final group = v(r, 'group').toUpperCase();
    if (group.isNotEmpty) {
      if (!groupMin.containsKey(group)) {
        issues.add(
          SheetIssue(
            SheetIssueKind.unknownGroup,
            SheetIssueLevel.error,
            row: row,
            code: code,
            other: group,
          ),
        );
      } else {
        groupOptions[group] = (groupOptions[group] ?? 0) + (credits ?? 0);
      }
    } else if (_offPlanKinds.contains(kind)) {
      trainings++;
    } else {
      compulsory += credits ?? 0;
    }
    if (yearText.isEmpty && group.isEmpty && !_offPlanKinds.contains(kind)) {
      noPlace.add(code);
    }
    prereqs[code] = [
      for (final item in v(r, 'prerequisites').split(RegExp(r'\s*;\s*')))
        if (item.trim().isNotEmpty) normalizeCourseCode(item.split(':').first),
    ];
  }

  // ---- المتطلبات ----
  for (final e in prereqs.entries) {
    final row = courseRow[e.key];
    final (cy, ct) = place[e.key]!;
    for (final p in e.value) {
      if (p == e.key) {
        issues.add(
          SheetIssue(
            SheetIssueKind.selfPrerequisite,
            SheetIssueLevel.error,
            row: row,
            code: e.key,
          ),
        );
      } else if (!courseRow.containsKey(p)) {
        // ممكن تكون مادة موجودة قبل كده في الداتابيز، فدي ملاحظة مش خطأ
        issues.add(
          SheetIssue(
            SheetIssueKind.prerequisiteOutside,
            SheetIssueLevel.warning,
            row: row,
            code: e.key,
            other: p,
          ),
        );
      } else {
        final (py, pt) = place[p]!;
        if (cy != null &&
            py != null &&
            ct != null &&
            pt != null &&
            (py > cy || (py == cy && pt >= ct))) {
          issues.add(
            SheetIssue(
              SheetIssueKind.prerequisiteNotEarlier,
              SheetIssueLevel.warning,
              row: row,
              code: e.key,
              other: p,
            ),
          );
        }
      }
    }
  }
  final cycle = _findCycle(prereqs);
  if (cycle != null) {
    issues.add(
      SheetIssue(
        SheetIssueKind.cycle,
        SheetIssueLevel.error,
        row: courseRow[cycle.first],
        code: cycle.first,
        other: cycle.join(' ← '),
      ),
    );
  }

  // ---- المجموعات: فاضية أو موادها أقل من المطلوب ----
  for (final g in groupMin.entries) {
    final options = groupOptions[g.key] ?? 0;
    if (options == 0) {
      issues.add(
        SheetIssue(
          SheetIssueKind.emptyGroup,
          SheetIssueLevel.warning,
          row: groupRow[g.key],
          code: g.key,
        ),
      );
    } else if (options < g.value) {
      issues.add(
        SheetIssue(
          SheetIssueKind.groupShort,
          SheetIssueLevel.error,
          row: groupRow[g.key],
          code: g.key,
          a: options,
          b: g.value,
        ),
      );
    }
  }

  if (noPlace.isNotEmpty) {
    issues.add(
      SheetIssue(
        SheetIssueKind.noPlace,
        SheetIssueLevel.warning,
        a: noPlace.length,
        other: noPlace.take(4).join(', '),
      ),
    );
  }

  issues.sort((x, y) {
    final l = x.level.index.compareTo(y.level.index);
    return l != 0 ? l : (x.row ?? 1 << 30).compareTo(y.row ?? 1 << 30);
  });

  // ملف النموذج اللي بيتحمّل من المعالج (مثال بس) اترفع بدل ورقة الخطة
  if (courseRow.isNotEmpty && courseRow.keys.every(samplePlanCodes.contains)) {
    issues.insert(
      0,
      const SheetIssue(SheetIssueKind.sampleTemplate, SheetIssueLevel.error),
    );
  }

  final electiveCredits = groupMin.values.fold(0, (s, c) => s + c);
  final yearMatch = fileName == null
      ? null
      : RegExp(r'(19|20)\d{2}').firstMatch(fileName);

  return PlanSheetReview(
    courses: courses,
    groups: groupMin.length,
    planCredits: compulsory + electiveCredits,
    electiveCredits: electiveCredits,
    trainings: trainings,
    issues: issues,
    guessedYear: yearMatch == null ? null : int.parse(yearMatch[0]!),
  );
}

/// أول دائرة في المتطلبات (A ← B ← ... ← A)، أو null.
List<String>? _findCycle(Map<String, List<String>> graph) {
  final state = <String, int>{}; // 1 = جاري، 2 = خلص
  final stack = <String>[];
  List<String>? found;

  bool visit(String n) {
    state[n] = 1;
    stack.add(n);
    for (final p in graph[n] ?? const <String>[]) {
      if (!graph.containsKey(p)) continue;
      if (state[p] == 1) {
        found = [...stack.sublist(stack.indexOf(p)), p];
        return true;
      }
      if (state[p] == null && visit(p)) return true;
    }
    stack.removeLast();
    state[n] = 2;
    return false;
  }

  for (final n in graph.keys) {
    if (state[n] == null && visit(n)) return found;
  }
  return null;
}
