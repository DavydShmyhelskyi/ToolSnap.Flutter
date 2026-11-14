import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../data/models/tool_models.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/catalog_repository.dart';
import '../../data/repositories/notification_repository.dart';
import '../../data/repositories/tool_repository.dart';
import '../../data/services/notification_service.dart';
import '../../utils/result.dart';

/// Інструмент на руках разом з усім, що потрібно для показу.
class MyToolItem {
  MyToolItem({
    required this.tool,
    required this.title,
    required this.subtitle,
    this.assignment,
  });

  final Tool tool;

  /// Тип інструменту: «Перфоратор».
  final String title;

  /// Бренд і модель; порожньо, якщо модель невідома.
  final String subtitle;

  /// Активне призначення — джерело дедлайну.
  final ToolAssignment? assignment;

  Uint8List? photo;
}

class MyToolsViewModel extends ChangeNotifier {
  MyToolsViewModel({
    required this._auth,
    required this._tools,
    required this._catalog,
    required this._notifications,
  });

  final AuthRepository _auth;
  final ToolRepository _tools;
  final CatalogRepository _catalog;
  final NotificationRepository _notifications;

  bool _loading = true;
  bool get loading => _loading;

  String? _error;
  String? get error => _error;

  List<MyToolItem> _items = const [];
  List<MyToolItem> get items => _items;

  /// Борг за пошкоджені чи втрачені інструменти; `null` — боргу немає.
  ({num total, int count})? debt;

  num get totalValue => _items.fold<num>(0, (sum, i) => sum + i.tool.price);

  bool _disposed = false;

  Future<void> load() async {
    final userId = _auth.user?.id;
    if (userId == null) return;

    final (catalog, tools, assignments, debtResult) = await (
      _catalog.load(),
      _tools.notReturned(userId),
      _tools.assignments(userId),
      _tools.debt(userId),
    ).wait;
    // Борг — довідка: якщо не завантажився, список усе одно показуємо.
    debt = switch (debtResult) {
      Ok(:final value) when value.count > 0 => value,
      _ => null,
    };

    switch ((catalog, tools, assignments)) {
      case (Ok(value: final catalog), Ok(value: final tools), final assigned):
        // Без призначень список усе одно корисний — просто без дедлайнів.
        final active = <String, ToolAssignment>{
          if (assigned case Ok(:final value))
            for (final a in value.where((a) => a.isActive)) a.toolId: a,
        };
        _items = [
          for (final tool in tools)
            MyToolItem(
              tool: tool,
              title: catalog.typeTitle(tool),
              subtitle: catalog.brandAndModel(tool),
              assignment: active[tool.id],
            ),
        ];
        _error = null;
        // Список на руках — єдине джерело дедлайнів, тож нагадування
        // пересинхронізовуємо при кожному його оновленні.
        unawaited(
          _notifications.syncDeadlines([
            for (final item in _items)
              if (item.assignment case ToolAssignment(:final id, :final dueAt?))
                DeadlineReminder(
                  assignmentId: id,
                  toolTitle: item.title,
                  dueAt: dueAt,
                ),
          ]),
        );
      case (Err(:final message), _, _) || (_, Err(:final message), _):
        _error = message;
    }
    _loading = false;
    _notify();

    // Фото довантажуємо після показу списку, усі паралельно.
    await Future.wait([
      for (final item in _items)
        _tools.frontPhoto(item.tool.id).then((photo) {
          if (photo == null) return;
          item.photo = photo;
          _notify();
        }),
    ]);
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
