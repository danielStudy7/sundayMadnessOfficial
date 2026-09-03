import 'package:sunday_madness_official/features/leagues/domain/entities/invite_status.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/league_platform.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/member_role.dart';
import 'package:sunday_madness_official/features/leagues/domain/failures/league_failure.dart';

abstract final class LeagueMessages {
  static String forFailure(LeagueFailure failure) {
    return switch (failure.messageKey) {
      'configuration' =>
        'Supabase ist nicht konfiguriert: Dieser Build enthält keine '
            'SUPABASE_URL / SUPABASE_ANON_KEY. Lokal mit "make run-dev" '
            'starten, für das Web-Release mit "make build-web" bauen.',
      'network' =>
        'Netzwerkfehler. Bitte Verbindung prüfen und erneut versuchen.',
      'notAuthenticated' =>
        'Deine Sitzung ist abgelaufen. Bitte melde dich erneut an.',
      'permission' =>
        'Dafür fehlen dir die Rechte. Nur Owner und Admins dürfen das.',
      'leagueNotFound' =>
        'Diese Liga wurde nicht gefunden oder du bist kein Mitglied mehr.',
      'nameRequired' => 'Bitte gib der Liga einen Namen.',
      'lastOwner' =>
        'Jede Liga braucht mindestens einen Owner. Ernenne zuerst '
            'jemand anderen zum Owner.',
      'invitationNotFound' =>
        'Zu diesem Code gibt es keine Einladung. Bitte prüfe die Eingabe.',
      'invitationExpired' =>
        'Diese Einladung ist abgelaufen. Bitte lass dir eine neue schicken.',
      'invitationAlreadyUsed' =>
        'Diese Einladung wurde bereits eingelöst.',
      'invitationDeclined' => 'Diese Einladung wurde abgelehnt.',
      _ => 'Es ist ein Fehler aufgetreten. Bitte später erneut versuchen.',
    };
  }

  static String role(MemberRole role) {
    return switch (role) {
      MemberRole.owner => 'Owner',
      MemberRole.admin => 'Admin',
      MemberRole.member => 'Mitglied',
    };
  }

  static String roleDescription(MemberRole role) {
    return switch (role) {
      MemberRole.owner => 'Verwaltet die Liga und kann Rollen vergeben.',
      MemberRole.admin => 'Kann Mitglieder verwalten und einladen.',
      MemberRole.member => 'Sieht alle Liga-Daten, ändert aber nichts.',
    };
  }

  static String platform(LeaguePlatform platform) {
    return switch (platform) {
      LeaguePlatform.nflFantasy => 'NFL Fantasy',
      LeaguePlatform.sleeper => 'Sleeper',
      LeaguePlatform.espn => 'ESPN',
      LeaguePlatform.yahoo => 'Yahoo',
      LeaguePlatform.other => 'Sonstige',
    };
  }

  static String inviteStatus(InviteStatus status) {
    return switch (status) {
      InviteStatus.pending => 'Offen',
      InviteStatus.accepted => 'Angenommen',
      InviteStatus.declined => 'Abgelehnt',
      InviteStatus.expired => 'Abgelaufen',
    };
  }

  static String memberCount(int count) {
    return count == 1 ? '1 Mitglied' : '$count Mitglieder';
  }

  /// Kurzes Datum ohne Intl-Abhängigkeit (die App hat noch keine Lokalisierung).
  static String date(DateTime value) {
    final day = value.day.toString().padLeft(2, '0');
    final month = value.month.toString().padLeft(2, '0');
    return '$day.$month.${value.year}';
  }

  /// Teilen-Text für eine Einladung.
  static String invitationShareText({
    required String leagueName,
    required String token,
    required MemberRole role,
  }) {
    return 'Du bist eingeladen, bei "$leagueName" als ${LeagueMessages.role(role)} '
        'mitzumachen.\n\n'
        'Einladungscode: $token\n\n'
        'In der Sunday-Madness-App: Ligen → Einladung einlösen → Code eingeben.';
  }
}
