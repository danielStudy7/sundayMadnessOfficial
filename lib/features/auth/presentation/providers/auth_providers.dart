import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunday_madness_official/features/auth/data/firebase/firebase_auth_repository.dart';
import 'package:sunday_madness_official/features/auth/domain/entities/app_user.dart';
import 'package:sunday_madness_official/features/auth/domain/repositories/auth_repository.dart';
import 'package:sunday_madness_official/features/auth/domain/services/auth_authorization_service.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return FirebaseAuthRepository();
});

final authAuthorizationServiceProvider = Provider<AuthAuthorizationService>(
  (ref) => const AuthAuthorizationService(),
);

final authStateChangesProvider = StreamProvider<AppUser?>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return repository.authStateChanges();
});

final currentUserProvider = Provider<AppUser?>((ref) {
  return ref.watch(authStateChangesProvider).valueOrNull ??
      ref.watch(authRepositoryProvider).currentUser;
});
