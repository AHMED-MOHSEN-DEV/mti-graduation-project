import 'package:course_registration/features/auth/data/auth_repository.dart';
import 'package:course_registration/features/auth/data/user_role.dart';
import 'package:course_registration/features/auth/presentation/widgets/account_badge.dart';
import 'package:course_registration/features/auth/providers/auth_providers.dart';
import 'package:course_registration/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeAuthRepository implements AuthRepository {
  String result = 'ok';
  final calls = <String>[];

  @override
  Future<String> changeMyPassword({
    required String current,
    required String next,
  }) async {
    calls.add('change($current, $next)');
    return result;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<FakeAuthRepository> pumpBadge(WidgetTester tester, UserRole role) async {
  tester.view.physicalSize = const Size(1200, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final repo = FakeAuthRepository();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        userRoleProvider.overrideWith((ref) => role),
        currentUserNameProvider.overrideWith((ref) => 'أحمد محسن'),
        authRepositoryProvider.overrideWithValue(repo),
      ],
      child: MaterialApp(
        locale: const Locale('ar'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(appBar: AppBar(actions: const [AccountBadge()])),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return repo;
}

Future<void> fill(
  WidgetTester tester,
  String current,
  String next,
  String again,
) async {
  await tester.enterText(find.byKey(const Key('current-password')), current);
  await tester.enterText(find.byKey(const Key('new-password')), next);
  await tester.enterText(find.byKey(const Key('confirm-password')), again);
  await tester.tap(find.byKey(const Key('change-password-submit')));
  await tester.pumpAndSettle();
}

void main() {
  for (final role in UserRole.values) {
    testWidgets(
      '${role.name} can change their own password from the account badge',
      (tester) async {
        final repo = await pumpBadge(tester, role);

        await tester.tap(find.byKey(const Key('account-badge')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('menu-change-password')));
        await tester.pumpAndSettle();

        // فحص على الجهاز قبل ما يتبعت
        await fill(tester, 'old-pass', '123', '123');
        expect(find.text('6 حروف أو أرقام على الأقل'), findsOneWidget);
        await fill(tester, 'old-pass', 'new-pass1', 'new-pass2');
        expect(find.text('كلمتين السر مش زي بعض'), findsOneWidget);
        expect(repo.calls, isEmpty);

        // رفض من الداتابيز بيتعرض جوه الحوار
        repo.result = 'wrong_password';
        await fill(tester, 'oops', 'new-pass1', 'new-pass1');
        expect(find.text('كلمة السر الحالية غلط'), findsOneWidget);

        repo.result = 'ok';
        await fill(tester, 'old-pass', 'new-pass1', 'new-pass1');
        expect(repo.calls.last, 'change(old-pass, new-pass1)');
        expect(find.byType(AlertDialog), findsNothing);
        expect(find.text('اتغيرت كلمة السر'), findsOneWidget);
      },
    );
  }
}
