import 'dart:convert';
import 'dart:io';

/// Звіряє підроблену відповідь зі справжнім API (`tool/update_api_schema.dart`). Помилка — зайве поле, не той тип
/// чи маршрут, якого на сервері немає. Пропущене поле — не помилка: тест пише лише те, що йому потрібно.
List<String> contractErrors(String method, String path, Object? json) {
  final route = _find(method, path);
  if (route == null) return ['$method $path: такого маршруту на сервері немає'];
  final errors = <String>[];
  _check(json, route, '$method $path', errors);
  return errors;
}

final Map<String, Object?> _schema = jsonDecode(
  File('test/api_schema.json').readAsStringSync(),
) as Map<String, Object?>;
final _schemas = _schema['schemas']! as Map<String, Object?>;
final _routes = [
  for (final MapEntry(:key, :value)
      in (_schema['routes']! as Map<String, Object?>).entries)
    (
      method: key.split(' ').first,
      parts: key.split(' ').last.split('/'),
      type: value! as String,
    ),
];

String? _find(String method, String path) {
  final parts = path.split('/');
  final found = _routes.where(
    (route) =>
        route.method == method &&
        route.parts.length == parts.length &&
        Iterable<int>.generate(parts.length).every(
          (i) =>
              route.parts[i].startsWith('{') ||
              route.parts[i].toLowerCase() == parts[i].toLowerCase(),
        ),
  );
  int fixed(List<String> parts) =>
      parts.where((p) => !p.startsWith('{')).length;
  // Точний маршрут важливіший за маршрут із параметром.
  return found.isEmpty
      ? null
      : found.reduce((a, b) => fixed(b.parts) > fixed(a.parts) ? b : a).type;
}

void _check(Object? value, String type, String where, List<String> errors) {
  if (type == 'any') return;
  if (value == null) {
    if (!type.endsWith('?')) {
      errors.add('$where: null, а сервер завжди дає $type');
    }
    return;
  }
  final plain = type.endsWith('?') ? type.substring(0, type.length - 1) : type;
  if (plain.endsWith('[]')) {
    if (value is! List) {
      errors.add('$where: має бути масив');
      return;
    }
    for (final (i, item) in value.indexed) {
      _check(item, plain.substring(0, plain.length - 2), '$where[$i]', errors);
    }
    return;
  }
  if (plain.endsWith('{}')) {
    for (final MapEntry(:key, value: item)
        in (value as Map<String, Object?>).entries) {
      _check(item, plain.substring(0, plain.length - 2), '$where.$key', errors);
    }
    return;
  }
  final shape = _schemas[plain] ?? plain;
  if (shape is String) {
    final fine = switch (shape) {
      'string' => value is String,
      'number' => value is num,
      'boolean' => value is bool,
      _ => true,
    };
    if (!fine) {
      errors.add('$where: ${value.runtimeType}, а сервер дає $shape');
    }
    return;
  }
  if (value is! Map<String, Object?>) {
    errors.add('$where: має бути $plain');
    return;
  }
  for (final MapEntry(:key, value: item) in value.entries) {
    final field = (shape as Map<String, Object?>)[key];
    if (field == null) {
      errors.add('$where.$key: такого поля в $plain немає');
    } else {
      _check(item, field as String, '$where.$key', errors);
    }
  }
}
