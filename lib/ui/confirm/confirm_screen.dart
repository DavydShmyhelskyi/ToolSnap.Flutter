import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/strings.dart';
import '../damage/report_screen.dart';
import '../core/home_back_scope.dart';
import '../core/search_picker.dart';
import '../core/widgets.dart' show decodeWidth, FieldLabel, ScreenTitle;
import '../../data/models/damage_models.dart';
import '../../data/models/detection_models.dart';
import '../../data/models/tool_models.dart';
import '../../data/repositories/catalog_repository.dart';
import '../../data/repositories/detection_draft_store.dart';
import '../../data/services/device_services.dart';
import '../../routing/routes.dart';
import '../../utils/json.dart';
import '../../utils/names.dart';
import 'confirm_view_model.dart';

/// Підтвердження розпізнаного: користувач уточнює тип, бренд, модель
/// і обирає конкретний інструмент. Один екран для «взяти» та «повернути».
class ConfirmScreen extends StatefulWidget {
  const ConfirmScreen({super.key, required this.result, this.onLeave});

  /// Екран закрито за бажанням людини або все підтверджено.
  final VoidCallback? onLeave;

  final DetectionResult result;

  @override
  State<ConfirmScreen> createState() => _ConfirmScreenState();
}

class _ConfirmScreenState extends State<ConfirmScreen> {
  late final ConfirmViewModel _viewModel;
  late final DetectionDraftStore _drafts;
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    // Читаємо тут: у dispose звертатися до context уже не можна.
    _drafts = context.read();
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
    // Стираємо, лише коли людина вийшла сама. Блокування PIN, натиснуте сповіщення чи
    // кінець сесії вибір і фото лишають.
    if (_leaving) {
      _drafts.clearConfirm(widget.result);
      widget.onLeave?.call();
    }
    super.dispose();
  }

  bool _confirming = false;

  /// Попередження про пошкодження чекає на мережу: другий дотик не повинен узяти двічі.
  Future<void> _confirm() async {
    if (_confirming) return;
    setState(() => _confirming = true);
    await _submit();
    if (mounted) setState(() => _confirming = false);
  }

  Future<void> _submit() async {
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
    _leaving = true;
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
      onLeave: () => _leaving = true,
      builder: (context, leading) => Scaffold(
        appBar: AppBar(leading: leading, title: ScreenTitle(S.confirmTitle)),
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
                if (vm.result.manual && vm.result.toolId == null)
                  Text(S.manualHint),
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
                  onPressed: _confirming || vm.saving || vm.items.isEmpty
                      ? null
                      : _confirm,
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

class _ItemCard extends StatefulWidget {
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

  @override
  State<_ItemCard> createState() => _ItemCardState();
}

class _ItemCardState extends State<_ItemCard> {
  /// Розпізнане збіглося з довідником: тип, бренд і модель показуємо одним рядком, а
  /// поля — лише якщо це інший інструмент.
  late bool _details =
      !_scanned &&
      (widget.viewModel.result.manual || widget.item.model == null);

  /// Інструмент із QR-наліпки: він точний, тож без відсотка впевненості.
  bool get _scanned =>
      widget.viewModel.result.toolId != null &&
      widget.item.detection.toolType.isNotEmpty;

  ConfirmItem get item => widget.item;
  Catalog get catalog => widget.catalog;
  ConfirmViewModel get viewModel => widget.viewModel;
  VoidCallback get onPickDeadline => widget.onPickDeadline;

  /// Вибір із пошуком; необов'язкове поле має пункт «Будь-який».
  Widget _picker<T>({
    required String label,
    required T? value,
    required List<T> options,
    required String Function(T) title,
    required ValueChanged<T?> onChanged,
    bool optional = true,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: SearchPickerField<T>(
      label: label,
      value: value,
      options: options,
      title: title,
      anyLabel: optional ? S.any : null,
      onChanged: onChanged,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final detection = item.detection;
    final vm = viewModel;
    final remove = IconButton(
      tooltip: S.removeItem,
      onPressed: () => vm.remove(item),
      icon: const Icon(Icons.delete_outline),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (vm.result.manual && !_scanned)
              Row(
                children: [
                  Expanded(
                    child: Text(
                      S.manualItem,
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                  remove,
                ],
              )
            else
              _Match(
                detection: detection,
                matched: _details ? null : item.model,
                scanned: _scanned,
                viaQr: viewModel.result.viaQr,
                photo: vm.result.photos.firstOrNull,
                trailing: remove,
              ),
            if (detection.redFlagged)
              Text(
                S.redFlagged,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            const SizedBox(height: 16),
            if (_details) ...[
              _picker<TitledItem>(
                label: S.toolType,
                value: item.type,
                options: catalog.toolTypes,
                title: (t) => prettyTitle(S.dictName(t.id, t.title)),
                onChanged: (value) => vm.setType(item, value),
                optional: false,
              ),
              _picker<TitledItem>(
                label: S.brand,
                value: item.brand,
                options: catalog.brands,
                title: (b) => b.title,
                onChanged: (value) => vm.setBrand(item, value),
              ),
              _picker<ToolModel>(
                label: S.model,
                value: item.model,
                options: catalog.modelsFor(item.type?.id, item.brand?.id),
                title: (m) => m.title,
                onChanged: (value) => vm.setModel(item, value),
              ),
            ],
            if (item.loadingTools)
              const LinearProgressIndicator()
            else if (item.tools.isEmpty)
              // Поки тип не обрано, шукати ще нічого: помилку не показуємо.
              if (item.type != null)
                Text(
                  S.noMatchingTools,
                  style: TextStyle(color: theme.colorScheme.error),
                )
              else
                const SizedBox.shrink()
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
            if (!_details)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () => setState(() => _details = true),
                  icon: const Icon(Icons.edit_outlined),
                  label: Text(S.confirmOther),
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
                    helperMaxLines: 5,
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

/// Що впізнав ШІ: знімок, «Bosch GBH 180» і кільце впевненості.
class _Match extends StatelessWidget {
  const _Match({
    required this.detection,
    required this.matched,
    required this.photo,
    required this.scanned,
    required this.viaQr,
    required this.trailing,
  });

  final Detection detection;
  final ToolModel? matched;
  final PickedPhoto? photo;
  final bool scanned;
  final bool viaQr;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final percent = (detection.confidence * 100).round();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (photo case final photo?) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.memory(
              photo.bytes,
              width: 76,
              height: 76,
              fit: BoxFit.cover,
              cacheWidth: decodeWidth(context, 76),
            ),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                [
                  prettyTitle(detection.toolType),
                  // Назва з довідника охайніша за сиру відповідь («BOSCH»).
                  if (matched case final matched?)
                    prettyModel(matched.title)
                  else ...[
                    // Назва моделі зазвичай уже починається з бренду.
                    if (detection.brand case final brand?
                        when !(detection.model ?? '').toLowerCase().startsWith(
                          brand.toLowerCase(),
                        ))
                      prettyModel(brand),
                    if (detection.model case final model?) prettyModel(model),
                  ],
                ].join(' · '),
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              if (scanned)
                Row(
                  children: [
                    Icon(
                      viaQr ? Icons.qr_code_2 : Icons.handyman_outlined,
                      size: 20,
                      color: colors.primary,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        viaQr ? S.qrFound : S.chosenFromCard,
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                )
              else
                Row(
                  children: [
                    SizedBox.square(
                      dimension: 22,
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: detection.confidence),
                        duration: MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : const Duration(milliseconds: 700),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, _) =>
                            CircularProgressIndicator(
                              value: value,
                              strokeWidth: 4,
                              backgroundColor: colors.surfaceContainerHighest,
                              color: detection.confidence >= 0.7
                                  ? colors.primary
                                  : colors.error,
                            ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        S.confidence(percent),
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
        trailing,
      ],
    );
  }
}
