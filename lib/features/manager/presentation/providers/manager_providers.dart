import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunday_madness_official/features/auth/presentation/providers/auth_providers.dart';
import 'package:sunday_madness_official/features/manager/data/supabase/supabase_manager_repository.dart';
import 'package:sunday_madness_official/features/manager/domain/entities/manager_profile.dart';
import 'package:sunday_madness_official/features/manager/domain/repositories/manager_repository.dart';

final managerRepositoryProvider = Provider<ManagerRepository>((ref) {
  return SupabaseManagerRepository();
});

final managerProfileProvider =
    FutureProvider.family<ManagerProfile, String>((ref, managerId) {
  ref.watch(currentUserProvider);
  return ref.watch(managerRepositoryProvider).fetchProfile(managerId);
});
