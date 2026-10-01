import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// بيفتح تبويب بالاسم من أي مكان هو فيه: الـ rail (تابلت/ديسكتوب)، أو الـ bar تحت (موبايل)،
/// أو من "المزيد" لو التبويبات أكتر من 5.
Future<void> openNavTab(WidgetTester tester, String label) async {
  final rail = find.descendant(of: find.byType(NavigationRail), matching: find.text(label));
  final bar = find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

  if (rail.evaluate().isNotEmpty) {
    await tester.tap(rail);
  } else if (bar.evaluate().isNotEmpty) {
    await tester.tap(bar);
  } else {
    await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('المزيد')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, label));
  }
  await tester.pumpAndSettle();
}
