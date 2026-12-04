import 'package:course_registration/app.dart';
import 'package:course_registration/features/advising/data/advising_models.dart';
import 'package:course_registration/features/registration/data/registration.dart';
import 'package:course_registration/features/registration/data/review_request.dart';
import 'package:course_registration/features/advising/data/advising_repository.dart';
import 'package:course_registration/features/advising/presentation/widgets/request_detail_view.dart';
import 'package:course_registration/features/advising/providers/advising_providers.dart';
import 'package:course_registration/features/auth/data/user_role.dart';
import 'package:course_registration/features/auth/providers/auth_providers.dart';
import 'package:course_registration/features/courses/data/plan_course.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'support/fixtures.dart';

const mobile = Size(400, 800);
const tablet = Size(800, 1000);
// ديسكتوب عريض: القائمة والتفاصيل جنب بعض (الأضيق بيعرض لوح واحد، اختباره في list_detail_layout_test)
const desktop = Size(1800, 1000);

Map<String, dynamic> requestJson({
  required int id,
  required String code,
  required String name,
  String status = 'pending_advisor',
  int totalCredits = 13,
  int maxCredits = 18,
  bool extra = false,
  String? advisorNote,
  String? coordinatorNote,
  String? gpa = '2.67',
  String? studentNote,
  List<Map<String, dynamic>> notes = const [],
}) =>
    {
      'request_id': id,
      'status': status,
      'submitted_at': '2026-10-01T15:18:39+00:00',
      'advisor_note': advisorNote,
      'coordinator_note': coordinatorNote,
      'graduation_extra_allowed': extra,
      'student_note': studentNote,
      'notes': notes,
      'student_id': 'stu-$id',
      'university_code': code,
      'full_name': name,
      'program_name': 'هندسة الاتصالات',
      'gpa': gpa == null ? null : double.parse(gpa),
      'earned_credits': 160,
      'program_credits': 171,
      'level': 'Senior 2',
      'semester': {
        'academic_year': '2026/2027',
        'term': 'fall',
        'add_deadline': '2026-10-16',
      },
      'total_credits': totalCredits,
      'max_credits': maxCredits,
      'items': [
        {
          'enrollment_id': id * 10,
          'status': status == 'rejected' ? 'rejected' : 'requested',
          'is_improvement': false,
          'section_id': 1,
          'section_no': 1,
          'code': 'ELTE 310',
          'title': 'Antennas & Waves Propagation',
          'credits': 3,
          'meetings': [
            {'day': 1, 'start': '09:00', 'end': '10:40', 'kind': 'lecture', 'room': 'H402'},
          ],
        },
        {
          'enrollment_id': id * 10 + 1,
          'status': status == 'rejected' ? 'rejected' : 'requested',
          'is_improvement': true,
          'section_id': 2,
          'section_no': 2,
          'code': 'MATH 101',
          'title': 'Mathematics (I)',
          'credits': 3,
          'meetings': [],
        },
      ],
    };

Map<String, dynamic> studentJson({
  required String id,
  required String code,
  required String name,
  String? requestStatus,
  int warnings = 0,
  String status = 'active',
  double? gpa = 2.67,
}) =>
    {
      'student_id': id,
      'university_code': code,
      'full_name': name,
      'program_name': 'هندسة الاتصالات',
      'status': status,
      'gpa': gpa,
      'earned_credits': 160,
      'program_credits': 171,
      'level': 'Senior 2',
      'request_status': requestStatus,
      'warnings_count': warnings,
    };

/// بيرجّع بيانات ثابتة ويسجل القرارات، وبيحدّث الحالة بعد القرار زي الداتابيز.
class FakeAdvisingRepository implements AdvisingRepository {
  FakeAdvisingRepository({this.result = 'ok', this.assistant = false});

  @override
  final bool assistant;

  String result;
  final calls = <String>[];

  /// الطلب اللي اتقرر فيه بيختفي من القائمة، وقائمة الطلاب بتتأخر عنها
  /// (زي الشبكة: الشاشة بتتبني تاني قبل ما التحديث يخلص).
  bool dropDecided = false;

  final requests = [
    requestJson(id: 1, code: '20260001', name: 'أحمد محسن'),
    requestJson(
      id: 2,
      code: '20260002',
      name: 'منى حسن',
      totalCredits: 21,
      maxCredits: 18,
      studentNote: 'محتاجة المادة دي للتخرج',
      notes: [
        {'kind': 'over_limit', 'a': 21, 'b': 18},
        {'kind': 'failed_not_registered', 'codes': ['ELTE 211']},
        {'kind': 'may_graduate', 'a': 181, 'b': 171},
      ],
    ),
    requestJson(
        id: 3,
        code: '20260003',
        name: 'علي سمير',
        status: 'pending_coordinator',
        advisorNote: 'وافقت'),
    requestJson(
        id: 4,
        code: '20260004',
        name: 'سارة خالد',
        status: 'rejected',
        advisorNote: 'الساعات كتير',
        gpa: null),
  ];

  final students = [
    studentJson(id: 'stu-1', code: '20260001', name: 'أحمد محسن', requestStatus: 'pending_advisor'),
    studentJson(id: 'stu-2', code: '20260002', name: 'منى حسن', requestStatus: 'draft', warnings: 2),
    studentJson(id: 'stu-9', code: '20260009', name: 'طالب منسحب', status: 'withdrawn', gpa: null),
  ];

  @override
  Future<List<ReviewRequest>> fetchRequests() async => [
    for (final r in requests)
      ReviewRequest.fromJson(
        // عند المعيد: الطلبات المنتظرة حالتها pending_assistant
        assistant && r['status'] == 'pending_advisor' && r['ta_decided'] != true
            ? {...r, 'status': 'pending_assistant'}
            : r,
        pendingStatus: assistant
            ? RequestStatus.pendingAssistant
            : RequestStatus.pendingAdvisor,
      ),
  ];

  @override
  Future<List<AdvisedStudent>> fetchStudents() async {
    if (dropDecided) await Future<void>.delayed(const Duration(milliseconds: 300));
    return [for (final s in students) AdvisedStudent.fromJson(s)];
  }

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
      if (assistant) {
        r['status'] = approve ? 'pending_advisor' : 'draft';
        r['ta_decided'] = true;
      } else {
        r['status'] = approve ? 'pending_coordinator' : 'rejected';
      }
      r['advisor_note'] = note;
      if (dropDecided) requests.remove(r);
    }
    return result;
  }

  @override
  Future<String> allowGraduationExtra(int requestId) async {
    calls.add('extra($requestId)');
    if (result == 'ok') {
      requests.firstWhere((r) => r['request_id'] == requestId)['graduation_extra_allowed'] = true;
    }
    return result;
  }
}

final _session = Session(
  accessToken: 'test',
  tokenType: 'bearer',
  user: const User(
    id: 'adv-1',
    appMetadata: {},
    userMetadata: {},
    aud: 'authenticated',
    createdAt: '2026-01-01T00:00:00Z',
  ),
);

Future<FakeAdvisingRepository> pumpAdvisorApp(
  WidgetTester tester, {
  required Size size,
  String result = 'ok',
  UserRole role = UserRole.advisor,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final repo = FakeAdvisingRepository(
    result: result,
    assistant: role == UserRole.assistant,
  );
  await tester.pumpWidget(ProviderScope(
    overrides: [
      sessionProvider.overrideWithValue(_session),
      userRoleProvider.overrideWith((ref) => role),
      advisingRepositoryProvider.overrideWithValue(repo),
    ],
    child: const App(),
  ));
  await tester.pumpAndSettle();
  return repo;
}

Finder inDetails(Finder f) =>
    find.descendant(of: find.byType(RequestDetailView), matching: f);

Future<void> openRequest(WidgetTester tester, String name) async {
  await tester.tap(find.text(name));
  await tester.pumpAndSettle();
}

Future<void> scrollToDecision(WidgetTester tester) async {
  await tester.scrollUntilVisible(find.byKey(const Key('approve')), 200,
      scrollable: find
          .descendant(of: find.byType(RequestDetailView), matching: find.byType(Scrollable))
          .first);
  await tester.ensureVisible(find.byKey(const Key('approve')));
  await tester.pumpAndSettle();
}

void main() {
  test('requests parse the rows of advisor_requests', () {
    final r = ReviewRequest.fromJson(requestJson(id: 1, code: '20260001', name: 'أحمد'));
    expect(r.isPending, isTrue);
    expect(r.items.map((i) => i.code), ['ELTE 310', 'MATH 101']);
    expect(r.items.last.isImprovement, isTrue);
    expect(r.semesterLabel, '2026/2027');
    expect(r.addDeadline, DateTime(2026, 10, 16));
    expect(r.overLimit, isFalse);
    expect(
        ReviewRequest.fromJson(requestJson(id: 2, code: '1', name: 'x', totalCredits: 21))
            .overLimit,
        isTrue);
    expect(r.matches('2026'), isTrue);
    expect(r.matches('أحمد'), isTrue);
    expect(r.matches('zzz'), isFalse);
    // ملاحظة فاضية بتتعامل كأنها مفيش
    expect(ReviewRequest.fromJson(requestJson(id: 1, code: '1', name: 'x', advisorNote: '  ')).advisorNote,
        isNull);
  });

  for (final (name, size) in [('mobile', mobile), ('tablet', tablet), ('desktop', desktop)]) {
    testWidgets('$name: pending requests come first, with counts and badge',
        (tester) async {
      await pumpAdvisorApp(tester, size: size);

      expect(find.text('أحمد محسن'), findsOneWidget);
      expect(find.text('منى حسن'), findsOneWidget);
      // الطلبات اللي اتراجعت مش في فلتر "بانتظار مراجعتي"
      expect(find.text('علي سمير'), findsNothing);
      expect(find.text('بانتظار مراجعتي (2)'), findsOneWidget);
      expect(find.text('تمت مراجعتها (2)'), findsOneWidget);
      expect(find.text('الكل (4)'), findsOneWidget);
      expect(find.text('21 من 18 ساعة'), findsOneWidget);
      expect(find.text('فوق الحد'), findsOneWidget);
      // بادج الاعتماد على الـ navigation (جرس الإشعارات له بادج تاني بمفتاحه)
      expect(find.byWidgetPredicate((w) => w is Badge && w.key == null), findsOneWidget);
    });
  }

  testWidgets('filters and search narrow the list', (tester) async {
    await pumpAdvisorApp(tester, size: desktop);

    await tester.tap(find.text('تمت مراجعتها (2)'));
    await tester.pumpAndSettle();
    expect(find.text('علي سمير'), findsOneWidget);
    expect(find.text('سارة خالد'), findsOneWidget);
    expect(find.text('أحمد محسن'), findsNothing);

    await tester.tap(find.text('الكل (4)'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '0003');
    await tester.pumpAndSettle();
    expect(find.text('علي سمير'), findsOneWidget);
    expect(find.text('سارة خالد'), findsNothing);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('لا توجد نتائج'), findsOneWidget);
  });

  testWidgets('the advisor sees the student note and the computed notes', (tester) async {
    await pumpAdvisorApp(tester, size: desktop);

    await openRequest(tester, 'أحمد محسن');
    expect(inDetails(find.text('مفيش ملاحظات: الطلب ماشي مع خطة الطالب')), findsOneWidget);
    expect(inDetails(find.byKey(const Key('student-note'))), findsNothing);

    await openRequest(tester, 'منى حسن');
    expect(inDetails(find.text('محتاجة المادة دي للتخرج')), findsOneWidget);
    expect(inDetails(find.text('الساعات (21) أكتر من الحد المسموح (18)')), findsOneWidget);
    expect(inDetails(find.text('راسب في مواد متاحة الترم ده ومش في الطلب: ELTE 211')), findsOneWidget);
    expect(inDetails(find.text('ممكن يتخرج بالطلب ده: 181 من 171 ساعة')), findsOneWidget);
  });

  testWidgets('desktop: the request opens beside the list', (tester) async {
    await pumpAdvisorApp(tester, size: desktop);

    expect(find.text('اختر طلبًا لمراجعته'), findsOneWidget);
    await openRequest(tester, 'أحمد محسن');

    expect(find.byKey(const Key('requests-list')), findsOneWidget);
    expect(inDetails(find.text('20260001')), findsOneWidget);
    expect(inDetails(find.text('2.67')), findsOneWidget);
    expect(inDetails(find.text('160 من 171')), findsOneWidget);
    expect(inDetails(find.text('المستوى الخامس')), findsOneWidget);
    expect(inDetails(find.text('ELTE 310')), findsOneWidget);
    expect(inDetails(find.text('تحسين')), findsOneWidget);
    expect(inDetails(find.text('13 من 18')), findsOneWidget);
    expect(inDetails(find.textContaining('آخر موعد للإضافة')), findsOneWidget);
  });

  testWidgets('mobile: the request opens as its own page', (tester) async {
    await pumpAdvisorApp(tester, size: mobile);

    await openRequest(tester, 'أحمد محسن');
    expect(find.text('مراجعة الطلب'), findsOneWidget);
    expect(find.byKey(const Key('requests-list')), findsNothing);
    expect(inDetails(find.text('ELTE 310')), findsOneWidget);
  });

  testWidgets('approving asks first, then sends the note', (tester) async {
    final repo = await pumpAdvisorApp(tester, size: desktop);
    await openRequest(tester, 'أحمد محسن');

    await tester.enterText(find.byKey(const Key('advisor-note')), 'راجع التعارضات');
    await scrollToDecision(tester);
    await tester.tap(find.byKey(const Key('approve')));
    await tester.pumpAndSettle();
    expect(repo.calls, isEmpty);

    await tester.tap(find.widgetWithText(FilledButton, 'موافقة').last);
    await tester.pumpAndSettle();

    expect(repo.calls, ['decide(1, true, راجع التعارضات)']);
    expect(find.textContaining('تمت الموافقة'), findsOneWidget);
    // الطلب اتحول للمنسق فبقى من المراجَعة، وخرج من "بانتظار مراجعتي"
    expect(find.text('بانتظار مراجعتي (1)'), findsOneWidget);
    expect(inDetails(find.text('وافقت — عند الكنترول')), findsOneWidget);
    expect(find.byKey(const Key('approve')), findsNothing);
  });

  testWidgets('approving without a note sends none', (tester) async {
    final repo = await pumpAdvisorApp(tester, size: desktop);
    await openRequest(tester, 'منى حسن');

    await scrollToDecision(tester);
    await tester.tap(find.byKey(const Key('approve')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'موافقة').last);
    await tester.pumpAndSettle();

    expect(repo.calls, ['decide(2, true, null)']);
  });

  testWidgets('the TA returns a request with a note, or sends it to the advisor',
      (tester) async {
    final repo = await pumpAdvisorApp(
      tester,
      size: desktop,
      role: UserRole.assistant,
    );
    // شاشة واحدة من غير تبويب "طلابي" ولا "شعبي"
    expect(find.text('طلابي'), findsNothing);
    await openRequest(tester, 'أحمد محسن');
    final forward = find.byKey(const Key('forward'));
    await tester.scrollUntilVisible(forward, 200,
        scrollable: find
            .descendant(of: find.byType(RequestDetailView), matching: find.byType(Scrollable))
            .first);
    expect(find.byKey(const Key('approve')), findsNothing);
    expect(find.byKey(const Key('allow-extra')), findsNothing);

    await tester.ensureVisible(find.byKey(const Key('return')));
    await tester.pumpAndSettle();
    // الإرجاع محتاج ملاحظة
    await tester.tap(find.byKey(const Key('return')));
    await tester.pumpAndSettle();
    expect(find.text('اكتب للطالب يعدّل إيه'), findsOneWidget);
    expect(repo.calls, isEmpty);

    await tester.enterText(find.byKey(const Key('assistant-note')), 'شيل مادة');
    await tester.tap(find.byKey(const Key('return')));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, 'رجّعه للطالب')));
    await tester.pumpAndSettle();
    expect(repo.calls, ['decide(1, false, شيل مادة)']);
    expect(find.text('اترجع الطلب للطالب بملاحظتك'), findsOneWidget);
    // الـ snackbar بيغطي أزرار القرار تحت
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();

    await openRequest(tester, 'منى حسن');
    await tester.scrollUntilVisible(forward, 200,
        scrollable: find
            .descendant(of: find.byType(RequestDetailView), matching: find.byType(Scrollable))
            .first);
    await tester.ensureVisible(forward);
    await tester.pumpAndSettle();
    await tester.tap(forward);
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, 'ابعته للمرشد')));
    await tester.pumpAndSettle();
    expect(repo.calls.last, 'decide(2, true, null)');
    expect(find.text('اتبعت الطلب للمرشد'), findsOneWidget);

    // اللي قرر فيها بتظهر في "تمت مراجعتها" بحالتها من وجهة نظره
    await tester.tap(find.textContaining('تمت مراجعتها'));
    await tester.pumpAndSettle();
    expect(find.text('رجّعته للطالب'), findsWidgets);
    expect(find.text('بعته للمرشد'), findsWidgets);
  });

  for (final (name, size) in [('mobile', mobile), ('desktop', desktop)]) {
    testWidgets(
        '$name: returning a request that leaves the list while refreshing does not crash',
        (tester) async {
      final repo = await pumpAdvisorApp(tester, size: size, role: UserRole.assistant)
        ..dropDecided = true;
      await openRequest(tester, 'أحمد محسن');
      final back = find.byKey(const Key('return'));
      await tester.scrollUntilVisible(back, 200,
          scrollable: find
              .descendant(of: find.byType(RequestDetailView), matching: find.byType(Scrollable))
              .first);
      await tester.enterText(find.byKey(const Key('assistant-note')), 'شيل مادة');
      await tester.ensureVisible(back);
      await tester.pumpAndSettle();
      await tester.tap(back);
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(FilledButton, 'رجّعه للطالب')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(repo.calls, ['decide(1, false, شيل مادة)']);
      expect(find.byType(RequestDetailView), findsNothing);
    });
  }

  testWidgets('rejecting needs a reason that reaches the student', (tester) async {
    final repo = await pumpAdvisorApp(tester, size: desktop);
    await openRequest(tester, 'أحمد محسن');

    await scrollToDecision(tester);
    await tester.tap(find.byKey(const Key('reject')));
    await tester.pumpAndSettle();
    expect(find.text('اكتب سبب الرفض ليصل للطالب'), findsOneWidget);
    expect(repo.calls, isEmpty);
    expect(find.byType(AlertDialog), findsNothing);

    await tester.enterText(find.byKey(const Key('advisor-note')), 'الساعات كتير');
    await tester.tap(find.byKey(const Key('reject')));
    await tester.pumpAndSettle();
    expect(find.text('رفض الطلب'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'رفض'));
    await tester.pumpAndSettle();

    expect(repo.calls, ['decide(1, false, الساعات كتير)']);
    expect(find.textContaining('تم رفض الطلب'), findsOneWidget);
  });

  testWidgets('a database rejection is shown in Arabic', (tester) async {
    await pumpAdvisorApp(tester, size: desktop, result: 'wrong_status');
    await openRequest(tester, 'أحمد محسن');

    await scrollToDecision(tester);
    await tester.tap(find.byKey(const Key('approve')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'موافقة').last);
    await tester.pumpAndSettle();

    expect(
        find.descendant(
            of: find.byType(SnackBar), matching: find.textContaining('تغيرت حالة الطلب')),
        findsOneWidget);
  });

  testWidgets('allowing a graduation extra course is confirmed and remembered',
      (tester) async {
    final repo = await pumpAdvisorApp(tester, size: desktop);
    await openRequest(tester, 'منى حسن');

    await scrollToDecision(tester);
    await tester.tap(find.byKey(const Key('allow-extra')));
    await tester.pumpAndSettle();
    expect(repo.calls, isEmpty);
    await tester.tap(find.widgetWithText(FilledButton, 'سماح'));
    await tester.pumpAndSettle();

    expect(repo.calls, ['extra(2)']);
    expect(find.byKey(const Key('allow-extra')), findsNothing);
    expect(inDetails(find.text('سمحت بمادة إضافية للتخرج لهذا الطالب')), findsOneWidget);
  });

  testWidgets('a reviewed request is read-only and shows the notes',
      (tester) async {
    await pumpAdvisorApp(tester, size: desktop);
    await tester.tap(find.text('تمت مراجعتها (2)'));
    await tester.pumpAndSettle();

    await openRequest(tester, 'سارة خالد');
    expect(find.byKey(const Key('approve')), findsNothing);
    expect(find.byKey(const Key('reject')), findsNothing);
    expect(inDetails(find.text('الساعات كتير')), findsNothing);
    expect(inDetails(find.textContaining('الساعات كتير')), findsOneWidget);
    expect(inDetails(find.text('مرفوض')), findsWidgets);
    expect(inDetails(find.text('مرفوضة')), findsNWidgets(2));
    expect(inDetails(find.text('—')), findsOneWidget);
  });

  testWidgets('the student plan opens from a request', (tester) async {
    final repo = await pumpAdvisorApp(tester, size: desktop);
    await openRequest(tester, 'أحمد محسن');

    await tester.scrollUntilVisible(find.byKey(const Key('open-student')), 200,
        scrollable: find
            .descendant(of: find.byType(RequestDetailView), matching: find.byType(Scrollable))
            .first);
    await tester.tap(find.byKey(const Key('open-student')));
    await tester.pumpAndSettle();

    expect(repo.calls, ['plan(stu-1)']);
    expect(find.text('أحمد محسن'), findsWidgets);
    expect(find.text('الإعدادي'), findsOneWidget);
    expect(find.text('MATH 101'), findsOneWidget);
    expect(find.text('ناجح · B+'), findsOneWidget);
  });

  for (final (name, size) in [('mobile', mobile), ('desktop', desktop)]) {
    testWidgets('$name: students tab lists advisees with their status',
        (tester) async {
      final repo = await pumpAdvisorApp(tester, size: size);
      await tester.tap(find.text('طلابي'));
      await tester.pumpAndSettle();

      expect(find.text('20260001'), findsOneWidget);
      expect(find.text('بانتظار مراجعتك'), findsOneWidget);
      // المسودة مبتتعرضش للمرشد
      expect(find.text('مسودة'), findsNothing);
      expect(find.text('إنذار أكاديمي × 2'), findsOneWidget);
      expect(find.text('غير منتظم'), findsOneWidget);
      expect(find.textContaining('160 من 171 ساعة'), findsWidgets);

      await tester.tap(find.text('منى حسن'));
      await tester.pumpAndSettle();
      expect(repo.calls, ['plan(stu-2)']);
      // على الموبايل سنة واحدة في المرة
      if (size == mobile) {
        await tester.tap(find.text('أولى تخصص'));
        await tester.pumpAndSettle();
      }
      expect(find.text('ELTE 201'), findsOneWidget);
    });
  }

  testWidgets('students can be searched', (tester) async {
    await pumpAdvisorApp(tester, size: desktop);
    await tester.tap(find.text('طلابي'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'منسحب');
    await tester.pumpAndSettle();
    expect(find.text('طالب منسحب'), findsOneWidget);
    expect(find.text('أحمد محسن'), findsNothing);
  });
}
