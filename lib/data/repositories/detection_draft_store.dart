import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../config/strings.dart';
import '../../utils/result.dart';
import '../local/local_database.dart';
import '../models/detection_draft.dart';
import '../models/detection_models.dart';

/// Одна чернетка розпізнавання на телефоні (остання зйомка). Зберігається локально,
/// тож результат не губиться після блокування PIN, виходу з екрана чи перезапуску.
class DetectionDraftStore {
  DetectionDraftStore({
    required this._prefs,
    this._database,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  static const _key = 'detection_draft';

  final SharedPreferences _prefs;
  final DateTime Function() _clock;

  /// Зашифрована локальна база для фото зйомки; без неї фото живуть лише на екрані.
  final LocalDatabase Function()? _database;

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

  static String _photosKey(CaptureMode mode) => 'capture:${mode.name}';

  /// Зберігає фото зйомки, щоб вони пережили блокування PIN. Вихід з облікового запису
  /// стирає їх разом з іншими даними на телефоні.
  void savePhotos(CaptureMode mode, List<PickedPhoto> photos) {
    final database = _database?.call();
    if (database == null) return;
    clearPhotos(mode);
    if (photos.isEmpty) return;
    final key = _photosKey(mode);
    database.transaction(() {
      for (final (index, photo) in photos.indexed) {
        database.putPhoto('$key:$index', photo.bytes);
      }
      database.setMeta(
        key,
        jsonEncode({
          'savedAt': _clock().toUtc().toIso8601String(),
          'photos': [
            for (final photo in photos)
              {'name': photo.name, 'lowQuality': photo.lowQuality},
          ],
        }),
      );
    });
  }

  /// Збережені фото зйомки; застарілі (як і чернетку) забуває.
  List<PickedPhoto> loadPhotos(CaptureMode mode) {
    final database = _database?.call();
    final key = _photosKey(mode);
    final raw = database?.meta(key);
    if (database == null || raw == null) return const [];
    final saved = jsonDecode(raw) as Map<String, Object?>;
    final age = _clock().difference(DateTime.parse(saved['savedAt']! as String));
    if (age > DetectionDraft.lifetime) {
      clearPhotos(mode);
      return const [];
    }
    return [
      for (final (index, item) in (saved['photos']! as List<Object?>).indexed)
        if (database.photo('$key:$index').$2 case final bytes?)
          PickedPhoto(
            name: (item! as Map<String, Object?>)['name']! as String,
            bytes: bytes,
            lowQuality: (item as Map<String, Object?>)['lowQuality']! as bool,
          ),
    ];
  }

  void clearPhotos(CaptureMode mode) {
    final database = _database?.call();
    final key = _photosKey(mode);
    final raw = database?.meta(key);
    if (database == null || raw == null) return;
    final count =
        ((jsonDecode(raw) as Map<String, Object?>)['photos']! as List<Object?>)
            .length;
    database.transaction(() {
      for (var index = 0; index < count; index++) {
        database.putPhoto('$key:$index', null);
      }
      database.setMeta(key, null);
    });
  }

  static const _cancelKey = 'detection_cancel_pending';

  /// Скасування, які не дійшли до сервера (не було мережі).
  List<String> get pendingCancels => _prefs.getStringList(_cancelKey) ?? const [];

  Future<void> queueCancel(String jobId) => _prefs.setStringList(
    _cancelKey,
    {...pendingCancels, jobId}.toList(),
  );

  /// Відправляє відкладені скасування; знову без мережі — лишає на наступний раз. Відповідь
  /// сервера з помилкою (завдання вже немає) теж прибирає запис: повторювати нема чого.
  Future<void> flushCancels(Future<Result<void>> Function(String jobId) cancel) async {
    for (final jobId in pendingCancels) {
      final result = await cancel(jobId);
      if (result case Err(:final message) when message == S.noConnection) continue;
      await _prefs.setStringList(
        _cancelKey,
        pendingCancels.where((id) => id != jobId).toList(),
      );
    }
  }

  /// Чи цей маршрут push веде на екран, який користувач уже бачить.
  bool isShowing(String route) {
    final active = activeJobId;
    return active != null && route == detectionRoute(active);
  }
}

/// Маршрут екрана підтвердження завдання розпізнавання (той самий, що в push).
String detectionRoute(String jobId) => '/detection/$jobId';
