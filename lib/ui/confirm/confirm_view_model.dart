import 'package:flutter/foundation.dart';

import '../../config/strings.dart';
import '../../data/models/detection_models.dart';
import '../../data/models/tool_models.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/catalog_repository.dart';
import '../../data/repositories/detection_draft_store.dart';
import '../../data/repositories/detection_repository.dart';
import '../../data/repositories/tool_repository.dart';
import '../../data/services/device_services.dart';
import '../../data/sync/pending_action.dart';
import '../../utils/result.dart';

/// Один розпізнаний інструмент разом з вибором користувача.
class ConfirmItem {
  ConfirmItem(this.detection);

  final Detection detection;

  TitledItem? type;
  TitledItem? brand;
  ToolModel? model;

  /// Інструменти, що підходять під поточний вибір.
  List<Tool> tools = const [];
  Tool? tool;
  bool loadingTools = false;

  /// Вибір, відновлений після PIN: замість самостійної підстановки беремо його.
  bool restored = false;
  String? restoredToolId;

  /// Під цим ключем у локальній базі лежить фото пошкодження.
  String damageKey = newUuid();

  Map<String, Object?> toJson() => {
    'damaged': damaged,
    'damageNote': damageNote,
    'damageKey': damageKey,
    'detection': detection.toJson(),
    'typeId': type?.id,
    'brandId': brand?.id,
    'modelId': model?.id,
    'toolId': tool?.id,
    'hasDeadline': hasDeadline,
    'deadline': deadline.toUtc().toIso8601String(),
  };

  /// Пошкодження — лише коли інструмент повертають.
  bool damaged = false;
  String damageNote = '';
  PickedPhoto? damagePhoto;

  /// Термін повернення — лише коли інструмент беруть.
  bool hasDeadline = false;
  DateTime deadline = DateTime.now().add(const Duration(days: 1));
}

class ConfirmViewModel extends ChangeNotifier {
  ConfirmViewModel({
    required this.result,
    required this._auth,
    required this._catalogRepository,
    required this._detection,
    required this._tools,
    required this._photos,
    this._drafts,
  });

  final DetectionResult result;
  final AuthRepository _auth;
  final CatalogRepository _catalogRepository;
  final DetectionRepository _detection;
  final ToolRepository _tools;
  final PhotoPickerService _photos;

  /// Зберігає вибір, щоб він пережив блокування PIN.
  final DetectionDraftStore? _drafts;

  /// Список інструментів зібрано: лише тоді його можна зберігати.
  bool _ready = false;

  bool get isTake => result.mode == CaptureMode.take;

  bool _loading = true;
  bool get loading => _loading;

  bool _saving = false;
  bool get saving => _saving;

  String? error;

  Catalog? _catalog;
  Catalog? get catalog => _catalog;

  List<ConfirmItem> items = [];

  // Для повернення: інструменти на руках та їхні активні призначення.
  List<Tool> _held = const [];
  Map<String, ToolAssignment> _active = const {};

  bool _disposed = false;

  Future<void> load() async {
    final userId = _auth.user?.id;
    if (userId == null) return;

    switch (await _catalogRepository.load()) {
      case Ok(:final value):
        _catalog = value;
      case Err(:final message):
        error = message;
    }

    if (!isTake && error == null) {
      final (held, assignments) = await (
        _tools.notReturned(userId),
        _tools.assignments(userId),
      ).wait;
      switch ((held, assignments)) {
        case (Ok(value: final held), Ok(value: final assignments)):
          _held = held;
          _active = {
            for (final a in assignments.where((a) => a.isActive)) a.toolId: a,
          };
        case (Err(:final message), _) || (_, Err(:final message)):
          error = message;
      }
    }

    _company = switch (await _tools.all()) {
      Ok(:final value) => value,
      Err() => const [],
    };
    final catalog = _catalog;
    if (catalog != null && error == null) {
      final saved = _drafts?.confirmItems(result);
      items = saved != null
          ? [for (final json in saved) _restore(json, catalog)]
          : result.manual
          ? [_scanned(catalog) ?? ConfirmItem(_manual)]
          : [for (final d in result.detections) _preselect(d, catalog)];
      await Future.wait(items.map(_refreshTools));
      _ready = true;
    }
    _loading = false;
    _notify();
  }

  static const _manual = Detection(
    toolType: '',
    confidence: 0,
    redFlagged: false,
  );

  /// Інструмент із QR-наліпки з усіма полями з довідника.
  ConfirmItem? _scanned(Catalog catalog) {
    for (final tool in _company) {
      if (tool.id != result.toolId) continue;
      final model = catalog.brandAndModel(tool);
      return ConfirmItem(
          Detection(
            toolType: catalog.typeTitle(tool),
            model: model.isEmpty ? null : model,
            confidence: 1,
            redFlagged: false,
          ),
        )
        ..type = _byId(catalog.toolTypes, tool.toolTypeId, (t) => t.id)
        ..brand = _byId(catalog.brands, tool.brandId, (b) => b.id)
        ..model = _byId(
          catalog.modelsFor(tool.toolTypeId, tool.brandId),
          tool.modelId,
          (m) => m.id,
        )
        ..restored = true
        ..restoredToolId = tool.id;
    }
    return null;
  }

  static T? _byId<T>(Iterable<T> list, Object? id, String Function(T) of) {
    for (final entry in list) {
      if (of(entry) == id) return entry;
    }
    return null;
  }

  /// Ще один інструмент при ручному виборі.
  void addItem() {
    items.add(ConfirmItem(_manual));
    error = null;
    _notify();
  }

  /// Підбирає тип, бренд і модель за назвами від Gemini (без урахування регістру).
  ConfirmItem _preselect(Detection detection, Catalog catalog) {
    T? byTitle<T>(Iterable<T> list, String? name, String Function(T) title) {
      final wanted = name?.trim().toLowerCase();
      if (wanted == null || wanted.isEmpty) return null;
      for (final entry in list) {
        if (title(entry).toLowerCase() == wanted) return entry;
      }
      return null;
    }

    final item = ConfirmItem(detection)
      ..type = byTitle(catalog.toolTypes, detection.toolType, (t) => t.title)
      ..brand = byTitle(catalog.brands, detection.brand, (b) => b.title);

    // Назва моделі в довіднику буває з брендом: «bosch gsb 18v-55».
    final wanted = detection.model?.trim().toLowerCase();
    if (wanted != null && wanted.isNotEmpty) {
      for (final model in catalog.modelsFor(item.type?.id, item.brand?.id)) {
        final title = model.title.toLowerCase();
        if (title == wanted || title.endsWith(' $wanted')) {
          item.model = model;
          break;
        }
      }
    }
    return item;
  }

  ConfirmItem _restore(Map<String, Object?> json, Catalog catalog) {
    final item =
        ConfirmItem(
            Detection.fromJson(json['detection']! as Map<String, Object?>),
          )
          ..type = _byId(catalog.toolTypes, json['typeId'], (t) => t.id)
          ..brand = _byId(catalog.brands, json['brandId'], (b) => b.id)
          ..hasDeadline = json['hasDeadline']! as bool
          ..deadline = DateTime.parse(json['deadline']! as String).toLocal()
          ..restored = true
          ..restoredToolId = json['toolId'] as String?
          ..damaged = json['damaged'] as bool? ?? false
          ..damageNote = json['damageNote'] as String? ?? '';
    if (json['damageKey'] case final String key) {
      item
        ..damageKey = key
        ..damagePhoto = _drafts?.damagePhoto(result.mode, key);
    }
    item.model = _byId(
      catalog.modelsFor(item.type?.id, item.brand?.id),
      json['modelId'],
      (m) => m.id,
    );
    return item;
  }

  Future<void> setType(ConfirmItem item, TitledItem? type) {
    item
      ..type = type
      ..model = null;
    return _refreshTools(item);
  }

  Future<void> setBrand(ConfirmItem item, TitledItem? brand) {
    item
      ..brand = brand
      ..model = null;
    return _refreshTools(item);
  }

  Future<void> setModel(ConfirmItem item, ToolModel? model) {
    item.model = model;
    return _refreshTools(item);
  }

  void setTool(ConfirmItem item, Tool? tool) {
    item.tool = tool;
    error = null;
    _notify();
  }

  void setDeadline(ConfirmItem item, {bool? enabled, DateTime? at}) {
    item
      ..hasDeadline = enabled ?? item.hasDeadline
      ..deadline = at ?? item.deadline;
    _notify();
  }

  void setDamage(ConfirmItem item, {bool? damaged, String? note}) {
    item
      ..damaged = damaged ?? item.damaged
      ..damageNote = note ?? item.damageNote;
    error = null;
    _notify();
  }

  /// Знімає фото пошкодження камерою.
  Future<void> pickDamagePhoto(
    ConfirmItem item, {
    Future<PickedPhoto?> Function()? camera,
  }) async {
    try {
      final photo = await (camera ?? _photos.fromCamera)();
      if (photo == null) return;
      item.damagePhoto = photo;
      // Одразу в базу: поки працювала камера, екран міг закритися за PIN-кодом.
      _drafts?.setDamagePhoto(result.mode, item.damageKey, photo);
      error = null;
    } on Exception {
      error = S.cameraFailed;
    }
    _notify();
  }

  void removeDamagePhoto(ConfirmItem item) {
    item.damagePhoto = null;
    _drafts?.setDamagePhoto(result.mode, item.damageKey, null);
    _notify();
  }

  /// Прибирає хибне розпізнавання зі списку.
  void remove(ConfirmItem item) {
    items.remove(item);
    _drafts?.setDamagePhoto(result.mode, item.damageKey, null);
    _notify();
  }

  /// Усі інструменти компанії — щоб знати, чи модель у неї одна.
  List<Tool> _company = const [];

  /// Що підставити самим: впізнану кличку або єдиний у компанії інструмент цієї
  /// моделі. Кілька без клички — поле порожнє, вибирає працівник.
  Tool? _suggest(ConfirmItem item) {
    final nickname = item.detection.nickname?.trim().toLowerCase();
    if (nickname != null && nickname.isNotEmpty) {
      for (final tool in item.tools) {
        if (tool.nickname?.toLowerCase() == nickname) return tool;
      }
    }
    final modelId = item.model?.id;
    if (modelId != null &&
        _company.where((t) => t.modelId == modelId).length == 1) {
      for (final tool in item.tools) {
        if (tool.modelId == modelId) return tool;
      }
    }
    // При поверненні єдиний із виданих обираємо одразу.
    return !isTake && item.tools.length == 1 ? item.tools.first : null;
  }

  Future<void> _refreshTools(ConfirmItem item) async {
    final typeId = item.type?.id;
    final previous = item.tool?.id;

    if (typeId == null) {
      item.tools = const [];
    } else if (isTake) {
      item.loadingTools = true;
      _notify();
      final found = await _detection.searchAvailable(
        toolTypeId: typeId,
        brandId: item.brand?.id,
        modelId: item.model?.id,
      );
      item
        ..loadingTools = false
        ..tools = switch (found) {
          Ok(:final value) => value,
          Err() => const [],
        };
    } else {
      item.tools = [
        for (final tool in _held)
          if (tool.toolTypeId == typeId &&
              (item.brand == null || tool.brandId == item.brand?.id) &&
              (item.model == null || tool.modelId == item.model?.id))
            tool,
      ];
    }

    // Зберігаємо попередній вибір, якщо він ще підходить.
    Tool? keep;
    for (final tool in item.tools) {
      if (tool.id == previous) keep = tool;
    }
    if (item.restored) {
      item.restored = false;
      for (final tool in item.tools) {
        if (tool.id == item.restoredToolId) keep = tool;
      }
      item.tool = keep;
    } else {
      item.tool = keep ?? _suggest(item);
    }
    _notify();
  }

  /// Зберігає вибір у чергу й пробує відправити. Повертає `true`, якщо все
  /// прийнято або чекає на мережу.
  Future<bool> confirm() async {
    // Другий дотик, поки перший ще відправляється, не повинен повторити дії.
    if (_saving) return false;
    final userId = _auth.user?.id;
    if (userId == null || items.isEmpty) return false;

    final chosen = [for (final item in items) item.tool?.id];
    if (chosen.contains(null)) return _fail(S.chooseToolForEach);
    if (chosen.toSet().length != chosen.length) return _fail(S.duplicateTool);
    if (!isTake && chosen.any((id) => !_active.containsKey(id))) {
      return _fail(S.noActiveAssignment);
    }

    if (!isTake && items.any((i) => i.damaged && i.damageNote.trim().isEmpty)) {
      return _fail(S.damageNoteRequired);
    }

    _saving = true;
    error = null;
    _notify();

    // Без сесії сервер вимагає фото в кожній дії.
    final photos = result.session == null
        ? result.photos
        : const <PickedPhoto>[];
    // Інструмент, який камера не знаходила, працівник вибрав сам.
    bool manual(ConfirmItem item) => item.detection.toolType.isEmpty;
    // Людина могла вибрати інший інструмент, ніж на наліпці.
    bool viaQr(ConfirmItem item) =>
        result.viaQr && item.tool?.id == result.toolId;
    double? confidence(ConfirmItem item) =>
        result.manual ? null : item.detection.confidence;
    // Чернетка стає «відправленою» в тій самій транзакції, що й запис усіх дій у чергу:
    // коли б не закрили застосунок, є або черга, або чернетка.
    void saved() => _drafts?.markConfirmSubmitted(result);
    final sent = [...items];
    final outcomes = isTake
        ? await _detection.take([
            for (final item in sent)
              TakeRequest(
                toolId: item.tool!.id,
                locationId: result.location.id,
                dueAt: item.hasDeadline ? item.deadline : null,
                photoSessionId: result.session?.id,
                latitude: result.latitude,
                longitude: result.longitude,
                confidence: confidence(item),
                redFlagged: item.detection.redFlagged,
                photos: photos,
                manual: manual(item),
                mocked: result.mocked,
                lowQuality: result.lowQuality,
                viaQr: viaQr(item),
              ),
          ], saved: saved)
        : await _detection.returnTools([
            for (final item in sent)
              ReturnRequest(
                toolId: item.tool!.id,
                locationId: result.location.id,
                damageNote: item.damaged ? item.damageNote.trim() : null,
                damagePhoto: item.damaged ? item.damagePhoto : null,
                photoSessionId: result.session?.id,
                latitude: result.latitude,
                longitude: result.longitude,
                confidence: confidence(item),
                redFlagged: item.detection.redFlagged,
                photos: photos,
                manual: manual(item),
                mocked: result.mocked,
                lowQuality: result.lowQuality,
                viaQr: viaQr(item),
              ),
          ], saved: saved);

    final accepted = <ConfirmItem>[];
    String? rejection;
    for (final (index, outcome) in outcomes.indexed) {
      if (outcome case Err(:final message)) {
        rejection = message;
      } else {
        accepted.add(sent[index]);
      }
    }

    _saving = false;
    // Прийняте прибираємо, щоб повторне підтвердження його не дублювало.
    if (rejection != null) {
      error = rejection;
      items.removeWhere(accepted.contains);
    } else {
      // Усе прийнято: вибір більше не зберігаємо, інакше після PIN його запропонували б знову.
      _ready = false;
    }
    _notify();
    return rejection == null;
  }

  bool _fail(String message) {
    error = message;
    _notify();
    return false;
  }

  void _notify() {
    // Зберігаємо й після закриття екрана: знімок з камери міг прийти вже після
    // блокування. Якщо екран закрили самі, зберігати вже нема куди.
    if (_ready && !_saving) {
      _drafts?.saveConfirmItems(result, [
        for (final item in items) item.toJson(),
      ]);
    }
    if (_disposed) return;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
