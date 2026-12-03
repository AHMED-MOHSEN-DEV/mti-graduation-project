import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supabase/supabase_provider.dart';
import '../../auth/providers/auth_providers.dart';
import '../../courses/providers/courses_providers.dart';
import '../data/registration.dart';
import '../data/registration_repository.dart';

final registrationRepositoryProvider = Provider<RegistrationRepository>(
  (ref) => RegistrationRepository(ref.watch(supabaseClientProvider)),
);

final registrationProvider = FutureProvider<Registration>((ref) {
  ref.watch(dataScopeProvider);
  return ref.watch(registrationRepositoryProvider).fetchRegistration();
});

final myAssistantsProvider = FutureProvider<List<AssistantOption>>((ref) {
  ref.watch(dataScopeProvider);
  return ref.watch(registrationRepositoryProvider).fetchAssistants();
});

final academicSummaryProvider = FutureProvider<AcademicSummary>((ref) {
  ref.watch(dataScopeProvider);
  return ref.watch(registrationRepositoryProvider).fetchAcademicSummary();
});

/// عمليات التسجيل. كل عملية بترجع كود النتيجة من الداتابيز،
/// وبعدها بتعمل refresh لكل البيانات المعروضة.
class RegistrationActions {
  RegistrationActions(this._ref);

  final Ref _ref;

  RegistrationRepository get _repo => _ref.read(registrationRepositoryProvider);

  Future<String> addCourse(int sectionId) => _run(_repo.addCourse(sectionId));

  Future<String> removeCourse(int enrollmentId) =>
      _run(_repo.removeCourse(enrollmentId));

  Future<String> joinWaitlist(int sectionId) =>
      _run(_repo.joinWaitlist(sectionId));

  Future<String> submitRequest({String? note, String? assistantId}) =>
      _run(_repo.submitRequest(note: note, assistantId: assistantId));

  Future<String> _run(Future<String> action) async {
    try {
      return await action;
    } finally {
      // حتى لو العملية اترفضت، الحالة على السيرفر ممكن تكون اتغيرت
      await refresh();
    }
  }

  Future<void> refresh() async {
    _ref.invalidate(offeredSectionsProvider);
    _ref.invalidate(registrationProvider);
    _ref.invalidate(academicSummaryProvider);
    _ref.invalidate(myStudyPlanProvider);
    //نستنى البيانات الجديدة عشان الشاشة تتحدث قبل ما الـ snackbar يظهر
    try {
      await Future.wait<Object>([
        _ref.read(offeredSectionsProvider.future),
        _ref.read(registrationProvider.future),
      ]).timeout(const Duration(seconds: 8));
    } catch (_) {
      // الشاشات نفسها بتعرض حالة الخطأ وزرار إعادة المحاولة
    }
  }
}

final registrationActionsProvider = Provider<RegistrationActions>(
  (ref) => RegistrationActions(ref),
);
