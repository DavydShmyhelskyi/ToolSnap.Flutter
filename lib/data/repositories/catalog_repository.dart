import '../../config/strings.dart';
import '../../utils/json.dart';
import '../../utils/result.dart';
import '../models/tool_models.dart';
import '../services/api_client.dart';
import 'guard.dart';

/// Довідники для підписів: типи, бренди, моделі.
class Catalog {
  Catalog({required this.toolTypes, required this.brands, required this.models})
    : _toolTypes = {for (final t in toolTypes) t.id: t.title},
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

/// Довідники змінюються рідко, тому вантажимо їх один раз на сесію.
class CatalogRepository {
  CatalogRepository({required this._api});

  final ApiClient _api;
  Catalog? _cache;

  Future<Result<Catalog>> load() async {
    if (_cache case final cached?) return Ok(cached);
    return guard(() async {
      final (types, brands, models) = await (
        _api.get('tool-types'),
        _api.get('brands'),
        _api.get('models'),
      ).wait;
      return _cache = Catalog(
        toolTypes: parseList(types, TitledItem.fromJson),
        brands: parseList(brands, TitledItem.fromJson),
        models: parseList(models, ToolModel.fromJson),
      );
    });
  }

  /// Після виходу інший користувач може належати іншій компанії.
  void clear() => _cache = null;
}
