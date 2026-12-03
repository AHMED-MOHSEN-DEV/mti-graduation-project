import 'package:course_registration/app.dart';
import 'package:course_registration/core/layout/list_detail_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/manager_harness.dart';

/// على الديسكتوب العادي: لوح واحد في المرة بدل لوحين مزنوقين جنب بعض.
void main() {
  testWidgets(
    'normal desktop: list alone, then the plan takes the full width',
    (tester) async {
      await pumpManagerApp(tester, size: const Size(1400, 900));
      await tester.tap(find.text('اللوائح').first);
      await tester.pumpAndSettle();

      // من غير اختيار: القائمة لوحدها، ومفيش لوح "اختر برنامجًا" فاضي جنبها
      expect(find.byKey(const Key('regulations-list')), findsOneWidget);
      expect(find.text('اختر برنامجًا لتعديل خطته'), findsNothing);

      await tester.tap(find.byKey(const Key('program-1')));
      await tester.pumpAndSettle();

      // الخطة بالعرض كله، والقائمة مستخبية لحد ما تطلبها
      expect(find.byKey(const Key('detail-back')), findsOneWidget);
      expect(find.text('Mathematics (I)'), findsWidgets);
      expect(
        find.byKey(const Key('regulations-list')).hitTestable(),
        findsNothing,
      );

      // "القائمة" بتطلعها فوق الخطة، والستارة بتقفلها
      await tester.tap(find.byKey(const Key('detail-browse')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('regulations-list')).hitTestable(),
        findsOneWidget,
      );
      // القائمة بتطلع من البداية (يمين في العربي)، فالستارة على الشمال
      await tester.tapAt(const Offset(150, 600));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('regulations-list')).hitTestable(),
        findsNothing,
      );

      // رجوع للقائمة بيلغي الاختيار
      await tester.tap(find.byKey(const Key('detail-back')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('detail-back')), findsNothing);
      expect(
        find.byKey(const Key('regulations-list')).hitTestable(),
        findsOneWidget,
      );
    },
  );

  testWidgets('wide desktop keeps list and detail side by side', (
    tester,
  ) async {
    await pumpManagerApp(tester, size: const Size(1800, 1000));
    await tester.tap(find.text('اللوائح').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('program-1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('detail-back')), findsNothing);
    expect(
      find.byKey(const Key('regulations-list')).hitTestable(),
      findsOneWidget,
    );
    expect(find.byType(ListDetailLayout), findsOneWidget);
    expect(find.byType(App), findsOneWidget);
  });

  testWidgets('the program plan shows as a tree with a grid toggle', (
    tester,
  ) async {
    await pumpManagerApp(tester, size: const Size(1800, 1000), planTree: true);
    await tester.tap(find.text('اللوائح').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('program-1')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('plan-view-mode')), findsOneWidget);
    expect(find.byKey(const Key('plan-tree-1')), findsOneWidget);

    await tester.tap(find.text('جدول الخطة').first);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('plan-tree-1')), findsNothing);
  });
}
