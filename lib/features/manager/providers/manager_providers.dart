import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supabase/supabase_provider.dart';
import '../../admin/providers/admin_providers.dart';
import '../../auth/data/user_role.dart';
import '../../auth/providers/auth_providers.dart';
import '../../courses/providers/courses_providers.dart';
import '../data/manager_models.dart';
import '../data/manager_repository.dart';
import 'catalog_providers.dart';
import '../../../core/l10n/l10n.dart';

final managerRepositoryProvider = Provider<ManagerRepository>(
  (ref) => ManagerRepository(ref.watch(supabaseClientProvider)),
);

final managedUsersProvider = FutureProvider<List<ManagedUser>>((ref) {
  ref.watch(dataScopeProvider);
  return ref.watch(managerRepositoryProvider).fetchUsers();
});

/// المرشدين، للاختيار من قائمة وقت إضافة طالب.
final advisorsProvider = Provider<List<ManagedUser>>((ref) => [
      for (final u in ref.watch(managedUsersProvider).value ?? const <ManagedUser>[])
        if (u.role == UserRole.advisor) u,
    ]);

enum AccountFilter {
  students,
  staff,
  all;

  /// الاسم بلغة التطبيق الحالية.
  String get label => switch (this) {
        students => tr.students,
        staff => tr.staff,
        all => tr.all,
      };

  bool accepts(ManagedUser u) => switch (this) {
        students => u.isStudent,
        staff => !u.isStudent,
        all => true,
      };
}

/// حمل الإشراف: كل مرشد وعدد طلابه وحده.
final advisorLoadsProvider = FutureProvider<List<AdvisorLoad>>(
  (ref) => ref.watch(managerRepositoryProvider).fetchAdvisorLoads(),
);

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

  Future<String> setStaffPrograms(String userId, List<int> programIds) =>
      _run(_repo.setStaffPrograms(userId, programIds));

  Future<String> setAdvisorCapacity(String userId, int? capacity) =>
      _run(_repo.setAdvisorCapacity(userId, capacity));

  Future<DistributionReport> distributeAdvisees({required bool dryRun}) async {
    final report = await _repo.distributeAdvisees(dryRun: dryRun);
    if (!dryRun) await refresh();
    return report;
  }

  Future<AssignReport> assignAdvisees(
    String? advisorId,
    List<String> codes, {
    required bool dryRun,
  }) async {
    final report = await _repo.assignAdvisees(advisorId, codes, dryRun: dryRun);
    if (!dryRun && report.ok) await refresh();
    return report;
  }

  Future<AccountResult> resetPassword(String userId, {String? password}) =>
      _run(_repo.resetPassword(userId, password: password));

  Future<DeleteImpact> deleteImpact(String userId) => _repo.fetchDeleteImpact(userId);

  Future<String> deleteUser(String userId, String confirm) =>
      _run(_repo.deleteUser(userId, confirm));

  Future<RevealedPassword> revealPassword(String userId) => _repo.revealPassword(userId);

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
    _ref.invalidate(advisorLoadsProvider);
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

/// نقل البيانات: تصدير نسخة، واستيراد نسخة أو ملف CSV. الاستيراد بيغيّر
/// حاجات كتير (حسابات، مواد، خطط، درجات)، فبعده بنحدّث كل الشاشات المرتبطة.
class DataActions {
  DataActions(this._ref);

  final Ref _ref;

  ManagerRepository get _repo => _ref.read(managerRepositoryProvider);

  Future<Map<String, dynamic>> export(List<String> sections) =>
      _repo.exportData(sections);

  Future<ImportReport> importRows(
    String kind,
    List<Map<String, String>> rows, {
    required bool dryRun,
  }) async {
    final report = await _repo.importRows(kind, rows, dryRun: dryRun);
    if (report.applied) _refreshAll();
    return report;
  }

  Future<ImportReport> importPackage(
    Map<String, dynamic> payload, {
    required bool dryRun,
  }) async {
    final report = await _repo.importPackage(payload, dryRun: dryRun);
    if (report.applied) _refreshAll();
    return report;
  }

  void _refreshAll() {
    _ref.invalidate(managedUsersProvider);
    _ref.invalidate(regulationsProvider);
    _ref.invalidate(programsProvider);
    _ref.invalidate(catalogCoursesProvider);
    _ref.invalidate(programPlanProvider);
    _ref.invalidate(programGroupsProvider);
    _ref.invalidate(prerequisiteMapProvider);
    _ref.invalidate(adminStudentsProvider);
    _ref.invalidate(adminStudentPlanProvider);
    _ref.invalidate(semestersProvider);
  }
}

final dataActionsProvider = Provider<DataActions>((ref) => DataActions(ref));
