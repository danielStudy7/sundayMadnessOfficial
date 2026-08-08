import 'package:sunday_madness_official/features/achievements/domain/failures/achievement_failure.dart';

abstract final class AchievementMessages {
  static const badgeAwarded = 'Badge verliehen.';

  static String forFailure(AchievementFailure failure) {
    return switch (failure.messageKey) {
      'network' =>
        'Netzwerkfehler. Bitte Verbindung prüfen und erneut versuchen.',
      'notAuthenticated' =>
        'Deine Sitzung ist abgelaufen. Bitte melde dich erneut an.',
      'permission' =>
        'Du darfst dieses Badge nicht verleihen.',
      'notFound' =>
        'Achievement-Daten wurden nicht gefunden.',
      'validation' =>
        'Bitte ein Badge auswählen.',
      _ => 'Es ist ein Fehler aufgetreten. Bitte später erneut versuchen.',
    };
  }

  static String categoryLabel(String? category) {
    return switch (category) {
      'season' => 'Saison',
      'career' => 'Karriere',
      'fun' => 'Fun',
      null || '' => 'Sonstiges',
      _ => category,
    };
  }
}
