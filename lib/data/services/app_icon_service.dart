import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Варіанти піктограми застосунку. [id] збігається з іменем alias-а в маніфесті
/// (`.Icon<Id>`) і з файлами `assets/icon/variants/<name>.png`.
enum AppIconVariant {
  main('Main'),
  dark('Dark'),
  light('Light'),
  mono('Mono');

  const AppIconVariant(this.id);

  /// Суфікс імені alias-а в AndroidManifest.xml.
  final String id;

  String get asset => 'assets/icon/variants/$name.png';

  static AppIconVariant fromName(String? name) => values.firstWhere(
    (variant) => variant.name == name,
    orElse: () => AppIconVariant.main,
  );
}

/// Перемикання піктограми застосунку. Працює без мережі.
///
/// Точка розширення для iOS: там альтернативні піктограми задаються через
/// `setAlternateIconName`, і достатньо додати ще одну реалізацію (див. docs/ios.md
/// у серверному репозиторії); екран вибору не змінюється.
abstract interface class AppIconService {
  /// Чи вміє платформа міняти піктограму.
  bool get isSupported;

  /// Піктограма, що зараз в системі.
  Future<AppIconVariant> current();

  Future<void> select(AppIconVariant variant);

  /// Android — через alias-и; решта платформ поки без вибору.
  factory AppIconService.platform() =>
      defaultTargetPlatform == TargetPlatform.android
      ? AndroidAppIconService()
      : const UnsupportedAppIconService();
}

/// Android: у маніфесті по одному `activity-alias` на варіант, увімкнений один;
/// перемикає `PackageManager.setComponentEnabledSetting` у `MainActivity`.
class AndroidAppIconService implements AppIconService {
  AndroidAppIconService([MethodChannel? channel])
    : _channel = channel ?? const MethodChannel(channelName);

  static const channelName = 'toolsnap/app_icon';

  final MethodChannel _channel;

  @override
  bool get isSupported => true;

  @override
  Future<AppIconVariant> current() async {
    final id = await _channel.invokeMethod<String>('current');
    return AppIconVariant.values.firstWhere(
      (variant) => variant.id == id,
      orElse: () => AppIconVariant.main,
    );
  }

  @override
  Future<void> select(AppIconVariant variant) =>
      _channel.invokeMethod<void>('select', {'variant': variant.id});
}

class UnsupportedAppIconService implements AppIconService {
  const UnsupportedAppIconService();

  @override
  bool get isSupported => false;

  @override
  Future<AppIconVariant> current() async => AppIconVariant.main;

  @override
  Future<void> select(AppIconVariant variant) async {}
}
