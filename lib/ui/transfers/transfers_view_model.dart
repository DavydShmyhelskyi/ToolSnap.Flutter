import 'package:flutter/foundation.dart';

import '../../config/strings.dart';
import '../../data/models/evidence.dart';
import '../../data/models/tool_models.dart';
import '../../data/models/transfer_models.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/catalog_repository.dart';
import '../../data/repositories/tool_repository.dart';
import '../../data/repositories/transfer_repository.dart';
import '../../data/repositories/user_repository.dart';
import '../../utils/result.dart';

/// Передача з підписами для показу.
class TransferItem {
  TransferItem({
    required this.transfer,
    required this.toolLabel,
    required this.otherUserName,
    this.toolTypeId,
  });

  /// Для контуру камери.
  final String? toolTypeId;

  final ToolTransfer transfer;

  /// «Перфоратор — BSH-18055-0013».
  final String toolLabel;

  /// Відправник для вхідних, отримувач для вихідних.
  final String otherUserName;

  Uint8List? photo;
}

class TransfersViewModel extends ChangeNotifier {
  TransfersViewModel({
    required this._auth,
    required this._transfers,
    required this._users,
    required this._tools,
    required this._catalog,
  });

  final AuthRepository _auth;
  final TransferRepository _transfers;
  final UserRepository _users;
  final ToolRepository _tools;
  final CatalogRepository _catalog;

  bool _loading = true;
  bool get loading => _loading;

  String? _error;
  String? get error => _error;

  /// Запити, що чекають на відповідь користувача.
  List<TransferItem> incoming = const [];

  /// Усі запити, які користувач надіслав сам.
  List<TransferItem> outgoing = const [];

  /// Передача, над якою зараз виконується дія (кнопки вимкнені).
  String? busyId;

  bool _disposed = false;

  Future<void> load() async {
    final userId = _auth.user?.id;
    if (userId == null) return;

    final (incomingResult, outgoingResult, usersResult, catalogResult) = await (
      _transfers.pendingIncoming(userId),
      _transfers.initiatedBy(userId),
      _users.all(),
      _catalog.load(),
    ).wait;

    switch ((incomingResult, outgoingResult)) {
      case (Ok(value: final inc), Ok(value: final out)):
        final names = <String, String>{
          if (usersResult case Ok(:final value))
            for (final u in value) u.id: u.fullName,
        };
        final toolsResult = await _tools.byIds([
          for (final t in [...inc, ...out]) ?t.toolId,
        ]);
        final tools = <String, Tool>{
          if (toolsResult case Ok(:final value))
            for (final t in value) t.id: t,
        };
        final catalog = switch (catalogResult) {
          Ok(:final value) => value,
          Err() => null,
        };

        String label(ToolTransfer transfer) {
          final tool = tools[transfer.toolId];
          if (tool == null || catalog == null) return S.unknownTool;
          final serial = tool.serialNumber;
          final type = catalog.typeTitle(tool);
          final name = tool.nickname;
          if (name != null) return '$name — ${S.serial(serial)}';
          return serial == null || serial.isEmpty ? type : '$type — $serial';
        }

        TransferItem item(ToolTransfer transfer, String otherUserId) =>
            TransferItem(
              transfer: transfer,
              toolLabel: label(transfer),
              toolTypeId: tools[transfer.toolId]?.toolTypeId,
              otherUserName: names[otherUserId] ?? S.unknownUser,
            );

        incoming = [for (final t in inc) item(t, t.fromUserId)];
        outgoing = [for (final t in out) item(t, t.toUserId)]
          ..sort(
            (a, b) => b.transfer.initiatedAt.compareTo(a.transfer.initiatedAt),
          );
        _error = null;
      case (Err(:final message), _) || (_, Err(:final message)):
        _error = message;
    }
    _loading = false;
    _notify();

    await Future.wait([
      for (final item in [...incoming, ...outgoing])
        if (item.transfer.toolId case final toolId?)
          _tools.frontPhoto(toolId).then((photo) {
            if (photo == null) return;
            item.photo = photo;
            _notify();
          }),
    ]);
  }

  /// Кожна дія повертає текст для повідомлення користувачу.
  Future<String> accept(TransferItem item, [Evidence? evidence]) => _act(
    item,
    (transferId, userId) =>
        _transfers.accept(transferId, userId, evidence: evidence),
    S.transferAccepted,
  );

  Future<String> reject(TransferItem item) =>
      _act(item, _transfers.reject, S.transferRejected);

  Future<String> cancel(TransferItem item) =>
      _act(item, _transfers.cancel, S.transferCancelled);

  Future<String> _act(
    TransferItem item,
    Future<Result<void>> Function(String transferId, String userId) action,
    String success,
  ) async {
    final userId = _auth.user?.id;
    if (userId == null) return S.requestFailed;

    busyId = item.transfer.id;
    _notify();
    final result = await action(item.transfer.id, userId);
    busyId = null;
    await load();
    return switch (result) {
      Ok() => success,
      Err(:final message) => message,
    };
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
