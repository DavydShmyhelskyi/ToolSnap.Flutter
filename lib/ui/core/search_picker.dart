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
  });

  final String label;
  final List<T> options;
  final T? value;
  final String? hint;
  final String Function(T) title;
  final String? Function(T)? subtitle;

  /// Текст, у якому шукаємо (типово — [title] і [subtitle]).
  final String Function(T)? searchText;

  final ValueChanged<T?> onChanged;

  Future<void> _open(BuildContext context) async {
    final picked = await showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => _PickerSheet<T>(
        label: label,
        options: options,
        title: title,
        subtitle: subtitle,
        searchText: searchText ?? (o) => '${title(o)} ${subtitle?.call(o) ?? ''}',
      ),
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final selected = value;
    return Semantics(
      button: true,
      label: selected == null ? label : '$label: ${title(selected)}',
      excludeSemantics: true,
      child: InkWell(
        onTap: () => _open(context),
        child: InputDecorator(
          decoration: InputDecoration(
            label: FieldLabel(label),
            suffixIcon: const Icon(Icons.search),
          ),
          isEmpty: selected == null,
          child: Text(
            selected == null ? (hint ?? '') : title(selected),
            style: selected == null
                ? TextStyle(color: Theme.of(context).hintColor)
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
    required this.options,
    required this.title,
    required this.subtitle,
    required this.searchText,
  });

  final String label;
  final List<T> options;
  final String Function(T) title;
  final String? Function(T)? subtitle;
  final String Function(T) searchText;

  @override
  State<_PickerSheet<T>> createState() => _PickerSheetState<T>();
}

class _PickerSheetState<T> extends State<_PickerSheet<T>> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final needle = _query.trim().toLowerCase();
    final shown = needle.isEmpty
        ? widget.options
        : [
            for (final option in widget.options)
              if (widget.searchText(option).toLowerCase().contains(needle)) option,
          ];

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.75,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                autofocus: true,
                decoration: InputDecoration(
                  label: FieldLabel(S.searchIn(widget.label)),
                  prefixIcon: const Icon(Icons.search),
                ),
                onChanged: (value) => setState(() => _query = value),
              ),
            ),
            Expanded(
              child: shown.isEmpty
                  ? Center(child: Text(S.nothingFound))
                  : ListView.builder(
                      itemCount: shown.length,
                      itemBuilder: (context, index) {
                        final option = shown[index];
                        final subtitle = widget.subtitle?.call(option);
                        return ListTile(
                          title: Text(widget.title(option)),
                          subtitle: subtitle == null ? null : Text(subtitle),
                          onTap: () => Navigator.of(context).pop(option),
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
