import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunday_madness_official/features/auth/data/supabase/supabase_auth_repository.dart';
import 'package:sunday_madness_official/features/auth/domain/entities/app_user.dart';
import 'package:sunday_madness_official/features/auth/domain/repositories/auth_repository.dart';
import 'package:sunday_madness_official/features/auth/domain/services/auth_authorization_service.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return SupabaseAuthRepository();
});

final authAuthorizationServiceProvider = Provider<AuthAuthorizationService>(
  (ref) => const AuthAuthorizationService(),
);

/// Session-Stream (Supabase `onAuthStateChange`); `null` = abgemeldet.
final authStateProvider = StreamProvider<AppUser?>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return repository.authStateChanges();
});

final currentUserProvider = Provider<AppUser?>((ref) {
  return ref.watch(authStateProvider).valueOrNull ??
      ref.watch(authRepositoryProvider).currentUser;
});
