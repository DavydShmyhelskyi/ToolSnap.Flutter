import 'dart:async';
import 'dart:convert';
import 'dart:ui' show Color;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../config/strings.dart';
import '../services/api_client.dart';

/// Мова інтерфейсу: вибір живе в профілі на сервері, словник із бази кешується на телефоні
/// й перевіряється за версією (незмінений сервер не пересилає).
class LanguageRepository extends ChangeNotifier {
  LanguageRepository({required this._api, required this._prefs}) {
    _apply(_prefs.getString(languageKey) ?? 'uk');
  }

  /// Ключ налаштувань; потрібен і до створення репозиторіїв (`StartupFailure`).
  static const languageKey = 'language';
  static const codes = ['uk', 'en'];
  static const names = {'uk': 'Українська', 'en': 'English'};

  final ApiClient _api;
  final SharedPreferences _prefs;

  String get code => S.language;

  /// Вибір користувача: одразу на телефоні, потім — у профіль.
  Future<void> choose(String language) async {
    await _prefs.setString(languageKey, language);
    _apply(language);
    notifyListeners();
    try {
      await _api.put('auth/preferences', body: {'languageCode': language});
    } on Exception {
      // Без зв'язку вибір лишається на телефоні й піде в профіль наступного разу.
    }
    await refresh();
  }

  /// Колір шапки теж живе в профілі.
  Future<void> saveAccent(Color? color) async {
    if (color == null) return;
    final rgb = color.toARGB32() & 0xFFFFFF;
    try {
      await _api.put(
        'auth/preferences',
        body: {'accentColor': '#${rgb.toRadixString(16).padLeft(6, '0')}'},
      );
    } on Exception {
      // Без зв'язку вибір лишається на телефоні.
    }
  }

  /// Після входу: мова з профілю (або компанії) і свіжий словник.
  Future<void> sync() async {
    try {
      final preferences =
          await _api.get('auth/preferences') as Map<String, Object?>;
      final language =
          (preferences['languageCode'] ?? preferences['companyLanguageCode'])
              as String?;
      if (language != null && codes.contains(language) && language != code) {
        await _prefs.setString(languageKey, language);
        _apply(language);
        notifyListeners();
      }
    } on Exception {
      return;
    }
    await refresh();
  }

  Future<void> refresh() async {
    final language = code;
    try {
      final loaded = await _api.getIfChanged(
        'translations/$language',
        _prefs.getString('translations.$language.version'),
      );
      if (loaded == null) return;
      final body = jsonDecode(loaded) as Map<String, Object?>;
      await _prefs.setString(
        'translations.$language',
        jsonEncode(body['entries']),
      );
      await _prefs.setString(
        'translations.$language.version',
        body['version']! as String,
      );
      if (code == language) {
        _apply(language);
        notifyListeners();
      }
    } on Exception {
      // Без зв'язку діє кешований або вбудований словник.
    }
  }

  void _apply(String language) {
    final cached = _prefs.getString('translations.$language');
    S.use(language, {
      if (cached != null)
        for (final MapEntry(:key, :value)
            in (jsonDecode(cached) as Map<String, Object?>).entries)
          key: value! as String,
    });
  }
}
