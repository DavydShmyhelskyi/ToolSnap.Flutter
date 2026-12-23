import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Захищене сховище пристрою (Keystore / Keychain): токени, PIN і ключ локальної бази.
///
/// Типово плагін після будь-якої помилки читання стирає значення й повертає `null`. Для
/// ключа бази це означало б втрату черги невідправлених дій через разовий збій Keystore,
/// тому помилку він лише повідомляє, а вирішує людина (`StartupFailure`).
const secureStorage = FlutterSecureStorage(
  aOptions: AndroidOptions(resetOnError: false),
);
