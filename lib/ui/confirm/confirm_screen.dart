import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/strings.dart';
import '../damage/report_screen.dart';
import '../core/home_back_scope.dart';
import '../core/search_picker.dart';
import '../core/widgets.dart' show decodeWidth, FieldLabel;
import '../../data/models/damage_models.dart';
import '../../data/models/detection_models.dart';
import '../../data/models/tool_models.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/catalog_repository.dart';
import '../../data/repositories/detection_draft_store.dart';
import '../../data/services/device_services.dart';
import '../../routing/routes.dart';
import '../../utils/json.dart';
import 'confirm_view_model.dart';

/// Підтвердження розпізнаного: користувач уточнює тип, бренд, модель
/// і обирає конкретний інструмент. Один екран для «взяти» та «повернути».
class ConfirmScreen extends StatefulWidget {
  const ConfirmScreen({super.key, required this.result});

  final DetectionResult result;

  @override
  State<ConfirmScreen> createState() => _ConfirmScreenState();
}

class _ConfirmScreenState extends State<ConfirmScreen> {
  late final ConfirmViewModel _viewModel;
  late final DetectionDraftStore _drafts;
  late final AuthRepository _auth;

  @override
  void initState() {
    super.initState();
    // Читаємо тут: у dispose звертатися до context уже не можна.
    _drafts = context.read();
    _auth = context.read();
    // Одразу, ще до завантаження: блокування може статися будь-якої миті.
    _drafts.startConfirm(widget.result);
    _viewModel = ConfirmViewModel(
      result: widget.result,
      auth: context.read(),
      catalogRepository: context.read(),
      detection: context.read(),
      tools: context.read(),
      photos: context.read(),
      drafts: _drafts,
    );
    _viewModel.load().then((_) => _reopenReport());
  }

  /// Репорт, заповнення якого перервав PIN, повертаємо поверх підтвердження — лише
  /// якщо він про інструмент із цього списку.
  void _reopenReport() {
    if (!mounted) return;
    final saved = _drafts.savedReport;
    if (saved != null &&
        saved['stage'] == (_viewModel.isTake ? 'take' : 'return') &&
        _viewModel.items.any((i) => i.tool?.id == saved['toolId'])) {
      openDamageReport(context, DamageTarget.fromJson(saved));
    }
  }

  @override
  void dispose() {
    _viewModel.dispose();
    // Під час блокування PIN вибір лишаємо: після нього повернемося сюди ж.
    if (_auth.status != AuthStatus.locked) _drafts.clearConfirm(widget.result);
    super.dispose();
  }

  Future<void> _confirm() async {
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    // Пошкоджений інструмент: працівник бачить попередження й підтверджує, що знає.
    if (_viewModel.isTake) {
      for (final item in _viewModel.items) {
        if (item.tool case final tool?) {
          if (!await confirmDamaged(context, toolId: tool.id)) return;
          if (!mounted) return;
        }
      }
    }
    if (!await _viewModel.confirm()) return;
    messenger.showSnackBar(
      SnackBar(content: Text(_viewModel.isTake ? S.takeDone : S.returnDone)),
    );
    router.go(Routes.myTools);
  }

  Future<void> _pickDeadline(ConfirmItem item) async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: item.deadline,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(item.deadline),
    );
    if (time == null) return;
    _viewModel.setDeadline(
      item,
      at: DateTime(date.year, date.month, date.day, time.hour, time.minute),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return HomeBackScope(
      builder: (context, leading) => Scaffold(
        appBar: AppBar(leading: leading, title: FieldLabel(S.confirmTitle)),
        body: ListenableBuilder(
          listenable: _viewModel,
          builder: (context, _) {
            final vm = _viewModel;
            final catalog = vm.catalog;
            if (vm.loading) {
              return const Center(child: CircularProgressIndicator());
            }
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  S.atLocation(vm.result.location.name),
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                if (vm.result.manual) Text(S.manualHint),
                if (catalog != null)
                  for (final item in vm.items)
                    _ItemCard(
                      // Ключ потрібен, щоб після видалення картки поля
                      // не «переїхали» до сусідньої.
                      key: ObjectKey(item),
                      item: item,
                      catalog: catalog,
                      viewModel: vm,
                      onPickDeadline: () => _pickDeadline(item),
                    ),
                for (final item in vm.items)
                  if (item.tool case final tool?)
                    TextButton.icon(
                      onPressed: () => openDamageReport(
                        context,
                        DamageTarget(
                          title: S.toolName(tool.nickname, tool.serialNumber),
                          stage: vm.isTake ? 'take' : 'return',
                          toolId: tool.id,
                        ),
                      ),
                      icon: const Icon(Icons.report_problem_outlined),
                      label: Text(S.reportDamage),
                    ),
                if (vm.result.manual && catalog != null)
                  TextButton.icon(
                    onPressed: vm.saving ? null : vm.addItem,
                    icon: const Icon(Icons.add),
                    label: Text(S.addAnotherTool),
                  ),
                if (vm.error case final error?) ...[
                  const SizedBox(height: 8),
                  Text(error, style: TextStyle(color: theme.colorScheme.error)),
                ],
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: vm.saving || vm.items.isEmpty ? null : _confirm,
                  child: vm.saving
                      ? const SizedBox.square(
                          dimension: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(S.confirm),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ItemCard extends StatelessWidget {
  const _ItemCard({
    super.key,
    required this.item,
    required this.catalog,
    required this.viewModel,
    required this.onPickDeadline,
  });

  final ConfirmItem item;
  final Catalog catalog;
  final ConfirmViewModel viewModel;
  final VoidCallback onPickDeadline;

  /// Випадний список з необов'язковим пунктом «Будь-який».
  Widget _dropdown<T>({
    required String label,
    required T? value,
    required List<T> options,
    required String Function(T) title,
    required ValueChanged<T?> onChanged,
    bool optional = true,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: DropdownButtonFormField<T?>(
      // Список пересоздаємо при зміні набору варіантів, інакше поле
      // тримало б значення, якого в новому наборі вже немає.
      key: ValueKey((label, value, options.length)),
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(label: FieldLabel(label)),
      items: [
        if (optional) DropdownMenuItem(child: Text(S.any)),
        for (final option in options)
          DropdownMenuItem(value: option, child: Text(title(option))),
      ],
      onChanged: onChanged,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final detection = item.detection;
    final vm = viewModel;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    vm.result.manual
                        ? S.manualItem
                        : [
                            detection.toolType,
                            ?detection.brand,
                            ?detection.model,
                          ].join(' · '),
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                IconButton(
                  tooltip: S.removeItem,
                  onPressed: () => vm.remove(item),
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
            if (!vm.result.manual)
              Text(
                S.confidence((detection.confidence * 100).round()),
                style: theme.textTheme.bodySmall,
              ),
            if (detection.redFlagged)
              Text(
                S.redFlagged,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            const SizedBox(height: 12),
            _dropdown<TitledItem>(
              label: S.toolType,
              value: item.type,
              options: catalog.toolTypes,
              title: (t) => S.dictName(t.id, t.title),
              onChanged: (value) => vm.setType(item, value),
              optional: false,
            ),
            _dropdown<TitledItem>(
              label: S.brand,
              value: item.brand,
              options: catalog.brands,
              title: (b) => b.title,
              onChanged: (value) => vm.setBrand(item, value),
            ),
            _dropdown<ToolModel>(
              label: S.model,
              value: item.model,
              options: catalog.modelsFor(item.type?.id, item.brand?.id),
              title: (m) => m.title,
              onChanged: (value) => vm.setModel(item, value),
            ),
            if (item.loadingTools)
              const LinearProgressIndicator()
            else if (item.tools.isEmpty)
              Text(
                S.noMatchingTools,
                style: TextStyle(color: theme.colorScheme.error),
              )
            else
              // Пошук за серійним номером: однакових інструментів може бути сотні (В3).
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SearchPickerField<Tool>(
                  key: ValueKey((S.tool, item.tools.length)),
                  label: S.tool,
                  hint: S.chooseTool,
                  value: item.tool,
                  options: item.tools,
                  // Без клички — серійний номер і ціна; з кличкою номер поряд.
                  title: (t) => t.nickname == null
                      ? '${S.serial(t.serialNumber)} · ${formatPrice(t.price)}'
                      : S.toolName(t.nickname, t.serialNumber),
                  subtitle: (t) =>
                      t.nickname == null ? null : formatPrice(t.price),
                  onChanged: (value) => vm.setTool(item, value),
                ),
              ),
            if (!vm.isTake) ...[
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(S.damaged),
                value: item.damaged,
                onChanged: (value) => vm.setDamage(item, damaged: value),
              ),
              if (item.damaged)
                TextFormField(
                  initialValue: item.damageNote,
                  maxLines: 2,
                  decoration: InputDecoration(
                    label: FieldLabel(S.damageNote),
                    helperText: S.damageHint,
                    helperMaxLines: 2,
                  ),
                  onChanged: (text) => vm.setDamage(item, note: text),
                ),
              if (item.damaged) ...[
                const SizedBox(height: 8),
                if (item.damagePhoto case final photo?)
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.memory(
                          photo.bytes,
                          width: 72,
                          height: 72,
                          fit: BoxFit.cover,
                          cacheWidth: decodeWidth(context, 72),
                        ),
                      ),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: () => vm.pickDamagePhoto(
                          item,
                          camera: () => context
                              .read<PhotoPickerService>()
                              .withOutline(context, genericToolOutline, S.tool),
                        ),
                        child: Text(S.damagePhotoRetake),
                      ),
                      IconButton(
                        tooltip: S.damagePhotoRemove,
                        onPressed: () => vm.removeDamagePhoto(item),
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ],
                  )
                else
                  OutlinedButton.icon(
                    onPressed: () => vm.pickDamagePhoto(
                      item,
                      camera: () => context
                          .read<PhotoPickerService>()
                          .withOutline(context, genericToolOutline, S.tool),
                    ),
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: Text(S.damagePhotoAdd),
                  ),
              ],
            ],
            if (vm.isTake) ...[
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(S.setDeadline),
                value: item.hasDeadline,
                onChanged: (value) => vm.setDeadline(item, enabled: value),
              ),
              if (item.hasDeadline)
                OutlinedButton.icon(
                  onPressed: onPickDeadline,
                  icon: const Icon(Icons.event),
                  label: Text(formatDateTime(item.deadline)),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
