import 'package:course_registration/core/errors/rejection_messages.dart';
import 'package:course_registration/core/layout/breakpoints.dart';
import 'package:course_registration/features/auth/data/auth_repository.dart';
import 'package:course_registration/features/auth/data/user_role.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('rejection messages', () {
    const codes = [
      'registration_closed', 'student_not_active', 'not_in_study_plan',
      'already_registered', 'prerequisites_not_met', 'project_not_in_summer',
      'credit_limit_exceeded', 'time_conflict', 'section_full',
      'section_not_found', 'below_min_credits', 'withdraw_deadline_passed',
    ];

    test('every rejection code in CLAUDE.md has an Arabic message', () {
      for (final code in codes) {
        expect(rejectionMessagesAr[code], isNotNull, reason: code);
      }
    });

    test('unknown or empty code falls back to a generic message', () {
      expect(rejectionMessage('something_new'), contains('something_new'));
      expect(rejectionMessage(null), isNotEmpty);
    });
  });

  test('screen size breakpoints', () {
    expect(Breakpoints.fromWidth(599), ScreenSize.mobile);
    expect(Breakpoints.fromWidth(600), ScreenSize.tablet);
    expect(Breakpoints.fromWidth(1024), ScreenSize.tablet);
    expect(Breakpoints.fromWidth(1025), ScreenSize.desktop);
  });

  test('email is built from the university code', () {
    expect(AuthRepository.emailFromCode(' 2021ABC '), '2021abc@mti.edu.eg');
  });

  test('roles match the database enum', () {
    expect(UserRole.tryParse('coordinator'), UserRole.coordinator);
    expect(UserRole.tryParse(null), isNull);
  });
}
