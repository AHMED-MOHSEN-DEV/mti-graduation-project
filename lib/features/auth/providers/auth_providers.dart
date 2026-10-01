import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/supabase_provider.dart';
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

/// دور المستخدم الحالي. بيتجاب تاني بس لما المستخدم نفسه يتغير
/// (مش مع كل token refresh).
final userRoleProvider = FutureProvider<UserRole?>((ref) async {
  final userId = ref.watch(sessionProvider.select((s) => s?.user.id));
  if (userId == null) return null;
  return ref.watch(authRepositoryProvider).fetchRole();
});

/// اسم المستخدم الحالي، للترحيب.
final currentUserNameProvider = FutureProvider<String?>((ref) async {
  final userId = ref.watch(sessionProvider.select((s) => s?.user.id));
  if (userId == null) return null;
  return ref.watch(authRepositoryProvider).fetchFullName();
});
