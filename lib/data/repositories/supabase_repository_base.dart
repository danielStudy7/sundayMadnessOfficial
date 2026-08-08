import 'package:supabase_flutter/supabase_flutter.dart';

/// Shared Supabase client access for `lib/data` repositories.
mixin SupabaseRepositoryBase {
  SupabaseClient? get clientOverride;

  SupabaseClient get client => clientOverride ?? Supabase.instance.client;

  List<Map<String, dynamic>> mapRows(List<dynamic> rows) {
    return rows
        .map((row) => Map<String, dynamic>.from(row as Map))
        .toList(growable: false);
  }
}
