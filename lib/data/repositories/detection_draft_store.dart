import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/detection_draft.dart';

/// Одна чернетка розпізнавання на телефоні (остання зйомка). Зберігається локально,
/// тож результат не губиться після блокування PIN, виходу з екрана чи перезапуску.
class DetectionDraftStore {
  DetectionDraftStore({required this._prefs, DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  static const _key = 'detection_draft';

  final SharedPreferences _prefs;
  final DateTime Function() _clock;

  /// Завдання, чий результат зараз на екрані або очікується на ньому: push «результат
  /// готовий» для нього не показуємо.
  String? activeJobId;

  /// Чернетка, якщо є й не застаріла; застарілу прибирає.
  DetectionDraft? load() {
    final raw = _prefs.getString(_key);
    if (raw == null) return null;
    try {
      final draft = DetectionDraft.fromJson(jsonDecode(raw) as Map<String, Object?>);
      if (!draft.isExpired(_clock())) return draft;
    } on Object {
      // Пошкоджений запис (інша версія застосунку) — просто забуваємо.
    }
    _prefs.remove(_key);
    return null;
  }

  Future<void> save(DetectionDraft draft) => _prefs.setString(_key, jsonEncode(draft.toJson()));

  Future<void> clear() => _prefs.remove(_key);

  /// Чи цей маршрут push веде на екран, який користувач уже бачить.
  bool isShowing(String route) {
    final active = activeJobId;
    return active != null && route == detectionRoute(active);
  }
}

/// Маршрут екрана підтвердження завдання розпізнавання (той самий, що в push).
String detectionRoute(String jobId) => '/detection/$jobId';
