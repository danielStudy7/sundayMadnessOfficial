import 'package:sunday_madness_official/data/models/feed_entry.dart';

/// UI-Strings und Typ-Labels für den Liga-Feed.
abstract final class FeedMessages {
  static const pageTitle = 'Feed';
  static const composeTooltip = 'Beitrag schreiben';
  static const composeTitle = 'Neuer Beitrag';
  static const composeHint = 'Was gibt\'s Neues in der Liga?';
  static const composeSubmit = 'Posten';
  static const composeEmpty = 'Schreib etwas, bevor du postest.';
  static const postSuccess = 'Beitrag gepostet.';
  static const commentsTitle = 'Kommentare';
  static const commentHint = 'Kommentar schreiben…';
  static const commentSubmit = 'Senden';
  static const commentEmpty = 'Noch keine Kommentare.';
  static const voteNow = 'Jetzt abstimmen';
  static const emptyTitle = 'Noch nichts im Feed';
  static const emptyBody =
      'Ergebnisse, Trades und Fakten erscheinen hier automatisch. '
      'Oder schreib den ersten Beitrag.';
  static const loadError = 'Feed konnte nicht geladen werden.';
  static const retry = 'Erneut versuchen';
  static const reactionError = 'Reaktion fehlgeschlagen.';
  static const commentError = 'Kommentar fehlgeschlagen.';
  static const postError = 'Beitrag konnte nicht gepostet werden.';
  static const systemActor = 'Liga';

  static const reactionEmojis = ['🔥', '😂', '😭', '🐐', '💩'];

  static String actorName(FeedEntry entry) {
    final name = entry.actor_name?.trim();
    if (name != null && name.isNotEmpty) return name;
    return systemActor;
  }

  static String actorInitial(FeedEntry entry) {
    final name = actorName(entry);
    return name.isEmpty ? '?' : name.substring(0, 1).toUpperCase();
  }

  /// Titel/Body für manuelle Posts aus einem Freitext ableiten.
  static ({String title, String? body}) splitPostText(String raw) {
    final trimmed = raw.trim();
    final lines = trimmed
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList(growable: false);
    if (lines.isEmpty) {
      return (title: '', body: null);
    }
    final title = lines.first.length <= 120
        ? lines.first
        : '${lines.first.substring(0, 117)}...';
    final rest = lines.skip(1).join('\n').trim();
    return (title: title, body: rest.isEmpty ? null : rest);
  }

  static int reactionCount(FeedEntry entry, String emoji) {
    final raw = entry.reactions?[emoji];
    if (raw is int) return raw;
    if (raw is num) return raw.toInt();
    return 0;
  }
}
