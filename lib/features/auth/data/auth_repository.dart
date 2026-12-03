import 'package:supabase_flutter/supabase_flutter.dart';

import 'account_scope.dart';
import 'user_role.dart';

/// الحساب موجود في Auth بس ملوش صف في `profiles`.
class NoProfileException implements Exception {
  const NoProfileException();
}

class AuthRepository {
  AuthRepository(this._client);

  final SupabaseClient _client;

  static const emailDomain = 'mti.edu.eg';

  /// المستخدم بيكتب الكود بس، والإيميل بيتكوّن منه.
  static String emailFromCode(String code) =>
      '${code.trim().toLowerCase()}@$emailDomain';

  Session? get currentSession => _client.auth.currentSession;

  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  /// بيدخل ويتأكد إن الحساب له دور؛ لو ملوش بيخرج ويرمي [NoProfileException].
  Future<void> signIn({required String code, required String password}) async {
    await _client.auth.signInWithPassword(
      email: emailFromCode(code),
      password: password,
    );
    if (await fetchRole() == null) {
      await signOut();
      throw const NoProfileException();
    }
  }

  Future<void> signOut() => _client.auth.signOut();

  /// تغيير كلمة سر الحساب نفسه بعد كتابة الحالية (`change_my_password`).
  /// النظام بيحتفظ بنسخة مشفرة يقدر مسئول النظام يعرضها لو اتنست.
  Future<String> changeMyPassword({required String current, required String next}) async =>
      await _client.rpc('change_my_password',
          params: {'p_current': current, 'p_new': next}) as String;

  /// اسم المستخدم الحالي من `profiles`.
  Future<String?> fetchFullName() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return null;
    final row = await _client
        .from('profiles')
        .select('full_name')
        .eq('id', userId)
        .maybeSingle();
    return row?['full_name'] as String?;
  }

  /// البرامج واللوائح اللي الحساب الحالي بيشتغل عليها.
  Future<AccountScope> fetchScope() async {
    final json = await _client.rpc('my_scope');
    return AccountScope.fromJson(Map<String, dynamic>.from(json as Map));
  }

  /// الدور بتاع المستخدم الحالي، أو null لو ملوش profile.
  Future<UserRole?> fetchRole() async {
    final result = await _client.rpc('current_user_role');
    return UserRole.tryParse(result);
  }
}
