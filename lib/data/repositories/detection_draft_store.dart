import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../config/strings.dart';
import '../../routing/routes.dart';
import '../../utils/result.dart';
import '../local/local_database.dart';
import '../models/detection_draft.dart';
import '../models/detection_models.dart';

/// Інструмент, відомий з наліпки: номер і назва для екрана зйомки.
typedef ScannedTool = ({String toolId, String title, bool viaQr});

/// Одна чернетка розпізнавання на телефоні (остання зйомка). Зберігається локально,
/// тож результат не губиться після блокування PIN, виходу з екрана чи перезапуску.
class DetectionDraftStore {
  DetectionDraftStore({
    required this._prefs,
    required LocalDatabase Function() database,
    DateTime Function()? clock,
  }) : _database = database,
       _clock = clock ?? DateTime.now {
    // Попередні версії тримали чернетку з координатами незашифрованою в налаштуваннях.
    if (_prefs.getString(_key) case final old?) {
      database().setMeta(_key, old);
      _prefs.remove(_key);
    }
  }

  static const _key = 'detection_draft';

  final SharedPreferences _prefs;
  final DateTime Function() _clock;

  /// Зашифрована локальна база: вихід з облікового запису стирає чернетки разом з нею.
  final LocalDatabase Function() _database;

  /// Завдання, чий результат зараз на екрані або очікується на ньому: push «результат
  /// готовий» для нього не показуємо.
  String? activeJobId;

  /// Чернетка, якщо є й не застаріла; застарілу прибирає.
  DetectionDraft? load() {
    final raw = _database().meta(_key);
    if (raw == null) return null;
    try {
      final draft = DetectionDraft.fromJson(
        jsonDecode(raw) as Map<String, Object?>,
      );
      if (!draft.isExpired(_clock())) return draft;
    } on Object {
      // Пошкоджений запис (інша версія застосунку) — просто забуваємо.
    }
    _database().setMeta(_key, null);
    return null;
  }

  Future<void> save(DetectionDraft draft) async =>
      _database().setMeta(_key, jsonEncode(draft.toJson()));

  Future<void> clear() async => _database().setMeta(_key, null);

  static String _photosKey(CaptureMode mode) => 'capture:${mode.name}';

  /// Зберігає фото зйомки, щоб вони пережили блокування PIN. Вихід з облікового запису
  /// стирає їх разом з іншими даними на телефоні.
  void savePhotos(CaptureMode mode, List<PickedPhoto> photos) =>
      _savePhotos(_photosKey(mode), photos);

  /// Збережені фото зйомки; застарілі (як і чернетку) забуває.
  List<PickedPhoto> loadPhotos(CaptureMode mode) =>
      _loadPhotos(_photosKey(mode));

  void clearPhotos(CaptureMode mode) => _clearPhotos(_photosKey(mode));

  static String _scannedKey(CaptureMode mode) => 'scanned:${mode.name}';

  /// Інструмент з QR-наліпки чи з картки, з яким відкрито зйомку: переживає блокування PIN, як і фото.
  void saveScanned(CaptureMode mode, ScannedTool? tool) => _database().setMeta(
    _scannedKey(mode),
    tool == null
        ? null
        : jsonEncode({
            'toolId': tool.toolId,
            'title': tool.title,
            'viaQr': tool.viaQr,
            'savedAt': _clock().toUtc().toIso8601String(),
          }),
  );

  ScannedTool? scanned(CaptureMode mode) {
    final raw = _database().meta(_scannedKey(mode));
    if (raw == null) return null;
    final saved = jsonDecode(raw) as Map<String, Object?>;
    final age = _clock().difference(
      DateTime.parse(saved['savedAt']! as String),
    );
    if (age > DetectionDraft.lifetime) {
      saveScanned(mode, null);
      return null;
    }
    return (
      toolId: saved['toolId']! as String,
      title: saved['title']! as String,
      viaQr: saved['viaQr'] as bool? ?? true,
    );
  }

  void _savePhotos(String key, List<PickedPhoto> photos) {
    final database = _database();
    // Разом зі стиранням попередніх: закритий посередині застосунок не лишиться без жодного.
    database.transaction(() {
      _clearPhotos(key);
      if (photos.isEmpty) return;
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

  List<PickedPhoto> _loadPhotos(String key) {
    final database = _database();
    final raw = database.meta(key);
    if (raw == null) return const [];
    final saved = jsonDecode(raw) as Map<String, Object?>;
    final age = _clock().difference(
      DateTime.parse(saved['savedAt']! as String),
    );
    if (age > DetectionDraft.lifetime) {
      _clearPhotos(key);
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

  void _clearPhotos(String key) {
    final database = _database();
    final raw = database.meta(key);
    if (raw == null) return;
    final count =
        ((jsonDecode(raw) as Map<String, Object?>)['photos']! as List<Object?>)
            .length;
    database.transaction(() {
      for (var index = 0; index < count; index++) {
        database.deletePhoto('$key:$index');
      }
      database.setMeta(key, null);
    });
  }

  // ------------------------------------------------- екран підтвердження

  static String _confirmKey(CaptureMode mode) => 'confirm:${mode.name}';

  static String _confirmPhotosKey(CaptureMode mode) =>
      'confirm:${mode.name}:photos';

  static String _confirmId(DetectionResult result) =>
      result.jobId ?? result.session?.id ?? 'manual';

  Map<String, Object?>? _confirm(CaptureMode mode) {
    final database = _database();
    final raw = database.meta(_confirmKey(mode));
    if (raw == null) return null;
    final saved = jsonDecode(raw) as Map<String, Object?>;
    final age = _clock().difference(
      DateTime.parse(saved['savedAt']! as String),
    );
    if (age > DetectionDraft.lifetime) {
      _dropConfirm(mode);
      return null;
    }
    return saved;
  }

  void _writeConfirm(CaptureMode mode, Map<String, Object?> saved) =>
      _database().setMeta(_confirmKey(mode), jsonEncode(saved));

  void _dropConfirm(CaptureMode mode) {
    _clearPhotos(_confirmPhotosKey(mode));
    final raw = _database().meta(_confirmKey(mode));
    if (raw != null) {
      final items = (jsonDecode(raw) as Map<String, Object?>)['items'];
      for (final item in (items as List<Object?>?) ?? const []) {
        if ((item! as Map<String, Object?>)['damageKey']
            case final String key) {
          setDamagePhoto(mode, key, null);
        }
      }
    }
    _database().setMeta(_confirmKey(mode), null);
  }

  static String _damageKey(CaptureMode mode, String key) =>
      'confirm:${mode.name}:damage:$key';

  /// Фото пошкодження на екрані підтвердження; `null` — прибрати.
  void setDamagePhoto(CaptureMode mode, String key, PickedPhoto? photo) =>
      photo == null
      ? _clearPhotos(_damageKey(mode, key))
      : _savePhotos(_damageKey(mode, key), [photo]);

  PickedPhoto? damagePhoto(CaptureMode mode, String key) =>
      _loadPhotos(_damageKey(mode, key)).firstOrNull;

  // ------------------------------------------- репорт про пошкодження

  static const _reportKey = 'damage_report';
  static const _reportPhotosKey = 'damage_report:photos';

  /// Заповнювана форма репорту (без фото); `null` — її немає чи вона застаріла.
  Map<String, Object?>? get savedReport {
    final raw = _database().meta(_reportKey);
    if (raw == null) return null;
    final saved = jsonDecode(raw) as Map<String, Object?>;
    final age = _clock().difference(
      DateTime.parse(saved['savedAt']! as String),
    );
    if (age <= DetectionDraft.lifetime) return saved;
    clearReport();
    return null;
  }

  void saveReport(Map<String, Object?> form) => _database().setMeta(
    _reportKey,
    jsonEncode({...form, 'savedAt': _clock().toUtc().toIso8601String()}),
  );

  void saveReportPhotos(List<PickedPhoto> photos) =>
      _savePhotos(_reportPhotosKey, photos);

  List<PickedPhoto> get reportPhotos => _loadPhotos(_reportPhotosKey);

  /// Репорт надіслано або форму закрили самі.
  void clearReport() {
    _clearPhotos(_reportPhotosKey);
    _database().setMeta(_reportKey, null);
  }

  /// Відкрито екран підтвердження: запам'ятовуємо, з чим, разом із фото. Для того
  /// самого результату вже збережений вибір лишається.
  void startConfirm(DetectionResult result) {
    if (_confirm(result.mode)?['id'] == _confirmId(result)) return;
    _dropConfirm(result.mode);
    _savePhotos(_confirmPhotosKey(result.mode), result.photos);
    final location = result.location;
    _writeConfirm(result.mode, {
      'savedAt': _clock().toUtc().toIso8601String(),
      'id': _confirmId(result),
      'submitted': false,
      'items': null,
      'result': {
        'jobId': result.jobId,
        'session': result.session?.toJson(),
        'location': location.toJson(),
        'latitude': result.latitude,
        'longitude': result.longitude,
        'mocked': result.mocked,
        'lowQuality': result.lowQuality,
        'toolId': result.toolId,
        'viaQr': result.viaQr,
        'detections': [for (final d in result.detections) d.toJson()],
      },
    });
  }

  /// Вибір на екрані підтвердження (інструменти, терміни).
  void saveConfirmItems(
    DetectionResult result,
    List<Map<String, Object?>> items,
  ) {
    final saved = _confirm(result.mode);
    if (saved == null || saved['id'] != _confirmId(result)) return;
    _writeConfirm(result.mode, {...saved, 'submitted': false, 'items': items});
  }

  /// Дію відправлено: вдруге пропонувати її після PIN не можна.
  void markConfirmSubmitted(DetectionResult result) {
    final saved = _confirm(result.mode);
    if (saved != null && saved['id'] == _confirmId(result)) {
      _writeConfirm(result.mode, {...saved, 'submitted': true});
    }
    // І те, з чого підтвердження зібралося б наново: розпізнане й фото зйомки.
    if (result.jobId != null && load()?.jobId == result.jobId) {
      _database().setMeta(_key, null);
    }
    clearPhotos(result.mode);
    saveScanned(result.mode, null);
  }

  /// Збережений вибір для цього результату; `null` — його немає.
  List<Map<String, Object?>>? confirmItems(DetectionResult result) {
    final saved = _confirm(result.mode);
    if (saved == null ||
        saved['id'] != _confirmId(result) ||
        saved['submitted'] == true) {
      return null;
    }
    return (saved['items'] as List<Object?>?)?.cast<Map<String, Object?>>();
  }

  /// Чи є незавершене підтвердження, до якого треба повернутися після PIN.
  bool get hasPendingConfirm =>
      CaptureMode.values.any((mode) => _confirm(mode)?['submitted'] == false);

  /// Екран зйомки, підтвердження чи репорту, перерваний закриттям застосунку: туди
  /// повертаємось після PIN. `null` — нічого незавершеного.
  String? get unfinishedRoute {
    if (hasPendingConfirm) return Routes.confirm;
    for (final mode in CaptureMode.values) {
      if (loadPhotos(mode).isNotEmpty) {
        return mode == CaptureMode.take ? Routes.take : Routes.returnTool;
      }
    }
    // Репорт поверх зйомки чи підтвердження вони відкриють самі.
    return savedReport == null ? null : Routes.damageReport;
  }

  /// Непідтверджений вибір саме цього режиму.
  DetectionResult? unfinishedConfirm(CaptureMode mode) {
    final saved = _confirm(mode);
    return saved == null || saved['submitted'] != false
        ? null
        : _confirmResult(mode, saved);
  }

  /// Результат останнього відкритого екрана підтвердження.
  DetectionResult? get savedConfirm {
    CaptureMode? latest;
    Map<String, Object?>? saved;
    for (final mode in CaptureMode.values) {
      final found = _confirm(mode);
      if (found == null) continue;
      if (saved == null ||
          (found['savedAt']! as String).compareTo(saved['savedAt']! as String) >
              0) {
        latest = mode;
        saved = found;
      }
    }
    return latest == null || saved == null
        ? null
        : _confirmResult(latest, saved);
  }

  DetectionResult _confirmResult(
    CaptureMode latest,
    Map<String, Object?> saved,
  ) {
    final result = saved['result']! as Map<String, Object?>;
    return DetectionResult(
      mode: latest,
      jobId: result['jobId'] as String?,
      session: switch (result['session']) {
        final Map<String, Object?> session => PhotoSession.fromJson(session),
        _ => null,
      },
      location: Location.fromJson(result['location']! as Map<String, Object?>),
      latitude: (result['latitude'] as num?)?.toDouble(),
      longitude: (result['longitude'] as num?)?.toDouble(),
      mocked: result['mocked']! as bool,
      lowQuality: result['lowQuality']! as bool,
      toolId: result['toolId'] as String?,
      viaQr: result['viaQr'] as bool? ?? false,
      detections: [
        for (final d in result['detections']! as List<Object?>)
          Detection.fromJson(d! as Map<String, Object?>),
      ],
      photos: _loadPhotos(_confirmPhotosKey(latest)),
    );
  }

  /// Екран підтвердження закрили самі: вибір більше не потрібен.
  void clearConfirm(DetectionResult result) {
    if (_confirm(result.mode)?['id'] == _confirmId(result)) {
      _dropConfirm(result.mode);
    }
  }

  /// Нова зйомка: попередні підтвердження вже неактуальні.
  void clearConfirms() {
    clearReport();
    for (final mode in CaptureMode.values) {
      _dropConfirm(mode);
    }
  }

  static const _cancelKey = 'detection_cancel_pending';

  /// Скасування, які не дійшли до сервера (не було мережі).
  List<String> get pendingCancels =>
      _prefs.getStringList(_cancelKey) ?? const [];

  Future<void> queueCancel(String jobId) =>
      _prefs.setStringList(_cancelKey, {...pendingCancels, jobId}.toList());

  /// Відправляє відкладені скасування; знову без мережі — лишає на наступний раз. Відповідь
  /// сервера з помилкою (завдання вже немає) теж прибирає запис: повторювати нема чого.
  Future<void> flushCancels(
    Future<Result<void>> Function(String jobId) cancel,
  ) async {
    for (final jobId in pendingCancels) {
      final result = await cancel(jobId);
      if (result case Err(:final message) when message == S.noConnection) {
        continue;
      }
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
