import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sunday_madness_official/features/seasons/data/mappers/season_exception_mapper.dart';
import 'package:sunday_madness_official/features/seasons/domain/failures/season_failure.dart';

void main() {
  group('SeasonExceptionMapper', () {
    test('mappt Unique-Jahr als DuplicateYear', () {
      final failure = SeasonExceptionMapper.map(
        const PostgrestException(
          message: 'duplicate key value violates unique constraint '
              '"seasons_league_id_year_key"',
          code: '23505',
        ),
      );
      expect(failure, isA<SeasonDuplicateYearFailure>());
    });

    test('mappt Unique display_name als DuplicateManager', () {
      final failure = SeasonExceptionMapper.map(
        const PostgrestException(
          message: 'duplicate key value violates unique constraint '
              '"managers_display_name_key"',
          code: '23505',
        ),
      );
      expect(failure, isA<SeasonDuplicateManagerFailure>());
    });

    test('erkennt RLS als Permission', () {
      expect(
        SeasonExceptionMapper.map(
          const PostgrestException(
            message: 'new row violates row-level security policy',
            code: '42501',
          ),
        ),
        isA<SeasonPermissionFailure>(),
      );
    });

    test('erkennt Netzwerkfehler', () {
      expect(
        SeasonExceptionMapper.map(
          Exception('SocketException: Failed host lookup'),
        ),
        isA<SeasonNetworkFailure>(),
      );
    });
  });
}
