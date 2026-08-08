/// Kurze relative Zeitangaben auf Deutsch („vor 3 Std.“).
String relativeTime(DateTime dateTime, {DateTime? now}) {
  final local = dateTime.toLocal();
  final reference = (now ?? DateTime.now()).toLocal();
  var diff = reference.difference(local);

  if (diff.isNegative) {
    diff = Duration.zero;
  }

  if (diff.inSeconds < 45) {
    return 'gerade eben';
  }
  if (diff.inMinutes < 60) {
    final m = diff.inMinutes;
    return 'vor $m Min.';
  }
  if (diff.inHours < 24) {
    final h = diff.inHours;
    return 'vor $h Std.';
  }
  if (diff.inDays < 7) {
    final d = diff.inDays;
    return d == 1 ? 'vor 1 Tag' : 'vor $d Tagen';
  }
  if (diff.inDays < 30) {
    final w = (diff.inDays / 7).floor();
    return w == 1 ? 'vor 1 Woche' : 'vor $w Wochen';
  }
  if (diff.inDays < 365) {
    final m = (diff.inDays / 30).floor();
    return m == 1 ? 'vor 1 Monat' : 'vor $m Monaten';
  }
  final y = (diff.inDays / 365).floor();
  return y == 1 ? 'vor 1 Jahr' : 'vor $y Jahren';
}
