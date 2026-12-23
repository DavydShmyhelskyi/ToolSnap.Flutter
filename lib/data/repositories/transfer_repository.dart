import 'package:flutter/foundation.dart';

import '../../config/strings.dart';
import '../models/evidence.dart';
import '../../utils/result.dart';
import '../models/transfer_models.dart';
import '../sync/labels.dart';
import '../sync/local_store.dart';
import '../sync/pending_action.dart';
import '../sync/sections.dart';
import '../sync/sync_service.dart';

/// Передачі інструменту. Сповіщає слухачів про зміну кількості
/// вхідних запитів — від неї залежить бейдж у меню.
class TransferRepository extends ChangeNotifier {
  TransferRepository({required this._store, required this._sync}) {
    _store.addListener(_count);
    _count();
  }

  final LocalStore _store;
  final SyncService _sync;

  int _pendingCount = 0;

  /// Скільки передач чекає на відповідь поточного користувача.
  int get pendingCount => _pendingCount;

  Future<Result<List<ToolTransfer>>> pendingIncoming(String userId) =>
      _list((t) => t.toUserId == userId && t.status == TransferStatus.pending);

  Future<Result<List<ToolTransfer>>> initiatedBy(String userId) =>
      _list((t) => t.fromUserId == userId);

  Future<Result<List<ToolTransfer>>> receivedBy(String userId) =>
      _list((t) => t.toUserId == userId);

  Future<Result<void>> initiate(InitiateTransferRequest request) =>
      _sync.submit(
        () => _store.add(ActionType.toolTransfer, {
          'toolId': request.toolId,
          'toUserId': request.toUserId,
        }, label: _store.toolLabel(S.actionTransfer, request.toolId)),
      );

  Future<Result<void>> accept(
    String transferId,
    String userId, {
    Evidence? evidence,
  }) => _respond(ActionType.transferAccept, S.accept, transferId, evidence);

  Future<Result<void>> reject(String transferId, String userId) =>
      _respond(ActionType.transferReject, S.reject, transferId);

  Future<Result<void>> cancel(String transferId, String userId) =>
      _respond(ActionType.transferCancel, S.cancelTransfer, transferId);

  Future<Result<void>> _respond(
    String type,
    String title,
    String transferId, [
    Evidence? evidence,
  ]) =>
      _sync.submit(
        () => _store.add(
          type,
          {'transferId': transferId, ...?evidence?.toData()},
          files: evidenceFiles(evidence),
          label: _store.toolLabel(
            title,
            _store.find(Sections.transfers, transferId)?['toolId'],
          ),
        ),
        saved: evidence?.saved,
        refused: evidence?.refused,
      );

  Future<Result<List<ToolTransfer>>> _list(bool Function(ToolTransfer) match) =>
      _store.read(() => _all().where(match).toList());

  Iterable<ToolTransfer> _all() =>
      _store.section(Sections.transfers).map(ToolTransfer.fromJson);

  void _count() {
    final userId = _store.userId;
    final value = userId == null
        ? 0
        : _all()
              .where(
                (t) =>
                    t.toUserId == userId && t.status == TransferStatus.pending,
              )
              .length;
    if (_pendingCount == value) return;
    _pendingCount = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _store.removeListener(_count);
    super.dispose();
  }
}
