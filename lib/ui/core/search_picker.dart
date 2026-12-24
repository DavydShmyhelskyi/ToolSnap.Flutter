import 'package:material_ui/material_ui.dart';

import '../../config/strings.dart';
import 'widgets.dart';

/// Поле вибору зі списку з пошуком (docs/ui-ux.md, В3/U4): дотик відкриває аркуш із полем
/// пошуку й ліниво побудованим списком, тож і 500 варіантів гортаються без ривків.
class SearchPickerField<T> extends StatelessWidget {
  const SearchPickerField({
    super.key,
    required this.label,
    required this.options,
    required this.title,
    required this.onChanged,
    this.value,
    this.hint,
    this.subtitle,
    this.searchText,
    this.anyLabel,
    this.enabled = true,
  });

  final String label;
  final List<T> options;
  final T? value;

  /// Перший пункт «Будь-який»: вибір без обмеження. `null` — поле обов'язкове.
  final String? anyLabel;

  final bool enabled;
  final String? hint;
  final String Function(T) title;
  final String? Function(T)? subtitle;

  /// Текст, у якому шукаємо (типово — [title] і [subtitle]).
  final String Function(T)? searchText;

  final ValueChanged<T?> onChanged;

  Future<void> _open(BuildContext context) async {
    // Обгортка відрізняє «Будь-який» (значення немає) від закритого аркуша.
    final picked = await showModalBottomSheet<(T?,)>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => _PickerSheet<T>(
        label: label,
        anyLabel: anyLabel,
        options: options,
        title: title,
        subtitle: subtitle,
        searchText:
            searchText ?? (o) => '${title(o)} ${subtitle?.call(o) ?? ''}',
      ),
    );
    if (picked case (final value,)) onChanged(value);
  }

  @override
  Widget build(BuildContext context) {
    final selected = value;
    final text = selected == null ? anyLabel : title(selected);
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      enabled: enabled,
      label: text == null ? label : '$label: $text',
      excludeSemantics: true,
      // Вкладений InkWell читачеві екрана не видно, тож дія має бути тут.
      onTap: enabled ? () => _open(context) : null,
      child: InkWell(
        onTap: enabled ? () => _open(context) : null,
        child: InputDecorator(
          decoration: InputDecoration(
            label: FieldLabel(label),
            suffixIcon: const Icon(Icons.search),
            enabled: enabled,
            // Підказка стоїть там, де лежав би підпис порожнього поля: тримаємо його вгорі.
            floatingLabelBehavior: hint == null
                ? FloatingLabelBehavior.auto
                : FloatingLabelBehavior.always,
          ),
          isEmpty: text == null && hint == null,
          child: Text(
            text ?? hint ?? '',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text == null
                ? TextStyle(color: colors.onSurfaceVariant)
                : null,
          ),
        ),
      ),
    );
  }
}

class _PickerSheet<T> extends StatefulWidget {
  const _PickerSheet({
    required this.label,
    required this.anyLabel,
    required this.options,
    required this.title,
    required this.subtitle,
    required this.searchText,
  });

  final String label;
  final String? anyLabel;
  final List<T> options;
  final String Function(T) title;
  final String? Function(T)? subtitle;
  final String Function(T) searchText;

  @override
  State<_PickerSheet<T>> createState() => _PickerSheetState<T>();
}

class _PickerSheetState<T> extends State<_PickerSheet<T>> {
  String _query = '';

  /// У короткому списку клавіатура лише закривала б варіанти.
  static const _short = 8;

  @override
  Widget build(BuildContext context) {
    final needle = _query.trim().toLowerCase();
    final shown = needle.isEmpty
        ? widget.options
        : [
            for (final option in widget.options)
              if (widget.searchText(option).toLowerCase().contains(needle))
                option,
          ];

    final any = needle.isEmpty ? widget.anyLabel : null;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.75,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                autofocus: widget.options.length > _short,
                decoration: InputDecoration(
                  label: FieldLabel(S.searchIn(widget.label)),
                  prefixIcon: const Icon(Icons.search),
                ),
                onChanged: (value) => setState(() => _query = value),
              ),
            ),
            Expanded(
              child: shown.isEmpty && any == null
                  ? Center(child: Text(S.nothingFound))
                  : ListView.builder(
                      itemCount: shown.length + (any == null ? 0 : 1),
                      itemBuilder: (context, index) {
                        if (any != null && index == 0) {
                          return ListTile(
                            title: Text(any),
                            onTap: () => Navigator.of(context).pop((null,)),
                          );
                        }
                        final option = shown[any == null ? index : index - 1];
                        final subtitle = widget.subtitle?.call(option);
                        return ListTile(
                          title: Text(widget.title(option)),
                          subtitle: subtitle == null ? null : Text(subtitle),
                          onTap: () => Navigator.of(context).pop((option,)),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
