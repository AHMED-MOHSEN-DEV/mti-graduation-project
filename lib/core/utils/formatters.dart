/// نصوص العرض للقيم اللي بترجع من الداتابيز، بلغة التطبيق الحالية.
library;

import '../l10n/l10n.dart';

/// 0 = الأحد
String dayName(int day) {
  final days = [
    tr.daySunday, tr.dayMonday, tr.dayTuesday, tr.dayWednesday,
    tr.dayThursday, tr.dayFriday, tr.daySaturday,
  ];
  return day >= 0 && day < days.length ? days[day] : '—';
}

String meetingKindLabel(String kind) => switch (kind) {
      'lecture' => tr.lecture,
      'tutorial' => tr.tutorial,
      'lab' => tr.lab,
      _ => kind,
    };

String phaseLabel(String phase) => switch (phase) {
      'preparatory' => tr.phasePreparatory,
      'basic' => tr.phaseBasic,
      'specialized' => tr.phaseSpecialized,
      _ => phase,
    };

/// السنة في الخطة الدراسية: 0 = إعدادي، 1..4 = سنين التخصص، null = مادة من غير ترم محدد.
String planYearLabel(int? year) => switch (year) {
      0 => tr.yearPreparatory,
      1 => tr.yearFirstSpec,
      2 => tr.yearSecondSpec,
      3 => tr.yearThirdSpec,
      4 => tr.yearFourthSpec,
      _ => tr.yearOther,
    };

String planTermLabel(int? term) => switch (term) {
      1 => tr.termFirst,
      2 => tr.termSecond,
      _ => tr.noSpecificTerm,
    };

/// عنوان مجموعة مواد في القوائم: السنة والترم، أو المرحلة لو المادة ملهاش ترم.
String planGroupLabel(int? year, int? term, String? phase) {
  if (year != null) return '${planYearLabel(year)} · ${planTermLabel(term)}';
  return phase == null ? tr.outsideStudyPlan : phaseLabel(phase);
}

/// مثال: "فصل الخريف 2025/2026"
String semesterLabel(String academicYear, String term) =>
    '${termLabel(term)} $academicYear';

/// المستوى الدراسي زي ما بيرجع من `student_level`.
String levelLabel(String level) => switch (level) {
      'Freshman' => tr.levelOne,
      'Sophomore' => tr.levelTwo,
      'Junior' => tr.levelThree,
      'Senior 1' => tr.levelFour,
      'Senior 2' => tr.levelFive,
      _ => level,
    };

String termLabel(String term) => switch (term) {
      'fall' => tr.semesterFall,
      'spring' => tr.semesterSpring,
      'summer' => tr.semesterSummer,
      _ => term,
    };

String creditsLabel(int credits) => tr.creditsCount(credits);

String daysLabel(int days) => tr.daysCount(days);

String seatsLabel(int seats) => tr.seatsCount(seats);

String formatDate(DateTime date) {
  final months = [
    tr.monthJanuary, tr.monthFebruary, tr.monthMarch, tr.monthApril,
    tr.monthMay, tr.monthJune, tr.monthJuly, tr.monthAugust,
    tr.monthSeptember, tr.monthOctober, tr.monthNovember, tr.monthDecember,
  ];
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}

/// عدد الأيام من النهارده لحد [date] (سالب لو عدّى).
int daysUntil(DateTime date, {DateTime? now}) {
  final today = now ?? DateTime.now();
  // UTC عشان الفرق بين يومين ميتأثرش بتغيير التوقيت الصيفي (يوم 23 ساعة)
  return DateTime.utc(date.year, date.month, date.day)
      .difference(DateTime.utc(today.year, today.month, today.day))
      .inDays;
}
