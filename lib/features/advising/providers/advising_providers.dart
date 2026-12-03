import '../../registration/data/review_request.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supabase/supabase_provider.dart';
import '../../auth/data/user_role.dart';
import '../../auth/providers/auth_providers.dart';
import '../../courses/data/plan_course.dart';
import '../../courses/providers/courses_providers.dart';
import '../../registration/data/registration.dart';
import '../data/advising_models.dart';
import '../data/advising_repository.dart';
import '../../../core/l10n/l10n.dart';

/// المعيد بيشوف نفس شاشة الطلبات، بس بطلباته وقراره هو.
final isAssistantProvider = Provider<bool>(
  (ref) => ref.watch(userRoleProvider).value == UserRole.assistant,
);

final advisingRepositoryProvider = Provider<AdvisingRepository>(
  (ref) => AdvisingRepository(
    ref.watch(supabaseClientProvider),
    assistant: ref.watch(isAssistantProvider),
  ),
);

final advisorRequestsProvider = FutureProvider<List<ReviewRequest>>((ref) {
  ref.watch(dataScopeProvider);
  return ref.watch(advisingRepositoryProvider).fetchRequests();
});

final advisedStudentsProvider = FutureProvider<List<AdvisedStudent>>((ref) {
  ref.watch(dataScopeProvider);
  return ref.watch(advisingRepositoryProvider).fetchStudents();
});

final advisedStudentPlanProvider =
    FutureProvider.autoDispose.family<List<PlanCourse>, String>(
  (ref, studentId) =>
      ref.watch(advisingRepositoryProvider).fetchStudentPlan(studentId),
);

enum RequestFilter {
  pending,
  decided,
  all;

  /// الاسم بلغة التطبيق الحالية.
  String get label => switch (this) {
        pending => tr.waitingForMyReview,
        decided => tr.reviewed,
        all => tr.all,
      };

  bool accepts(ReviewRequest r) => switch (this) {
        pending => r.isPending,
        decided => !r.isPending,
        all => true,
      };
}

final requestFilterProvider =
    NotifierProvider<ValueController<RequestFilter>, RequestFilter>(
        () => ValueController(RequestFilter.pending));

final requestSearchProvider =
    NotifierProvider<ValueController<String>, String>(() => ValueController(''));

final studentSearchProvider =
    NotifierProvider<ValueController<String>, String>(() => ValueController(''));

/// الطلب المختار في عرض الديسكتوب (القائمة والتفاصيل جنب بعض).
final selectedRequestIdProvider =
    NotifierProvider<ValueController<int?>, int?>(() => ValueController(null));

/// عدد الطلبات المنتظرة قرار المرشد، لبادج التبويب.
final pendingRequestsCountProvider = Provider<int>((ref) =>
    ref.watch(advisorRequestsProvider).value?.where((r) => r.isPending).length ??
    0);

/// قرارات المرشد. كل عملية بترجع كود النتيجة من الداتابيز، وبعدها بنحدّث القوايم.
class AdvisingActions {
  AdvisingActions(this._ref);

  final Ref _ref;

  AdvisingRepository get _repo => _ref.read(advisingRepositoryProvider);

  Future<String> approve(int requestId, {String? note}) =>
      _run(_repo.decide(requestId, approve: true, note: note));

  Future<String> reject(int requestId, {required String note}) =>
      _run(_repo.decide(requestId, approve: false, note: note));

  Future<String> allowGraduationExtra(int requestId) =>
      _run(_repo.allowGraduationExtra(requestId));

  Future<String> _run(Future<String> action) async {
    try {
      return await action;
    } finally {
      // حتى لو القرار اترفض (مثلًا الطلب اتغير)، الحالة على السيرفر ممكن تكون اتغيرت
      await refresh();
    }
  }

  Future<void> refresh() async {
    _ref.invalidate(advisorRequestsProvider);
    _ref.invalidate(advisedStudentsProvider);
    try {
      await Future.wait<Object>([
        _ref.read(advisorRequestsProvider.future),
        _ref.read(advisedStudentsProvider.future),
      ]).timeout(const Duration(seconds: 8));
    } catch (_) {
      // الشاشات نفسها بتعرض حالة الخطأ وزرار إعادة المحاولة
    }
  }
}

final advisingActionsProvider =
    Provider<AdvisingActions>((ref) => AdvisingActions(ref));

/// نص حالة الطلب من وجهة نظر المعيد.
String assistantStatusLabel(RequestStatus status) => switch (status) {
      RequestStatus.pendingAssistant => tr.waitingForYourReview,
      RequestStatus.pendingAdvisor => tr.sentToTheAdvisorByYou,
      RequestStatus.draft => tr.returnedToTheStudent,
      _ => advisorStatusLabel(status),
    };

/// نص حالة الطلب من وجهة نظر المرشد.
String advisorStatusLabel(RequestStatus status) => switch (status) {
      RequestStatus.pendingAssistant => tr.waitingForTheAssistant,
      RequestStatus.pendingAdvisor => tr.waitingForYourReview,
      RequestStatus.pendingCoordinator => tr.approvedByAdvisorWithCoordinator,
      RequestStatus.approved => tr.approved2,
      RequestStatus.rejected => tr.rejected,
      RequestStatus.draft => tr.draft,
    };
