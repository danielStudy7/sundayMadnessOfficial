import 'dart:convert';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sunday_madness_official/features/legal/domain/repositories/data_export_repository.dart';

/// Ruft die RPC `export_my_data()` auf, die serverseitig alle Tabellen des
/// angemeldeten Users zusammenträgt.
class SupabaseDataExportRepository implements DataExportRepository {
  SupabaseDataExportRepository({SupabaseClient? client})
    : _clientOverride = client;

  final SupabaseClient? _clientOverride;

  SupabaseClient get _client => _clientOverride ?? Supabase.instance.client;

  @override
  Future<String> exportMyDataAsJson() async {
    if (_client.auth.currentUser == null) {
      throw const DataExportFailure('notAuthenticated');
    }

    try {
      final data = await _client.rpc<dynamic>('export_my_data');
      return const JsonEncoder.withIndent('  ').convert(data);
    } on PostgrestException catch (error) {
      throw DataExportFailure(
        error.code == '28000' ? 'notAuthenticated' : 'unknown',
      );
    } on AuthException {
      throw const DataExportFailure('notAuthenticated');
    } catch (_) {
      throw const DataExportFailure('unknown');
    }
  }
}
