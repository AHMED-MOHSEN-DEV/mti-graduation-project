import 'dart:convert';
import 'dart:io';

import 'package:course_registration/core/files/file_gateway.dart';
import 'package:course_registration/app.dart';
import 'package:course_registration/core/l10n/l10n.dart';
import 'package:course_registration/features/auth/providers/auth_providers.dart';
import 'package:course_registration/features/courses/presentation/widgets/section_card.dart';
import 'package:course_registration/core/l10n/locale_controller.dart';
import 'package:course_registration/features/auth/data/user_role.dart';
import 'package:course_registration/features/manager/data/catalog_models.dart';
import 'package:course_registration/features/manager/data/manager_models.dart';
import 'package:course_registration/features/notifications/data/notification_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'advising_test.dart' show pumpAdvisorApp;
import 'student_screens_test.dart' show pumpStudentApp;
import 'support/coordination_harness.dart' show pumpStaffApp;
import 'support/manager_harness.dart'
    show pumpManagerApp, programJson, regulationJson;
import 'teaching_test.dart' show pumpInstructorApp;
import 'support/nav.dart';

final _arabicLetters = RegExp(r'[؀-ۿ]');
const _desktop = Size(1800, 1000);
const _mobile = Size(400, 800);

Map<String, dynamic> _arb(String lang) =>
    jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync())
        as Map<String, dynamic>;

Set<String> _placeholders(String message) => {
  for (final m in RegExp(r'\{(\w+)(?:,|\})').allMatches(message)) m.group(1)!,
};

/// كل النصوص العربي اللي ظاهرة (أو موجودة في الشجرة) دلوقتي: نصوص وtooltips وعناوين الحقول.
Set<String> _arabicOnScreen(WidgetTester tester) {
  final found = <String>{};
  void add(String? s) {
    if (s != null && _arabicLetters.hasMatch(s)) found.add(s);
  }

  for (final w in tester.allWidgets) {
    if (w is Text) {
      add(w.data);
      add(w.textSpan?.toPlainText());
      add(w.semanticsLabel);
    } else if (w is RichText) {
      add(w.text.toPlainText());
    } else if (w is Tooltip) {
      add(w.message);
    } else if (w is TextField) {
      add(w.decoration?.labelText);
      add(w.decoration?.hintText);
      add(w.decoration?.helperText);
    }
  }
  return found;
}

/// بيمر على كل تبويبات الـ rail (ديسكتوب) واحد واحد، ويرجّع النصوص العربي اللي ظهرت.
Future<Set<String>> _visitEveryTab(WidgetTester tester) async {
  final found = <String>{};
  final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
  for (var i = 0; i < rail.destinations.length; i++) {
    tester
        .widget<NavigationRail>(find.byType(NavigationRail))
        .onDestinationSelected!(i);
    await tester.pumpAndSettle();
    found.addAll(_arabicOnScreen(tester));
  }
  return found;
}

/// بيانات تجريبية بالعربي في الـ fixtures (أسماء أشخاص وبرامج)، مش نصوص واجهة.
/// نصوص عربي جاية من بيانات الاختبار نفسها (أسماء ناس وبرامج ولوائح) مش من الواجهة.
/// النص بيعتبر بيانات لو مفضلش فيه عربي بعد شيل الأسماء دي بالظبط.
const _fixtureData = [
  'طالب تجريبي 1',
  'طالب تجريبي 2',
  'طالب منسحب',
  'مرشد تجريبي',
  'أحمد محسن',
  'منى حسن',
  'د. أحمد',
  'هندسة الاتصالات',
  'لائحة 2007',
];

bool _isFixtureData(String s) {
  var rest = s;
  for (final name in _fixtureData) {
    rest = rest.replaceAll(name, '');
  }
  return !_arabicLetters.hasMatch(rest);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('translation files', () {
    final ar = _arb('ar');
    final en = _arb('en');
    final keys = ar.keys.where((k) => !k.startsWith('@')).toSet();

    test('Arabic and English have exactly the same messages', () {
      final enKeys = en.keys.where((k) => !k.startsWith('@')).toSet();
      expect(enKeys.difference(keys), isEmpty, reason: 'only in English');
      expect(keys.difference(enKeys), isEmpty, reason: 'only in Arabic');
    });

    test('every message has the same placeholders in both languages', () {
      for (final key in keys.where((k) => k != '@@locale')) {
        expect(
          _placeholders(en[key] as String),
          _placeholders(ar[key] as String),
          reason: key,
        );
      }
    });

    test('English messages contain no Arabic text, and are never empty', () {
      for (final key in keys.where((k) => k != '@@locale')) {
        final text = en[key] as String;
        expect(text.trim(), isNotEmpty, reason: key);
        // اسم اللغة العربية بيتكتب بالعربي عن قصد، ومش في الـ ARB
        expect(_arabicLetters.hasMatch(text), isFalse, reason: '$key: $text');
      }
    });

    test(
      'Arabic messages are Arabic, apart from the ones that are only symbols',
      () {
        const allowed = {'csvListJoin', 'studentToAdvisor'};
        for (final key in keys.where(
          (k) => k != '@@locale' && !allowed.contains(k),
        )) {
          final text = ar[key] as String;
          final plain = text.replaceAll(RegExp(r'\{[^}]*\}'), '').trim();
          if (plain.isEmpty || !RegExp(r'[A-Za-z]').hasMatch(text)) continue;
          // رسالة فيها حروف إنجليزية: لازم يكون فيها عربي كمان (أسماء أعمدة وأكواد بس)
          expect(_arabicLetters.hasMatch(text), isTrue, reason: '$key: $text');
        }
      },
    );

    test('helpers outside widgets follow the current language', () {
      final previous = currentLocale;
      addTearDown(() => currentLocale = previous);

      currentLocale = const Locale('ar');
      expect(tr.signOut, 'تسجيل الخروج');
      expect(UserRole.coordinator.labelAr, 'منسق البرنامج');

      currentLocale = const Locale('en');
      expect(tr.signOut, 'Sign out');
      expect(UserRole.coordinator.labelAr, 'Coordinator');
      expect(UserRole.systemManager.labelAr, 'System manager');
    });
  });

  group('data names', () {
    tearDown(() => currentLocale = const Locale('ar'));

    test(
      'programs and regulations show the English name in English when they have one',
      () {
        final program = ProgramOption.fromJson(programJson());
        final regulation = Regulation.fromJson(
          regulationJson()..['name_en'] = 'Regulation 2007',
        );
        currentLocale = const Locale('ar');
        expect(program.displayName, 'هندسة الاتصالات');
        expect(regulation.displayName, 'لائحة 2007');
        currentLocale = const Locale('en');
        expect(program.displayName, 'Communications');
        expect(regulation.displayName, 'Regulation 2007');
        // من غير اسم إنجليزي بنرجع للعربي بدل ما يظهر فاضي
        expect(Regulation.fromJson(regulationJson()).displayName, 'لائحة 2007');
      },
    );

    test(
      'a notification shows its English text in English, and Arabic when missing',
      () {
        final both = AppNotification.fromJson({
          'id': 1,
          'title': 'تم رصد درجة',
          'body': 'نص',
          'created_at': '2026-10-01T10:00:00Z',
          'read_at': null,
          'title_en': 'Grade recorded',
          'body_en': 'A grade was recorded',
        });
        final arabicOnly = AppNotification.fromJson({
          'id': 2,
          'title': 'قديم',
          'body': 'نص قديم',
          'created_at': '2026-10-01T10:00:00Z',
          'read_at': null,
          'title_en': null,
          'body_en': null,
        });
        currentLocale = const Locale('ar');
        expect(both.displayTitle, 'تم رصد درجة');
        currentLocale = const Locale('en');
        expect(both.displayTitle, 'Grade recorded');
        expect(both.displayBody, 'A grade was recorded');
        expect(arabicOnly.displayTitle, 'قديم');
      },
    );
  });

  group('plurals and dates', () {
    test('credit, day and seat counts follow each language', () {
      final ar = lookupAppLocalizations(const Locale('ar'));
      final en = lookupAppLocalizations(const Locale('en'));
      expect(ar.creditsCount(1), 'ساعة واحدة');
      expect(ar.creditsCount(2), 'ساعتان');
      expect(ar.creditsCount(5), '5 ساعات');
      expect(ar.creditsCount(15), '15 ساعة');
      expect(ar.daysCount(2), 'يومان');
      expect(ar.seatsCount(4), '4 أماكن');
      expect(en.creditsCount(1), '1 credit');
      expect(en.creditsCount(3), '3 credits');
      expect(en.daysCount(1), '1 day');
      expect(en.seatsCount(12), '12 seats');
    });

    test('relative time in English', () {
      final en = lookupAppLocalizations(const Locale('en'));
      expect(en.minutesAgo(5), '5 minutes ago');
      expect(en.hoursAgo(1), '1 hour ago');
      expect(en.daysAgo(3), '3 days ago');
      expect(en.timeJustNow, 'Just now');
    });
  });

  group('switching the language', () {
    testWidgets(
      'the button switches the whole app, keeps working, and flips direction',
      (tester) async {
        await pumpStaffApp(tester, size: _desktop);
        expect(find.text('نظرة عامة'), findsWidgets);
        expect(
          Directionality.of(tester.element(find.byType(Scaffold).first)),
          TextDirection.rtl,
        );

        await tester.tap(find.byKey(const Key('language-button')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('language-en')));
        await tester.pumpAndSettle();

        expect(find.text('Overview'), findsWidgets);
        expect(find.text('نظرة عامة'), findsNothing);
        expect(
          find.descendant(
            of: find.byKey(const Key('account-badge')),
            matching: find.text('Coordinator'),
          ),
          findsOneWidget,
        );
        expect(
          Directionality.of(tester.element(find.byType(Scaffold).first)),
          TextDirection.ltr,
        );
        expect(tester.takeException(), isNull);

        await tester.tap(find.byKey(const Key('language-button')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('language-ar')));
        await tester.pumpAndSettle();
        expect(find.text('نظرة عامة'), findsWidgets);
        expect(
          find.descendant(
            of: find.byKey(const Key('account-badge')),
            matching: find.text('منسق البرنامج'),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets('the choice is saved and restored on the next start', (
      tester,
    ) async {
      await pumpStaffApp(tester, size: _desktop);
      await tester.tap(find.byKey(const Key('language-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('language-en')));
      await tester.pumpAndSettle();

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('app_locale'), 'en');
    });

    testWidgets('a saved English choice starts the app in English', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({'app_locale': 'en'});
      await pumpStaffApp(tester, size: _desktop);
      expect(find.text('Overview'), findsWidgets);
      expect(find.text('Sign out'), findsNothing); // tooltip only
      expect(find.byTooltip('Sign out'), findsOneWidget);
    });

    testWidgets('an unknown saved value falls back to Arabic', (tester) async {
      SharedPreferences.setMockInitialValues({'app_locale': 'fr'});
      await pumpStaffApp(tester, size: _desktop);
      expect(find.text('نظرة عامة'), findsWidgets);
    });

    testWidgets('on a phone the extra button still fits in the app bar', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({'app_locale': 'en'});
      await pumpStaffApp(tester, size: _mobile);
      expect(find.byKey(const Key('language-button')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    for (final (name, pump) in <(String, Future<void> Function(WidgetTester))>[
      ('student', (t) => pumpStudentApp(t, size: _mobile)),
      ('advisor', (t) => pumpAdvisorApp(t, size: _mobile)),
      ('coordinator', (t) => pumpStaffApp(t, size: _mobile)),
      ('admin', (t) => pumpStaffApp(t, size: _mobile, role: UserRole.admin)),
      ('instructor', (t) => pumpInstructorApp(t, size: _mobile)),
      ('system manager', (t) => pumpManagerApp(t, size: _mobile)),
    ]) {
      testWidgets('English app bar fits on a phone: $name', (tester) async {
        SharedPreferences.setMockInitialValues({'app_locale': 'en'});
        await pump(tester);
        expect(find.byKey(const Key('language-button')), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    test('the controller only accepts the supported languages', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final controller = container.read(localeProvider.notifier);
      controller.select(const Locale('fr'));
      expect(container.read(localeProvider), const Locale('ar'));
    });
  });

  group('login screen', () {
    Future<void> pumpLogin(WidgetTester tester) async {
      tester.view.physicalSize = _mobile;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sessionProvider.overrideWithValue(null)],
          child: const App(),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('has a language button that switches the form', (tester) async {
      await pumpLogin(tester);
      expect(find.text('تسجيل الدخول'), findsWidgets);
      expect(find.byKey(const Key('language-button')), findsOneWidget);

      await tester.tap(find.byKey(const Key('language-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('language-en')));
      await tester.pumpAndSettle();

      expect(find.text('Sign in'), findsWidgets);
      expect(find.text('University code'), findsWidgets);
      expect(find.text('Password'), findsWidgets);
      expect(_arabicOnScreen(tester), isEmpty);
      expect(tester.takeException(), isNull);
    });

    testWidgets('validation messages follow the language', (tester) async {
      SharedPreferences.setMockInitialValues({'app_locale': 'en'});
      await pumpLogin(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
      await tester.pumpAndSettle();
      expect(find.text('Enter the university code'), findsOneWidget);
      expect(find.text('Enter the password'), findsOneWidget);
    });
  });

  group('English screens show no Arabic interface text', () {
    setUp(() => SharedPreferences.setMockInitialValues({'app_locale': 'en'}));

    void expectClean(Set<String> arabic) {
      final leaks = arabic.where((s) => !_isFixtureData(s)).toList()..sort();
      expect(leaks, isEmpty, reason: 'Arabic text left in the English UI');
    }

    testWidgets('student', (tester) async {
      await pumpStudentApp(tester, size: _desktop);
      final found = await _visitEveryTab(tester);
      expectClean(found);
    });

    testWidgets('advisor', (tester) async {
      await pumpAdvisorApp(tester, size: _desktop);
      final found = await _visitEveryTab(tester);
      expectClean(found);
    });

    testWidgets('coordinator', (tester) async {
      await pumpStaffApp(tester, size: _desktop);
      final found = await _visitEveryTab(tester);
      expectClean(found);
    });

    testWidgets('admin', (tester) async {
      await pumpStaffApp(tester, size: _desktop, role: UserRole.admin);
      final found = await _visitEveryTab(tester);
      expectClean(found);
    });

    testWidgets('instructor', (tester) async {
      await pumpInstructorApp(tester, size: _desktop);
      final found = await _visitEveryTab(tester);
      expectClean(found);
    });

    testWidgets('system manager dialogs and detail panes', (tester) async {
      final env = await pumpManagerApp(
        tester,
        size: _desktop,
        picked: const PickedTextFile(name: 'x.csv', content: 'a,b\n1,2\n'),
      );
      final found = <String>{};
      Future<void> scanAndClose() async {
        found.addAll(_arabicOnScreen(tester));
        final dialog = find.byWidgetPredicate(
          (w) => w is AlertDialog || w is Dialog,
        );
        if (dialog.evaluate().isNotEmpty) {
          Navigator.of(tester.element(dialog.first)).pop();
          await tester.pumpAndSettle();
        }
      }

      // الحسابات: إضافة حساب (طالب ثم منسق) واستيراد من ملف
      await openNavTab(tester, 'Accounts');
      await tester.tap(find.text('Add an account'));
      await tester.pumpAndSettle();
      await scanAndClose();
      await tester.tap(find.text('Add an account'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('user-role')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Coordinator').last);
      await tester.pumpAndSettle();
      await scanAndClose();
      await tester.tap(find.text('Import from a file'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Choose a file'));
      await tester.pumpAndSettle();
      await scanAndClose();

      // اللوائح: المعالج واللائحة الفاضية وخطة برنامج والنشر
      await openNavTab(tester, 'Regulations');
      await tester.tap(find.byKey(const Key('new-regulation-wizard')));
      await tester.pumpAndSettle();
      // كل خطوات المعالج: الورقة الأول (بمراجعتها وملاحظاتها)، وبعدها البيانات
      env.files.picked = const PickedTextFile(
        name: 'plan.csv',
        content:
            'type,code,title,credits,year,term,prerequisites\n'
            'group,EL,Electives,2,3,,\n'
            'course,ZZ 1,First,3,0,1,ZZ 9\n'
            'course,ZZ 2,Second,3,0,1,ZZ 1\n',
      );
      found.addAll(_arabicOnScreen(tester));
      await tester.tap(find.byKey(const Key('wiz-pick')));
      await tester.pumpAndSettle();
      found.addAll(_arabicOnScreen(tester));
      await tester.tap(find.byKey(const Key('wiz-next')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('wiz-reg-code')), 'R1');
      await tester.enterText(find.byKey(const Key('wiz-reg-name')), 'R');
      for (var step = 0; step < 4; step++) {
        found.addAll(_arabicOnScreen(tester));
        if (step == 2) {
          await tester.enterText(find.byKey(const Key('wiz-prog-code')), 'P1');
          await tester.enterText(
            find.byKey(const Key('wiz-prog-name-ar')),
            'P',
          );
          await tester.enterText(
            find.byKey(const Key('wiz-prog-name-en')),
            'P',
          );
        }
        if (step == 3) break;
        await tester.tap(find.byKey(const Key('wiz-next')));
        await tester.pumpAndSettle();
      }
      await scanAndClose();
      await tester.tap(find.byKey(const Key('new-regulation-empty')));
      await tester.pumpAndSettle();
      await scanAndClose();
      await tester.tap(find.byKey(const Key('program-1')));
      await tester.pumpAndSettle();
      found.addAll(_arabicOnScreen(tester));
      await tester.tap(find.byKey(const Key('publish-1')));
      await tester.pumpAndSettle();
      await scanAndClose();

      // نقل البيانات: كل زرار استيراد
      await openNavTab(tester, 'Data');
      found.addAll(_arabicOnScreen(tester));
      for (final key in [
        'import-package',
        'import-users',
        'import-courses',
        'import-plan',
      ]) {
        await tester.tap(find.byKey(Key(key)));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Choose a file'));
        await tester.pumpAndSettle();
        await scanAndClose();
      }
      expect(env.repo.calls, isEmpty);
      expectClean(found);
    });

    testWidgets('student detail panes, cart and plan', (tester) async {
      await pumpStudentApp(tester, size: _desktop);
      final found = <String>{};
      void goTo(int i) => tester
          .widget<NavigationRail>(find.byType(NavigationRail))
          .onDestinationSelected!(i);

      goTo(1);
      await tester.pumpAndSettle();
      final cards = find.byType(SectionCard);
      for (var i = 0; i < cards.evaluate().length && i < 6; i++) {
        await tester.ensureVisible(cards.at(i));
        await tester.pumpAndSettle();
        await tester.tap(cards.at(i));
        await tester.pumpAndSettle();
        found.addAll(_arabicOnScreen(tester));
      }
      goTo(2);
      await tester.pumpAndSettle();
      found.addAll(_arabicOnScreen(tester));
      goTo(3);
      await tester.pumpAndSettle();
      final tiles = find.byType(ListTile);
      for (var i = 0; i < tiles.evaluate().length && i < 4; i++) {
        await tester.tap(tiles.at(i), warnIfMissed: false);
        await tester.pumpAndSettle();
        found.addAll(_arabicOnScreen(tester));
      }
      expectClean(found);
    });

    testWidgets('system manager', (tester) async {
      await pumpManagerApp(tester, size: _desktop);
      final found = await _visitEveryTab(tester);
      expectClean(found);
    });
  });
}
