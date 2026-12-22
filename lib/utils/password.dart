/// Вимоги сервера до нового пароля. На вхід не поширюються: старі паролі чинні.
bool isStrongPassword(String value) =>
    value.length >= 8 &&
    value.contains(RegExp('[A-Z]')) &&
    value.contains(RegExp('[a-z]')) &&
    value.contains(RegExp('[0-9]'));
