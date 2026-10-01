import '../../../core/files/csv.dart';

/// أقسام النسخة الكاملة اللي ممكن تتصدّر كملف CSV يتفتح في Excel ويتستورد تاني.
/// أعمدة كل قسم هي نفس أعمدة الاستيراد بتاعه، فالملف المُصدَّر ينفع يتستورد زي ما هو.
class ExportSection {
  const ExportSection({
    required this.id,
    required this.package,
    required this.title,
    required this.fileName,
    required this.columns,
  });

  /// اسم القسم في `sm_export_data`: catalog / users / grades.
  final String package;

  /// مفتاح القسم جوه النسخة: users / grades / courses / plan / prerequisites.
  final String id;
  final String title;
  final String fileName;
  final List<String> columns;

  String toCsvText(List<dynamic> rows) => toCsv([
        columns,
        for (final row in rows)
          [
            for (final c in columns)
              switch ((row as Map)[c]) {
                null => '',
                final Object v => '$v',
              },
          ],
      ]);
}

const exportUsers = ExportSection(
  id: 'users',
  package: 'users',
  title: 'الطلاب والموظفين',
  fileName: 'users.csv',
  columns: ['code', 'name', 'role', 'program', 'advisor', 'phone', 'status',
    'admission_year', 'admission_term'],
);

const exportGrades = ExportSection(
  id: 'grades',
  package: 'grades',
  title: 'درجات الطلاب',
  fileName: 'grades.csv',
  columns: ['student', 'course', 'year', 'term', 'grade', 'percent'],
);

const exportCourses = ExportSection(
  id: 'courses',
  package: 'catalog',
  title: 'المواد',
  fileName: 'courses.csv',
  columns: ['code', 'title', 'credits', 'lecture', 'exercise', 'lab', 'kind',
    'counts_in_gpa'],
);

const exportPlan = ExportSection(
  id: 'plan',
  package: 'catalog',
  title: 'خطط البرامج',
  fileName: 'plan.csv',
  columns: ['program', 'course', 'year', 'term', 'phase', 'requirement', 'group'],
);

const exportPrerequisites = ExportSection(
  id: 'prerequisites',
  package: 'catalog',
  title: 'المتطلبات السابقة',
  fileName: 'prerequisites.csv',
  columns: ['course', 'prerequisite', 'min_grade'],
);

const csvExportSections = [
  exportUsers,
  exportGrades,
  exportCourses,
  exportPlan,
  exportPrerequisites,
];
