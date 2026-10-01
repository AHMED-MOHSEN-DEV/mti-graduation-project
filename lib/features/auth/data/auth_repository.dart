import 'package:supabase_flutter/supabase_flutter.dart';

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

  /// الدور بتاع المستخدم الحالي، أو null لو ملوش profile.
  Future<UserRole?> fetchRole() async {
    final result = await _client.rpc('current_user_role');
    return UserRole.tryParse(result);
  }
}
