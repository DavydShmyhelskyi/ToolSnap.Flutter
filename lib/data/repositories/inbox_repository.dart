import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../config/strings.dart';
import '../sync/sections.dart';
import '../models/damage_models.dart';
import '../../routing/routes.dart';
import '../../utils/json.dart';
import '../../utils/result.dart';
import '../models/liability_models.dart';
import '../models/transfer_models.dart';
import '../sync/local_store.dart';
import 'liability_repository.dart';
import 'transfer_repository.dart';
import 'vehicle_repository.dart';

enum NoticeKind { debt, receiptAccepted, receiptRejected, transfer, accident }

/// Одне сповіщення в списку під дзвіночком.
class Notice {
  const Notice({
    required this.key,
    required this.kind,
    required this.title,
    required this.text,
    required this.at,
    required this.route,
  });

  /// Однаковий для тієї самої події — за ним пам'ятаємо прочитане.
  final String key;
  final NoticeKind kind;
  final String title;
  final String text;
  final DateTime at;

  /// Куди перейти за натисканням.
  final String route;
}

/// Сповіщення під дзвіночком. Окремої таблиці на сервері немає: список
/// складається з боргів та вхідних передач, а прочитане пам'ятає пристрій.
class InboxRepository extends ChangeNotifier {
  InboxRepository({
    required this._liabilities,
    required this._transfers,
    required this._vehicles,
    required this._prefs,
    required this._store,
    this._manager,
  }) {
    _store.addListener(_onData);
  }

  final LocalStore _store;

  /// Замовник чи адміністратор: їм приходять push про ДТП.
  final bool Function()? _manager;

  void _onData() {
    final userId = _store.userId;
    // Без даних читати нічого: перша синхронізація сама повідомить.
    if (userId != null && _store.hasData) unawaited(refresh(userId));
  }

  final LiabilityRepository _liabilities;
  final TransferRepository _transfers;
  final VehicleRepository _vehicles;
  final SharedPreferences _prefs;

  String? _userId;
  List<Notice> _items = const [];
  Set<String> _seen = {};

  /// Від найновішого.
  List<Notice> get items => _items;

  int get unreadCount => _items.where((n) => !_seen.contains(n.key)).length;

  bool isUnread(Notice notice) => !_seen.contains(notice.key);

  static String _seenKey(String userId) => 'seen_notices_$userId';

  /// Джерело, яке не відповіло, просто пропускаємо.
  Future<void> refresh(String userId) async {
    if (_userId != userId) {
      _userId = userId;
      _items = const [];
      _seen = {...?_prefs.getStringList(_seenKey(userId))};
    }

    final (liabilities, transfers, vehicleTransfers) = await (
      _liabilities.mine(userId),
      _transfers.pendingIncoming(userId),
      _vehicles.transfers(),
    ).wait;
    // Поки чекали, користувач міг вийти.
    if (_userId != userId) return;

    _items = [
      // Мережа є, а чернетки правок чекають підтвердження.
      if (_prefs.getStringList('edit_drafts_$userId') case final drafts?
          when drafts.isNotEmpty)
        Notice(
          key: 'drafts-${drafts.length}',
          kind: NoticeKind.transfer,
          title: S.confirmEdits,
          text: S.confirmEditsHint,
          at: DateTime.now().toUtc(),
          route: Routes.workTime,
        ),
      // ДТП і «не працює», ще не розглянуті: сюди веде push замовнику й адміністратору.
      if (_manager?.call() ?? false)
        for (final record in _store.section(Sections.damageReports))
          if (record['status'] == 'new' &&
              (record['type'] == 'accident' || record['severity'] == 'broken'))
            Notice(
              key:
                  '${record['type'] == 'accident' ? 'accident' : 'critical'}-${record['id']}',
              kind: NoticeKind.accident,
              title: record['type'] == 'accident'
                  ? S.damageTypeName('accident')
                  : record['vehicleId'] != null
                  ? S.noticeCriticalVehicle
                  : S.noticeCriticalTool,
              text: record['description']! as String,
              at: parseUtc(record['occurredAt']! as String),
              route: record['vehicleId'] != null
                  ? Routes.vehicleSearch
                  : Routes.notifications,
            ),
      // Рішення по репорту: і підтвердження, і відхилення.
      for (final record in _store.section(Sections.damageReports))
        if (DamageReport.fromJson(record) case final report
            when report.responsibleUserId == userId && report.decidedAt != null)
          Notice(
            key: 'report-${report.id}-${report.status == 'rejected'}',
            kind: NoticeKind.debt,
            title: report.status == 'rejected'
                ? S.noticeReportRejected
                : S.noticeReportConfirmed,
            text: report.description,
            at: report.decidedAt!,
            route: Routes.liability,
          ),
      if (liabilities case Ok(:final value))
        for (final liability in value) ...?_fromLiability(liability),
      if (transfers case Ok(:final value))
        for (final t in value)
          Notice(
            key: 'transfer-${t.id}',
            kind: NoticeKind.transfer,
            title: S.noticeToolTransfer,
            text: S.noticeRespond,
            at: t.initiatedAt,
            route: Routes.transfers,
          ),
      if (vehicleTransfers case Ok(:final value))
        for (final t in value)
          if (t.toUserId == userId && t.status == TransferStatus.pending)
            Notice(
              key: 'vehicle-transfer-${t.id}',
              kind: NoticeKind.transfer,
              title: S.noticeVehicleTransfer,
              text: S.noticeRespond,
              at: t.initiatedAt,
              route: Routes.vehicles,
            ),
    ]..sort((a, b) => b.at.compareTo(a.at));
    notifyListeners();
  }

  List<Notice>? _fromLiability(Liability liability) {
    final amount = formatPrice(liability.amount);
    Notice notice(
      String key,
      NoticeKind kind,
      String title,
      String text,
      DateTime at,
    ) => Notice(
      key: key,
      kind: kind,
      title: title,
      text: text,
      at: at,
      route: Routes.liability,
    );

    final claim = liability.claim;
    return [
      // Сума в ключі: якщо адміністратор її змінить, сповістимо знову.
      if (liability.isDebt)
        notice(
          'debt-${liability.id}-${liability.amount}',
          NoticeKind.debt,
          S.noticeDebt(amount),
          liability.note ?? liability.damageNote ?? S.noticeDebtHint,
          liability.createdAt,
        ),
      if (claim != null && claim.status == ClaimStatus.rejected)
        notice(
          'claim-${claim.id}-rejected',
          NoticeKind.receiptRejected,
          S.noticeReceiptRejected,
          claim.resolutionNote ?? amount,
          claim.submittedAt,
        ),
      if (claim != null && claim.status == ClaimStatus.accepted)
        notice(
          'claim-${claim.id}-accepted',
          NoticeKind.receiptAccepted,
          S.noticeReceiptAccepted,
          amount,
          claim.submittedAt,
        ),
    ];
  }

  Future<void> markAllRead() async {
    final userId = _userId;
    if (userId == null || unreadCount == 0) return;
    _seen = {for (final n in _items) n.key};
    notifyListeners();
    await _prefs.setStringList(_seenKey(userId), _seen.toList());
  }

  /// Після виходу з акаунта.
  void clear() {
    _userId = null;
    _items = const [];
    _seen = {};
    notifyListeners();
  }
}
