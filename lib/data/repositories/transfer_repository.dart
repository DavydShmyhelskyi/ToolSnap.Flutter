import 'package:flutter/foundation.dart';

import '../../config/strings.dart';
import '../../utils/json.dart';
import '../../utils/result.dart';
import '../models/transfer_models.dart';
import '../services/api_client.dart';
import 'guard.dart';

/// Передачі інструменту. Сповіщає слухачів про зміну кількості
/// вхідних запитів — від неї залежить бейдж у меню.
class TransferRepository extends ChangeNotifier {
  TransferRepository({required this._api});

  final ApiClient _api;

  int _pendingCount = 0;

  /// Скільки передач чекає на відповідь поточного користувача.
  int get pendingCount => _pendingCount;

  Future<Result<List<ToolTransfer>>> pendingIncoming(String userId) async {
    final result = await _list('tool-transfers/pending/to/$userId');
    if (result case Ok(:final value)) _setPendingCount(value.length);
    return result;
  }

  Future<Result<List<ToolTransfer>>> initiatedBy(String userId) =>
      _list('tool-transfers/initiated-by/$userId');

  Future<Result<List<ToolTransfer>>> receivedBy(String userId) =>
      _list('tool-transfers/received-by/$userId');

  Future<Result<ToolTransfer>> initiate(InitiateTransferRequest request) =>
      _one(
        () => _api.post('tool-transfers', body: request.toJson()),
        S.transferCreateFailed,
      );

  Future<Result<ToolTransfer>> accept(String transferId, String userId) =>
      _respond(transferId, 'accept', {'responderUserId': userId});

  Future<Result<ToolTransfer>> reject(String transferId, String userId) =>
      _respond(transferId, 'reject', {'responderUserId': userId});

  Future<Result<ToolTransfer>> cancel(String transferId, String userId) =>
      _respond(transferId, 'cancel', {'initiatorUserId': userId});

  /// Скидає бейдж після виходу з акаунта.
  void clear() => _setPendingCount(0);

  Future<Result<ToolTransfer>> _respond(
    String transferId,
    String action,
    Map<String, Object?> body,
  ) => _one(
    () => _api.patch('tool-transfers/$transferId/$action', body: body),
    S.transferActionFailed,
  );

  Future<Result<ToolTransfer>> _one(
    Future<Object?> Function() request,
    String onApiError,
  ) => guard(
    () async => ToolTransfer.fromJson(await request() as Map<String, Object?>),
    onApiError: onApiError,
  );

  Future<Result<List<ToolTransfer>>> _list(String path) =>
      guard(() async => parseList(await _api.get(path), ToolTransfer.fromJson));

  void _setPendingCount(int value) {
    if (_pendingCount == value) return;
    _pendingCount = value;
    notifyListeners();
  }
}
