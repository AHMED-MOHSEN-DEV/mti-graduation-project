import 'package:course_registration/app.dart';
import 'package:course_registration/features/admin/data/grade_models.dart';
import 'package:course_registration/features/auth/data/user_role.dart';
import 'package:course_registration/features/auth/providers/auth_providers.dart';
import 'package:course_registration/features/coordination/data/coordination_models.dart';
import 'package:course_registration/features/coordination/data/coordination_repository.dart';
import 'package:course_registration/features/coordination/providers/coordination_providers.dart';
import 'package:course_registration/features/courses/data/plan_course.dart';
import 'package:course_registration/features/registration/data/review_request.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../advising_test.dart' show requestJson;
import 'fixtures.dart';

const mobile = Size(400, 800);
const tablet = Size(800, 1000);
// ديسكتوب عريض: القائمة والتفاصيل جنب بعض (الأضيق بيعرض لوح واحد، اختباره في list_detail_layout_test)
const desktop = Size(1800, 1000);

Map<String, dynamic> approvalJson({
  required int id,
  required String code,
  required String name,
  String status = 'pending_coordinator',
  String? advisorNote = 'وافقت على الطلب',
  String? coordinatorNote,
  int totalCredits = 13,
  int maxCredits = 18,
}) =>
    {
      ...requestJson(
        id: id,
        code: code,
        name: name,
        status: status,
        totalCredits: totalCredits,
        maxCredits: maxCredits,
        advisorNote: advisorNote,
        coordinatorNote: coordinatorNote,
      ),
      'advisor_name': 'د. مرشد تجريبي',
    };

Map<String, dynamic> sectionJson2({
  required int id,
  required String code,
  required String title,
  int capacity = 40,
  int enrolled = 10,
  int confirmed = 4,
  int waitlist = 0,
  String? instructor = 'د. أحمد',
}) =>
    {
      'section_id': id,
      'semester_id': 1,
      'course_id': id + 100,
      'code': code,
      'title': title,
      'credits': 3,
      'section_no': 1,
      'instructor_id': instructor == null ? null : 'ins-$id',
      'instructor_name': instructor,
      'capacity': capacity,
      'enrolled_count': enrolled,
      'confirmed_count': confirmed,
      'waitlist_count': waitlist,
      'meetings': [
        {'day': 0, 'start': '09:00', 'end': '10:40', 'kind': 'lecture', 'room': 'A101'},
      ],
    };

const overviewJson = {
  'semester': {
    'id': 1,
    'academic_year': '2026/2027',
    'term': 'fall',
    'add_deadline': '2099-10-16',
    'registration_opens': '2026-09-19',
  },
  'requests': {
    'pending_advisor': 3,
    'pending_coordinator': 2,
    'approved': 5,
    'rejected': 1,
    'draft': 4,
  },
  'students': {'total': 120, 'active': 118},
  'sections': {'total': 73, 'full': 6, 'nearly_full': 4},
  'waitlist': 9,
  'warnings': 2,
};

class FakeCoordinationRepository implements CoordinationRepository {
  FakeCoordinationRepository({this.result = 'ok'});

  String result;
  final calls = <String>[];

  final requests = [
    approvalJson(id: 1, code: '20260001', name: 'أحمد محسن'),
    approvalJson(id: 2, code: '20260002', name: 'منى حسن', totalCredits: 21),
    approvalJson(
        id: 3,
        code: '20260003',
        name: 'علي سمير',
        status: 'approved',
        coordinatorNote: 'تم الاعتماد'),
    approvalJson(
        id: 4,
        code: '20260004',
        name: 'سارة خالد',
        status: 'rejected',
        coordinatorNote: 'مادة مكررة'),
  ];

  Map<String, dynamic> overview = Map<String, dynamic>.from(overviewJson);

  final sections = [
    sectionJson2(id: 1, code: 'MATH 101', title: 'Mathematics (I)', capacity: 40, enrolled: 40, confirmed: 30, waitlist: 3),
    sectionJson2(id: 2, code: 'PHY 107', title: 'Physics (I)', capacity: 40, enrolled: 37, confirmed: 20),
    sectionJson2(id: 3, code: 'CHM 106', title: 'Chemistry (I)', enrolled: 5, confirmed: 2, instructor: null),
  ];

  final warnings = [
    {
      'student_id': 'stu-1',
      'university_code': '20260001',
      'full_name': 'أحمد محسن',
      'program_name': 'هندسة الاتصالات',
      'academic_year': '2025/2026',
      'term': 'spring',
      'semester_gpa': 1.5,
    },
  ];

  final students = [
    {
      'id': 'stu-1',
      'university_code': '20260001',
      'full_name': 'أحمد محسن',
      'program': 'هندسة الاتصالات',
      'status': 'active',
      'gpa': 2.67,
      'earned_credits': 160,
      'total_credits': 171,
      'level': 'Senior 2',
    },
    {
      'id': 'stu-2',
      'university_code': '20260002',
      'full_name': 'منى حسن',
      'program': 'هندسة الاتصالات',
      'status': 'active',
      'gpa': null,
      'earned_credits': 0,
      'total_credits': 171,
      'level': 'Freshman',
    },
  ];

  @override
  Future<List<ReviewRequest>> fetchRequests() async =>
      [for (final r in requests) ReviewRequest.fromJson(r)];

  @override
  Future<StaffOverview> fetchOverview() async => StaffOverview.fromJson(overview);

  @override
  Future<List<StaffSection>> fetchSections({int? semesterId}) async =>
      [for (final s in sections) StaffSection.fromJson(s)];

  @override
  Future<List<StaffWarning>> fetchWarnings({int? semesterId}) async =>
      [for (final w in warnings) StaffWarning.fromJson(w)];

  @override
  Future<List<AdminStudent>> fetchStudents() async =>
      [for (final s in students) AdminStudent.fromJson(s)];

  @override
  Future<List<PlanCourse>> fetchStudentPlan(String studentId) async {
    calls.add('plan($studentId)');
    return samplePlan;
  }

  @override
  Future<String> decide(int requestId, {required bool approve, String? note}) async {
    calls.add('decide($requestId, $approve, $note)');
    if (result == 'ok') {
      final r = requests.firstWhere((r) => r['request_id'] == requestId);
      r['status'] = approve ? 'approved' : 'rejected';
      r['coordinator_note'] = note;
    }
    return result;
  }

  @override
  Future<int> recordWarnings(int semesterId) async {
    calls.add('record_warnings($semesterId)');
    return 3;
  }

  /// صفوف التصدير (`admin_export_registrations`).
  List<Map<String, dynamic>> exportRows = [
    {
      'student_code': '20260001',
      'student_name': 'أحمد محمد',
      'program_code': 'COMM',
      'regulation_code': 'R2007',
      'academic_year': '2026/2027',
      'term': 1,
      'course_code': 'ELTE 310',
      'course_title': 'Antennas & Waves Propagation',
      'credits': 3,
      'section_no': 1,
      'group_name': 'Communication Phase 3-D',
      'is_improvement': false,
      'status': 'enrolled',
      'advisor_code': 'sharaf',
      'approved_by': '90003',
      'approved_at': '2026-12-04T15:56:42.050938+00:00',
    },
  ];

  @override
  Future<List<Map<String, dynamic>>> fetchRegistrationExport({int? semesterId}) async {
    calls.add('export_registrations($semesterId)');
    return exportRows;
  }
}

final _session = Session(
  accessToken: 'test',
  tokenType: 'bearer',
  user: const User(
    id: 'staff-1',
    appMetadata: {},
    userMetadata: {},
    aud: 'authenticated',
    createdAt: '2026-01-01T00:00:00Z',
  ),
);

/// التطبيق بمنسق (أو أدمن) مسجل دخول وبيانات وهمية.
Future<FakeCoordinationRepository> pumpStaffApp(
  WidgetTester tester, {
  required Size size,
  UserRole role = UserRole.admin,
  String result = 'ok',
  List<Override> overrides = const [],
  FakeCoordinationRepository? repository,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final repo = repository ?? FakeCoordinationRepository(result: result);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      sessionProvider.overrideWithValue(_session),
      userRoleProvider.overrideWith((ref) => role),
      coordinationRepositoryProvider.overrideWithValue(repo),
      ...overrides,
    ],
    child: const App(),
  ));
  await tester.pumpAndSettle();
  return repo;
}
