import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/data/user_role.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/role_home_placeholder.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/auth/providers/auth_providers.dart';

abstract final class AppRoutes {
  static const splash = '/splash';
  static const login = '/login';
}

final appRouterProvider = Provider<GoRouter>((ref) {
  // بيخلّي الـ router يعيد حساب الـ redirect مع أي تغيير في الدخول أو الدور
  final refresh = ValueNotifier(0);
  ref.listen(sessionProvider, (_, _) => refresh.value++);
  ref.listen(userRoleProvider, (_, _) => refresh.value++);

  final router = GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: refresh,
    redirect: (context, state) {
      final location = state.matchedLocation;
      String? goTo(String path) => location == path ? null : path;

      if (ref.read(sessionProvider) == null) return goTo(AppRoutes.login);

      final role = ref.read(userRoleProvider);
      if (role.isLoading || role.hasError) return goTo(AppRoutes.splash);

      final userRole = role.value;
      // session من غير profile: الـ login screen بتخرج وتعرض الرسالة
      if (userRole == null) return goTo(AppRoutes.login);

      // كل دور محصور في الـ routes بتاعته
      return location.startsWith(userRole.homePath)
          ? null
          : userRole.homePath;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      for (final role in UserRole.values)
        GoRoute(
          path: role.homePath,
          builder: (context, state) => RoleHomePlaceholder(role: role),
        ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});
