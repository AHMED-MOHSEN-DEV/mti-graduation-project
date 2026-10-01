import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supabase/supabase_provider.dart';
import '../../auth/data/user_role.dart';
import '../../auth/providers/auth_providers.dart';
import '../../courses/providers/courses_providers.dart';
import '../data/manager_models.dart';
import '../data/manager_repository.dart';

final managerRepositoryProvider = Provider<ManagerRepository>(
  (ref) => ManagerRepository(ref.watch(supabaseClientProvider)),
);

final managedUsersProvider = FutureProvider<List<ManagedUser>>((ref) {
  ref.watch(sessionProvider.select((s) => s?.user.id));
  return ref.watch(managerRepositoryProvider).fetchUsers();
});

final programsProvider = FutureProvider<List<ProgramOption>>((ref) {
  ref.watch(sessionProvider.select((s) => s?.user.id));
  return ref.watch(managerRepositoryProvider).fetchPrograms();
});

/// المرشدين، للاختيار من قائمة وقت إضافة طالب.
final advisorsProvider = Provider<List<ManagedUser>>((ref) => [
      for (final u in ref.watch(managedUsersProvider).value ?? const <ManagedUser>[])
        if (u.role == UserRole.advisor) u,
    ]);

enum AccountFilter {
  students('الطلاب'),
  staff('الموظفين'),
  all('الكل');

  const AccountFilter(this.label);

  final String label;

  bool accepts(ManagedUser u) => switch (this) {
        students => u.isStudent,
        staff => !u.isStudent,
        all => true,
      };
}

final accountSearchProvider =
    NotifierProvider<ValueController<String>, String>(() => ValueController(''));

final accountFilterProvider =
    NotifierProvider<ValueController<AccountFilter>, AccountFilter>(
        () => ValueController(AccountFilter.students));

/// عمليات الحسابات. بعد كل عملية بنعمل refresh للقائمة.
class AccountActions {
  AccountActions(this._ref);

  final Ref _ref;

  ManagerRepository get _repo => _ref.read(managerRepositoryProvider);

  Future<AccountResult> create({
    required String code,
    required String name,
    required UserRole role,
    int? programId,
    String? advisorId,
    String? phone,
    String? password,
  }) =>
      _run(_repo.createUser(
        code: code,
        name: name,
        role: role,
        programId: programId,
        advisorId: advisorId,
        phone: phone,
        password: password,
      ));

  Future<String> update(
    String userId, {
    String? name,
    String? phone,
    int? programId,
    String? advisorId,
    bool clearAdvisor = false,
    String? status,
  }) =>
      _run(_repo.updateUser(
        userId,
        name: name,
        phone: phone,
        programId: programId,
        advisorId: advisorId,
        clearAdvisor: clearAdvisor,
        status: status,
      ));

  Future<AccountResult> resetPassword(String userId, {String? password}) =>
      _run(_repo.resetPassword(userId, password: password));

  Future<ImportReport> importUsers(
    List<Map<String, String>> rows, {
    required bool dryRun,
  }) async {
    final report = await _repo.importUsers(rows, dryRun: dryRun);
    if (report.applied) await refresh();
    return report;
  }

  Future<T> _run<T>(Future<T> action) async {
    try {
      return await action;
    } finally {
      await refresh();
    }
  }

  Future<void> refresh() async {
    _ref.invalidate(managedUsersProvider);
    try {
      await _ref
          .read(managedUsersProvider.future)
          .timeout(const Duration(seconds: 8));
    } catch (_) {
      // الشاشة نفسها بتعرض حالة الخطأ وزرار إعادة المحاولة
    }
  }
}

final accountActionsProvider =
    Provider<AccountActions>((ref) => AccountActions(ref));
