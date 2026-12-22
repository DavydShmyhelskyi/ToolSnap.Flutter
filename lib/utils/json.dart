import '../config/strings.dart';

/// Розбирає JSON-масив об'єктів у список моделей.
List<T> parseList<T>(Object? json, T Function(Map<String, Object?>) fromJson) =>
    [
      for (final item in json as List<Object?>)
        fromJson(item as Map<String, Object?>),
    ];

/// Сервер віддає час у UTC, але не завжди з позначкою `Z`.
/// Без неї Dart вважав би час місцевим, тому примусово трактуємо як UTC.
DateTime parseUtc(String value) {
  final parsed = DateTime.parse(value);
  if (parsed.isUtc) return parsed;
  return DateTime.utc(
    parsed.year,
    parsed.month,
    parsed.day,
    parsed.hour,
    parsed.minute,
    parsed.second,
    parsed.millisecond,
    parsed.microsecond,
  );
}

DateTime? parseUtcOrNull(Object? value) =>
    value == null ? null : parseUtc(value as String);

/// Дата й час у місцевому поясі: `13.11.2026 21:47`.
String formatDateTime(DateTime value) {
  final local = value.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(local.day)}.${two(local.month)}.${local.year} '
      '${two(local.hour)}:${two(local.minute)}';
}

/// Лише дата в місцевому поясі: `13.11.2026`.
String formatDate(DateTime value) {
  final local = value.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(local.day)}.${two(local.month)}.${local.year}';
}

/// Число без зайвого дробу: `320`, але `45.5`.
String formatNumber(num value) =>
    value == value.roundToDouble() ? '${value.round()}' : '$value';

/// Сума в гривнях, як у панелі: `7 400 ₴`, з копійками — `740,50 ₴`; нуль — прочерк.
String formatPrice(num value) => value > 0 ? formatMoney(value) : '—';

/// Те саме, але нуль лишається нулем: `0 ₴`. Пробіли нерозривні.
String formatMoney(num value) {
  final cents = (value * 100).round();
  final whole = '${cents ~/ 100}'.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+$)'),
    (_) => '\u00A0',
  );
  final rest = cents % 100;
  return S.priceText(
    rest == 0 ? whole : '$whole${S.decimalMark}${'$rest'.padLeft(2, '0')}',
  );
}
