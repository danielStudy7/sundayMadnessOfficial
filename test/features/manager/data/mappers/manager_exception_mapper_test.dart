import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sunday_madness_official/features/manager/data/mappers/manager_exception_mapper.dart';
import 'package:sunday_madness_official/features/manager/domain/failures/manager_failure.dart';

void main() {
  group('ManagerExceptionMapper', () {
    test('erkennt RLS-Verstöße als fehlende Berechtigung', () {
      final failure = ManagerExceptionMapper.map(
        const PostgrestException(
          message: 'new row violates row-level security policy',
          code: '42501',
        ),
      );

      expect(failure, isA<ManagerPermissionFailure>());
    });

    test('behandelt leeres single() als notFound', () {
      final failure = ManagerExceptionMapper.map(
        const PostgrestException(
          message: 'JSON object requested, multiple (or no) rows returned',
          code: 'PGRST116',
        ),
      );

      expect(failure, isA<ManagerNotFoundFailure>());
    });

    test('erkennt Auth-Fehler', () {
      expect(
        ManagerExceptionMapper.map(
          const AuthException('JWT expired', statusCode: '401'),
        ),
        isA<ManagerNotAuthenticatedFailure>(),
      );
    });

    test('erkennt Transportfehler als Netzwerkfehler', () {
      expect(
        ManagerExceptionMapper.map(
          Exception('SocketException: Failed host lookup'),
        ),
        isA<ManagerNetworkFailure>(),
      );
    });

    test('mappt Storage-MIME-Fehler auf invalidAvatar', () {
      expect(
        ManagerExceptionMapper.map(
          const StorageException('mime type not supported'),
        ),
        isA<ManagerInvalidAvatarFailure>(),
      );
    });

    test('mappt Storage-Berechtigungsfehler', () {
      expect(
        ManagerExceptionMapper.map(
          const StorageException('Unauthorized'),
        ),
        isA<ManagerPermissionFailure>(),
      );
    });

    test('fällt auf einen unbekannten Fehler zurück', () {
      expect(
        ManagerExceptionMapper.map(Exception('etwas ganz anderes')),
        isA<ManagerUnknownFailure>(),
      );
    });
  });
}
