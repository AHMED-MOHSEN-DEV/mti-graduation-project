import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/admin/presentation/admin_prerequisites_screen.dart';
import '../../features/admin/presentation/sections_admin_screen.dart';
import '../../features/admin/presentation/semesters_screen.dart';
import '../../features/advising/presentation/advisor_shell.dart';
import '../../features/coordination/presentation/approvals_screen.dart';
import '../../features/coordination/presentation/coordinator_shell.dart';
import '../../features/coordination/presentation/overview_screen.dart';
import '../../features/coordination/presentation/sections_screen.dart';
import '../../features/coordination/presentation/staff_students_screen.dart';
import '../../features/coordination/presentation/warnings_screen.dart';
import '../../features/advising/presentation/requests_screen.dart';
import '../../features/advising/presentation/students_screen.dart';
import '../../features/admin/presentation/admin_shell.dart';
import '../../features/admin/presentation/admin_students_screen.dart';
import '../../features/admin/presentation/student_grades_screen.dart';
import '../../features/courses/presentation/study_plan_screen.dart';
import '../../features/manager/presentation/accounts_screen.dart';
import '../../features/manager/presentation/data_screen.dart';
import '../../features/manager/presentation/regulations_screen.dart';
import '../../features/advising/presentation/assistant_shell.dart';
import '../../features/auth/data/user_role.dart';
import '../../features/teaching/presentation/schedule_screen.dart';
import '../../features/teaching/presentation/teaching_sections_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/auth/providers/auth_providers.dart';
import '../../features/courses/presentation/courses_screen.dart';
import '../../features/courses/presentation/section_details_screen.dart';
import '../../features/registration/presentation/cart_screen.dart';
import '../../features/registration/presentation/student_home_screen.dart';
import '../../features/registration/presentation/student_shell.dart';

abstract final class AppRoutes {
  static const splash = '/splash';
  static const login = '/login';
  static const studentHome = '/student';
  static const studentCourses = '/student/courses';
  static const studentCart = '/student/cart';
  static const studentPlan = '/student/plan';
  static const coordinatorHome = '/coordinator';
  static const advisorHome = '/advisor';
  static const advisorStudents = '/advisor/students';
  static const assistantHome = '/assistant';

  /// الدكتور بيرشد وبيدرّس: شعبه وجدوله في نفس حساب المرشد.
  static const advisorSections = '/advisor/sections';
  static const advisorSchedule = '/advisor/schedule';
  static String advisorSection(int id) => '/advisor/section/$id';
  static const adminHome = '/admin';
  static const adminOverview = '/admin/overview';
  static const adminStudents = '/admin/students';

  /// شاشات مسئول النظام بس.
  static const adminManage = '/admin/manage';
  static const manageAccounts = '/admin/manage/accounts';
  static const manageRegulations = '/admin/manage/regulations';
  static const manageData = '/admin/manage/data';

  /// الشاشات المسموحة لمسئول النظام تحت `/admin`: إدارة النظام، والمواد ومتطلباتها.
  static bool managerAllowed(String location) =>
      location.startsWith(adminManage) ||
      location == adminHome ||
      location.startsWith('/admin/course/');
}

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  // بيخلّي الـ router يعيد حساب الـ redirect مع أي تغيير في الدخول أو الدور
  final refresh = ValueNotifier(0);
  ref.listen(sessionProvider, (_, _) => refresh.value++);
  ref.listen(userRoleProvider, (_, _) => refresh.value++);

  final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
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
      if (!location.startsWith(userRole.homePath)) return userRole.landingPath;
      // الحسابات ونقل البيانات لمسئول النظام بس؛ اللوائح للأدمن كمان
      final managerOnly =
          location.startsWith(AppRoutes.manageAccounts) ||
          location.startsWith(AppRoutes.manageData);
      if (managerOnly && userRole != UserRole.systemManager) {
        return userRole.landingPath;
      }
      // مسئول النظام: الحسابات والبيانات واللوائح والمواد بس (مش العمليات اليومية ولا الدرجات)
      if (userRole == UserRole.systemManager &&
          !AppRoutes.managerAllowed(location)) {
        return userRole.landingPath;
      }
      return null;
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
      _studentRoutes(),
      _adminRoutes(),
      _advisorRoutes(),
      _assistantRoutes(),
      _coordinatorRoutes(),
      GoRoute(
        path: '/advisor/section/:sectionId',
        builder: (context, state) => SectionRosterScreen(
          sectionId: int.tryParse(state.pathParameters['sectionId']!),
        ),
      ),
      // صفحات كاملة للمنسق والأدمن (فوق الـ shell) للموبايل والتابلت
      for (final base in const ['/coordinator', '/admin']) ...[
        GoRoute(
          path: '$base/request/:requestId',
          builder: (context, state) => ApprovalDetailScreen(
            requestId: int.tryParse(state.pathParameters['requestId']!),
            basePath: base,
          ),
        ),
        GoRoute(
          path: '$base/student/:studentId',
          builder: (context, state) => StaffStudentPlanScreen(
            studentId: state.pathParameters['studentId']!,
          ),
        ),
      ],
      // صفحات كاملة للمرشد (فوق الـ shell) للموبايل والتابلت
      GoRoute(
        path: '/advisor/request/:requestId',
        builder: (context, state) => RequestDetailScreen(
          requestId: int.tryParse(state.pathParameters['requestId']!),
        ),
      ),
      GoRoute(
        path: '/advisor/student/:studentId',
        builder: (context, state) =>
            StudentDetailScreen(studentId: state.pathParameters['studentId']!),
      ),
      // المعيد: نفس صفحات المرشد للطلب وخطة الطالب
      GoRoute(
        path: '/assistant/request/:requestId',
        builder: (context, state) => RequestDetailScreen(
          requestId: int.tryParse(state.pathParameters['requestId']!),
        ),
      ),
      GoRoute(
        path: '/assistant/student/:studentId',
        builder: (context, state) =>
            StudentDetailScreen(studentId: state.pathParameters['studentId']!),
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});

/// شاشات الطالب: كل tab ليه navigation stack لوحده.
RouteBase _studentRoutes() => StatefulShellRoute.indexedStack(
  builder: (context, state, navigationShell) =>
      StudentShell(navigationShell: navigationShell),
  branches: [
    StatefulShellBranch(
      routes: [
        GoRoute(
          path: AppRoutes.studentHome,
          builder: (context, state) => const StudentHomeScreen(),
        ),
      ],
    ),
    StatefulShellBranch(
      routes: [
        GoRoute(
          path: AppRoutes.studentCourses,
          builder: (context, state) => const CoursesScreen(),
          routes: [
            // صفحة كاملة فوق الـ shell (للموبايل والتابلت)
            GoRoute(
              path: ':sectionId',
              parentNavigatorKey: _rootNavigatorKey,
              builder: (context, state) => SectionDetailsScreen(
                sectionId: int.tryParse(state.pathParameters['sectionId']!),
              ),
            ),
          ],
        ),
      ],
    ),
    StatefulShellBranch(
      routes: [
        GoRoute(
          path: AppRoutes.studentCart,
          builder: (context, state) => const CartScreen(),
        ),
      ],
    ),
    StatefulShellBranch(
      routes: [
        GoRoute(
          path: AppRoutes.studentPlan,
          builder: (context, state) => const StudyPlanScreen(),
        ),
      ],
    ),
  ],
);

/// شاشات منسق البرنامج: نظرة عامة، الاعتماد النهائي، الطلاب، الشعب، الإنذارات.
RouteBase _coordinatorRoutes() => StatefulShellRoute.indexedStack(
  builder: (context, state, navigationShell) =>
      CoordinatorShell(navigationShell: navigationShell),
  branches: [
    StatefulShellBranch(
      routes: [
        GoRoute(
          path: AppRoutes.coordinatorHome,
          builder: (context, state) => const OverviewScreen(
            basePath: AppRoutes.coordinatorHome,
            studentsPath: '/coordinator/students',
          ),
        ),
      ],
    ),
    StatefulShellBranch(
      routes: [
        GoRoute(
          path: '/coordinator/requests',
          builder: (context, state) =>
              const ApprovalsScreen(basePath: AppRoutes.coordinatorHome),
        ),
      ],
    ),
    StatefulShellBranch(
      routes: [
        GoRoute(
          path: '/coordinator/students',
          builder: (context, state) =>
              const StaffStudentsScreen(basePath: AppRoutes.coordinatorHome),
        ),
      ],
    ),
    StatefulShellBranch(
      routes: [
        GoRoute(
          path: '/coordinator/sections',
          builder: (context, state) => const SectionsScreen(),
        ),
      ],
    ),
    StatefulShellBranch(
      routes: [
        GoRoute(
          path: '/coordinator/warnings',
          builder: (context, state) => const WarningsScreen(),
        ),
      ],
    ),
  ],
);

/// شاشات المرشد الأكاديمي: طلبات التسجيل وطلابه.
RouteBase _advisorRoutes() => StatefulShellRoute.indexedStack(
  builder: (context, state, navigationShell) =>
      AdvisorShell(navigationShell: navigationShell),
  branches: [
    StatefulShellBranch(
      routes: [
        GoRoute(
          path: AppRoutes.advisorHome,
          builder: (context, state) => const RequestsScreen(),
        ),
      ],
    ),
    StatefulShellBranch(
      routes: [
        GoRoute(
          path: AppRoutes.advisorStudents,
          builder: (context, state) => const StudentsScreen(),
        ),
      ],
    ),
    StatefulShellBranch(
      routes: [
        GoRoute(
          path: AppRoutes.advisorSections,
          builder: (context, state) => const TeachingSectionsScreen(),
        ),
      ],
    ),
    StatefulShellBranch(
      routes: [
        GoRoute(
          path: AppRoutes.advisorSchedule,
          builder: (context, state) => const ScheduleScreen(),
        ),
      ],
    ),
  ],
);

/// شاشة المعيد: طلبات التسجيل اللي اختاروه يراجعها.
RouteBase _assistantRoutes() => StatefulShellRoute.indexedStack(
  builder: (context, state, navigationShell) =>
      AssistantShell(navigationShell: navigationShell),
  branches: [
    StatefulShellBranch(
      routes: [
        GoRoute(
          path: AppRoutes.assistantHome,
          builder: (context, state) => const RequestsScreen(),
        ),
      ],
    ),
  ],
);

/// شاشات الأدمن: المتطلبات السابقة ودرجات الطلاب،
/// ومعاهم شاشات مسئول النظام (الحسابات، ...) تحت `/admin/manage`.
/// ترتيب الـ branches هنا هو اللي بيعتمد عليه `AdminShell`.
RouteBase _adminRoutes() => StatefulShellRoute.indexedStack(
  builder: (context, state, navigationShell) =>
      AdminShell(navigationShell: navigationShell),
  branches: [
    StatefulShellBranch(
      routes: [
        GoRoute(
          path: AppRoutes.adminHome,
          builder: (context, state) => const AdminPrerequisitesScreen(),
          routes: [
            // صفحة كاملة فوق الـ shell (للموبايل والتابلت)
            GoRoute(
              path: 'course/:courseId',
              parentNavigatorKey: _rootNavigatorKey,
              builder: (context, state) => CoursePrerequisitesScreen(
                courseId: int.tryParse(state.pathParameters['courseId']!),
                programId: int.tryParse(
                  state.uri.queryParameters['program'] ?? '',
                ),
              ),
            ),
          ],
        ),
      ],
    ),
    StatefulShellBranch(
      routes: [
        GoRoute(
          path: AppRoutes.adminStudents,
          builder: (context, state) => const AdminStudentsScreen(),
          routes: [
            GoRoute(
              path: ':studentId',
              builder: (context, state) => StudentGradesScreen(
                studentId: state.pathParameters['studentId']!,
              ),
            ),
          ],
        ),
      ],
    ),
    StatefulShellBranch(
      routes: [
        GoRoute(
          path: AppRoutes.manageAccounts,
          builder: (context, state) => const AccountsScreen(),
        ),
      ],
    ),
    StatefulShellBranch(
      routes: [
        GoRoute(
          path: AppRoutes.manageRegulations,
          builder: (context, state) => const RegulationsScreen(),
          routes: [
            // صفحة كاملة فوق الـ shell (للموبايل والتابلت)
            GoRoute(
              path: 'programs/:programId',
              parentNavigatorKey: _rootNavigatorKey,
              builder: (context, state) => ProgramPlanScreen(
                programId: int.tryParse(state.pathParameters['programId']!),
              ),
            ),
          ],
        ),
      ],
    ),
    StatefulShellBranch(
      routes: [
        GoRoute(
          path: AppRoutes.manageData,
          builder: (context, state) => const DataScreen(),
        ),
      ],
    ),
    // العمليات اليومية للأدمن (نفس شاشات المنسق + الفصول والشعب)
    StatefulShellBranch(
      routes: [
        GoRoute(
          path: AppRoutes.adminOverview,
          builder: (context, state) => const OverviewScreen(
            basePath: AppRoutes.adminHome,
            studentsPath: AppRoutes.adminStudents,
          ),
        ),
      ],
    ),
    StatefulShellBranch(
      routes: [
        GoRoute(
          path: '/admin/requests',
          builder: (context, state) =>
              const ApprovalsScreen(basePath: AppRoutes.adminHome),
        ),
      ],
    ),
    StatefulShellBranch(
      routes: [
        GoRoute(
          path: '/admin/semesters',
          builder: (context, state) => const SemestersScreen(),
        ),
      ],
    ),
    StatefulShellBranch(
      routes: [
        GoRoute(
          path: '/admin/sections',
          builder: (context, state) => const SectionsAdminScreen(),
        ),
      ],
    ),
    StatefulShellBranch(
      routes: [
        GoRoute(
          path: '/admin/warnings',
          builder: (context, state) => const WarningsScreen(),
        ),
      ],
    ),
  ],
);
