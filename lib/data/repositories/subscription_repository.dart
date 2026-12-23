import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../config/strings.dart';
import '../../utils/json.dart';
import '../../utils/result.dart';
import '../services/api_client.dart';
import 'guard.dart';

enum SubscriptionState {
  /// Ще не з'ясовано (немає ні відповіді сервера, ні збереженої).
  unknown,

  /// Нічого не оплачено: лише демо на телефоні.
  demo,
  active,

  /// Період закінчився, ще місяць усе працює.
  grace,

  /// Перегляд і повернення; нові видачі й передачі заблоковані.
  restricted;

  static SubscriptionState parse(String? value) =>
      values.firstWhere((state) => state.name == value, orElse: () => unknown);
}

class Plan {
  const Plan({required this.period, required this.price});

  /// `month`, `quarter` або `year` — так їх чекає `POST subscription/pay`.
  final String period;
  final num price;
}

/// Стан підписки. Рішення ухвалює лише сервер; телефон показує його останню
/// відому відповідь і нічого не вирішує сам.
class SubscriptionRepository extends ChangeNotifier {
  SubscriptionRepository({required this._api, required this._prefs}) {
    _restore();
  }

  static const _key = 'subscription';

  final ApiClient _api;
  final SharedPreferences _prefs;

  SubscriptionState _state = SubscriptionState.unknown;
  SubscriptionState get state => _state;

  DateTime? _activeUntil;
  DateTime? get activeUntil => _activeUntil;

  DateTime? _restrictedFrom;

  /// Коли закінчується додатковий місяць.
  DateTime? get restrictedFrom => _restrictedFrom;

  String _currency = 'UAH';
  String get currency => _currency;

  List<Plan> _plans = const [];
  List<Plan> get plans => _plans;

  String? _adminPanelUrl;

  /// Де відкривається панель; лише для оплаченої компанії.
  String? get adminPanelUrl => _adminPanelUrl;

  Set<String> _modules = const {};

  /// Увімкнені додаткові модулі компанії (`work_time`, `work_report`,
  /// `tool_rental`). Вимкнений модуль застосунок не показує.
  Set<String> get modules => _modules;

  bool hasModule(String module) => _modules.contains(module);

  bool get isDemo => _state == SubscriptionState.demo;
  bool get isRestricted => _state == SubscriptionState.restricted;

  /// Нові видачі й передачі дозволені. У демо вони теж можливі: це пісочниця
  /// на телефоні, на сервер нічого не йде.
  bool get canCreate => !isRestricted;

  /// Через скільки днів закінчується оплачений період; `null` — не оплачувалось.
  int? get daysLeft {
    final until = _activeUntil;
    if (until == null) return null;
    return until.difference(DateTime.now().toUtc()).inDays;
  }

  /// Режим презентації: стан вигаданої компанії показуємо, але не зберігаємо, щоб після
  /// виходу чи перезапуску повернувся справжній.
  bool _showcase = false;
  set showcase(bool value) {
    if (_showcase == value) return;
    _showcase = value;
    if (value) return;
    // Спершу забуваємо стан вигаданої компанії: у розробника свого збереженого немає.
    _reset();
    _restore();
    notifyListeners();
  }

  void _reset() {
    _state = SubscriptionState.unknown;
    _activeUntil = null;
    _restrictedFrom = null;
    _plans = const [];
    _adminPanelUrl = null;
    _modules = const {};
  }

  void _restore() {
    final saved = _prefs.getString(_key);
    if (saved != null) {
      apply(jsonDecode(saved) as Map<String, Object?>, save: false);
    }
  }

  /// Бере стан із відповіді сервера (`GET subscription` чи `POST sync`).
  void apply(Map<String, Object?> json, {bool save = true}) {
    _state = SubscriptionState.parse(json['state'] as String?);
    _activeUntil = parseUtcOrNull(json['activeUntil']);
    _restrictedFrom = parseUtcOrNull(json['restrictedFrom']);
    _currency = json['currency'] as String? ?? _currency;
    _plans = [
      for (final plan in json['plans'] as List<Object?>? ?? const [])
        Plan(
          period: (plan! as Map<String, Object?>)['period']! as String,
          price: (plan as Map<String, Object?>)['price']! as num,
        ),
    ];
    _adminPanelUrl = json['adminPanelUrl'] as String?;
    _modules = {
      for (final module in json['modules'] as List<Object?>? ?? const [])
        module! as String,
    };
    if (save && !_showcase) unawaited(_prefs.setString(_key, jsonEncode(json)));
    notifyListeners();
  }

  /// Питає сервер. Без мережі лишається останній відомий стан.
  Future<void> refresh() async {
    try {
      apply(await _api.get('subscription') as Map<String, Object?>);
    } on Exception {
      // Лишаємо збережений стан.
    }
  }

  /// Оплата періоду. Сервер сам називає суму; стан приходить у відповіді.
  Future<Result<void>> pay(String period) => guard(() async {
    apply(
      await _api.post('subscription/pay', body: {'period': period})
          as Map<String, Object?>,
    );
  }, onApiError: S.paymentFailed);

  /// Після виходу чужий стан нікому не потрібен.
  Future<void> clear() async {
    await _prefs.remove(_key);
    _reset();
    notifyListeners();
  }
}
