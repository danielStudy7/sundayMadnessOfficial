import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sunday_madness_official/features/stats/data/mappers/stats_exception_mapper.dart';
import 'package:sunday_madness_official/features/stats/domain/failures/stats_failure.dart';

void main() {
  group('StatsExceptionMapper', () {
    test('erkennt RLS-Verstöße als fehlende Berechtigung', () {
      final failure = StatsExceptionMapper.map(
        const PostgrestException(
          message: 'new row violates row-level security policy',
          code: '42501',
        ),
      );

      expect(failure, isA<StatsPermissionFailure>());
    });

    test('behandelt leeres single() als notFound', () {
      final failure = StatsExceptionMapper.map(
        const PostgrestException(
          message: 'JSON object requested, multiple (or no) rows returned',
          code: 'PGRST116',
        ),
      );

      expect(failure, isA<StatsNotFoundFailure>());
    });

    test('erkennt Auth-Fehler', () {
      expect(
        StatsExceptionMapper.map(
          const AuthException('JWT expired', statusCode: '401'),
        ),
        isA<StatsNotAuthenticatedFailure>(),
      );
    });

    test('erkennt Transportfehler als Netzwerkfehler', () {
      expect(
        StatsExceptionMapper.map(
          Exception('SocketException: Failed host lookup'),
        ),
        isA<StatsNetworkFailure>(),
      );
    });

    test('fällt auf einen unbekannten Fehler zurück', () {
      expect(
        StatsExceptionMapper.map(Exception('etwas ganz anderes')),
        isA<StatsUnknownFailure>(),
      );
    });
  });
}
