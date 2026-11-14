/// Налаштування збірки. Значення задаються через `--dart-define`.
abstract final class AppConfig {
  /// Базова адреса API без кінцевої скісної риски.
  ///
  /// За замовчуванням — HTTP-профіль сервера на хост-машині,
  /// як його бачить Android-емулятор (10.0.2.2 = localhost хоста).
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:5029',
  );

  /// Ідентифікатор застосунку — ним він представляється серверу плиток карти.
  static const applicationId = 'com.grafdavid.toolsnap';

  /// Після такої паузи у фоні застосунок знову просить PIN-код.
  static const lockAfter = Duration(minutes: 1);
}
