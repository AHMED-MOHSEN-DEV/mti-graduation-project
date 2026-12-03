import 'package:supabase_flutter/supabase_flutter.dart';

import '../../auth/data/user_role.dart';
import 'manager_models.dart';

/// كل الكتابة بتمشي من خلال `sm_*` functions؛ الصلاحية والتحقق في الداتابيز.
class ManagerRepository {
  ManagerRepository(this._client);

  final SupabaseClient _client;

  Future<List<ManagedUser>> fetchUsers() async {
    final rows = await _client.rpc('sm_list_users') as List;
    return [
      for (final row in rows)
        ManagedUser.fromJson(Map<String, dynamic>.from(row as Map)),
    ];
  }

  Future<AccountResult> createUser({
    required String code,
    required String name,
    required UserRole role,
    int? programId,
    String? advisorId,
    String? phone,
    String? password,
  }) async {
    final rows = await _client.rpc('sm_create_user', params: {
      'p_code': code,
      'p_name': name,
      'p_role': role.dbValue,
      'p_program': programId,
      'p_advisor': advisorId,
      'p_phone': phone,
      'p_password': password,
    }) as List;
    return _account(rows);
  }

  Future<String> updateUser(
    String userId, {
    String? name,
    String? phone,
    int? programId,
    String? advisorId,
    bool clearAdvisor = false,
    String? status,
  }) async =>
      await _client.rpc('sm_update_user', params: {
        'p_user': userId,
        'p_name': name,
        'p_phone': phone,
        'p_program': programId,
        'p_advisor': advisorId,
        'p_clear_advisor': clearAdvisor,
        'p_status': status,
      }) as String;

  /// البرامج اللي بينسقها المنسق. قايمة فاضية = كل البرامج.
  Future<String> setStaffPrograms(String userId, List<int> programIds) async =>
      await _client.rpc('sm_set_staff_programs',
          params: {'p_user': userId, 'p_programs': programIds}) as String;

  Future<AccountResult> resetPassword(String userId, {String? password}) async {
    final rows = await _client.rpc('sm_reset_password',
        params: {'p_user': userId, 'p_password': password}) as List;
    return _account(rows);
  }

  /// اللي هيتمسح أو يتأثر لو الحساب اتحذف.
  Future<DeleteImpact> fetchDeleteImpact(String userId) async {
    final json = await _client.rpc('sm_user_delete_impact', params: {'p_user': userId});
    return DeleteImpact.fromJson(Map<String, dynamic>.from(json as Map));
  }

  /// حذف نهائي. [confirm] لازم يساوي كود الحساب.
  Future<String> deleteUser(String userId, String confirm) async =>
      await _client.rpc('sm_delete_user',
          params: {'p_user': userId, 'p_confirm': confirm}) as String;

  /// كلمة السر المحفوظة (مشفرة في الداتابيز، والعرض بيتسجل).
  Future<RevealedPassword> revealPassword(String userId) async {
    final rows = await _client.rpc('sm_reveal_password', params: {'p_user': userId}) as List;
    final row = Map<String, dynamic>.from(rows.first as Map);
    return RevealedPassword(
      result: row['result'] as String,
      password: row['password'] as String?,
      updatedAt: row['updated_at'] == null ? null : DateTime.parse(row['updated_at'] as String),
    );
  }

  /// استيراد جماعي. لو [dryRun] بيجرّب من غير ما يضيف حاجة.
  Future<ImportReport> importUsers(
    List<Map<String, String>> rows, {
    required bool dryRun,
  }) async {
    final json = await _client.rpc('sm_import_users',
        params: {'p_rows': rows, 'p_dry_run': dryRun});
    return ImportReport.fromJson(Map<String, dynamic>.from(json as Map));
  }

  /// استيراد ملف CSV من نوع واحد (مواد، خطة، متطلبات، درجات...) بنفس أسلوب الفحص ثم التطبيق.
  Future<ImportReport> importRows(
    String kind,
    List<Map<String, String>> rows, {
    required bool dryRun,
  }) async {
    final json = await _client.rpc('sm_import_rows',
        params: {'p_kind': kind, 'p_rows': rows, 'p_dry_run': dryRun});
    return ImportReport.fromJson(Map<String, dynamic>.from(json as Map));
  }

  /// استيراد نسخة كاملة اتصدّرت من `exportData`.
  Future<ImportReport> importPackage(
    Map<String, dynamic> payload, {
    required bool dryRun,
  }) async {
    final json = await _client.rpc('sm_import_package',
        params: {'p_payload': payload, 'p_dry_run': dryRun});
    return ImportReport.fromJson(Map<String, dynamic>.from(json as Map));
  }

  /// نسخة JSON من الأقسام المطلوبة: `catalog` / `users` / `grades`.
  Future<Map<String, dynamic>> exportData(List<String> sections) async {
    final json = await _client.rpc('sm_export_data', params: {'p_sections': sections});
    return Map<String, dynamic>.from(json as Map);
  }

  /// المرشدين وعدد طلاب كل واحد وحده الأقصى.
  Future<List<AdvisorLoad>> fetchAdvisorLoads() async {
    final rows = await _client.rpc('sm_advisor_loads') as List;
    return [
      for (final row in rows)
        AdvisorLoad.fromJson(Map<String, dynamic>.from(row as Map)),
    ];
  }

  /// [capacity] = null بيشيل الحد.
  Future<String> setAdvisorCapacity(String userId, int? capacity) async =>
      await _client.rpc('sm_set_advisor_capacity',
          params: {'p_user': userId, 'p_capacity': capacity}) as String;

  /// توزيع الطلاب اللي من غير مرشد. لو [dryRun] بيوري النتيجة من غير ما يغيّر حاجة.
  Future<DistributionReport> distributeAdvisees({
    int? programId,
    required bool dryRun,
  }) async {
    final json = await _client.rpc('sm_distribute_advisees',
        params: {'p_program': programId, 'p_dry_run': dryRun});
    return DistributionReport.fromJson(Map<String, dynamic>.from(json as Map));
  }

  /// لستة طلاب بأكوادهم لدكتور معين ([advisorId] = null بيشيل مرشدهم). كله أو ولا حاجة.
  Future<AssignReport> assignAdvisees(
    String? advisorId,
    List<String> codes, {
    required bool dryRun,
  }) async {
    final json = await _client.rpc('sm_assign_advisees', params: {
      'p_advisor': advisorId,
      'p_codes': codes,
      'p_dry_run': dryRun,
    });
    return AssignReport.fromJson(Map<String, dynamic>.from(json as Map));
  }

  AccountResult _account(List rows) {
    final row = Map<String, dynamic>.from(rows.first as Map);
    return AccountResult(
      result: row['result'] as String,
      id: row['created_id'] as String?,
      password: row['initial_password'] as String?,
    );
  }
}
