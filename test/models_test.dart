import 'package:course_registration/core/errors/rejection_messages.dart';
import 'package:course_registration/core/theme/status_style.dart';
import 'package:course_registration/core/utils/formatters.dart';
import 'package:course_registration/features/courses/data/offered_section.dart';
import 'package:course_registration/features/courses/providers/courses_providers.dart';
import 'package:course_registration/features/registration/data/registration.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fixtures.dart';

void main() {
  OfferedSection byCode(String code) =>
      sampleSections.firstWhere((s) => s.code == code);

  group('OfferedSection', () {
    test('parses a row from my_offered_sections', () {
      final s = byCode('BENG 111');
      expect(s.sectionId, 3);
      expect(s.credits, 3);
      expect(s.remainingSeats, 30);
      expect(s.meetings.first.label, 'الأحد 09:00–10:40 · محاضرة · A101');
      expect(s.prerequisites.map((p) => p.passed), [false, true]);
    });

    test('display status follows my_status and eligibility as returned', () {
      expect(byCode('MATH 101').uiStatus, UiStatus.available);
      expect(byCode('PHY 107').uiStatus, UiStatus.inCart);
      expect(byCode('ELTE 201').uiStatus, UiStatus.approved);
      expect(byCode('BENG 111').uiStatus, UiStatus.locked);
      expect(byCode('CHM 106').uiStatus, UiStatus.warning);
      expect(byCode('CHM 106').statusLabel, 'تعارض');
      expect(byCode('HUM 115').uiStatus, UiStatus.warning);
      expect(byCode('HUM 115').statusLabel, 'ممتلئة');
      expect(byCode('HUM 115').isFull, isTrue);
    });

    test('search matches code (with or without space) and title', () {
      expect(byCode('MATH 101').matches('math101'), isTrue);
      expect(byCode('MATH 101').matches('MATH 1'), isTrue);
      expect(byCode('MATH 101').matches('mathematics'), isTrue);
      expect(byCode('MATH 101').matches('physics'), isFalse);
    });
  });

  group('groupSections', () {
    test('groups by phase in study-plan order', () {
      final groups = groupSections(sampleSections);
      expect(groups.map((g) => g.phase), ['preparatory', 'basic']);
      expect(groups.first.sections, hasLength(6));
    });

    test('filters', () {
      List<String> codes(CourseFilter f) => [
            for (final g in groupSections(sampleSections, filter: f))
              for (final s in g.sections) s.code,
          ];

      expect(codes(CourseFilter.available), ['MATH 101', 'LNG 116']);
      expect(codes(CourseFilter.inCart), ['PHY 107', 'ELTE 201']);
      expect(codes(CourseFilter.locked), ['BENG 111', 'CHM 106', 'HUM 115']);
    });

    test('search and filter combine', () {
      final groups = groupSections(sampleSections,
          query: 'eng', filter: CourseFilter.locked);
      expect(groups.single.sections.map((s) => s.code),
          ['BENG 111', 'CHM 106', 'HUM 115']);
    });
  });

  group('Registration', () {
    test('parses my_registration', () {
      final r = sampleRegistration(advisorNote: '  راجع الساعات  ');
      final now = DateTime.now();
      expect(r.semester!.addDeadline, DateTime(now.year, now.month, now.day + 4));
      expect(r.request!.status, RequestStatus.draft);
      expect(r.request!.advisorNote, 'راجع الساعات');
      expect(r.items, hasLength(2));
      expect(r.itemForSection(2)!.enrollmentId, 11);
      expect(r.totalCredits, 6);
      expect(r.maxCredits, 18);
      expect(r.canSubmit, isTrue);
      expect(r.isSubmitted, isFalse);
    });

    test('no request yet', () {
      final r = sampleRegistration(status: null, withItems: false);
      expect(r.request, isNull);
      expect(r.canSubmit, isFalse);
    });

    test('a submitted request cannot be submitted again', () {
      final r = sampleRegistration(status: 'pending_advisor');
      expect(r.isSubmitted, isTrue);
      expect(r.canSubmit, isFalse);
    });

    test('summary handles a new student without GPA', () {
      final s = AcademicSummary.fromJson(const {
        'gpa': null,
        'earned_credits': 0,
        'level': 'Freshman',
      });
      expect(s.gpa, isNull);
      expect(levelLabel(s.level), 'المستوى الأول');
    });
  });

  test('every code returned by the registration RPCs has a message', () {
    for (final code in [
      'not_found', 'not_active', 'section_not_full', 'no_draft_request',
      'empty_request', 'dropped', 'withdrawn',
    ]) {
      expect(rejectionMessages[code], isNotNull, reason: code);
    }
  });

  test('daysUntil counts whole days', () {
    final now = DateTime(2026, 10, 1, 23, 30);
    expect(daysUntil(DateTime(2026, 10, 16), now: now), 15);
    expect(daysUntil(DateTime(2026, 9, 30), now: now), -1);
  });
}
