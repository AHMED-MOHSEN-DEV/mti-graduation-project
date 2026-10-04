import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supabase/supabase_provider.dart';
import '../../admin/data/grade_models.dart';
import '../../auth/providers/auth_providers.dart';
import '../../courses/data/plan_course.dart';
import '../../courses/providers/courses_providers.dart';
import '../../registration/data/registration.dart';
import '../../registration/data/review_request.dart';
import '../data/coordination_models.dart';
import '../data/coordination_repository.dart';
import '../../../core/l10n/l10n.dart';

final coordinationRepositoryProvider = Provider<CoordinationRepository>(
  (ref) => CoordinationRepository(ref.watch(supabaseClientProvider)),
);

final staffOverviewProvider = FutureProvider<StaffOverview>((ref) {
  ref.watch(sessionProvider.select((s) => s?.user.id));
  return ref.watch(coordinationRepositoryProvider).fetchOverview();
});

final coordinatorRequestsProvider = FutureProvider<List<ReviewRequest>>((ref) {
  ref.watch(sessionProvider.select((s) => s?.user.id));
  return ref.watch(coordinationRepositoryProvider).fetchRequests();
});

/// شعب فصل ([semesterId] = null → الحالي).
final staffSectionsProvider =
    FutureProvider.family<List<StaffSection>, int?>((ref, semesterId) {
  ref.watch(sessionProvider.select((s) => s?.user.id));
  return ref
      .watch(coordinationRepositoryProvider)
      .fetchSections(semesterId: semesterId);
});

final staffWarningsProvider =
    FutureProvider.family<List<StaffWarning>, int?>((ref, semesterId) {
  ref.watch(sessionProvider.select((s) => s?.user.id));
  return ref
      .watch(coordinationRepositoryProvider)
      .fetchWarnings(semesterId: semesterId);
});

final staffStudentsProvider = FutureProvider<List<AdminStudent>>((ref) {
  ref.watch(sessionProvider.select((s) => s?.user.id));
  return ref.watch(coordinationRepositoryProvider).fetchStudents();
});

final staffStudentPlanProvider =
    FutureProvider.autoDispose.family<List<PlanCourse>, String>(
  (ref, studentId) =>
      ref.watch(coordinationRepositoryProvider).fetchStudentPlan(studentId),
);

enum ApprovalFilter {
  pending,
  decided,
  all;

  /// الاسم بلغة التطبيق الحالية.
  String get label => switch (this) {
        pending => tr.waitingForMyApproval,
        decided => tr.decided,
        all => tr.all,
      };

  bool accepts(ReviewRequest r) => switch (this) {
        pending => r.status == RequestStatus.pendingCoordinator,
        decided => r.status != RequestStatus.pendingCoordinator,
        all => true,
      };
}

enum SectionFilter {
  all,
  full,
  nearlyFull,
  waitlist,
  noInstructor;

  /// الاسم بلغة التطبيق الحالية.
  String get label => switch (this) {
        all => tr.all,
        full => tr.full,
        nearlyFull => tr.nearlyFull,
        waitlist => tr.withAWaitlist,
        noInstructor => tr.noInstructor,
      };

  bool accepts(StaffSection s) => switch (this) {
        all => true,
        full => s.isFull,
        nearlyFull => s.isNearlyFull,
        waitlist => s.waitlistCount > 0,
        noInstructor => s.instructorId == null,
      };
}

final approvalFilterProvider =
    NotifierProvider<ValueController<ApprovalFilter>, ApprovalFilter>(
        () => ValueController(ApprovalFilter.pending));

final approvalSearchProvider =
    NotifierProvider<ValueController<String>, String>(() => ValueController(''));

final selectedApprovalIdProvider =
    NotifierProvider<ValueController<int?>, int?>(() => ValueController(null));

final staffStudentSearchProvider =
    NotifierProvider<ValueController<String>, String>(() => ValueController(''));

final sectionFilterProvider =
    NotifierProvider<ValueController<SectionFilter>, SectionFilter>(
        () => ValueController(SectionFilter.all));

final sectionSearchProvider =
    NotifierProvider<ValueController<String>, String>(() => ValueController(''));

/// عدد الطلبات المنتظرة اعتماد المنسق، لبادج التبويب.
final pendingApprovalsCountProvider = Provider<int>((ref) =>
    ref
        .watch(coordinatorRequestsProvider)
        .value
        ?.where((r) => r.status == RequestStatus.pendingCoordinator)
        .length ??
    0);

/// قرارات المنسق والأدمن. بعد كل عملية بنحدّث الطلبات والنظرة العامة والشعب (الأماكن بتتغير).
class CoordinationActions {
  CoordinationActions(this._ref);

  final Ref _ref;

  CoordinationRepository get _repo => _ref.read(coordinationRepositoryProvider);

  Future<String> approve(int requestId, {String? note}) =>
      _run(_repo.decide(requestId, approve: true, note: note));

  Future<String> reject(int requestId, {required String note}) =>
      _run(_repo.decide(requestId, approve: false, note: note));

  Future<int> recordWarnings(int semesterId) async {
    try {
      return await _repo.recordWarnings(semesterId);
    } finally {
      _ref.invalidate(staffWarningsProvider);
      _ref.invalidate(staffOverviewProvider);
      _ref.invalidate(staffStudentsProvider);
    }
  }

  Future<T> _run<T>(Future<T> action) async {
    try {
      return await action;
    } finally {
      await refresh();
    }
  }

  Future<void> refresh() async {
    _ref.invalidate(coordinatorRequestsProvider);
    _ref.invalidate(staffOverviewProvider);
    _ref.invalidate(staffSectionsProvider);
    _ref.invalidate(staffStudentsProvider);
    try {
      await _ref
          .read(coordinatorRequestsProvider.future)
          .timeout(const Duration(seconds: 8));
    } catch (_) {
      // الشاشات نفسها بتعرض حالة الخطأ وزرار إعادة المحاولة
    }
  }
}

final coordinationActionsProvider =
    Provider<CoordinationActions>((ref) => CoordinationActions(ref));

/// نص حالة الطلب من وجهة نظر المنسق.
String coordinatorStatusLabel(RequestStatus status) => switch (status) {
      RequestStatus.pendingAdvisor => tr.withTheAdvisor,
      RequestStatus.pendingCoordinator => tr.waitingForYourApproval,
      RequestStatus.approved => tr.approved2,
      RequestStatus.rejected => tr.rejected,
      RequestStatus.draft => tr.draft,
    };
