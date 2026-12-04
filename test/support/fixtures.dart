import 'package:course_registration/features/courses/data/offered_section.dart';
import 'package:course_registration/features/courses/data/plan_course.dart';
import 'package:course_registration/features/registration/data/registration.dart';

/// صف زي اللي بيرجع من `my_offered_sections()` بالظبط.
Map<String, dynamic> sectionJson({
  required int id,
  required String code,
  required String title,
  String phase = 'preparatory',
  int credits = 3,
  int capacity = 40,
  int enrolled = 10,
  String? myStatus,
  String? eligibility,
  bool alreadyPassed = false,
  bool onWaitlist = false,
  List<Map<String, dynamic>> prerequisites = const [],
  String? groupName,
  List<String> conflictsWith = const [],
}) =>
    {
      'section_id': id,
      'course_id': id + 100,
      'code': code,
      'title': title,
      'credits': credits,
      'kind': 'regular',
      'phase': phase,
      'requirement': 'compulsory',
      'elective_group': null,
      'section_no': 1,
      'capacity': capacity,
      'enrolled_count': enrolled,
      'already_passed': alreadyPassed,
      'my_status': myStatus,
      'on_waitlist': onWaitlist,
      'eligibility': eligibility,
      'meetings': [
        {'day': 0, 'start': '09:00', 'end': '10:40', 'kind': 'lecture', 'room': 'A101'},
        {'day': 2, 'start': '11:00', 'end': '12:40', 'kind': 'tutorial', 'room': 'A101'},
      ],
      'prerequisites': prerequisites,
      'group_name': groupName,
      'conflicts_with': conflictsWith,
    };

/// سكشن لكل حالة عرض.
final sampleSections = [
  sectionJson(id: 1, code: 'MATH 101', title: 'Mathematics (I)'),
  sectionJson(
      id: 2, code: 'PHY 107', title: 'Physics (I)', myStatus: 'requested',
      eligibility: 'already_registered'),
  sectionJson(
      id: 3, code: 'BENG 111', title: 'Engineering Drawing (II)',
      eligibility: 'prerequisites_not_met',
      prerequisites: [
        {'code': 'BENG 110', 'title': 'Engineering Drawing (I)', 'passed': false},
        {'code': 'MATH 101', 'title': 'Mathematics (I)', 'passed': true},
      ]),
  sectionJson(
      id: 4, code: 'CHM 106', title: 'Engineering Chemistry',
      eligibility: 'time_conflict', groupName: 'Phase 1-A',
      conflictsWith: ['PHY 107']),
  sectionJson(
      id: 5, code: 'HUM 115', title: 'History of Engineering and Technology',
      eligibility: 'section_full', capacity: 40, enrolled: 40),
  sectionJson(
      id: 6, code: 'LNG 116', title: 'Technical English Language',
      alreadyPassed: true),
  sectionJson(
      id: 7, code: 'ELTE 201', title: 'Electric Circuits (I)', phase: 'basic',
      myStatus: 'enrolled', eligibility: 'already_registered'),
].map(OfferedSection.fromJson).toList();

/// صف زي اللي بيرجع من `my_study_plan()` / `admin_student_plan()` بالظبط.
Map<String, dynamic> planJson({
  required int id,
  required String code,
  required String title,
  int? year,
  int? term,
  String phase = 'preparatory',
  String requirement = 'compulsory',
  String status = 'remaining',
  String? grade,
  bool prereqsMet = true,
  bool offered = false,
  List<Map<String, dynamic>> prerequisites = const [],
  List<Map<String, dynamic>> attempts = const [],
}) =>
    {
      'course_id': id,
      'code': code,
      'title': title,
      'credits': 3,
      'kind': 'regular',
      'phase': phase,
      'requirement': requirement,
      'elective_group': null,
      'plan_year': year,
      'plan_term': term,
      'grade': grade,
      'status': status,
      'prereqs_met': prereqsMet,
      'offered': offered,
      'prerequisites': prerequisites,
      'attempts': attempts,
    };

/// مادة لكل حالة، موزعة على سنتين + مادة من غير ترم.
final samplePlan = [
  planJson(
      id: 1, code: 'MATH 101', title: 'Mathematics (I)', year: 0, term: 1,
      status: 'passed', grade: 'B+',
      attempts: [
        {'semester_id': 11, 'academic_year': '2025/2026', 'term': 'fall', 'grade': 'F'},
        {'semester_id': 12, 'academic_year': '2025/2026', 'term': 'spring', 'grade': 'B+'},
      ]),
  planJson(
      id: 2, code: 'PHY 107', title: 'Physics (I)', year: 0, term: 1,
      status: 'failed', grade: 'F'),
  planJson(
      id: 3, code: 'MATH 102', title: 'Mathematics (II)', year: 0, term: 2,
      offered: true,
      prerequisites: [
        {'code': 'MATH 101', 'title': 'Mathematics (I)', 'min_grade': 'D', 'passed': true},
      ]),
  planJson(
      id: 4, code: 'PHY 108', title: 'Physics (II)', year: 0, term: 2,
      status: 'registered'),
  planJson(
      id: 5, code: 'ELTE 201', title: 'Mathematics (III)', year: 1, term: 1,
      phase: 'basic', prereqsMet: false,
      prerequisites: [
        {'code': 'MATH 102', 'title': 'Mathematics (II)', 'min_grade': 'D', 'passed': false},
      ]),
  planJson(
      id: 6, code: 'ELTE 202', title: 'Mathematics (IV)', year: 1, term: 2,
      phase: 'basic'),
  planJson(
      id: 7, code: 'STR 1', title: 'Summer Training (I)',
      requirement: 'compulsory'),
].map(PlanCourse.fromJson).toList();

/// تاريخ بعد [days] يوم من النهارده (سالب = قبل) بصيغة الداتابيز.
String _day(int days) {
  final now = DateTime.now();
  final d = DateTime(now.year, now.month, now.day + days);
  return '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

Map<String, dynamic> registrationJson({
  String? status = 'draft',
  String? advisorNote,
  bool withItems = true,
}) =>
    {
      'semester': {
        'id': 1,
        'term': 'fall',
        'academic_year': '2026/2027',
        // مواعيد حوالين النهارده عشان التسجيل يفضل مفتوح مهما اتشغلت الاختبارات إمتى
        'starts_on': _day(-3),
        'registration_opens': _day(-24),
        'late_registration_end': _day(-3),
        'add_deadline': _day(4),
        'drop_deadline': _day(11),
        'withdraw_deadline': _day(67),
      },
      'request': status == null
          ? null
          : {
              'id': 7,
              'status': status,
              'submitted_at': null,
              'advisor_note': advisorNote,
              'advisor_decided_at': null,
              'coordinator_note': null,
              'coordinator_decided_at': null,
              'graduation_extra_allowed': false,
            },
      'items': [
        if (withItems) ...[
          {
            'enrollment_id': 11,
            'status': 'requested',
            'is_improvement': false,
            'section_id': 2,
            'section_no': 1,
            'code': 'PHY 107',
            'title': 'Physics (I)',
            'credits': 3,
            'meetings': [
              {'day': 1, 'start': '09:00', 'end': '10:40', 'kind': 'lecture', 'room': 'A103'},
            ],
          },
          {
            'enrollment_id': 12,
            'status': 'enrolled',
            'is_improvement': true,
            'section_id': 7,
            'section_no': 1,
            'code': 'ELTE 201',
            'title': 'Electric Circuits (I)',
            'credits': 3,
            'meetings': [],
          },
        ],
      ],
      'total_credits': withItems ? 6 : 0,
      'max_credits': 18,
    };

Registration sampleRegistration({
  String? status = 'draft',
  String? advisorNote,
  bool withItems = true,
}) =>
    Registration.fromJson(registrationJson(
        status: status, advisorNote: advisorNote, withItems: withItems));

final sampleSummary = AcademicSummary.fromJson(
  const {
    'gpa': 3.25,
    'earned_credits': 36,
    'level': 'Sophomore',
    'max_credits': 21,
    'registered_credits': 6,
  },
  programTotalCredits: 171,
);
