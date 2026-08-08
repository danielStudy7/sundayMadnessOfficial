import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sunday_madness_official/features/auth/domain/repositories/profile_repository.dart';

/// Schreibt in `public.profiles` (RLS: `id = auth.uid()`), es braucht also
/// eine aktive Session.
class SupabaseProfileRepository implements ProfileRepository {
  SupabaseProfileRepository({SupabaseClient? client}) : _clientOverride = client;

  final SupabaseClient? _clientOverride;

  SupabaseClient get _client => _clientOverride ?? Supabase.instance.client;

  @override
  Future<void> ensureProfile({
    required String userId,
    String? displayName,
  }) async {
    final trimmedName = displayName?.trim();

    await _client.from('profiles').upsert(
      {
        'id': userId,
        if (trimmedName != null && trimmedName.isNotEmpty)
          'display_name': trimmedName,
      },
      onConflict: 'id',
      ignoreDuplicates: true,
    );
  }
}
