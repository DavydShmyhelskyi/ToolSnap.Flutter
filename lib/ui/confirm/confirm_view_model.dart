import 'package:flutter/foundation.dart';

import '../../config/strings.dart';
import '../../data/models/detection_models.dart';
import '../../data/models/tool_models.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/catalog_repository.dart';
import '../../data/repositories/detection_repository.dart';
import '../../data/repositories/tool_repository.dart';
import '../../data/services/device_services.dart';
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
  });

  final DetectionResult result;
  final AuthRepository _auth;
  final CatalogRepository _catalogRepository;
  final DetectionRepository _detection;
  final ToolRepository _tools;
  final PhotoPickerService _photos;

  bool get isTake => result.mode == CaptureMode.take;

  bool _loading = true;
  bool get loading => _loading;

  bool _saving = false;
  bool get saving => _saving;

  String? error;

  /// Зауваження після успішного збереження (наприклад, фото не надіслалось).
  String? notice;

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

    final catalog = _catalog;
    if (catalog != null && error == null) {
      items = [for (final d in result.detections) _preselect(d, catalog)];
      await Future.wait(items.map(_refreshTools));
    }
    _loading = false;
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
  Future<void> pickDamagePhoto(ConfirmItem item) async {
    try {
      final photo = await _photos.fromCamera();
      if (photo == null) return;
      item.damagePhoto = photo;
      error = null;
    } on Exception {
      error = S.cameraFailed;
    }
    _notify();
  }

  void removeDamagePhoto(ConfirmItem item) {
    item.damagePhoto = null;
    _notify();
  }

  /// Прибирає хибне розпізнавання зі списку.
  void remove(ConfirmItem item) {
    items.remove(item);
    _notify();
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

    // Зберігаємо попередній вибір, якщо він ще підходить; при поверненні
    // єдиний варіант обираємо одразу.
    Tool? keep;
    for (final tool in item.tools) {
      if (tool.id == previous) keep = tool;
    }
    item.tool =
        keep ?? (!isTake && item.tools.length == 1 ? item.tools.first : null);
    _notify();
  }

  /// Зберігає вибір. Повертає `true`, якщо все записано на сервері.
  Future<bool> confirm() async {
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

    final saved = await _detection.saveDetectedTools([
      for (final item in items)
        DetectedToolRequest(
          photoSessionId: result.session.id,
          toolTypeId: item.type!.id,
          brandId: item.brand?.id,
          modelId: item.model?.id,
          serialNumber: item.tool?.serialNumber,
          confidence: item.detection.confidence,
          redFlagged: item.detection.redFlagged,
        ),
    ]);

    final Result<void> outcome;
    switch (saved) {
      case Err(:final message):
        outcome = Err(message);
      case Ok(value: final detectedIds) when isTake:
        outcome = await _detection.take([
          for (final (index, item) in items.indexed)
            TakeRequest(
              takenDetectedToolId: detectedIds[index],
              toolId: item.tool!.id,
              userId: userId,
              locationId: result.location.id,
              dueAt: item.hasDeadline ? item.deadline : null,
            ),
        ]);
      case Ok(value: final detectedIds):
        outcome = await _returnAll(detectedIds);
    }

    _saving = false;
    if (outcome case Err(:final message)) error = message;
    _notify();
    return outcome is Ok;
  }

  /// Повертає все одним пакетом, потім досилає фото пошкоджень.
  /// Невдале фото повернення не скасовує — лише лишає зауваження.
  Future<Result<void>> _returnAll(List<String> detectedIds) async {
    final returned = await _detection.returnTools([
      for (final (index, item) in items.indexed)
        ReturnRequest(
          toolAssignmentId: _active[item.tool!.id]!.id,
          locationId: result.location.id,
          returnedDetectedToolId: detectedIds[index],
          damageNote: item.damaged ? item.damageNote.trim() : null,
        ),
    ]);
    if (returned is Err) return returned;

    for (final item in items) {
      final photo = item.damagePhoto;
      if (!item.damaged || photo == null) continue;
      final sent = await _detection.uploadDamagePhoto(
        _active[item.tool!.id]!.id,
        photo,
      );
      if (sent case Err(:final message)) notice = message;
    }
    return const Ok(null);
  }

  bool _fail(String message) {
    error = message;
    _notify();
    return false;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
