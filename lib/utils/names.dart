import '../config/strings.dart';

/// Сервер зберігає назви довідників малими літерами («dewalt dcd778», «осцпв»). Тут — як їх
/// показувати людині. Ті самі правила в панелі: `ToolSnap.Admin/src/utils/names.js`.
const _known = {
  'kraz': 'KrAZ', 'краз': 'КрАЗ', 'dcv': 'DCV',
  'dewalt': 'DeWalt', 'jcb': 'JCB', 'man': 'MAN', 'daf': 'DAF', 'bmw': 'BMW', //
  'iveco': 'IVECO', 'stihl': 'STIHL', 'mercedes-benz': 'Mercedes-Benz',
  'black+decker': 'Black+Decker', 'oleo-mac': 'Oleo-Mac', //
  'осцпв': 'ОСЦПВ', 'каско': 'КАСКО', 'то': 'ТО', 'vin': 'VIN', 'gps': 'GPS',
};

final _latin = RegExp(r'^[a-z]+$');
final _code = RegExp(r'^(?=.*\d)[a-z\d./-]+$');
final _upper = RegExp(r'\p{Lu}', unicode: true);
final _generic = RegExp(r'\s*\(generic\)$');

/// Короткі слова, які не є позначенням серії.
const _words = {'set', 'pro', 'max', 'kit'};

String _first(String text) =>
    text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

/// Тип, категорія, статус, документ: перша літера велика, абревіатури — теж.
String prettyTitle(String title) {
  final text = title.trim();
  if (_generic.hasMatch(text)) {
    return S.genericModel(prettyTitle(text.replaceFirst(_generic, '')));
  }
  return _first(text.split(' ').map((w) => _known[w] ?? w).join(' '));
}

/// Бренд і модель: «DeWalt DCD778», «Bosch GSB 18V-55», «Ford Transit».
String prettyModel(String title) {
  final text = title.trim();
  if (text == 'generic') return S.genericBrand;
  // Великі літери вже є — назву ввели чи переклали навмисно.
  if (_upper.hasMatch(text)) return text;
  if (_generic.hasMatch(text)) return prettyTitle(text);
  return _first(
    text
        .split(' ')
        .map((word) {
          if (_known[word] case final known?) return known;
          if (_code.hasMatch(word)) return word.toUpperCase();
          if (!_latin.hasMatch(word)) return word;
          return word.length <= 3 && !_words.contains(word)
              ? word.toUpperCase()
              : _first(word);
        })
        .join(' '),
  );
}
