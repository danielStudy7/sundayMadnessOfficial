import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sunday_madness_official/features/head_to_head/data/mappers/head_to_head_exception_mapper.dart';
import 'package:sunday_madness_official/features/head_to_head/domain/failures/head_to_head_failure.dart';

void main() {
  group('HeadToHeadExceptionMapper', () {
    test('erkennt RLS-Verstöße als fehlende Berechtigung', () {
      final failure = HeadToHeadExceptionMapper.map(
        const PostgrestException(
          message: 'new row violates row-level security policy',
          code: '42501',
        ),
      );

      expect(failure, isA<HeadToHeadPermissionFailure>());
    });

    test('behandelt leeres single() als notFound', () {
      final failure = HeadToHeadExceptionMapper.map(
        const PostgrestException(
          message: 'JSON object requested, multiple (or no) rows returned',
          code: 'PGRST116',
        ),
      );

      expect(failure, isA<HeadToHeadNotFoundFailure>());
    });

    test('erkennt Auth-Fehler', () {
      expect(
        HeadToHeadExceptionMapper.map(
          const AuthException('JWT expired', statusCode: '401'),
        ),
        isA<HeadToHeadNotAuthenticatedFailure>(),
      );
    });

    test('erkennt Transportfehler als Netzwerkfehler', () {
      expect(
        HeadToHeadExceptionMapper.map(
          Exception('SocketException: Failed host lookup'),
        ),
        isA<HeadToHeadNetworkFailure>(),
      );
    });

    test('fällt auf einen unbekannten Fehler zurück', () {
      expect(
        HeadToHeadExceptionMapper.map(Exception('etwas ganz anderes')),
        isA<HeadToHeadUnknownFailure>(),
      );
    });
  });
}
