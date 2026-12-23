const _after = {'ґ': 'г', 'є': 'е', 'і': 'и', 'ї': 'и\uFFFF'};

/// Порівнює назви за українською абеткою. У Юнікоді «і», «ї», «є» та «ґ» стоять окремо від
/// решти літер, тож звичайне порівняння ставило б Ігоря після Ярослава або перед Андрієм.
int compareNames(String a, String b) => _key(a).compareTo(_key(b));

String _key(String text) => [
  for (final letter in text.toLowerCase().split(''))
    if (_after[letter] case final base?) '$base\uFFFF' else letter,
].join();
