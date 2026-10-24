// نموذج Excel للبيانات المطلوبة من الجامعة (ورقة لكل نوع)، بيتبعت مع docs/university_data_request.pdf.
// التشغيل: dart run tool/make_data_request_template.dart
// الأسماء في الأمثلة وهمية، والأكواد من ملف "120 CHRS" اللي جه من الكلية.
import 'dart:io';

import 'package:course_registration/core/files/xlsx.dart';

void main() {
  final bytes = writeWorkbook(const [
    SheetData('students', [
      ['code', 'name', 'department', 'earned_credits', 'gpa', 'admission_year', 'status', 'advisor', 'phone'],
      ['3906', 'طالب تجريبي أول', 'Control', '120', '2.85', '2018/2019', 'active', '90011', '01000000000'],
      ['95827', 'طالب تجريبي ثاني', 'Architecture', '121', '3.10', '2017/2018', 'active', '90012', ''],
      ['102523', 'طالب تجريبي ثالث', 'Mechatronics', '120', '2.40', '2019/2020', 'postponed', '', ''],
    ]),
    SheetData('advisors', [
      ['code', 'name', 'department', 'phone'],
      ['90011', 'د. مرشد تجريبي', 'Control', '01100000000'],
      ['90012', 'د. مرشدة تجريبية', 'Architecture', ''],
    ]),
    SheetData('departments', [
      ['department', 'name_ar', 'name_en', 'total_credits'],
      ['Control', 'هندسة التحكم', 'Control Engineering', '173'],
      ['Architecture', 'الهندسة المعمارية', 'Architecture Engineering', '171'],
      ['Management', 'إدارة التشييد', 'Construction Management', '171'],
      ['Mechatronics', 'هندسة الميكاترونكس', 'Mechatronics Engineering', '171'],
    ]),
    SheetData('courses', [
      ['code', 'title', 'credits', 'lecture', 'exercise', 'lab', 'department'],
      ['CONT 208', 'Production Engineering (III)', '3', '2', '2', '0', 'Control'],
      ['CONT 323', 'B.Sc. Project Premium', '3', '', '', '', 'Control'],
      ['CONT 324', 'B.Sc. Project', '5', '', '', '', 'Control'],
      ['ARCH 220', 'Mathematics (III)', '2', '2', '1', '0', 'Architecture'],
    ]),
    SheetData('remaining', [
      ['student', 'course', 'requirement', 'group', 'group_credits'],
      ['3906', 'CONT 208', 'compulsory', '', ''],
      ['3906', 'CONT 324', 'compulsory', '', ''],
      ['3906', 'CONT 216', 'elective', 'E1', '3'],
      ['3906', 'CONT 218', 'elective', 'E1', '3'],
      ['3906', 'CONT 325', 'elective', 'E2', '2'],
      ['3906', 'CONT 326', 'elective', 'E2', '2'],
    ]),
    SheetData('grades', [
      ['student', 'course', 'year', 'term', 'grade', 'percent'],
      ['3906', 'CONT 201', '2019/2020', 'fall', 'B+', '79'],
      ['3906', 'CONT 202', '2019/2020', 'spring', 'C', '64'],
    ]),
  ]);
  final out = File('docs/university_data_template.xlsx');
  out.writeAsBytesSync(bytes);
  stdout.writeln('${out.path}: ${bytes.length} bytes');
}
