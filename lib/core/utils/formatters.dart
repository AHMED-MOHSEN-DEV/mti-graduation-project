/// نصوص العرض بالعربي للقيم اللي بترجع من الداتابيز.
library;

const _days = [
  'الأحد', 'الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت',
];

/// 0 = الأحد
String dayName(int day) =>
    day >= 0 && day < _days.length ? _days[day] : '—';

String meetingKindLabel(String kind) => switch (kind) {
      'lecture' => 'محاضرة',
      'tutorial' => 'تمارين',
      'lab' => 'معمل',
      _ => kind,
    };

String phaseLabel(String phase) => switch (phase) {
      'preparatory' => 'المرحلة الإعدادية',
      'basic' => 'المرحلة الأساسية',
      'specialized' => 'مرحلة التخصص',
      _ => phase,
    };

/// السنة في الخطة الدراسية: 0 = إعدادي، 1..4 = سنين التخصص، null = مادة من غير ترم محدد.
String planYearLabel(int? year) => switch (year) {
      0 => 'الإعدادي',
      1 => 'أولى تخصص',
      2 => 'ثانية تخصص',
      3 => 'ثالثة تخصص',
      4 => 'رابعة تخصص',
      _ => 'مواد أخرى',
    };

String planTermLabel(int? term) => switch (term) {
      1 => 'الترم الأول',
      2 => 'الترم الثاني',
      _ => 'بدون ترم محدد',
    };

/// عنوان مجموعة مواد في القوائم: السنة والترم، أو المرحلة لو المادة ملهاش ترم.
String planGroupLabel(int? year, int? term, String? phase) {
  if (year != null) return '${planYearLabel(year)} · ${planTermLabel(term)}';
  return phase == null ? 'خارج الخطة الدراسية' : phaseLabel(phase);
}

/// مثال: "فصل الخريف 2025/2026"
String semesterLabel(String academicYear, String term) =>
    '${termLabel(term)} $academicYear';

/// المستوى الدراسي زي ما بيرجع من `student_level`.
String levelLabel(String level) => switch (level) {
      'Freshman' => 'المستوى الأول',
      'Sophomore' => 'المستوى الثاني',
      'Junior' => 'المستوى الثالث',
      'Senior 1' => 'المستوى الرابع',
      'Senior 2' => 'المستوى الخامس',
      _ => level,
    };

String termLabel(String term) => switch (term) {
      'fall' => 'فصل الخريف',
      'spring' => 'فصل الربيع',
      'summer' => 'الفصل الصيفي',
      _ => term,
    };

String creditsLabel(int credits) => switch (credits) {
      1 => 'ساعة واحدة',
      2 => 'ساعتان',
      >= 3 && <= 10 => '$credits ساعات',
      _ => '$credits ساعة',
    };

String daysLabel(int days) => switch (days) {
      1 => 'يوم واحد',
      2 => 'يومان',
      >= 3 && <= 10 => '$days أيام',
      _ => '$days يومًا',
    };

String seatsLabel(int seats) => switch (seats) {
      1 => 'مكان واحد',
      2 => 'مكانان',
      >= 3 && <= 10 => '$seats أماكن',
      _ => '$seats مكانًا',
    };

const _months = [
  'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
  'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
];

String formatDate(DateTime date) =>
    '${date.day} ${_months[date.month - 1]} ${date.year}';

/// عدد الأيام من النهارده لحد [date] (سالب لو عدّى).
int daysUntil(DateTime date, {DateTime? now}) {
  final today = now ?? DateTime.now();
  // UTC عشان الفرق بين يومين ميتأثرش بتغيير التوقيت الصيفي (يوم 23 ساعة)
  return DateTime.utc(date.year, date.month, date.day)
      .difference(DateTime.utc(today.year, today.month, today.day))
      .inDays;
}
