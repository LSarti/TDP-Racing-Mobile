const Map<int, double> championshipPoints = <int, double>{
  1: 10,
  2: 7,
  3: 5,
  4: 3,
  5: 2,
  6: 1,
};

int pointsForPosition(int position) =>
    championshipPoints[position]?.round() ?? 0;

/// Converts common kart lap formats to milliseconds.
/// Examples: 1:05.547, 00:37.30, 37.300, 1:02:699.
int? parseLapTimeMs(String? raw) {
  if (raw == null || raw.trim().isEmpty) return null;
  final value = raw.trim().replaceAll(',', '.');
  final parts = value.split(':');
  try {
    if (parts.length == 3) {
      final first = int.parse(parts[0]);
      final second = int.parse(parts[1]);
      final tail = parts[2];

      // Excel exports appear in both M:SS:mmm (1:02:699) and
      // HH:MM:SS.cc (00:00:39.07) forms. Distinguish by the decimal point.
      if (tail.contains('.')) {
        final seconds = double.parse(tail);
        return (first * 3600 * 1000 + second * 60 * 1000 + seconds * 1000)
            .round();
      }
      if (tail.length <= 2) {
        return first * 3600 * 1000 +
            second * 60 * 1000 +
            int.parse(tail) * 1000;
      }
      return first * 60000 + second * 1000 + _fractionToMillis(tail);
    }
    if (parts.length == 2) {
      final minutesOrSeconds = int.parse(parts[0]);
      final tail = parts[1];
      if (tail.contains('.')) {
        final seconds = int.parse(tail.split('.').first);
        final millis = _fractionToMillis(tail.split('.').last);
        // Values such as 00:37.30 are seconds.milliseconds, not minutes:seconds.
        if (minutesOrSeconds == 0) return seconds * 1000 + millis;
        return minutesOrSeconds * 60000 + seconds * 1000 + millis;
      }
      final seconds = int.parse(tail);
      return minutesOrSeconds * 60000 + seconds * 1000;
    }
    final seconds = double.parse(value);
    return (seconds * 1000).round();
  } on FormatException {
    return null;
  }
}

int _fractionToMillis(String raw) {
  final digits = raw.padRight(3, '0').substring(0, 3);
  return int.parse(digits);
}

String formatLapTime(int? milliseconds) {
  if (milliseconds == null || milliseconds <= 0) return '—';
  final minutes = milliseconds ~/ 60000;
  final seconds = (milliseconds % 60000) ~/ 1000;
  final millis = milliseconds % 1000;
  return '${minutes.toString().padLeft(1, '0')}:${seconds.toString().padLeft(2, '0')}.${millis.toString().padLeft(3, '0')}';
}

int positionFromText(String? raw) {
  if (raw == null || raw.trim().isEmpty) return 99;
  final value = raw.trim().toLowerCase();
  final numeric = RegExp(r'\d+').firstMatch(value);
  if (numeric != null) return int.tryParse(numeric.group(0)!) ?? 99;
  const names = <String, int>{
    'primeiro': 1,
    'primeira': 1,
    'segundo': 2,
    'segunda': 2,
    'terceiro': 3,
    'terceira': 3,
    'quarto': 4,
    'quarta': 4,
    'quinto': 5,
    'quinta': 5,
    'sexto': 6,
    'sexta': 6,
    'setimo': 7,
    'sétimo': 7,
    'oitavo': 8,
    'nono': 9,
    'decimo': 10,
    'décimo': 10,
    'decimo primeiro': 11,
    'décimo primeiro': 11,
    'decimo segundo': 12,
    'décimo segundo': 12,
  };
  return names[value] ?? 99;
}

String normalizeHeader(String value) => value
    .toLowerCase()
    .replaceAll(RegExp(r'[áàâãä]'), 'a')
    .replaceAll(RegExp(r'[éèêë]'), 'e')
    .replaceAll(RegExp(r'[íìîï]'), 'i')
    .replaceAll(RegExp(r'[óòôõö]'), 'o')
    .replaceAll(RegExp(r'[úùûü]'), 'u')
    .replaceAll('ç', 'c')
    .replaceAll(RegExp(r'[^a-z0-9]'), '');
