final _toolQr = RegExp(
  r'^TOOLSNAP:TOOL:([0-9A-F]{8}(?:-[0-9A-F]{4}){3}-[0-9A-F]{12})$',
);

/// Номер інструмента з наліпки або `null`, якщо це чужий код. Наліпки друкує панель:
/// `ToolSnap.Admin/src/features/tools/toolLabels.js`.
String? parseToolQr(String raw) =>
    _toolQr.firstMatch(raw.trim().toUpperCase())?.group(1)?.toLowerCase();
