import '../../config/strings.dart';
import '../../utils/result.dart';
import '../models/detection_models.dart';
import '../models/work_models.dart';
import '../sync/local_store.dart';
import '../sync/pending_action.dart';
import '../sync/sections.dart';
import '../sync/sync_service.dart';

/// Оренда: телефон видає й приймає інструмент із фото стану. Оформлює оренду й
/// розраховується з клієнтом адміністрація в панелі.
class RentalRepository {
  RentalRepository({required this._store, required this._sync});

  final LocalStore _store;
  final SyncService _sync;

  /// Відкриті оренди з урахуванням ще не відправлених видач і повернень.
  Future<Result<List<Rental>>> rentals() => _store.read(() {
    final pending = {
      for (final action in _store.actions)
        if (!action.failed &&
            (action.type == ActionType.rentalHandover ||
                action.type == ActionType.rentalReturn))
          action.data['rentalItemId']! as String: action,
    };
    return [
      for (final record in _store.section(Sections.rentals))
        _overlay(Rental.fromJson(record), pending),
    ]..sort((a, b) => a.dueAt.compareTo(b.dueAt));
  });

  static Rental _overlay(Rental rental, Map<String, PendingAction> pending) {
    final items = [
      for (final item in rental.items)
        switch (pending[item.id]) {
          final a? when a.type == ActionType.rentalHandover => item.copyWith(
            handedOverAt: a.occurredAt,
          ),
          final a? => item.copyWith(returnedAt: a.occurredAt),
          null => item,
        },
    ];
    return Rental(
      id: rental.id,
      renterName: rental.renterName,
      dueAt: rental.dueAt,
      // Термін минає й без змін на сервері, тож збереженому не віримо. Повернена оренда чекає лише на розрахунок.
      isOverdue:
          items.any((item) => item.returnedAt == null) &&
          rental.dueAt.isBefore(DateTime.now().toUtc()),
      items: items,
    );
  }

  List<ActionFile> _files(PickedPhoto? photo) => [
    if (photo != null)
      ActionFile(
        kind: ActionFile.photo,
        name: photo.name,
        contentType: photo.contentType,
        bytes: photo.bytes,
      ),
  ];

  Future<Result<void>> handOver(
    RentalItem item,
    PickedPhoto? photo, {
    void Function()? saved,
    void Function()? refused,
  }) => _sync.submit(
    () => _store.add(
      ActionType.rentalHandover,
      {'rentalItemId': item.id, 'toolId': item.toolId},
      label: S.actionOn(S.rentalHandover, item.title),
      files: _files(photo),
    ),
    saved: saved,
    refused: refused,
  );

  Future<Result<void>> returnItem(
    RentalItem item, {
    required bool damaged,
    String? damageNote,
    PickedPhoto? photo,
    void Function()? saved,
    void Function()? refused,
  }) => _sync.submit(
    () => _store.add(
      ActionType.rentalReturn,
      {
        'rentalItemId': item.id,
        'toolId': item.toolId,
        'damaged': damaged,
        'damageNote': damaged ? damageNote : null,
      },
      label: S.actionOn(S.rentalReturn, item.title),
      files: _files(photo),
    ),
    saved: saved,
    refused: refused,
  );
}
