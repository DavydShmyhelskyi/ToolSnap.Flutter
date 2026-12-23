import 'package:flutter/foundation.dart';

import '../../data/models/transfer_models.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/transfer_repository.dart';
import '../../data/repositories/user_repository.dart';
import '../../utils/result.dart';
import '../../utils/sorting.dart';

class TransferCreateViewModel extends ChangeNotifier {
  TransferCreateViewModel({
    required this._auth,
    required this._users,
    required this._transfers,
    required this.toolId,
  });

  final AuthRepository _auth;
  final UserRepository _users;
  final TransferRepository _transfers;
  final String toolId;

  bool _loading = true;
  bool get loading => _loading;

  bool _sending = false;
  bool get sending => _sending;

  String? _error;
  String? get error => _error;

  List<AppUser> _recipients = const [];

  /// Активні працівники компанії, окрім поточного користувача.
  List<AppUser> get recipients => _recipients;

  AppUser? _selected;
  AppUser? get selected => _selected;

  bool get canSend => _selected != null && !_sending;

  Future<void> load() async {
    final me = _auth.user?.id;
    switch (await _users.all()) {
      case Ok(:final value):
        _recipients = value.where((u) => u.isActive && u.id != me).toList()
          ..sort((a, b) => compareNames(a.fullName, b.fullName));
        _error = null;
      case Err(:final message):
        _error = message;
    }
    _loading = false;
    notifyListeners();
  }

  void select(AppUser? user) {
    _selected = user;
    notifyListeners();
  }

  /// Повертає `true`, якщо запит на передачу створено.
  Future<bool> send() async {
    final me = _auth.user?.id;
    final recipient = _selected;
    if (me == null || recipient == null) return false;

    _sending = true;
    _error = null;
    notifyListeners();

    final result = await _transfers.initiate(
      InitiateTransferRequest(
        fromUserId: me,
        toUserId: recipient.id,
        toolId: toolId,
      ),
    );

    _sending = false;
    if (result case Err(:final message)) _error = message;
    notifyListeners();
    return result is Ok;
  }
}
