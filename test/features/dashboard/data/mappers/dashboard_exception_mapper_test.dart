import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sunday_madness_official/features/dashboard/data/mappers/dashboard_exception_mapper.dart';
import 'package:sunday_madness_official/features/dashboard/domain/failures/dashboard_failure.dart';

void main() {
  group('DashboardExceptionMapper', () {
    test('erkennt RLS-Verstöße als fehlende Berechtigung', () {
      final failure = DashboardExceptionMapper.map(
        const PostgrestException(
          message: 'new row violates row-level security policy',
          code: '42501',
        ),
      );

      expect(failure, isA<DashboardPermissionFailure>());
    });

    test('behandelt leeres single() als notFound', () {
      final failure = DashboardExceptionMapper.map(
        const PostgrestException(
          message: 'JSON object requested, multiple (or no) rows returned',
          code: 'PGRST116',
        ),
      );

      expect(failure, isA<DashboardNotFoundFailure>());
    });

    test('erkennt Auth-Fehler', () {
      expect(
        DashboardExceptionMapper.map(
          const AuthException('JWT expired', statusCode: '401'),
        ),
        isA<DashboardNotAuthenticatedFailure>(),
      );
    });

    test('erkennt Transportfehler als Netzwerkfehler', () {
      expect(
        DashboardExceptionMapper.map(
          Exception('SocketException: Failed host lookup'),
        ),
        isA<DashboardNetworkFailure>(),
      );
    });

    test('fällt auf einen unbekannten Fehler zurück', () {
      expect(
        DashboardExceptionMapper.map(Exception('etwas ganz anderes')),
        isA<DashboardUnknownFailure>(),
      );
    });
  });
}
