import 'package:course_registration/app.dart';
import 'package:course_registration/features/auth/data/user_role.dart';
import 'package:course_registration/features/auth/providers/auth_providers.dart';
import 'package:course_registration/features/courses/presentation/widgets/section_card.dart';
import 'package:course_registration/features/courses/presentation/widgets/section_details_view.dart';
import 'package:course_registration/features/courses/providers/courses_providers.dart';
import 'package:course_registration/features/registration/data/registration.dart';
import 'package:course_registration/features/registration/data/registration_repository.dart';
import 'package:course_registration/features/registration/providers/registration_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'support/fixtures.dart';

const mobile = Size(400, 800);
const tablet = Size(800, 1000);
const desktop = Size(1400, 900);

/// بيسجل العمليات اللي اتنادت ويرجّع كود ثابت.
class FakeRegistrationRepository implements RegistrationRepository {
  FakeRegistrationRepository({this.result = 'ok'});

  final String result;
  final calls = <String>[];

  @override
  Future<String> addCourse(int sectionId) async {
    calls.add('add_course($sectionId)');
    return result;
  }

  @override
  Future<String> removeCourse(int enrollmentId) async {
    calls.add('remove_course($enrollmentId)');
    return result;
  }

  @override
  Future<String> joinWaitlist(int sectionId) async {
    calls.add('join_waitlist($sectionId)');
    return result;
  }

  @override
  Future<String> submitRequest() async {
    calls.add('submit_request()');
    return result;
  }

  @override
  Future<Registration> fetchRegistration() async => sampleRegistration();

  @override
  Future<AcademicSummary> fetchAcademicSummary() async => sampleSummary;
}

final _session = Session(
  accessToken: 'test',
  tokenType: 'bearer',
  user: const User(
    id: 'student-1',
    appMetadata: {},
    userMetadata: {},
    aud: 'authenticated',
    createdAt: '2026-01-01T00:00:00Z',
  ),
);

/// التطبيق كله بطالب مسجل دخول وبيانات وهمية.
Future<FakeRegistrationRepository> pumpStudentApp(
  WidgetTester tester, {
  required Size size,
  Registration? registration,
  String actionResult = 'ok',
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final repo = FakeRegistrationRepository(result: actionResult);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      sessionProvider.overrideWithValue(_session),
      userRoleProvider.overrideWith((ref) => UserRole.student),
      currentUserNameProvider.overrideWith((ref) => 'طالب تجريبي 1'),
      offeredSectionsProvider.overrideWith((ref) => sampleSections),
      registrationProvider
          .overrideWith((ref) => registration ?? sampleRegistration()),
      academicSummaryProvider.overrideWith((ref) => sampleSummary),
      registrationRepositoryProvider.overrideWithValue(repo),
    ],
    child: const App(),
  ));
  await tester.pumpAndSettle();
  return repo;
}

Future<void> openTab(WidgetTester tester, String label) async {
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

void main() {
  for (final (name, size) in [
    ('mobile', mobile),
    ('tablet', tablet),
    ('desktop', desktop),
  ]) {
    group('$name ${size.width.toInt()}x${size.height.toInt()}', () {
      testWidgets('home shows greeting, stats and registration status',
          (tester) async {
        await pumpStudentApp(tester, size: size);

        expect(find.text('مرحبًا، طالب تجريبي 1'), findsOneWidget);
        expect(find.text('3.25'), findsOneWidget);
        expect(find.text('36 من 171'), findsOneWidget);
        expect(find.text('المستوى الثاني'), findsOneWidget);
        expect(find.text('سجّل موادك'), findsOneWidget);
        expect(find.textContaining('آخر موعد'), findsOneWidget);
      });

      testWidgets('courses list shows every state without overflow',
          (tester) async {
        await pumpStudentApp(tester, size: size);
        await openTab(tester, 'المواد');

        expect(find.text('المرحلة الإعدادية'), findsOneWidget);
        expect(find.text('MATH 101'), findsOneWidget);
        // سبب القفل بالعربي
        await tester.scrollUntilVisible(find.text('BENG 111'), 200,
            scrollable: sectionsList);
        expect(find.textContaining('المتطلب السابق'), findsWidgets);
      });

      testWidgets('cart shows items, credits and submit', (tester) async {
        await pumpStudentApp(tester,
            size: size,
            registration: sampleRegistration(
                status: 'pending_advisor', advisorNote: 'راجع عدد الساعات'));
        await openTab(tester, 'السلة');

        expect(find.text('PHY 107'), findsOneWidget);
        expect(find.text('6 من 18'), findsOneWidget);
        expect(find.textContaining('راجع عدد الساعات'), findsOneWidget);
        expect(find.text('في انتظار المرشد الأكاديمي'), findsOneWidget);
        // الطلب اتبعت بالفعل، فالزرار مقفول
        final button = tester.widget<FilledButton>(
            find.ancestor(
                of: find.text('إرسال للمرشد'),
                matching: find.bySubtype<FilledButton>()));
        expect(button.onPressed, isNull);
      });

      testWidgets('empty cart shows the empty state', (tester) async {
        await pumpStudentApp(tester,
            size: size,
            registration: sampleRegistration(status: null, withItems: false));
        await openTab(tester, 'السلة');

        expect(find.text('السلة فارغة'), findsOneWidget);
        expect(find.text('تصفح المواد'), findsOneWidget);
      });
    });
  }

  testWidgets('desktop: tapping a card shows details beside the list',
      (tester) async {
    await pumpStudentApp(tester, size: desktop);
    await openTab(tester, 'المواد');

    expect(find.text('اختر مادة لعرض تفاصيلها'), findsOneWidget);
    await tester.tap(find.text('MATH 101'));
    await tester.pumpAndSettle();

    // القائمة لسه ظاهرة والتفاصيل جنبها
    expect(find.byType(SectionCard), findsWidgets);
    expect(find.byType(SectionDetailsView), findsOneWidget);
    expect(find.text('أضف للسلة'), findsOneWidget);
  });

  testWidgets('mobile: tapping a card opens the details page', (tester) async {
    await pumpStudentApp(tester, size: mobile);
    await openTab(tester, 'المواد');

    await tester.tap(find.text('MATH 101'));
    await tester.pumpAndSettle();

    expect(find.text('تفاصيل المادة'), findsOneWidget);
    expect(find.byType(SectionCard), findsNothing);
    expect(find.text('أضف للسلة'), findsOneWidget);
  });

  testWidgets('add to cart calls add_course and shows the Arabic rejection',
      (tester) async {
    final repo = await pumpStudentApp(tester,
        size: desktop, actionResult: 'time_conflict');
    await openTab(tester, 'المواد');
    await tester.tap(find.text('MATH 101'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('أضف للسلة'));
    await tester.pumpAndSettle();

    expect(repo.calls, ['add_course(1)']);
    expect(
        find.descendant(
            of: find.byType(SnackBar),
            matching: find.textContaining('يتعارض')),
        findsOneWidget);
  });

  testWidgets('details: prerequisites, full section and locked reason',
      (tester) async {
    final repo = await pumpStudentApp(tester, size: desktop);
    await openTab(tester, 'المواد');

    // مقفولة بالمتطلبات: الزرار مقفول ومعاه السبب
    await tester.tap(find.text('BENG 111'));
    await tester.pumpAndSettle();
    final details = find.byType(SectionDetailsView);
    expect(find.descendant(of: details, matching: find.text('BENG 110')),
        findsOneWidget);
    expect(find.descendant(of: details, matching: find.byIcon(Icons.cancel)),
        findsOneWidget);
    expect(
        find.descendant(of: details, matching: find.byIcon(Icons.check_circle)),
        findsOneWidget);

    // ممتلئة: قائمة الانتظار
    await tester.scrollUntilVisible(find.text('HUM 115'), 200,
        scrollable: sectionsList);
    await tester.tap(find.text('HUM 115'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('انضم لقائمة الانتظار'));
    await tester.pumpAndSettle();
    expect(repo.calls, ['join_waitlist(5)']);

    // سبق النجاح فيها: badge تحسين
    await tester.scrollUntilVisible(find.text('LNG 116'), 200,
        scrollable: sectionsList);
    await tester.tap(find.text('LNG 116'));
    await tester.pumpAndSettle();
    expect(
        find.descendant(
            of: find.byType(SectionDetailsView), matching: find.text('تحسين')),
        findsOneWidget);
  });

  testWidgets('submit asks for confirmation then calls submit_request',
      (tester) async {
    final repo = await pumpStudentApp(tester, size: mobile);
    await openTab(tester, 'السلة');

    await tester.scrollUntilVisible(find.text('إرسال للمرشد'), 200,
        scrollable: find.byType(Scrollable).last);
    await tester.tap(find.text('إرسال للمرشد'));
    await tester.pumpAndSettle();
    expect(repo.calls, isEmpty);

    await tester.tap(find.text('إرسال'));
    await tester.pumpAndSettle();
    expect(repo.calls, ['submit_request()']);
    expect(find.textContaining('تم إرسال الطلب'), findsOneWidget);
  });

  testWidgets('removing a cart item asks for confirmation', (tester) async {
    final repo = await pumpStudentApp(tester, size: mobile);
    await openTab(tester, 'السلة');

    await tester.tap(find.byTooltip('حذف المادة').first);
    await tester.pumpAndSettle();
    expect(repo.calls, isEmpty);

    await tester.tap(find.text('حذف'));
    await tester.pumpAndSettle();
    expect(repo.calls, ['remove_course(11)']);
  });
}

/// الـ scrollable بتاع قائمة المواد.
Finder get sectionsList => find.descendant(
      of: find.byKey(const Key('sections-list')),
      matching: find.byType(Scrollable),
    );
