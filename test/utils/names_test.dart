import 'package:flutter_test/flutter_test.dart';
import 'package:toolsnap_mobile/utils/names.dart';

/// Назви довідників для людини; той самий набір — у `src/utils/names.test.js` панелі.
void main() {
  const models = {
    'dewalt dcd778': 'DeWalt DCD778',
    'bosch gsb 18v-55': 'Bosch GSB 18V-55',
    'bosch gws 750-125': 'Bosch GWS 750-125',
    'bosch professional set 40': 'Bosch Professional Set 40',
    'makita hr2470': 'Makita HR2470',
    'man tgs 33.400': 'MAN TGS 33.400',
    'mercedes-benz sprinter 316': 'Mercedes-Benz Sprinter 316',
    'jcb 3cx': 'JCB 3CX',
    'black+decker cd121': 'Black+Decker CD121',
    'oleo-mac gs 370': 'Oleo-Mac GS 370',
    'caterpillar 320d': 'Caterpillar 320D',
    'напівпричіп': 'Напівпричіп',
    'Hilti TE 6-A22': 'Hilti TE 6-A22',
    'generic': 'Без бренду',
    'дриль (generic)': 'Дриль, модель не вказано',
  };
  const titles = {
    'перфоратор': 'Перфоратор',
    'осцпв': 'ОСЦПВ',
    'на то': 'На ТО',
    'сідловий тягач': 'Сідловий тягач',
    'in use': 'In use',
    '': '',
  };

  for (final MapEntry(:key, :value) in models.entries) {
    test('модель «$key»', () => expect(prettyModel(key), value));
  }
  for (final MapEntry(:key, :value) in titles.entries) {
    test('назва «$key»', () => expect(prettyTitle(key), value));
  }
}
