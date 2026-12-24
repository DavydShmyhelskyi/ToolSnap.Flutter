// Стискає опис API сервера (docs/openapi.json) до форм відповідей: test/api_schema.json.
//   dart run tool/update_api_schema.dart                 з гілки master на GitHub
//   dart run tool/update_api_schema.dart ../ToolSnap     із сусідньої теки сервера
import 'dart:convert';
import 'dart:io';

const _source =
    'https://raw.githubusercontent.com/DavydShmyhelskyi/ToolSnap.Server/master/docs/openapi.json';

Future<void> main(List<String> args) async {
  final api = jsonDecode(
    args.isEmpty
        ? await _download()
        : await File('${args.first}/docs/openapi.json').readAsString(),
  ) as Map<String, Object?>;

  final routes = <String, String>{};
  for (final MapEntry(key: path, value: methods) in _map(
    api['paths'],
  ).entries) {
    for (final MapEntry(key: method, value: operation) in _map(
      methods,
    ).entries) {
      final good = _map(_map(operation)['responses']).entries
          .where((e) => e.key.startsWith('2'))
          .firstOrNull;
      final json = _map(_map(good?.value)['content'])['application/json'];
      routes['${method.toUpperCase()} $path'] = _type(_map(json)['schema']);
    }
  }

  final schemas = <String, Object>{};
  for (final MapEntry(key: name, value: raw) in _map(
    _map(api['components'])['schemas'],
  ).entries) {
    final schema = _map(raw);
    schemas[name] = schema['enum'] != null
        ? (schema['type'] == 'string' ? 'string' : 'number')
        : {
            for (final MapEntry(:key, :value) in _map(
              schema['properties'],
            ).entries)
              key: _type(value),
          };
  }

  await File('test/api_schema.json').writeAsString(
    '${const JsonEncoder.withIndent(' ').convert({'routes': routes, 'schemas': schemas})}\n',
  );
  stdout.writeln('Маршрутів: ${routes.length}, форм: ${schemas.length}');
}

Map<String, Object?> _map(Object? value) =>
    value == null ? const {} : value as Map<String, Object?>;

/// `ToolDto`, `string`, `number`, `boolean`, `any`; `[]` — масив, `{}` — словник, `?` — може бути null.
String _type(Object? raw) {
  if (raw == null) return 'any';
  final schema = _map(raw);
  final mark = schema['nullable'] == true ? '?' : '';
  // Поруч із посиланням OpenAPI 3.0 не може написати nullable, тому null для нього допускаємо завжди.
  if (schema[r'$ref'] case final String ref) return '${ref.split('/').last}?';
  if (schema['allOf'] case [final only]) return _type(only) + mark;
  return switch (schema['type']) {
    'array' => '${_type(schema['items'])}[]$mark',
    'integer' || 'number' => 'number$mark',
    'string' => 'string$mark',
    'boolean' => 'boolean$mark',
    'object' when schema['additionalProperties'] is Map =>
      '${_type(schema['additionalProperties'])}{}$mark',
    _ => 'any',
  };
}

Future<String> _download() async {
  final client = HttpClient();
  try {
    final response = await (await client.getUrl(Uri.parse(_source))).close();
    if (response.statusCode != 200) {
      throw HttpException('${response.statusCode}', uri: Uri.parse(_source));
    }
    return await utf8.decodeStream(response);
  } finally {
    client.close();
  }
}
