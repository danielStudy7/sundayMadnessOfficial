import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sunday_madness_official/features/import/domain/failures/import_failure.dart';
import 'package:sunday_madness_official/features/import/domain/repositories/sleeper_import_repository.dart';

/// Ruft die Edge Function `import_sleeper` mit dem User-JWT auf.
class SupabaseSleeperImportRepository implements SleeperImportRepository {
  SupabaseSleeperImportRepository({SupabaseClient? client})
      : _clientOverride = client;

  final SupabaseClient? _clientOverride;

  SupabaseClient get _client => _clientOverride ?? Supabase.instance.client;

  @override
  Future<SleeperSyncResult> syncFromSleeper({
    required String leagueId,
    bool importHistory = true,
  }) {
    return _guard(() async {
      final response = await _client.functions.invoke(
        'import_sleeper',
        body: {
          'league_id': leagueId,
          'import_history': importHistory,
        },
      );

      final data = _asMap(response.data);
      return SleeperSyncResult(
        seasonCount: _asInt(data['season_count']),
        matchupCount: _asInt(data['matchup_count']),
        managerCount: _asInt(data['manager_count']),
        years: _asIntList(data['years']),
      );
    });
  }

  ImportFailure _mapStatus(int status, Map<String, dynamic> data) {
    final detail = data['error']?.toString();
    return switch (status) {
      401 || 403 => ImportPermissionFailure(detail: detail),
      400 => () {
          final lower = (detail ?? '').toLowerCase();
          if (lower.contains('external_id')) {
            return ImportMissingExternalIdFailure(detail: detail);
          }
          return ImportSleeperFailure(detail: detail);
        }(),
      _ => ImportSleeperFailure(detail: detail),
    };
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on ImportFailure {
      rethrow;
    } on FunctionException catch (error) {
      final details = error.details;
      final map = details is Map
          ? Map<String, dynamic>.from(details)
          : <String, dynamic>{
              'error': details?.toString() ?? error.reasonPhrase,
            };
      throw _mapStatus(error.status, map);
    } on AuthException {
      throw const ImportPermissionFailure();
    } catch (error) {
      final message = error.toString().toLowerCase();
      if (message.contains('network') ||
          message.contains('socket') ||
          message.contains('failed host lookup') ||
          message.contains('timeout')) {
        throw const ImportNetworkFailure();
      }
      throw ImportUnknownFailure(detail: error.toString());
    }
  }

  static Map<String, dynamic> _asMap(Object? data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    return const {};
  }

  static int _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static List<int> _asIntList(Object? value) {
    if (value is! List) return const [];
    return value.map(_asInt).where((y) => y > 0).toList(growable: false);
  }
}
