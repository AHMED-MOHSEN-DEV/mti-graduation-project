// صور الشاشات للعرض التقديمي والمراجعة، من التطبيق نفسه ببيانات الاختبار (مفيش داتابيز).
// مش بتشتغل مع باقي الاختبارات؛ التشغيل:
//   flutter test test/screenshots_test.dart --dart-define=SCREENSHOTS=true
// والصور بتتحفظ في build/screenshots/.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:course_registration/app.dart';
import 'package:course_registration/features/auth/data/user_role.dart';
import 'package:course_registration/features/auth/providers/auth_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'advising_test.dart' as advising;
import 'student_screens_test.dart' as student;
import 'support/coordination_harness.dart' as staff;
import 'support/manager_harness.dart' as manager;

const _enabled = bool.fromEnvironment('SCREENSHOTS');

/// `--dart-define=SCREENSHOT_LANG=en` بيصوّر الواجهة بالإنجليزي، والصور بتتحفظ بـ `_en` في آخر الاسم.
const _en = String.fromEnvironment('SCREENSHOT_LANG') == 'en';

/// النص اللي بيتضغط عليه باللغة اللي بنصوّر بيها.
String _label(String ar, String en) => _en ? en : ar;
const phone = Size(390, 844);
const wide = Size(1440, 900);

Future<void> _loadFonts() async {
  Future<void> load(String family, List<String> files) async {
    final loader = FontLoader(family);
    for (final f in files) {
      loader.addFont(
        Future.value(ByteData.sublistView(File(f).readAsBytesSync())),
      );
    }
    await loader.load();
  }

  await load('IBM Plex Sans Arabic', [
    for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold'])
      'assets/fonts/IBMPlexSansArabic-$w.ttf',
  ]);
  await load('IBM Plex Mono', [
    'assets/fonts/IBMPlexMono-Regular.ttf',
    'assets/fonts/IBMPlexMono-Medium.ttf',
  ]);
  final root = Platform.environment['FLUTTER_ROOT']!;
  await load('MaterialIcons', [
    '$root/bin/cache/artifacts/material_fonts/materialicons-regular.otf',
  ]);
}

/// بيحفظ الشاشة الحالية كـ PNG بدقة [ratio].
Future<void> shot(WidgetTester tester, String name, {double ratio = 2}) async {
  // الصور (اللوجو) محتاجة تتفك برا الـ fake async
  await tester.runAsync(() async {
    for (final e in find.byType(Image).evaluate()) {
      await precacheImage((e.widget as Image).image, e);
    }
  });
  await tester.pumpAndSettle();
  final view = tester.binding.renderViews.first;
  final layer = view.debugLayer! as OffsetLayer;
  final size = view.size;
  final bytes = await tester.runAsync(() async {
    final image = await layer.toImage(Offset.zero & size, pixelRatio: ratio);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  });
  final file = File('build/screenshots/$name${_en ? '_en' : ''}.png')..createSync(recursive: true);
  file.writeAsBytesSync(bytes!);
}

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.tap(find.text(text).last);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(_loadFonts);
  setUp(() => SharedPreferences.setMockInitialValues({if (_en) 'app_locale': 'en'}));

  group('screenshots', skip: !_enabled, () {
    testWidgets('login', (tester) async {
      for (final (name, size) in [('mobile', phone), ('desktop', wide)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        await tester.pumpWidget(
          ProviderScope(
            key: UniqueKey(),
            overrides: [sessionProvider.overrideWithValue(null)],
            child: const App(),
          ),
        );
        await tester.pumpAndSettle();
        await shot(tester, '${name}_01_login');
      }
      tester.view.reset();
    });

    testWidgets('student on the phone', (tester) async {
      await student.pumpStudentApp(tester, size: phone);
      await shot(tester, 'mobile_02_student_home');
      await tapText(tester, _label('المواد', 'Courses'));
      await shot(tester, 'mobile_03_student_courses');
      await tester.tap(find.byType(Card).first);
      await tester.pumpAndSettle();
      await shot(tester, 'mobile_04_student_course_details');
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await tester.pumpAndSettle();
      await tapText(tester, _label('طلبي', 'My request'));
      await shot(tester, 'mobile_05_student_request');
      await tapText(tester, _label('خطتي', 'My plan'));
      await shot(tester, 'mobile_06_student_plan');
    });

    testWidgets('student on the desktop', (tester) async {
      await student.pumpStudentApp(tester, size: wide);
      await tapText(tester, _label('المواد', 'Courses'));
      await shot(tester, 'desktop_02_student_courses', ratio: 1.5);
    });

    testWidgets('advisor', (tester) async {
      await advising.pumpAdvisorApp(tester, size: wide);
      await tester.tap(find.byType(Card).first);
      await tester.pumpAndSettle();
      await shot(tester, 'desktop_03_advisor_request', ratio: 1.5);
    });

    testWidgets('control', (tester) async {
      await staff.pumpStaffApp(tester, size: wide, role: UserRole.admin);
      await shot(tester, 'desktop_04_control_overview', ratio: 1.5);
      await tapText(tester, _label('الاعتماد', 'Approvals'));
      await tester.tap(find.byType(Card).first);
      await tester.pumpAndSettle();
      await shot(tester, 'desktop_05_control_approval', ratio: 1.5);
    });

    testWidgets('control timetable', (tester) async {
      final env = await manager.pumpManagerApp(tester, size: wide, role: UserRole.admin);
      for (final i in [0, 1]) {
        env.coordination.sections[i] = {
          ...env.coordination.sections[i],
          'group_name': 'Communication Phase 1-C',
        };
      }
      await tapText(tester, _label('الشعب', 'Sections'));
      await tapText(tester, _label('الجدول الأسبوعي', 'Weekly timetable'));
      await shot(tester, 'desktop_07_control_timetable', ratio: 1.5);
    });

    testWidgets('IT', (tester) async {
      await manager.pumpManagerApp(tester, size: wide);
      await shot(tester, 'desktop_06_it_accounts', ratio: 1.5);
    });
  });
}
