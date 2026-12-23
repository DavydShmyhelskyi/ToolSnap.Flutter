import '../../config/strings.dart';
import '../../utils/result.dart';
import '../models/auth_models.dart';
import '../services/api_client.dart';
import '../services/device_services.dart';
import '../sync/local_store.dart';
import '../sync/sync_service.dart';
import 'auth_repository.dart';
import 'detection_draft_store.dart';
import 'subscription_repository.dart';

/// Режим презентації: застосунок показує окрему компанію з прикладами від імені вигаданої
/// людини (ToolSnap/docs/showcase.md). Доступний лише розробникові застосунку; кому іншому
/// сервер відповість відмовою.
///
/// Приклади живуть в окремій базі в пам'яті, тож справжня копія даних і черга невідправлених
/// дій лишаються недоторканими й чекають виходу з режиму. Перезапуск застосунку теж вертає
/// до справжніх даних.
class ShowcaseRepository {
  ShowcaseRepository({
    required this._api,
    required this._auth,
    required this._store,
    required this._sync,
    required this._subscription,
    required this._drafts,
    required this._geolocation,
  });

  final ApiClient _api;
  final AuthRepository _auth;
  final LocalStore _store;
  final SyncService _sync;
  final SubscriptionRepository _subscription;
  final DetectionDraftStore _drafts;
  final GeolocationService _geolocation;

  /// Люди презентації: від імені будь-кого з них можна показувати.
  List<SessionUser> people = const [];

  /// Вмикає режим або переходить до іншої людини [as]. Головний склад презентації сервер
  /// переносить туди, де зараз телефон: інакше взяти інструмент не вийшло б через відстань.
  Future<Result<void>> enter({String? as}) async {
    // Справжню чергу спершу пробуємо відправити; без мережі вона просто чекатиме.
    if (!_auth.inShowcase) await _sync.sync();
    final place = await _geolocation.current();
    final Object? json;
    try {
      json = await _api.post(
        'showcase',
        // Вмикає режим розробник, а не вигаданий працівник: у того прав на це немає.
        asSelf: true,
        body: {'latitude': place.latitude, 'longitude': place.longitude},
        // Перше наповнення прикладами триває довше за звичайний запит.
        timeout: ApiClient.longTimeout,
      );
    } on ApiException catch (e) {
      // Права на режим забрали, поки він був увімкнений: вертаємось до справжніх даних.
      if (e.statusCode == 403) await leave();
      return Err(S.serverErrorBody(e.body) ?? S.requestFailed);
    } on Exception {
      return Err(S.noConnection);
    }

    people = [
      for (final user
          in ((json! as Map<String, Object?>)['users']! as List<Object?>)
              .cast<Map<String, Object?>>())
        SessionUser(
          id: user['id']! as String,
          fullName: user['fullName']! as String,
          email: null,
          role: user['role']! as String,
          isActive: true,
          emailConfirmed: true,
          companyId: '',
        ),
    ];
    final person =
        people.where((p) => p.id == as).firstOrNull ??
        people.where((p) => p.role == 'worker').firstOrNull ??
        people.first;

    _store.enterShowcase();
    _subscription.showcase = true;
    _auth.enterShowcase(person);
    if (await _sync.sync() || await _sync.sync()) return const Ok(null);
    await leave();
    return Err(S.requestFailed);
  }

  /// Приклади знову як на початку. Люди отримують нові номери, тому входимо заново.
  Future<Result<void>> reset() async {
    final name = _auth.user?.fullName;
    try {
      final json = await _api.post(
        'showcase/reset',
        asSelf: true,
        timeout: ApiClient.longTimeout,
      );
      final users = ((json! as Map<String, Object?>)['users']! as List<Object?>)
          .cast<Map<String, Object?>>();
      final next =
          users.where((u) => u['fullName'] == name).firstOrNull ?? users.first;
      // Старої людини вже немає, тож одразу переходимо на нову. Без заголовка не лишаємось
      // ні на мить: інакше фонова синхронізація пішла б у справжню компанію.
      _api.showcaseUser = next['id']! as String;
      final entered = await enter(as: next['id']! as String);
      if (entered is Err) await leave();
      return entered;
    } on ApiException catch (e) {
      return Err(S.serverErrorBody(e.body) ?? S.requestFailed);
    } on Exception {
      return Err(S.noConnection);
    }
  }

  /// Повертає справжні дані; усе з презентації з телефона зникає.
  Future<void> leave() async {
    if (!_auth.inShowcase) return;
    drop();
    await _drafts.clear();
    // Розробникові дані компаній закриті: питати в сервера нічого.
    if (_auth.user?.isDeveloper ?? false) return;
    await _subscription.refresh();
    await _sync.sync();
  }

  /// Лише місцева частина виходу — коли сесія закінчується й питати сервер уже нема про що.
  void drop() {
    people = const [];
    _store.leaveShowcase();
    _subscription.showcase = false;
    _auth.leaveShowcase();
  }
}
