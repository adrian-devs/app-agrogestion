/// "ahora", "hace 30 s", "hace 2 min", "hace 3 h".
String timeAgo(DateTime t) {
  final s = DateTime.now().difference(t).inSeconds;
  if (s < 10) return 'ahora';
  if (s < 60) return 'hace $s s';
  final m = s ~/ 60;
  if (m < 60) return 'hace $m min';
  return 'hace ${m ~/ 60} h';
}
