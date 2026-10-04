import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/l10n/locale_controller.dart';
import '../../../core/supabase/supabase_provider.dart';
import '../data/account_scope.dart';
import '../data/auth_repository.dart';
import '../data/user_role.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(supabaseClientProvider)),
);

final authStateProvider = StreamProvider<AuthState>(
  (ref) => ref.watch(authRepositoryProvider).authStateChanges,
);

/// الـ session الحالية، وبتتحدث مع كل تغيير في حالة الدخول.
final sessionProvider = Provider<Session?>((ref) {
  ref.watch(authStateProvider);
  return ref.watch(authRepositoryProvider).currentSession;
});

/// المستخدم الحالي ولغة التطبيق. البيانات اللي بتتجاب من الداتابيز بتعتمد عليه، فبتتجاب تاني
/// لما المستخدم أو اللغة يتغيروا (الداتابيز بترجع أسماء البرامج واللوائح بلغة المستخدم).
final dataScopeProvider = Provider<(String?, String)>((ref) => (
      ref.watch(sessionProvider.select((s) => s?.user.id)),
      ref.watch(localeProvider).languageCode,
    ));

/// دور المستخدم الحالي. بيتجاب تاني بس لما المستخدم نفسه يتغير
/// (مش مع كل token refresh).
final userRoleProvider = FutureProvider<UserRole?>((ref) async {
  final userId = ref.watch(sessionProvider.select((s) => s?.user.id));
  if (userId == null) return null;
  return ref.watch(authRepositoryProvider).fetchRole();
});

/// البرامج واللوائح اللي الحساب الحالي بيشتغل عليها. لو فشل التحميل الشاشات بتكمل من غيرها.
final accountScopeProvider = FutureProvider<AccountScope>((ref) async {
  final userId = ref.watch(dataScopeProvider).$1;
  if (userId == null) return const AccountScope(all: false, programs: []);
  return ref.watch(authRepositoryProvider).fetchScope();
});

/// اسم المستخدم الحالي، للترحيب.
final currentUserNameProvider = FutureProvider<String?>((ref) async {
  final userId = ref.watch(sessionProvider.select((s) => s?.user.id));
  if (userId == null) return null;
  return ref.watch(authRepositoryProvider).fetchFullName();
});
