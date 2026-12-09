import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/data/repositories/app_icon_repository.dart';
import 'package:toolsnap_mobile/data/services/app_icon_service.dart';

import 'fakes.dart';

/// Сервіс вибору піктограми (платформний канал, збереження) і маніфест Android.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AndroidAppIconService', () {
    const channel = MethodChannel(AndroidAppIconService.channelName);
    final calls = <MethodCall>[];
    var systemState = 'Main';

    setUp(() {
      calls.clear();
      systemState = 'Main';
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            calls.add(call);
            if (call.method == 'select') {
              systemState = (call.arguments as Map)['variant'] as String;
              return null;
            }
            return systemState;
          });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    test('читає поточну піктограму з системи', () async {
      systemState = 'Dark';

      expect(await AndroidAppIconService().current(), AppIconVariant.dark);
    });

    test('вибір передає в систему ідентифікатор alias-а', () async {
      await AndroidAppIconService().select(AppIconVariant.mono);

      expect(calls.single.method, 'select');
      expect(calls.single.arguments, {'variant': 'Mono'});
      expect(await AndroidAppIconService().current(), AppIconVariant.mono);
    });

    test('невідому відповідь системи вважає основною піктограмою', () async {
      systemState = 'щось нове';

      expect(await AndroidAppIconService().current(), AppIconVariant.main);
    });
  });

  group('AppIconRepository', () {
    late SharedPreferences prefs;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
    });

    test('вибір зберігається й змінює піктограму в системі', () async {
      final service = FakeAppIconService();
      final repository = AppIconRepository(service: service, prefs: prefs);

      final applied = await repository.select(AppIconVariant.light);

      expect(applied, isTrue);
      expect(repository.variant, AppIconVariant.light);
      expect(service.variant, AppIconVariant.light);
      expect(prefs.getString('app_icon'), 'light');
    });

    test('якщо система відмовила, вибір не зберігається', () async {
      final repository = AppIconRepository(
        service: FakeAppIconService(fails: true),
        prefs: prefs,
      );

      expect(await repository.select(AppIconVariant.dark), isFalse);
      expect(repository.variant, AppIconVariant.main);
      expect(prefs.getString('app_icon'), isNull);
    });

    test('після запуску підхоплює стан системи', () async {
      final repository = AppIconRepository(
        service: FakeAppIconService(variant: AppIconVariant.dark),
        prefs: prefs,
      );

      await repository.restore();

      expect(repository.variant, AppIconVariant.dark);
    });

    test('збережений вибір повертається, якщо система його втратила', () async {
      await prefs.setString('app_icon', 'mono');
      final service = FakeAppIconService();
      final repository = AppIconRepository(service: service, prefs: prefs);

      await repository.restore();

      expect(service.variant, AppIconVariant.mono);
      expect(repository.variant, AppIconVariant.mono);
    });

    test('на непідтримуваній платформі нічого не робить', () async {
      final service = FakeAppIconService(supported: false);
      final repository = AppIconRepository(service: service, prefs: prefs);

      await repository.restore();

      expect(repository.isSupported, isFalse);
      expect(service.selected, isEmpty);
    });
  });

  group('AndroidManifest.xml', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync()
        .replaceAll('\r\n', '\n');
    final activity = File(
      'android/app/src/main/kotlin/com/grafdavid/toolsnap/MainActivity.kt',
    ).readAsStringSync();

    final aliases = RegExp(
      r'<activity-alias(.*?)</activity-alias>',
      dotAll: true,
    ).allMatches(manifest).map((m) => m.group(1)!).toList();

    String attribute(String alias, String name) =>
        RegExp('android:$name="([^"]*)"').firstMatch(alias)!.group(1)!;

    test('по одному alias-у на кожен варіант піктограми', () {
      final names = [for (final a in aliases) attribute(a, 'name')];

      expect(names, [for (final v in AppIconVariant.values) '.Icon${v.id}']);
    });

    test('усі alias-и ведуть на MainActivity і мають значок запуску', () {
      for (final alias in aliases) {
        expect(attribute(alias, 'targetActivity'), '.MainActivity');
        expect(attribute(alias, 'exported'), 'true');
        expect(alias, contains('android.intent.action.MAIN'));
        expect(alias, contains('android.intent.category.LAUNCHER'));
      }
    });

    test('типово ввімкнена лише основна піктограма', () {
      final enabled = [
        for (final a in aliases)
          if (attribute(a, 'enabled') == 'true') attribute(a, 'name'),
      ];

      expect(enabled, ['.IconMain']);
    });

    test('MainActivity сам не є значком запуску: push і посилання йдуть повз alias', () {
      final start = manifest.indexOf('<activity\n');
      final end = manifest.indexOf('</activity>');
      final mainActivity = manifest.substring(start, end);

      expect(mainActivity, isNot(contains('category.LAUNCHER')));
      expect(mainActivity, contains('android:name=".MainActivity"'));
    });

    test('значки існують у всіх щільностях, а adaptive-піктограми повні', () {
      for (final alias in aliases) {
        final icon = attribute(alias, 'icon').split('/').last;
        expect(attribute(alias, 'roundIcon').split('/').last, icon);
        for (final density in ['mdpi', 'hdpi', 'xhdpi', 'xxhdpi', 'xxxhdpi']) {
          expect(
            File('android/app/src/main/res/mipmap-$density/$icon.png')
                .existsSync(),
            isTrue,
            reason: '$icon ($density)',
          );
        }
        expect(
          File('android/app/src/main/res/mipmap-anydpi-v26/$icon.xml')
              .existsSync(),
          isTrue,
          reason: 'adaptive $icon',
        );
      }
    });

    test('канал і alias-и в MainActivity збігаються з Dart-кодом', () {
      expect(activity, contains(AndroidAppIconService.channelName));
      for (final variant in AppIconVariant.values) {
        expect(activity, contains('"${variant.id}"'));
      }
      expect(activity, contains('DONT_KILL_APP'));
    });

    test('попередній перегляд кожного варіанта є серед ресурсів', () {
      for (final variant in AppIconVariant.values) {
        expect(File(variant.asset).existsSync(), isTrue, reason: variant.asset);
      }
    });
  });
}
