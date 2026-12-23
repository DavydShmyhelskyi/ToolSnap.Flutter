import '../sync/pending_action.dart';
import 'detection_models.dart';

/// Фото, місце й пробіг для дії з технікою чи прийняття передачі.
class Evidence {
  const Evidence({
    required this.photos,
    this.latitude,
    this.longitude,
    this.mocked = false,
    this.usage,
    this.saved,
    this.refused,
  });

  /// Стерти чернетку: викликається разом із записом дії в чергу.
  final void Function()? saved;

  /// Дію одразу відхилено: зняте повертається у форму.
  final void Function()? refused;

  final Map<String, PickedPhoto> photos;
  final double? latitude;
  final double? longitude;
  final bool mocked;

  /// Пробіг або мотогодини.
  final int? usage;

  Map<String, Object?> toData() => {
    'latitude': latitude,
    'longitude': longitude,
    'isMocked': mocked,
    'lowQuality': photos.values.any((p) => p.lowQuality),
    'usage': usage,
  };
}

/// Знімки доказу у вигляді файлів черги.
List<ActionFile> evidenceFiles(Evidence? evidence) => [
  for (final MapEntry(key: kind, value: photo)
      in (evidence?.photos ?? const <String, PickedPhoto>{}).entries)
    ActionFile(
      kind: kind,
      name: photo.name,
      contentType: photo.contentType,
      bytes: photo.bytes,
    ),
];
