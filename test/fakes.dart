import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/data/local/local_database.dart';
import 'package:toolsnap_mobile/data/models/detection_models.dart';
import 'package:toolsnap_mobile/data/repositories/auth_repository.dart';
import 'package:toolsnap_mobile/data/services/api_client.dart';
import 'package:toolsnap_mobile/data/services/app_icon_service.dart';
import 'package:toolsnap_mobile/data/services/app_lock_service.dart';
import 'package:toolsnap_mobile/data/services/biometric_service.dart';
import 'package:toolsnap_mobile/data/services/connectivity_service.dart';
import 'package:toolsnap_mobile/data/services/device_services.dart';
import 'package:toolsnap_mobile/data/services/photo_quality.dart';
import 'package:toolsnap_mobile/data/services/geocoding_service.dart';
import 'package:toolsnap_mobile/data/services/notification_service.dart';
import 'package:toolsnap_mobile/data/services/push_service.dart';
import 'package:toolsnap_mobile/data/services/token_storage.dart';
import 'package:toolsnap_mobile/main.dart';
import 'package:toolsnap_mobile/ui/map/map_screen.dart';
import 'package:toolsnap_mobile/config/strings.dart';
import 'package:go_router/go_router.dart';
import 'package:toolsnap_mobile/routing/routes.dart';

import 'api_contract.dart';

/// PIN-код, з яким тести входять у застосунок.
const testPin = '1234';

const meId = '11111111-1111-1111-1111-111111111111';
const ivanId = '33333333-3333-3333-3333-333333333333';
const drillId = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';
const spareDrillId = 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb';

/// JSON-відповідь у UTF-8, як її віддає ASP.NET Core.
http.Response jsonResponse(Object? body, [int status = 200]) =>
    http.Response.bytes(
      utf8.encode(jsonEncode(body)),
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

/// Відповідь сервера на `auth/login` та `auth/refresh`.
Map<String, Object?> authJson({String access = 'access'}) => {
  'id': meId,
  'fullName': 'Олена Коваль',
  'email': 'olena@example.com',
  'role': 'worker',
  'isActive': true,
  'emailConfirmed': true,
  'accessToken': access,
  'refreshToken': 'new-refresh',
  'companyId': '22222222-2222-2222-2222-222222222222',
};

/// Біометрія з наперед заданою поведінкою — без платформних каналів.
class FakeBiometricService extends BiometricService {
  FakeBiometricService({this.available = false, this.succeeds = true});

  bool available;
  bool succeeds;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<bool> authenticate(String reason) async => succeeds;
}

/// Локальні сповіщення без платформи: запам'ятовує, що заплановано
/// й показано. Обробку натискань успадковує від справжнього сервісу.
class FakeNotificationService extends NotificationService {
  List<DeadlineReminder> scheduled = [];
  final List<String> shown = [];
  bool cleared = false;

  @override
  Future<void> init() async {}

  @override
  Future<void> requestPermission() async {}

  @override
  Future<void> syncDeadlineReminders(
    List<DeadlineReminder> reminders, {
    required String route,
    required String title,
    required String Function(DeadlineReminder) body,
    Duration before = NotificationService.remindBefore,
  }) async {
    scheduled = reminders;
    scheduledBefore = before;
  }

  Duration? scheduledBefore;

  DateTime? sessionReminderAt;

  @override
  Future<void> scheduleSessionReminder(
    DateTime at, {
    required String title,
    required String body,
  }) async => sessionReminderAt = at;

  @override
  Future<void> show({
    required String title,
    required String body,
    required String route,
  }) async => shown.add('$title|$body|$route');

  @override
  Future<void> clear() async => cleared = true;
}

/// FCM без Firebase. З [configured] = false поводиться як збірка
/// без `google-services.json`.
class FakePushService extends PushService {
  FakePushService({this.configured = false}) : super(defaultRoute: '/tools');

  final bool configured;
  final _registrations = StreamController<String>.broadcast();

  /// Імітація повідомлення при відкритому застосунку.
  late void Function(PushMessage message) deliver;

  @override
  bool get ready => configured;

  @override
  Future<void> init({
    required void Function(PushMessage message) onForeground,
    required void Function(String route) onOpen,
  }) async => deliver = onForeground;

  @override
  Stream<String> get registrations =>
      configured ? _registrations.stream : const Stream.empty();

  @override
  Future<void> register() async {
    if (configured) _registrations.add('device-1');
  }
}

/// Мережа, поява якої керується тестом.
/// Піктограма застосунку в пам'яті: без системи, але з тими самими правилами.
class FakeAppIconService implements AppIconService {
  FakeAppIconService({
    this.supported = true,
    this.variant = AppIconVariant.main,
    this.fails = false,
  });

  final bool supported;
  final bool fails;
  AppIconVariant variant;
  final List<AppIconVariant> selected = [];

  @override
  bool get isSupported => supported;

  @override
  Future<AppIconVariant> current() async => variant;

  @override
  Future<void> select(AppIconVariant next) async {
    if (fails) throw PlatformException(code: 'failed');
    selected.add(next);
    variant = next;
  }
}

class FakeConnectivity extends ConnectivityService {
  final _restored = StreamController<void>.broadcast();

  /// Імітація «інтернет з'явився».
  void restore() => _restored.add(null);

  @override
  Stream<void> get restored => _restored.stream;
}

/// Геолокація з наперед заданим результатом.
class FakeGeolocationService extends GeolocationService {
  LocationReading reading = const LocationReading.ok(50.4501, 30.5234);

  @override
  Future<LocationReading> current() async => reading;
}

/// Камера й галерея, що повертають прозорий PNG 1×1.
class FakePhotoPickerService extends PhotoPickerService {
  /// Що не так зі знімком; типово — усе гаразд (піксель 1×1 інакше був би «замалим»).
  PhotoProblem? photoProblem;

  @override
  Future<PhotoProblem?> problem(PickedPhoto photo) async => photoProblem;

  static final _pixel = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAE'
    'hQGAhKmMIQAAAABJRU5ErkJggg==',
  );

  /// Що «побачить» сканер QR; `null` — сканування закрили.
  String? qr;

  @override
  Future<String?> scanQr(BuildContext context) async => qr;

  /// Знімок, що чекає від системної камери після перезапуску.
  List<PickedPhoto> lostPhotos = [];

  @override
  Future<List<PickedPhoto>> lost() async => lostPhotos;

  @override
  Future<void> sweep() async {}

  /// Підписи, з якими відкривали власну камеру, і чи була на ній рамка.
  final outlines = <String>[];
  final framed = <bool>[];

  @override
  Future<PickedPhoto?> withOutline(
    BuildContext context,
    String outline,
    String label, {
    bool vehicle = false,
  }) {
    outlines.add(label);
    framed.add(showOutlines());
    return fromCamera();
  }

  /// Камера чи галерея недоступні: наприклад, немає дозволу.
  bool denied = false;

  void _check() {
    if (denied) throw PlatformException(code: 'camera_access_denied');
  }

  @override
  Future<PickedPhoto?> fromCamera() async {
    _check();
    return PickedPhoto(name: 'camera.jpg', bytes: _pixel);
  }

  @override
  Future<List<PickedPhoto>> fromGallery() async {
    _check();
    return [
      PickedPhoto(name: 'one.jpg', bytes: _pixel),
      PickedPhoto(name: 'two.png', bytes: _pixel),
    ];
  }
}

/// Підроблений сервер ToolSnap зі станом у пам'яті.
///
/// Користувач «Олена» тримає один прострочений перфоратор; правильний
/// пароль — `secret`. Формати відповідей зняті з живого API.
class FakeServer {
  /// Поля місця інструмента поверх типових: чужий на руках, позначка тощо.
  final Map<String, Map<String, Object?>> toolPlaces = {};

  /// Перевірки фото, що чекають рішення, і самі рішення: (id, підтверджено, примітка).
  final List<Map<String, Object?>> photoChecks = [];
  final List<(String, bool, String?)> photoDecisions = [];

  /// Колега вже вирішив: сервер відповідає 409.
  bool photoCheckDecided = false;

  /// Режим презентації: номери людей міняються після скидання.
  int showcaseRound = 1;

  /// Сервер більше не пускає в режим: власник сесії не розробник.
  bool showcaseClosed = false;
  final List<Map<String, Object?>> showcaseActions = [];

  /// Запити, що прийшли із заголовком презентації, і без нього (крім входу).
  final List<String> showcaseCalls = [];
  final List<String> realCalls = [];

  Map<String, Object?> get _showcase => {
    'createdAt': '2026-12-22T10:00:00Z',
    'users': [
      {
        'id': 'boss-$showcaseRound',
        'fullName': 'Олена Ковальчук',
        'role': 'owner',
      },
      {
        'id': 'show-$showcaseRound',
        'fullName': 'Андрій Мельник',
        'role': 'worker',
      },
    ],
  };

  http.Response _showcaseSync(String person, Map<String, Object?> body) {
    final sent = (body['actions']! as List<Object?>)
        .cast<Map<String, Object?>>();
    showcaseActions.addAll(sent);
    return jsonResponse({
      'cursor': 1,
      'full': true,
      'results': [
        for (final a in sent) {'id': a['id'], 'status': 'applied'},
      ],
      'subscription': {
        ...subscription,
        'state': 'active',
        'modules': <String>[],
      },
      'changed': {
        ..._snapshot(),
        'tools': [
          {
            ..._tool('show-tool', 'SHOW-1', 700),
            'holderId': person,
            'takenLocationId': 'loc-1',
          },
        ],
        'assignments': const <Object?>[],
      },
      'deleted': const <String, Object?>{},
    });
  }

  /// Позначки, з якими телефон приходив по зміни; `null` — просив усе.
  final List<Object?> syncCursors = [];

  static Map<String, Object?> _tool(String id, String serial, double price) => {
    'id': id,
    'toolTypeId': 'type-1',
    'brandId': 'brand-1',
    'modelId': 'model-1',
    'serialNumber': serial,
    'toolStatusId': 'status-1',
    'price': price,
    'createdAt': '2026-03-24T11:50:21.143352+00:00',
  };

  /// Усі інструменти компанії: перфоратор на руках і вільний запасний.
  final Map<String, Map<String, Object?>> _tools = {
    drillId: _tool(drillId, 'BSH-0013', 7400),
    spareDrillId: _tool(spareDrillId, 'BSH-0099', 5000),
  };

  /// У компанії лишається один інструмент цієї моделі, і він вільний.
  void onlyOneDrill() {
    _tools.removeWhere((id, _) => id != drillId);
    held.clear();
  }

  /// Невирішені репорти про пошкодження.
  final List<Map<String, Object?>> damageReports = [];

  /// Вхід тимчасово заблоковано після невдач.
  bool loginLocked = false;

  /// Кличка, задана адміністратором.
  void nickname(String id, String value) => _tools[id]!['nickname'] = value;

  /// Інструменти, які користувач зараз тримає.
  final Set<String> held = {drillId};

  /// Історія «взяв / повернув» користувача.
  final List<Map<String, Object?>> assignments = [
    {
      'id': 'as-1',
      'toolId': drillId,
      'userId': meId,
      'takenAt': '2026-09-07T11:50:21.143352Z',
      'returnedAt': null,
      'dueAt': null,
      'isOverdue': false,
    },
  ];

  // ------------------------------------------------------- транспорт

  static Map<String, Object?> _vehicle(String id, String plate) => {
    'id': id,
    'vehicleModelId': 'vm-1',
    'plateNumber': plate,
    'vin': 'VIN$id',
    'yearMade': 2020,
    'price': 2500000.0,
  };

  /// Транспорт компанії: перший — на руках у користувача, другий вільний,
  /// третій тримає Іван.
  final Map<String, Map<String, Object?>> vehicles = {
    'v-1': _vehicle('v-1', 'AA1247OP'),
    'v-2': _vehicle('v-2', 'KA5521BX'),
    'v-3': _vehicle('v-3', 'BC0001AA'),
  };

  final List<Map<String, Object?>> vehicleAssignments = [
    {
      'id': 'va-1',
      'vehicleId': 'v-1',
      'userId': meId,
      'takenLocationId': 'loc-1',
      'returnedLocationId': null,
      'takenAt': '2026-11-10T08:00:00Z',
      'returnedAt': null,
      'dueAt': null,
      'isOverdue': false,
    },
    {
      'id': 'va-2',
      'vehicleId': 'v-3',
      'userId': ivanId,
      'takenLocationId': 'loc-1',
      'returnedLocationId': null,
      'takenAt': '2026-11-10T08:00:00Z',
      'returnedAt': null,
      'dueAt': null,
      'isOverdue': false,
    },
  ];

  /// Призначення, до яких надійшло фото пошкодження.
  final List<String> damagePhotos = [];

  /// Дії, які телефон надіслав синхронізацією.
  final List<Map<String, Object?>> actions = [];

  /// Типи надісланих дій по порядку.
  List<String> get actionTypes => [
    for (final a in actions) a['type']! as String,
  ];

  /// Параметри останньої дії такого типу.
  Map<String, Object?> data(String type) =>
      actions.lastWhere((a) => a['type'] == type)['data']!
          as Map<String, Object?>;

  /// Файли останньої дії такого типу: `receipt image/jpeg`.
  List<String> files(String type) => [
    for (final f
        in actions.lastWhere((a) => a['type'] == type)['files']!
            as List<Object?>)
      '${(f! as Map)['kind']} ${(f as Map)['contentType']}',
  ];

  /// Немає мережі: кожен запит падає, як при вимкненому інтернеті.
  bool offline = false;

  /// Тип дії → причина, з якою сервер її відхиляє.
  final Map<String, String> rejections = {};

  /// Коди тих самих відмов: за кодом застосунок показує власний текст.
  final Map<String, String> rejectionCodes = {};

  /// Роль, яку щойно змінили в панелі: старий токен уже не діє, новий несе цю роль.
  String? newRole;

  /// Типи дій, через які старий сервер відповідає 400 на весь `POST sync`.
  final Set<String> batchBreakers = {};

  /// Сервер відповідає 400 на кожен `POST sync`, навіть порожній.
  bool refusesEverySync = false;

  /// Скільки разів телефон синхронізувався.
  int syncs = 0;

  /// Працівника чи пристрій вимкнено: токени більше не діють.
  bool disabled = false;

  /// Стан підписки, який віддає сервер: demo, active, grace, restricted.
  String subscriptionState = 'active';

  /// Рішення щодо запитів входу в панель: approve / deny.
  final List<String> adminLoginDecisions = [];

  /// Кінець оплаченого періоду, який бачить застосунок.
  String subscriptionEnds = '2027-01-01T00:00:00Z';

  /// Чи проходить оплата.
  bool paymentWorks = true;

  Map<String, Object?> get subscription => {
    'state': subscriptionState,
    'activeUntil': subscriptionState == 'demo' ? null : subscriptionEnds,
    'restrictedFrom': subscriptionState == 'demo'
        ? null
        : '2027-01-31T00:00:00Z',
    'currency': 'UAH',
    'plans': [
      {'period': 'month', 'price': 300},
      {'period': 'quarter', 'price': 800},
      {'period': 'year', 'price': 3000},
    ],
    'adminPanelUrl': subscriptionState == 'demo'
        ? null
        : 'https://admin.example.test',
    'modules': subscriptionState == 'demo' ? const <String>[] : modules,
  };

  /// Увімкнені модулі компанії.
  List<String> modules = [];

  /// Зміни працівника (модуль «Робочий час»).
  final List<Map<String, Object?>> workShifts = [];

  /// Фотозвіти працівника (модуль «Фотозвіт»).
  final List<Map<String, Object?>> workReports = [];

  /// Відкриті оренди компанії (модуль «Оренда»).
  final List<Map<String, Object?>> rentals = [];

  /// Сесія просто закінчилась: потрібен новий вхід.
  bool expired = false;

  /// Що телефон віддав на перегляд замість виконання.
  List<Map<String, Object?>> reviewed = [];

  final List<Map<String, Object?>> vehicleTransfers = [];
  final List<Map<String, Object?>> fuelLogs = [];

  bool _vehicleBusy(String vehicleId) => vehicleAssignments.any(
    (a) => a['vehicleId'] == vehicleId && a['returnedAt'] == null,
  );

  Map<String, Object?> vehicleTransfer({
    required String id,
    required String vehicleId,
    required String from,
    required String to,
    String status = 'Pending',
  }) => {
    'id': id,
    'vehicleAssignmentId': 'va-1',
    'vehicleId': vehicleId,
    'fromUserId': from,
    'toUserId': to,
    'status': status,
    'initiatedAt': '2026-11-12T11:50:21.143352Z',
    'respondedAt': null,
  };

  /// Підтверджені адміністратором борги користувача.
  final List<Map<String, Object?>> liabilities = [];

  Map<String, Object?> liability({
    required String id,
    num amount = 740,
    String status = 'Damaged',
    String? note,
  }) => {
    'id': id,
    'toolId': drillId,
    'status': status,
    'isDebt': status == 'Damaged' || status == 'Lost',
    'priceAtAssignment': 7400,
    'compensationAmount': amount,
    'note': note,
    'damageNote': 'Тріснув корпус',
    'createdAt': '2026-11-14T09:00:00Z',
    'claim': null,
  };

  /// Передачі, які бачить поточний користувач.
  final List<Map<String, Object?>> transfers = [];

  /// Журнал запитів, що змінюють дані: `PATCH /tool-transfers/x/accept`.
  final List<String> writes = [];

  /// Тіла останніх JSON-запитів запису за шляхом.
  final Map<String, Map<String, Object?>> bodies = {};

  /// Термін повернення перфоратора на руках.
  String? drillDueAt = '2026-09-12T11:50:21.143352Z';

  static Map<String, Object?> _location(
    String id,
    String name,
    double latitude,
    double longitude, {
    String? address,
    bool isActive = true,
  }) => {
    'id': id,
    'name': name,
    'locationTypeId': 'lt-1',
    'address': address,
    'latitude': latitude,
    'longitude': longitude,
    'isActive': isActive,
    'createdAt': '2026-09-12T17:39:47.71986Z',
  };

  /// Імітація збою сервера на списку локацій.
  bool failLocations = false;

  /// Локації компанії для карти.
  List<Map<String, Object?>> locations = [
    _location(
      'loc-1',
      'Головний склад',
      50.4501,
      30.5234,
      address: 'вул. Складська, 1',
    ),
    _location('loc-2', 'Об\'єкт «Лівий берег»', 50.4530, 30.5270),
    _location('loc-3', 'Закритий склад', 50.40, 30.50, isActive: false),
  ];

  /// Чи є локація в радіусі 50 м від користувача.
  bool locationNearby = true;

  /// Що «розпізнає» Gemini.
  List<Map<String, Object?>> detections = [
    {
      'toolType': 'Перфоратор',
      'brand': 'BOSCH',
      'model': 'GBH 180',
      'confidence': 0.92,
      'redFlagged': false,
    },
  ];

  /// Заголовки `Content-Type` завантажених файлів.
  final List<String> uploads = [];

  /// Сервер із чергою розпізнавання: POST detect відповідає 202 з `jobId`, а статус
  /// по черзі береться з [jobStatuses] (останній повторюється).
  bool detectionQueue = false;

  /// Денний ліміт вичерпано: POST detect відповідає 429.
  bool detectionLimit = false;

  /// Статуси `GET detection-jobs/job-1` по черзі.
  List<String> jobStatuses = ['processing', 'succeeded'];

  /// Скільки разів застосунок питав статус.
  int jobPolls = 0;

  /// Завдання, які застосунок скасував на сервері.
  final List<String> cancelledJobs = [];

  /// Правильний поточний пароль для `change-password`.
  String password = 'secret';

  /// Працівник щойно створений: пароль тимчасовий, пошти немає.
  bool temporaryPassword = false;

  Map<String, Object?> transfer({
    required String id,
    required String from,
    required String to,
    String status = 'Pending',
    String toolId = drillId,
  }) => {
    'id': id,
    'toolId': toolId,
    'toolAssignmentId': 'as-1',
    'fromUserId': from,
    'toUserId': to,
    'status': status,
    'initiatedAt': '2026-09-12T11:50:21.143352Z',
    'respondedAt': null,
  };

  Future<http.Response> handle(http.Request request) async {
    final response = await _answer(request);
    // Підробка не має розходитися зі справжнім API: інакше тест зелений, а застосунок зламано.
    final json = response.headers['content-type']?.contains('json') ?? false;
    if (json && response.statusCode < 300) {
      final errors = contractErrors(
        request.method,
        request.url.path,
        jsonDecode(utf8.decode(response.bodyBytes)),
      );
      // Виняток тут застосунок сприйняв би як збій мережі, тому тест падає в кінці.
      if (errors.isNotEmpty) addTearDown(() => fail(errors.join('\n')));
    }
    return response;
  }

  Future<http.Response> _answer(http.Request request) async {
    final path = request.url.path;
    if (offline) throw http.ClientException('offline');
    // Multipart-тіло (завантаження фото) JSON-ом не є.
    final isJson =
        request.headers['content-type']?.contains('application/json') ?? false;
    final body = isJson
        ? jsonDecode(request.body) as Map<String, Object?>
        : const <String, Object?>{};
    if (isJson) bodies[path] = body;
    if (request.method != 'GET' &&
        !path.startsWith('/auth/') &&
        path != '/sync') {
      writes.add('${request.method} $path');
    }

    final person = request.headers['x-showcase-user'];
    if (!path.startsWith('/auth/')) {
      (person == null ? realCalls : showcaseCalls).add(
        '${request.method} $path',
      );
    }

    // Токен доступу вимкненого пристрою вже не приймається.
    if ((disabled || expired) && path == '/sync') {
      return http.Response('', 401);
    }

    if (newRole != null &&
        path == '/sync' &&
        request.headers['authorization'] == 'Bearer access') {
      return http.Response('', 401);
    }

    // Керує режимом лише власник сесії: від імені вигаданого працівника — 403.
    if (path.startsWith('/showcase') &&
        (person?.startsWith('show-') ?? false)) {
      return http.Response('', 403);
    }
    if (path == '/showcase/reset') showcaseRound++;
    if (path == '/showcase' || path == '/showcase/reset') {
      return jsonResponse(_showcase);
    }
    if (person != null) {
      if (showcaseClosed || !person.endsWith('-$showcaseRound')) {
        return http.Response('{"code":"showcase_ended"}', 409);
      }
      if (path == '/sync') return _showcaseSync(person, body);
    }

    switch ((request.method, path)) {
      case ('POST', '/auth/refresh'):
        if (disabled) return http.Response('', 403);
        return expired
            ? http.Response('', 401)
            : jsonResponse({
                ...authJson(access: 'refreshed'),
                'role': ?newRole,
              });
      case ('POST', '/sync/review'):
        reviewed = [
          for (final a in body['actions']! as List<Object?>)
            a! as Map<String, Object?>,
        ];
        return http.Response('', 204);
      case ('POST', '/auth/admin-login/lookup'):
        if (subscriptionState == 'demo') return http.Response('', 402);
        if (body['code'] != '123456') return http.Response('', 404);
        return jsonResponse({
          'requestId': 'req-1',
          'browser': 'Chrome · Windows',
          'requestedAt': DateTime.now().toUtc().toIso8601String(),
          'expiresAt': DateTime.now()
              .toUtc()
              .add(const Duration(minutes: 2))
              .toIso8601String(),
        });
      case ('POST', '/auth/admin-login/req-1/approve') ||
          ('POST', '/auth/admin-login/req-1/deny'):
        adminLoginDecisions.add(path.split('/').last);
        return http.Response('', 204);
      case ('GET', '/subscription'):
        return jsonResponse(subscription);
      case ('POST', '/subscription/pay'):
        if (!paymentWorks) return http.Response('', 503);
        subscriptionState = 'active';
        return jsonResponse(subscription);
      case ('POST', '/sync'):
        return _sync(body);
      case ('POST', '/auth/login'):
        if (loginLocked) return http.Response('', 429);
        if (body['password'] != password) return http.Response('', 401);
        return jsonResponse(
          temporaryPassword
              ? {
                  ...authJson(),
                  'email': null,
                  'username': 'olena.k',
                  'mustChangePassword': true,
                }
              : authJson(),
        );
      case ('POST', '/auth/register'):
        if (body['email'] == 'taken@example.com') return http.Response('', 409);
        return jsonResponse({
          ...authJson(),
          'fullName': body['fullName'],
          'email': body['email'],
          'role': 'owner',
        }, 201);
      case ('POST', '/auth/revoke'):
        return http.Response('', 200);
      case ('GET', '/photo-checks'):
        return jsonResponse(photoChecks);
      case ('PATCH', final decide) when decide.startsWith('/photo-checks/'):
        if (photoCheckDecided) {
          return jsonResponse({'code': 'photo_check_decided'}, 409);
        }
        final id = decide.split('/')[2];
        photoDecisions.add((
          id,
          body['confirmed']! as bool,
          body['note'] as String?,
        ));
        final check = photoChecks.firstWhere((c) => c['id'] == id);
        photoChecks.remove(check);
        return jsonResponse(check);
      case ('GET', '/photos-for-detection/session/before-session/files') ||
          ('GET', '/photos-for-detection/session/after-session/files') ||
          ('GET', '/photos-for-detection/session/damage-session/files'):
        return jsonResponse([
          {
            'fileName': 'damage.png',
            'contentBase64':
                'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAE'
                'hQGAhKmMIQAAAABJRU5ErkJggg==',
          },
        ]);
      case ('GET', '/tool-photos/file'):
        return http.Response('', 404);
      case ('GET', '/action-types/by-title/take') ||
          ('GET', '/action-types/by-title/return'):
        return jsonResponse({'id': 'action-1', 'title': path.split('/').last});
      case ('POST', '/photo-sessions'):
        return jsonResponse({
          'id': 'session-1',
          'latitude': body['latitude'],
          'longitude': body['longitude'],
          'actionTypeId': body['actionTypeId'],
          'createdAt': '2026-11-14T08:00:00+00:00',
        }, 201);
      case ('POST', '/photos-for-detection'):
        // Тип файлу стоїть у заголовку частини multipart. Тіло містить
        // байти зображення, тому читаємо його як latin1, а не UTF-8.
        final raw = latin1.decode(request.bodyBytes);
        uploads.add(RegExp(r'content-type: (image/\w+)').firstMatch(raw)![1]!);
        return jsonResponse({'id': 'photo-${uploads.length}'}, 201);
      case ('POST', '/photos-for-detection/detect/session-1'):
        if (detectionLimit) {
          return jsonResponse({
            'error': 'Денний ліміт розпізнавань вичерпано.',
          }, 429);
        }
        if (detectionQueue) {
          return jsonResponse({'jobId': 'job-1', 'status': 'queued'}, 202);
        }
        return jsonResponse({'detections': detections, 'detection': '{}'});
      case ('PATCH', '/detection-jobs/job-1/cancel'):
        cancelledJobs.add('job-1');
        return jsonResponse({
          'id': 'job-1',
          'status': 'cancelled',
          'cancelled': true,
        });
      case ('GET', '/detection-jobs/job-1'):
        final status =
            jobStatuses[jobPolls < jobStatuses.length
                ? jobPolls
                : jobStatuses.length - 1];
        jobPolls++;
        return jsonResponse({
          'id': 'job-1',
          'status': status,
          'detections': status == 'succeeded' ? detections : null,
        });
      case ('PATCH', '/users/$meId/fcm-token'):
        return jsonResponse(const <String, Object?>{});
      case ('PATCH', '/users/$meId/change-password'):
        if (body['currentPassword'] != password) return http.Response('', 400);
        password = body['newPassword']! as String;
        return jsonResponse(const <String, Object?>{});
    }
    return http.Response('unexpected ${request.method} $path', 500);
  }

  // ------------------------------------------------------- синхронізація

  http.Response _sync(Map<String, Object?> body) {
    if (failLocations) return http.Response('', 500);
    final broken = (body['actions']! as List<Object?>).any(
      (a) => batchBreakers.contains((a! as Map)['type']),
    );
    if (broken || refusesEverySync) {
      return http.Response(
        jsonEncode({'code': 'file_not_image', 'message': 'x'}),
        400,
      );
    }
    syncs++;
    syncCursors.add(body['cursor']);
    final results = <Map<String, Object?>>[];
    for (final entry in body['actions']! as List<Object?>) {
      final action = entry! as Map<String, Object?>;
      // Попередня дія серверу невідома — ця чекає, як і на справжньому сервері.
      if (action['dependsOn'] case final dependsOn?
          when !actions.any((a) => a['id'] == dependsOn)) {
        results.add({'id': action['id'], 'status': 'retry'});
        continue;
      }
      actions.add(action);
      final type = action['type']! as String;
      final error = rejections[type] ?? _apply(action);
      results.add({
        'id': action['id'],
        'status': error == null ? 'applied' : 'rejected',
        'error': error,
        'code': error == null ? null : rejectionCodes[type],
      });
    }
    return jsonResponse({
      'cursor': syncs,
      'full': true,
      'results': results,
      'subscription': subscription,
      'changed': _snapshot(),
      'deleted': const <String, Object?>{},
    });
  }

  static const _now = '2026-11-14T09:00:00Z';

  /// Виконує дію над станом; повертає причину відмови або `null`.
  String? _apply(Map<String, Object?> action) {
    final data = action['data']! as Map<String, Object?>;
    final id = action['id']! as String;
    final toolId = data['toolId'] as String?;
    final vehicleId = data['vehicleId'] as String?;
    switch (action['type']) {
      case 'tool.take':
        held.add(toolId!);
        assignments.add({
          'id': 'as-${assignments.length + 1}',
          'toolId': toolId,
          'userId': meId,
          'takenAt': _now,
          'returnedAt': null,
          'dueAt': data['dueAt'],
          'isOverdue': false,
        });
      case 'tool.return':
        final assignment = assignments.lastWhere(
          (a) => a['toolId'] == toolId && a['returnedAt'] == null,
        );
        assignment['returnedAt'] = _now;
        held.remove(toolId);
        if (data['damaged'] == true) {
          assignment['isDamaged'] = true;
          assignment['damageNote'] = data['damageNote'];
          final files = action['files']! as List<Object?>;
          if (files.any((f) => (f! as Map)['kind'] == 'damage')) {
            damagePhotos.add(assignment['id']! as String);
          }
        }
      case 'tool.transfer':
        transfers.add(
          transfer(
            id: id,
            from: meId,
            to: data['toUserId']! as String,
            toolId: toolId!,
          ),
        );
      case 'transfer.accept' || 'transfer.reject' || 'transfer.cancel':
        final target = transfers.firstWhere(
          (t) => t['id'] == (data['transferId'] ?? action['dependsOn']),
        );
        target['status'] = _status(action['type']! as String);
      case 'vehicle.take':
        // Як справжній сервер: зайнятий транспорт узяти не можна.
        if (_vehicleBusy(vehicleId!)) return 'Техніку вже взято.';
        vehicleAssignments.add({
          'id': 'va-${vehicleAssignments.length + 1}',
          'vehicleId': vehicleId,
          'userId': meId,
          'takenAt': _now,
          'returnedAt': null,
          'dueAt': data['dueAt'],
          'isOverdue': false,
        });
      case 'vehicle.return':
        vehicleAssignments.lastWhere(
          (a) => a['vehicleId'] == vehicleId && a['returnedAt'] == null,
        )['returnedAt'] = _now;
      case 'vehicle.transfer':
        vehicleTransfers.add(
          vehicleTransfer(
            id: id,
            vehicleId: vehicleId!,
            from: meId,
            to: data['toUserId']! as String,
          ),
        );
      case 'vehicleTransfer.accept' ||
          'vehicleTransfer.reject' ||
          'vehicleTransfer.cancel':
        final target = vehicleTransfers.firstWhere(
          (t) => t['id'] == (data['transferId'] ?? action['dependsOn']),
        );
        target['status'] = _status(action['type']! as String);
      case 'fuel.add':
        fuelLogs.add({
          'id': 'fl-${fuelLogs.length + 1}',
          'vehicleId': vehicleId,
          'userId': meId,
          'fuelKind': data['fuelKind'],
          'liters': data['liters'],
          'amount': data['amount'],
          'usageAtEvent': data['usage'],
          'status': 'Pending',
          'note': data['note'],
          'fueledAt': _now,
        });
      case 'liability.claim':
        liabilities.firstWhere(
          (l) => l['id'] == data['liabilityId'],
        )['claim'] = {
          'id': 'claim-1',
          'status': 'Pending',
          'description': data['description'],
          'submittedAt': '2026-11-15T09:00:00Z',
          'resolutionNote': null,
          'fileName': data['fileName'],
        };
      case 'shift.start':
        if (workShifts.any((s) => s['endedAt'] == null)) {
          return 'Зміна вже відкрита.';
        }
        workShifts.add({
          'id': 'ws-${workShifts.length + 1}',
          'userId': meId,
          'locationId': data['locationId'],
          'startedAt': action['occurredAt'],
          'endedAt': null,
          'breaks': <Map<String, Object?>>[],
          'workedMinutes': 0,
          'needsReview': false,
        });
      case 'shift.end' || 'break.start' || 'break.end':
        final open = workShifts.where((s) => s['endedAt'] == null).firstOrNull;
        if (open == null) return 'Відкритої зміни немає.';
        final breaks = open['breaks']! as List<Map<String, Object?>>;
        final at = action['occurredAt'];
        switch (action['type']) {
          case 'shift.end':
            open['endedAt'] = at;
            for (final b in breaks) {
              b['endedAt'] ??= at;
            }
          case 'break.start':
            breaks.add({'startedAt': at, 'endedAt': null});
          case 'break.end':
            breaks.last['endedAt'] = at;
        }
      case 'report.create':
        final photos = (action['files']! as List<Object?>).length;
        if (photos == 0) return 'Додайте від 1 до 10 фото.';
        workReports.add({
          'id': 'wr-${workReports.length + 1}',
          'userId': meId,
          'locationId': data['locationId'],
          'occurredAt': action['occurredAt'],
          'note': data['note'],
          'status': 'submitted',
          'photos': [
            for (var i = 0; i < photos; i++) {'id': 'ph-$i', 'position': i},
          ],
          'toolIds': data['toolIds'] ?? const <Object?>[],
          'comments': <Map<String, Object?>>[],
        });
      case 'rental.handover' || 'rental.return':
        final item = rentals
            .expand((r) => r['items']! as List<Map<String, Object?>>)
            .firstWhere((i) => i['id'] == data['rentalItemId']);
        if (action['type'] == 'rental.handover') {
          item['handedOverAt'] = action['occurredAt'];
        } else {
          if (data['damaged'] == true &&
              ((data['damageNote'] as String?) ?? '').isEmpty) {
            return 'Опишіть пошкодження.';
          }
          item['returnedAt'] = action['occurredAt'];
          item['isDamaged'] = data['damaged'];
        }
      case 'report.comment':
        final report = workReports.firstWhere(
          (r) => r['id'] == data['reportId'],
        );
        (report['comments']! as List<Map<String, Object?>>).add({
          'id': 'c-${DateTime.now().microsecondsSinceEpoch}',
          'authorName': 'Я',
          'text': data['note'],
          'createdAt': _now,
        });
    }
    return null;
  }

  static String _status(String type) => switch (type.split('.').last) {
    'accept' => 'Accepted',
    'reject' => 'Rejected',
    _ => 'Cancelled',
  };

  Map<String, Object?> _snapshot() {
    bool mine(Map<String, Object?> t) =>
        t['fromUserId'] == meId || t['toUserId'] == meId;
    return {
      'toolTypes': [
        {'id': 'type-1', 'title': 'перфоратор'},
      ],
      'brands': [
        {'id': 'brand-1', 'title': 'bosch'},
      ],
      'models': [
        {
          'id': 'model-1',
          'title': 'bosch gbh 180',
          'brandId': 'brand-1',
          'toolTypeId': 'type-1',
          'isGeneric': false,
        },
      ],
      'vehicleBrands': [
        {'id': 'vb-1', 'title': 'man'},
      ],
      'vehicleCategories': [
        {'id': 'vc-1', 'title': 'самоскид', 'usageUnit': 'Kilometers'},
      ],
      'vehicleModels': [
        {
          'id': 'vm-1',
          'title': 'man tgs',
          'vehicleBrandId': 'vb-1',
          'vehicleCategoryId': 'vc-1',
          'isGeneric': false,
        },
      ],
      'locations': [
        for (final l in locations)
          // «Поруч нічого немає» — усі локації далеко.
          locationNearby ? l : {...l, 'latitude': 10.0},
      ],
      'users': [
        for (final (id, name, active) in [
          (meId, 'Олена Коваль', true),
          (ivanId, 'Іван Петренко', true),
          (
            '44444444-4444-4444-4444-444444444444',
            'Звільнений Працівник',
            false,
          ),
        ])
          {'id': id, 'fullName': name, 'isActive': active},
      ],
      'tools': [
        for (final tool in _tools.values)
          {
            ...tool,
            'holderId': held.contains(tool['id']) ? meId : null,
            ...?toolPlaces[tool['id']],
          },
        // Два інструменти іншого типу лежать на головному складі.
        for (final id in ['tool-9', 'tool-8'])
          {
            ..._tool(id, id, 100),
            'toolTypeId': 'type-other',
            'modelId': 'model-other',
            'holderId': null,
            'locationId': 'loc-1',
          },
      ],
      'damageReports': damageReports,
      'assignments': [
        for (final a in assignments)
          // Термін перфоратора тести змінюють через [drillDueAt].
          a['id'] == 'as-1' ? {...a, 'dueAt': drillDueAt} : a,
      ],
      'transfers': [
        for (final t in transfers)
          if (mine(t)) t,
      ],
      'liabilities': liabilities,
      'vehicles': [
        for (final v in vehicles.values)
          {
            ...v,
            'holderId': vehicleAssignments
                .where(
                  (a) => a['vehicleId'] == v['id'] && a['returnedAt'] == null,
                )
                .firstOrNull?['userId'],
            'photoId': null,
          },
      ],
      'vehicleAssignments': [
        for (final a in vehicleAssignments)
          if (a['userId'] == meId) a,
      ],
      'vehicleTransfers': [
        for (final t in vehicleTransfers)
          if (mine(t)) t,
      ],
      'fuelLogs': [
        for (final log in fuelLogs)
          if (log['userId'] == meId) log,
      ],
      'rentals': [
        for (final rental in rentals)
          {
            ...rental,
            'items': [
              for (final i in rental['items']! as List<Object?>)
                {...i! as Map<String, Object?>},
            ],
          },
      ],
      'workReports': [
        for (final report in workReports)
          {
            ...report,
            'comments': [
              for (final c in report['comments']! as List<Object?>)
                {...c! as Map<String, Object?>},
            ],
          },
      ],
      'workShifts': [
        for (final shift in workShifts)
          // Копія: телефон не повинен бачити наступних змін списку перерв.
          {
            ...shift,
            'breaks': [
              for (final b in shift['breaks']! as List<Object?>)
                {...b! as Map<String, Object?>},
            ],
          },
      ],
    };
  }
}

/// Збирає весь застосунок поверх [server] і чекає перший екран.
Future<void> pumpApp(
  WidgetTester tester, {
  required FakeServer server,
  required BiometricService biometrics,
  GeolocationService? geolocation,
  NotificationService? notifications,
  PushService? push,
  GeocodingService? geocoding,
  LocalDatabase? database,
  FakeConnectivity? connectivity,
  AppIconService? appIcons,
  bool phoneSurface = true,
  bool autoPin = true,
  FakePhotoPickerService? photos,
  DateTime Function()? clock,
  Widget Function(Widget app)? wrap,
}) async {
  // Екран телефона (411×914 логічних пікселів) замість типових 800×600.
  if (phoneSurface) {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
  }

  const tokens = TokenStorage();
  final prefs = await SharedPreferences.getInstance();
  final api = ApiClient(
    baseUrl: 'http://api.test',
    tokens: tokens,
    httpClient: MockClient(server.handle),
  );
  final auth = AuthRepository(
    api: api,
    tokens: tokens,
    prefs: prefs,
    biometrics: biometrics,
    lock: const AppLockService(),
  );
  // PIN обов'язковий. Тести інших екранів стартують зі збереженою сесією,
  // уже створеним PIN-кодом [testPin] і відкритим застосунком.
  const lock = AppLockService();
  if (autoPin &&
      prefs.getString('current_user') != null &&
      !await lock.hasPin()) {
    await lock.setPin(testPin);
  }
  await auth.restore();
  if (autoPin && auth.status == AuthStatus.locked) {
    await auth.unlockWithPin(testPin);
  }

  final app = MultiProvider(
    providers: buildProviders(
      api: api,
      auth: auth,
      prefs: prefs,
      geolocation: geolocation ?? FakeGeolocationService(),
      photoPicker: photos ?? FakePhotoPickerService(),
      notifications: notifications ?? FakeNotificationService(),
      push: push ?? FakePushService(),
      mapTiles: const MapTileSource(null),
      geocoding:
          geocoding ??
          GeocodingService(
            client: MockClient((_) async => http.Response('[]', 200)),
          ),
      database: database ?? LocalDatabase.inMemory(),
      connectivity: connectivity ?? FakeConnectivity(),
      appIcons: appIcons ?? FakeAppIconService(),
    ),
    child: ToolSnapApp(clock: clock ?? DateTime.now),
  );
  await tester.pumpWidget(wrap?.call(app) ?? app);
  await tester.pumpAndSettle();
}

/// Відкриває бічне меню й переходить на екран [title].
Future<void> openFromDrawer(WidgetTester tester, String title) async {
  Future<void> tap(Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  // Черга — значок угорі; решта пунктів — у боковому меню, частина з них вкладками.
  if (title == S.menuQueue) {
    // Значка немає, коли черга порожня: тоді відкриваємо екран маршрутом.
    final icon = find.byTooltip(S.menuQueue);
    if (icon.evaluate().isNotEmpty) return tap(icon);
    GoRouter.of(tester.element(find.byType(Scaffold).first)).go(Routes.queue);
    await tester.pumpAndSettle();
    return;
  }

  await tap(find.byTooltip('Відкрити меню навігації'));
  Future<void> item(String label) => tap(find.widgetWithText(ListTile, label));
  Future<void> tab(String label) =>
      tap(find.descendant(of: find.byType(TabBar), matching: find.text(label)));

  if (title == S.menuProfile) {
    return tap(find.byKey(const ValueKey('profile-card')));
  }
  if (title == S.menuTransfers) {
    await item(S.menuMyTools);
    return tab(S.menuTransfers);
  }
  if (title == S.menuHistory) return item(S.menuHistoryDebts);
  if (title == S.menuLiability) {
    await item(S.menuHistoryDebts);
    return tab(S.tabDebts);
  }
  if (title == S.menuWorkTime || title == S.menuWorkReports) {
    await item(S.menuWork);
    final inTabs = find.descendant(
      of: find.byType(TabBar),
      matching: find.text(title),
    );
    if (inTabs.evaluate().isNotEmpty) await tab(title);
    return;
  }
  if (title == S.menuAdminLogin || title == S.menuSubscription) {
    await tap(find.byKey(const ValueKey('profile-card')));
    final target = find.widgetWithText(ListTile, title);
    await tester.scrollUntilVisible(
      target,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    return tap(target);
  }
  await item(title);
}

/// Прокручує до віджета (тестове вікно низьке) і натискає його.
Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    // Списки ліниві: віджет поза екраном ще не збудований, тому гортаємо.
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find.byType(Scrollable).first,
    );
  } else {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
  }
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Вводить PIN-код на екранній клавіатурі.
Future<void> enterPin(WidgetTester tester, String pin) async {
  for (final digit in pin.split('')) {
    await tester.tap(find.byKey(ValueKey('pin-$digit')));
    await tester.pump();
  }
  await tester.pumpAndSettle();
}
