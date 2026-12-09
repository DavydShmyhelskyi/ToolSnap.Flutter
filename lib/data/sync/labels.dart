import '../../config/strings.dart';
import 'local_store.dart';
import 'sections.dart';

/// Підписи дій у черзі: що саме взяли чи передали.
extension ActionLabels on LocalStore {
  Map<String, Object?>? find(String name, Object? id) {
    for (final record in section(name)) {
      if (record['id'] == id) return record;
    }
    return null;
  }

  String toolLabel(String action, Object? toolId) {
    final tool = find(Sections.tools, toolId);
    final type = find(Sections.toolTypes, tool?['toolTypeId'])?['title'];
    final serial = tool?['serialNumber'] as String?;
    return _join(action, [
      type == null ? null : _capitalize(type as String),
      serial,
    ]);
  }

  String vehicleLabel(String action, Object? vehicleId) {
    final vehicle = find(Sections.vehicles, vehicleId);
    return _join(action, [vehicle?['plateNumber'] as String?]);
  }

  static String _join(String action, List<String?> parts) {
    final item = parts.nonNulls.where((p) => p.isNotEmpty).join(' · ');
    return item.isEmpty ? action : S.actionOn(action, item);
  }

  static String _capitalize(String text) =>
      text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
}
