import 'dart:io';
import 'dart:typed_data';

import 'package:course_registration/core/l10n/l10n.dart';
import 'package:course_registration/features/auth/providers/auth_providers.dart';
import 'package:course_registration/features/transcript/data/transcript_models.dart';
import 'package:course_registration/features/transcript/data/transcript_pdf.dart';
import 'package:course_registration/features/transcript/data/transcript_repository.dart';
import 'package:course_registration/features/transcript/presentation/transcript_screen.dart';
import 'package:course_registration/features/transcript/providers/transcript_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'student_screens_test.dart' show pumpStudentApp;

Map<String, dynamic> sampleTranscriptJson({bool empty = false}) => {
      'student': {
        'id': 'stu-1',
        'university_code': '20260001',
        'full_name': 'طالب تجريبي 1',
        'status': 'active',
        'program_code': 'COMM',
        'program_name': 'هندسة الاتصالات',
        'regulation_code': 'R2007',
        'regulation_name': 'لائحة الساعات المعتمدة 2007',
        'program_credits': 171,
        'admission': {'academic_year': '2024/2025', 'term': 'fall'},
      },
      'summary': {'gpa': 3.12, 'earned_credits': 26, 'level': 'Freshman'},
      'semesters': empty
          ? []
          : [
              {
                'semester_id': 5,
                'academic_year': '2024/2025',
                'term': 'fall',
                'semester_gpa': 2.85,
                'cumulative_gpa': 2.85,
                'attempted_credits': 15,
                'earned_credits': 12,
                'courses': [
                  {'code': 'MATH 101', 'title': 'Mathematics (I)', 'credits': 3, 'grade': 'B+', 'points': 3.3, 'is_improvement': false, 'counts_in_gpa': true},
                  {'code': 'PHY 107', 'title': 'Physics (I)', 'credits': 3, 'grade': 'F', 'points': 0, 'is_improvement': false, 'counts_in_gpa': true},
                  {'code': 'HUM 115', 'title': 'History of Engineering', 'credits': 2, 'grade': 'A', 'points': 4, 'is_improvement': false, 'counts_in_gpa': true},
                  {'code': 'BENG 103', 'title': 'Engineering Drawing (I)', 'credits': 3, 'grade': 'B', 'points': 3, 'is_improvement': false, 'counts_in_gpa': true},
                  {'code': 'LNG 116', 'title': 'English Language (I)', 'credits': 4, 'grade': 'P', 'points': null, 'is_improvement': false, 'counts_in_gpa': false},
                ],
              },
              {
                'semester_id': 6,
                'academic_year': '2024/2025',
                'term': 'spring',
                'semester_gpa': 3.4,
                'cumulative_gpa': 3.12,
                'attempted_credits': 14,
                'earned_credits': 14,
                'courses': [
                  {'code': 'PHY 107', 'title': 'Physics (I)', 'credits': 3, 'grade': 'C+', 'points': 2.3, 'is_improvement': false, 'counts_in_gpa': true},
                  {'code': 'MATH 101', 'title': 'Mathematics (I)', 'credits': 3, 'grade': 'A-', 'points': 3.7, 'is_improvement': true, 'counts_in_gpa': true},
                  {'code': 'MATH 102', 'title': 'Mathematics (II)', 'credits': 3, 'grade': null, 'points': null, 'is_improvement': false, 'counts_in_gpa': false},
                ],
              },
            ],
    };

class FakeTranscriptRepository implements TranscriptRepository {
  FakeTranscriptRepository({this.json});

  Map<String, dynamic>? json;
  final calls = <String>[];

  @override
  Future<Transcript> fetchMine() async {
    calls.add('mine');
    return Transcript.fromJson(json ?? sampleTranscriptJson());
  }

  @override
  Future<Transcript> fetchFor(String studentId) async {
    calls.add('for($studentId)');
    return Transcript.fromJson(json ?? sampleTranscriptJson());
  }
}

class FakePrinter implements TranscriptPrinter {
  final printed = <String>[];
  final saved = <String>[];
  Uint8List? lastBytes;

  @override
  Future<void> printPdf(Uint8List bytes, {required String name}) async {
    printed.add(name);
    lastBytes = bytes;
  }

  @override
  Future<bool> savePdf(Uint8List bytes, {required String name}) async {
    saved.add(name);
    lastBytes = bytes;
    return true;
  }
}

Future<(FakeTranscriptRepository, FakePrinter)> pumpTranscript(
  WidgetTester tester, {
  String? studentId,
  Map<String, dynamic>? json,
  Locale locale = const Locale('ar'),
  Size size = const Size(1400, 900),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  currentLocale = locale;
  addTearDown(() => currentLocale = const Locale('ar'));

  final repo = FakeTranscriptRepository(json: json);
  final printer = FakePrinter();
  await tester.pumpWidget(ProviderScope(
    overrides: [
      transcriptRepositoryProvider.overrideWithValue(repo),
      transcriptPrinterProvider.overrideWithValue(printer),
      dataScopeProvider.overrideWithValue(('stu-1', 'ar')),
    ],
    child: MaterialApp(
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: TranscriptScreen(studentId: studentId),
    ),
  ));
  await tester.pumpAndSettle();
  return (repo, printer);
}

void main() {
  test('the transcript parses every part of the database JSON', () {
    final t = Transcript.fromJson(sampleTranscriptJson());
    expect(t.student.universityCode, '20260001');
    expect(t.student.admissionTerm, 'fall');
    expect(t.gpa, 3.12);
    expect(t.semesters, hasLength(2));
    expect(t.semesters.first.courses, hasLength(5));
    expect(t.semesters.last.courses.last.grade, isNull);
    expect(t.semesters.last.courses[1].isImprovement, isTrue);
    expect(Transcript.fromJson(sampleTranscriptJson(empty: true)).isEmpty, isTrue);
  });

  for (final lang in ['ar', 'en']) {
    test('the PDF is built in $lang with the app fonts', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      currentLocale = Locale(lang);
      addTearDown(() => currentLocale = const Locale('ar'));
      final bytes = await buildTranscriptPdf(
        Transcript.fromJson(sampleTranscriptJson()),
        l10n: lookupAppLocalizations(Locale(lang)),
        fonts: await TranscriptFonts.load(),
        rtl: lang == 'ar',
        issuedOn: DateTime(2026, 10, 25),
      );
      expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
      expect(bytes.length, greaterThan(10000));
      // للمراجعة بالعين: TRANSCRIPT_PDF_DIR=<folder> flutter test test/transcript_test.dart
      final dir = Platform.environment['TRANSCRIPT_PDF_DIR'];
      if (dir != null) File('$dir/transcript-$lang.pdf').writeAsBytesSync(bytes);
    });
  }

  test('a transcript without grades still makes a PDF', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final bytes = await buildTranscriptPdf(
      Transcript.fromJson(sampleTranscriptJson(empty: true)),
      l10n: lookupAppLocalizations(const Locale('ar')),
      fonts: await TranscriptFonts.load(),
      rtl: true,
    );
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
  });

  testWidgets('the screen shows the student, every semester and the GPAs', (tester) async {
    final (repo, _) = await pumpTranscript(tester);
    expect(repo.calls, ['mine']);
    expect(find.text('طالب تجريبي 1'), findsOneWidget);
    expect(find.text('هندسة الاتصالات (COMM)'), findsOneWidget);
    expect(find.byKey(const Key('transcript-semester-5')), findsOneWidget);
    expect(find.byKey(const Key('transcript-semester-6')), findsOneWidget);
    expect(find.text('المعدل الفصلي: 2.85'), findsOneWidget);
    expect(find.text('المعدل التراكمي: 3.12'), findsOneWidget);
    expect(find.text('الساعات المجتازة: 12 من 15'), findsOneWidget);
    expect(find.text('لم تُرصد'), findsOneWidget);
    expect(find.text('تحسين'), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const Key('transcript-gpa'))).data, '3.12');
  });

  testWidgets('staff open the transcript of a given student', (tester) async {
    final (repo, _) = await pumpTranscript(tester, studentId: 'stu-9');
    expect(repo.calls, ['for(stu-9)']);
  });

  testWidgets('print and save hand a real PDF to the printer', (tester) async {
    final (_, printer) = await pumpTranscript(tester);

    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('transcript-print')));
      // تحميل الخطوط وبناء الملف شغل حقيقي مش بيخلص في الـ fake async
      for (var i = 0; i < 50 && printer.printed.isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
    });
    await tester.pumpAndSettle();
    expect(printer.printed, ['transcript-20260001.pdf']);
    expect(String.fromCharCodes(printer.lastBytes!.take(5)), '%PDF-');

    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('transcript-save')));
      for (var i = 0; i < 50 && printer.saved.isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
    });
    await tester.pumpAndSettle();
    expect(printer.saved, ['transcript-20260001.pdf']);
    expect(find.text('تم حفظ كشف الدرجات'), findsOneWidget);
  });

  testWidgets('an empty transcript explains itself and still prints', (tester) async {
    await pumpTranscript(tester, json: sampleTranscriptJson(empty: true));
    expect(find.text('لا توجد درجات مرصودة بعد'), findsOneWidget);
    expect(find.byKey(const Key('transcript-print')), findsOneWidget);
  });

  testWidgets('the transcript reads in English too, without overflow on a phone',
      (tester) async {
    await pumpTranscript(tester, locale: const Locale('en'), size: const Size(400, 800));
    expect(find.text('Academic transcript'), findsOneWidget);
    expect(find.text('Semester GPA: 2.85'), findsOneWidget);
    expect(find.text('Fall semester 2024/2025'), findsWidgets); // الالتحاق وعنوان الفصل
    await tester.scrollUntilVisible(find.text('In progress'), 200,
        scrollable: find.byType(Scrollable).first);
    expect(find.text('In progress'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the student opens the transcript from the study plan', (tester) async {
    await pumpStudentApp(tester, size: const Size(1400, 900), extraOverrides: [
      transcriptRepositoryProvider.overrideWithValue(FakeTranscriptRepository()),
      transcriptPrinterProvider.overrideWithValue(FakePrinter()),
    ]);
    tester.widget<NavigationRail>(find.byType(NavigationRail)).onDestinationSelected!(3);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('open-transcript')));
    await tester.pumpAndSettle();
    expect(find.byType(TranscriptScreen), findsOneWidget);
    expect(find.text('كشف الدرجات'), findsWidgets);
  });
}
