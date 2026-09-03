import 'package:sunday_madness_official/features/auth/domain/failures/auth_failure.dart';

abstract final class AuthMessages {
  static String forFailure(AuthFailure failure) {
    return switch (failure.messageKey) {
      'invalidCredentials' =>
        'E-Mail oder Passwort ist ungültig. Bitte erneut versuchen.',
      'emailAlreadyInUse' =>
        'Diese E-Mail-Adresse wird bereits verwendet.',
      'weakPassword' =>
        'Das Passwort erfüllt nicht die Mindestanforderungen.',
      'userNotFound' =>
        'Es wurde kein Konto mit dieser E-Mail-Adresse gefunden.',
      'emailNotVerified' =>
        'Bitte bestätige zuerst deine E-Mail-Adresse.',
      'providerAlreadyLinked' =>
        'Dieses Konto ist bereits mit dem Anbieter verknüpft.',
      'accountExistsDifferentCredential' =>
        'Es existiert bereits ein Konto mit dieser E-Mail. '
            'Melde dich mit der ursprünglichen Anmeldemethode an '
            'und verknüpfe danach den Anbieter in den Kontoeinstellungen.',
      'cancelled' => 'Anmeldung abgebrochen.',
      'network' =>
        'Netzwerkfehler. Bitte Verbindung prüfen und erneut versuchen.',
      'configuration' =>
        'Supabase ist nicht konfiguriert: Dieser Build enthält keine '
            'SUPABASE_URL / SUPABASE_ANON_KEY. Lokal mit "make run-dev" '
            'starten, für das Web-Release mit "make build-web" bauen.',
      'googleNotConfigured' =>
        'Google-Anmeldung ist in diesem Build nicht verfügbar: '
            'GOOGLE_WEB_CLIENT_ID fehlt. Bitte E-Mail und Passwort verwenden.',
      'signUpDisabled' =>
        'Registrierung ist im Supabase-Projekt deaktiviert. '
            'Dashboard → Authentication → Providers → Email aktivieren.',
      'requiresRecentLogin' =>
        'Aus Sicherheitsgründen melde dich erneut an, '
            'bevor du dein Konto löschen kannst.',
      _ => 'Es ist ein Fehler aufgetreten. Bitte später erneut versuchen.',
    };
  }
}
