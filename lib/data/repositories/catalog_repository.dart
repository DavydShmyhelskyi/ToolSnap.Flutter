import '../../config/strings.dart';
import '../../utils/json.dart';
import '../../utils/result.dart';
import '../models/tool_models.dart';
import '../sync/local_store.dart';
import '../sync/sections.dart';

/// Довідники для підписів: типи, бренди, моделі.
class Catalog {
  Catalog({required this.toolTypes, required this.brands, required this.models})
    : _toolTypes = {for (final t in toolTypes) t.id: S.dictName(t.id, t.title)},
      _brands = {for (final b in brands) b.id: b.title},
      _models = {for (final m in models) m.id: m};

  /// Повні списки — для вибору на екрані підтвердження.
  final List<TitledItem> toolTypes;
  final List<TitledItem> brands;
  final List<ToolModel> models;

  /// Конкретні моделі обраного типу (і бренду, якщо він заданий).
  List<ToolModel> modelsFor(String? toolTypeId, String? brandId) => [
    for (final model in models)
      if (!model.isGeneric &&
          model.toolTypeId == toolTypeId &&
          (brandId == null || model.brandId == brandId))
        model,
  ];

  final Map<String, String> _toolTypes;
  final Map<String, String> _brands;
  final Map<String, ToolModel> _models;

  /// Назва типу з великої літери: «Перфоратор».
  String typeTitle(Tool tool) {
    final title = _toolTypes[tool.toolTypeId];
    if (title == null || title.isEmpty) return S.unknownTool;
    return _capitalize(title);
  }

  // Сервер зберігає назви довідників малими літерами.
  static String _capitalize(String text) =>
      text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

  /// «Бренд Модель»; службові (generic) записи пропускаємо.
  String brandAndModel(Tool tool) {
    final model = _models[tool.modelId];
    if (model == null || model.isGeneric) return '';
    final brand = _brands[tool.brandId];
    // Назва моделі часто вже починається з бренду: «bosch gsb 18v-55».
    final hasBrand =
        brand == null ||
        model.title.toLowerCase().startsWith(brand.toLowerCase());
    return _capitalize(hasBrand ? model.title : '$brand ${model.title}');
  }
}

/// Довідники з локальної бази.
class CatalogRepository {
  CatalogRepository({required this._store});

  final LocalStore _store;

  Future<Result<Catalog>> load() => _store.read(
    () => Catalog(
      toolTypes: parseList(
        _store.section(Sections.toolTypes),
        TitledItem.fromJson,
      ),
      brands: parseList(_store.section(Sections.brands), TitledItem.fromJson),
      models: parseList(_store.section(Sections.models), ToolModel.fromJson),
    ),
  );
}
