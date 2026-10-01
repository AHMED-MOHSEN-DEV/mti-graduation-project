import 'package:course_registration/features/coordination/data/coordination_models.dart';
import 'package:course_registration/features/coordination/presentation/widgets/approval_detail_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/coordination_harness.dart';

Finder inDetails(Finder f) =>
    find.descendant(of: find.byType(ApprovalDetailView), matching: f);

Future<void> openTab(WidgetTester tester, String label) async {
  // التبويب جوه الـ rail (تابلت/ديسكتوب) أو الـ bar (موبايل)، مش عنوان قسم في الصفحة
  final rail = find.descendant(of: find.byType(NavigationRail), matching: find.text(label));
  final bar = find.descendant(of: find.byType(NavigationBar), matching: find.text(label));
  await tester.tap(rail.evaluate().isNotEmpty ? rail : bar);
  await tester.pumpAndSettle();
}

Future<void> scrollToDecision(WidgetTester tester) async {
  await tester.scrollUntilVisible(find.byKey(const Key('approve')), 200,
      scrollable: find
          .descendant(of: find.byType(ApprovalDetailView), matching: find.byType(Scrollable))
          .first);
  await tester.ensureVisible(find.byKey(const Key('approve')));
  await tester.pumpAndSettle();
}

void main() {
  test('models parse the rows the database returns', () {
    final overview = StaffOverview.fromJson(overviewJson);
    expect(overview.pendingCoordinator, 2);
    expect(overview.requestsTotal, 15);
    expect(overview.semester!.academicYear, '2026/2027');
    expect(StaffOverview.fromJson({
      'semester': null,
      'requests': <String, dynamic>{},
      'students': <String, dynamic>{},
      'sections': <String, dynamic>{},
    }).semester, isNull);

    final full = StaffSection.fromJson(
        sectionJson2(id: 1, code: 'A 1', title: 'x', capacity: 40, enrolled: 40));
    final nearly = StaffSection.fromJson(
        sectionJson2(id: 2, code: 'A 2', title: 'x', capacity: 40, enrolled: 36));
    final fine = StaffSection.fromJson(
        sectionJson2(id: 3, code: 'A 3', title: 'x', capacity: 40, enrolled: 35));
    expect([full.isFull, nearly.isNearlyFull, fine.isNearlyFull], [true, true, false]);
    expect(full.fill, 1);
    expect(full.matches('a1'), isTrue);
    expect(full.matches('أحمد'), isTrue);
    expect(full.matches('zzz'), isFalse);
  });

  group('overview', () {
    for (final (name, size) in [('mobile', mobile), ('desktop', desktop)]) {
      testWidgets('$name: shows the semester and the numbers', (tester) async {
        await pumpStaffApp(tester, size: size);

        expect(find.text('فصل الخريف 2026/2027'), findsOneWidget);
        expect(find.textContaining('آخر موعد للإضافة'), findsOneWidget);
        expect(find.text('بانتظار الاعتماد'), findsOneWidget);
        expect(find.text('عند المرشدين'), findsOneWidget);
        if (size == mobile) await tester.scrollUntilVisible(find.text('120'), 200);
        expect(find.text('120'), findsOneWidget);
        expect(find.text('73'), findsOneWidget);
      });
    }

    testWidgets('cards open their page', (tester) async {
      await pumpStaffApp(tester, size: desktop);

      await tester.tap(find.byKey(const Key('stat-pending-coordinator')));
      await tester.pumpAndSettle();
      expect(find.text('طلبات الاعتماد'), findsWidgets);
      expect(find.byKey(const Key('approvals-list')), findsOneWidget);
    });

    testWidgets('no current semester is explained', (tester) async {
      final repo = FakeCoordinationRepository()
        ..overview = {...overviewJson, 'semester': null};
      await pumpStaffApp(tester, size: desktop, repository: repo);

      expect(find.textContaining('لا يوجد فصل دراسي حالي'), findsOneWidget);
    });
  });

  group('approvals', () {
    testWidgets('pending requests come first, with counts and a badge', (tester) async {
      await pumpStaffApp(tester, size: desktop);
      await openTab(tester, 'الاعتماد');

      expect(find.text('أحمد محسن'), findsOneWidget);
      expect(find.text('منى حسن'), findsOneWidget);
      expect(find.text('علي سمير'), findsNothing);
      expect(find.text('بانتظار اعتمادي (2)'), findsOneWidget);
      expect(find.text('تم القرار فيها (2)'), findsOneWidget);
      expect(find.text('الكل (4)'), findsOneWidget);
      expect(find.text('21 من 18 ساعة'), findsOneWidget);
      expect(find.byType(Badge), findsWidgets);
    });

    testWidgets('the detail shows the advisor and the advisor note', (tester) async {
      await pumpStaffApp(tester, size: desktop);
      await openTab(tester, 'الاعتماد');
      await tester.tap(find.text('أحمد محسن'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('approvals-list')), findsOneWidget);
      expect(inDetails(find.text('المرشد الأكاديمي: د. مرشد تجريبي')), findsOneWidget);
      expect(inDetails(find.text('ملاحظته: وافقت على الطلب')), findsOneWidget);
      expect(inDetails(find.text('بانتظار اعتمادك')), findsOneWidget);
      expect(inDetails(find.text('ELTE 310')), findsOneWidget);
      expect(inDetails(find.text('160 من 171')), findsOneWidget);
    });

    testWidgets('mobile: the request opens as its own page', (tester) async {
      await pumpStaffApp(tester, size: mobile);
      await openTab(tester, 'الاعتماد');
      await tester.tap(find.text('أحمد محسن'));
      await tester.pumpAndSettle();

      expect(find.text('مراجعة الطلب'), findsOneWidget);
      expect(find.byKey(const Key('approvals-list')), findsNothing);
      expect(inDetails(find.text('ELTE 310')), findsOneWidget);
    });

    testWidgets('approving asks first, then moves the request to decided',
        (tester) async {
      final repo = await pumpStaffApp(tester, size: desktop);
      await openTab(tester, 'الاعتماد');
      await tester.tap(find.text('أحمد محسن'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('coordinator-note')), 'تم');
      await scrollToDecision(tester);
      await tester.tap(find.byKey(const Key('approve')));
      await tester.pumpAndSettle();
      expect(repo.calls, isEmpty);
      await tester.tap(find.widgetWithText(FilledButton, 'اعتماد').last);
      await tester.pumpAndSettle();

      expect(repo.calls, ['decide(1, true, تم)']);
      expect(find.textContaining('تم اعتماد تسجيل أحمد محسن'), findsOneWidget);
      expect(find.text('بانتظار اعتمادي (1)'), findsOneWidget);
      expect(find.byKey(const Key('approve')), findsNothing);
      expect(inDetails(find.text('معتمد')), findsWidgets);
    });

    testWidgets('rejecting needs a reason', (tester) async {
      final repo = await pumpStaffApp(tester, size: desktop);
      await openTab(tester, 'الاعتماد');
      await tester.tap(find.text('منى حسن'));
      await tester.pumpAndSettle();

      await scrollToDecision(tester);
      await tester.tap(find.byKey(const Key('reject')));
      await tester.pumpAndSettle();
      expect(find.text('اكتب سبب الرفض ليصل للطالب'), findsOneWidget);
      expect(repo.calls, isEmpty);

      await tester.enterText(find.byKey(const Key('coordinator-note')), 'تعارض في الجدول');
      await tester.tap(find.byKey(const Key('reject')));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'رفض'));
      await tester.pumpAndSettle();

      expect(repo.calls, ['decide(2, false, تعارض في الجدول)']);
      expect(find.textContaining('تم رفض الطلب'), findsOneWidget);
    });

    testWidgets('a database rejection is shown in Arabic', (tester) async {
      await pumpStaffApp(tester, size: desktop, result: 'wrong_status');
      await openTab(tester, 'الاعتماد');
      await tester.tap(find.text('أحمد محسن'));
      await tester.pumpAndSettle();

      await scrollToDecision(tester);
      await tester.tap(find.byKey(const Key('approve')));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'اعتماد').last);
      await tester.pumpAndSettle();

      expect(
          find.descendant(
              of: find.byType(SnackBar), matching: find.textContaining('تغيرت حالة الطلب')),
          findsOneWidget);
    });

    testWidgets('a decided request is read-only and keeps the note', (tester) async {
      await pumpStaffApp(tester, size: desktop);
      await openTab(tester, 'الاعتماد');
      await tester.tap(find.text('تم القرار فيها (2)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('علي سمير'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('approve')), findsNothing);
      expect(inDetails(find.textContaining('تم الاعتماد')), findsOneWidget);
    });

    testWidgets('the student plan opens from the request', (tester) async {
      final repo = await pumpStaffApp(tester, size: desktop);
      await openTab(tester, 'الاعتماد');
      await tester.tap(find.text('أحمد محسن'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('open-student')));
      await tester.tap(find.byKey(const Key('open-student')));
      await tester.pumpAndSettle();

      expect(repo.calls, ['plan(stu-1)']);
      expect(find.text('MATH 101'), findsOneWidget);
    });
  });

  group('students', () {
    for (final (name, size) in [('mobile', mobile), ('desktop', desktop)]) {
      testWidgets('$name: lists students and opens the plan', (tester) async {
        final repo = await pumpStaffApp(tester, size: size);
        await openTab(tester, 'الطلاب');

        expect(find.text('20260001'), findsOneWidget);
        expect(find.text('2.67'), findsOneWidget);
        expect(find.textContaining('160 من 171 ساعة'), findsOneWidget);

        await tester.tap(find.text('منى حسن'));
        await tester.pumpAndSettle();
        expect(repo.calls, ['plan(stu-2)']);
        expect(find.text('الإعدادي'), findsOneWidget);
      });
    }

    testWidgets('search narrows the list', (tester) async {
      await pumpStaffApp(tester, size: desktop);
      await openTab(tester, 'الطلاب');

      await tester.enterText(find.byType(TextField), '0002');
      await tester.pumpAndSettle();
      expect(find.text('منى حسن'), findsOneWidget);
      expect(find.text('أحمد محسن'), findsNothing);
    });
  });

  group('sections', () {
    testWidgets('shows capacity, waitlist and missing instructors', (tester) async {
      await pumpStaffApp(tester, size: desktop);
      await openTab(tester, 'الشعب');

      expect(find.byKey(const Key('capacity-1')), findsOneWidget);
      expect(find.text('40 من 40'), findsOneWidget);
      expect(find.text('37 من 40'), findsOneWidget);
      expect(find.text('ممتلئة'), findsWidgets);
      expect(find.text('قريبة من الامتلاء'), findsWidgets);
      expect(find.text('انتظار: 3'), findsOneWidget);
      expect(find.text('بدون مدرس'), findsWidgets);
    });

    testWidgets('filters narrow the list', (tester) async {
      await pumpStaffApp(tester, size: desktop);
      await openTab(tester, 'الشعب');

      await tester.tap(find.text('ممتلئة (1)'));
      await tester.pumpAndSettle();
      expect(find.text('MATH 101'), findsOneWidget);
      expect(find.text('PHY 107'), findsNothing);

      await tester.tap(find.text('بدون مدرس (1)'));
      await tester.pumpAndSettle();
      expect(find.text('CHM 106'), findsOneWidget);
      expect(find.text('MATH 101'), findsNothing);

      await tester.tap(find.text('عليها انتظار (1)'));
      await tester.pumpAndSettle();
      expect(find.text('MATH 101'), findsOneWidget);
    });

    testWidgets('a section opens its details', (tester) async {
      await pumpStaffApp(tester, size: desktop);
      await openTab(tester, 'الشعب');

      await tester.tap(find.text('PHY 107'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.textContaining('37 (منهم 20 معتمد)'), findsOneWidget);
      expect(find.text('د. أحمد'), findsWidgets);
    });
  });

  group('warnings', () {
    testWidgets('lists warnings, with no way to record them', (tester) async {
      await pumpStaffApp(tester, size: desktop);
      await openTab(tester, 'الإنذارات');

      expect(find.text('20260001'), findsOneWidget);
      expect(find.text('1.50'), findsOneWidget);
      expect(find.textContaining('فصل الربيع 2025/2026'), findsOneWidget);
      expect(find.byKey(const Key('record-warnings')), findsNothing);
    });
  });
}
