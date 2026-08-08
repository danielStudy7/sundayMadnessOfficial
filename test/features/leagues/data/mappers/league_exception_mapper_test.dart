import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sunday_madness_official/features/leagues/data/mappers/league_exception_mapper.dart';
import 'package:sunday_madness_official/features/leagues/domain/failures/league_failure.dart';

void main() {
  group('LeagueExceptionMapper', () {
    test('erkennt RLS-Verstöße als fehlende Berechtigung', () {
      final failure = LeagueExceptionMapper.map(
        const PostgrestException(
          message: 'new row violates row-level security policy '
              'for table "league_members"',
          code: '42501',
        ),
      );

      expect(failure, isA<LeaguePermissionFailure>());
    });

    test('behandelt leeres single() als "Liga nicht gefunden"', () {
      final failure = LeagueExceptionMapper.map(
        const PostgrestException(
          message: 'JSON object requested, multiple (or no) rows returned',
          code: 'PGRST116',
        ),
      );

      expect(failure, isA<LeagueNotFoundFailure>());
    });

    test('mappt die raise-exception-Meldungen aus 0006', () {
      LeagueFailure mapRaise(String message) => LeagueExceptionMapper.map(
            PostgrestException(message: message, code: 'P0001'),
          );

      expect(mapRaise('invitation_not_found'), isA<InvitationNotFoundFailure>());
      expect(mapRaise('invitation_expired'), isA<InvitationExpiredFailure>());
      expect(
        mapRaise('invitation_already_used'),
        isA<InvitationAlreadyUsedFailure>(),
      );
      expect(mapRaise('invitation_declined'), isA<InvitationDeclinedFailure>());
      expect(mapRaise('league_name_required'), isA<LeagueNameRequiredFailure>());
      expect(mapRaise('last_owner'), isA<LeagueLastOwnerFailure>());
      expect(
        mapRaise('not_authenticated'),
        isA<LeagueNotAuthenticatedFailure>(),
      );
    });

    test('erkennt Transportfehler als Netzwerkfehler', () {
      expect(
        LeagueExceptionMapper.map(
          Exception('SocketException: Failed host lookup'),
        ),
        isA<LeagueNetworkFailure>(),
      );
    });

    test('fällt auf einen unbekannten Fehler zurück', () {
      expect(
        LeagueExceptionMapper.map(Exception('etwas ganz anderes')),
        isA<LeagueUnknownFailure>(),
      );
    });
  });
}
