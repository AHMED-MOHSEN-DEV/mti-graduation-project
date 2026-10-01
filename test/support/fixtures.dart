import 'package:course_registration/features/courses/data/offered_section.dart';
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
      eligibility: 'time_conflict'),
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
        'starts_on': '2026-10-10',
        'registration_opens': '2026-09-19',
        'late_registration_end': '2026-10-10',
        'add_deadline': '2026-10-16',
        'drop_deadline': '2026-10-23',
        'withdraw_deadline': '2026-12-18',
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
