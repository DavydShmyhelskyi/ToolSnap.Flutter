import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/data/models/detection_models.dart';
import 'package:toolsnap_mobile/data/repositories/auth_repository.dart';
import 'package:toolsnap_mobile/data/services/api_client.dart';
import 'package:toolsnap_mobile/data/services/app_lock_service.dart';
import 'package:toolsnap_mobile/data/services/biometric_service.dart';
import 'package:toolsnap_mobile/data/services/device_services.dart';
import 'package:toolsnap_mobile/data/services/geocoding_service.dart';
import 'package:toolsnap_mobile/data/services/notification_service.dart';
import 'package:toolsnap_mobile/data/services/push_service.dart';
import 'package:toolsnap_mobile/data/services/token_storage.dart';
import 'package:toolsnap_mobile/main.dart';
import 'package:toolsnap_mobile/ui/map/map_screen.dart';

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
  }) async => scheduled = reminders;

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

/// Геолокація з наперед заданим результатом.
class FakeGeolocationService extends GeolocationService {
  LocationReading reading = const LocationReading.ok(50.4501, 30.5234);

  @override
  Future<LocationReading> current() async => reading;
}

/// Камера й галерея, що повертають прозорий PNG 1×1.
class FakePhotoPickerService extends PhotoPickerService {
  static final _pixel = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAE'
    'hQGAhKmMIQAAAABJRU5ErkJggg==',
  );

  @override
  Future<PickedPhoto?> fromCamera() async =>
      PickedPhoto(name: 'camera.jpg', bytes: _pixel);

  @override
  Future<List<PickedPhoto>> fromGallery() async => [
    PickedPhoto(name: 'one.jpg', bytes: _pixel),
    PickedPhoto(name: 'two.png', bytes: _pixel),
  ];
}

/// Підроблений сервер ToolSnap зі станом у пам'яті.
///
/// Користувач «Олена» тримає один прострочений перфоратор; правильний
/// пароль — `secret`. Формати відповідей зняті з живого API.
class FakeServer {
  static Map<String, Object?> _tool(String id, String serial, double price) => {
    'id': id,
    'toolTypeId': 'type-1',
    'toolSubtypeId': null,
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
    'vehicleStatusId': 'vs-1',
    'plateNumber': plate,
    'vin': 'VIN$id',
    'yearMade': 2020,
    'price': 2500000.0,
    'createdAt': '2026-03-24T11:50:21.143352Z',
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
  bool damagePhotoFails = false;

  final List<Map<String, Object?>> vehicleTransfers = [];
  final List<Map<String, Object?>> fuelLogs = [];

  /// Текстові поля останнього multipart-запису про заправку.
  Map<String, String> fuelForm = {};

  bool _vehicleBusy(String vehicleId) => vehicleAssignments.any(
    (a) => a['vehicleId'] == vehicleId && a['returnedAt'] == null,
  );

  http.Response? _fleet(
    http.Request request,
    String path,
    Map<String, Object?> body,
  ) {
    final parts = path.split('/');
    switch ((request.method, parts)) {
      case ('GET', ['', 'vehicle-models']):
        return jsonResponse([
          {
            'id': 'vm-1',
            'title': 'man tgs',
            'vehicleBrandId': 'vb-1',
            'vehicleCategoryId': 'vc-1',
            'isGeneric': false,
          },
        ]);
      case ('GET', ['', 'vehicle-brands']):
        return jsonResponse([
          {'id': 'vb-1', 'title': 'man'},
        ]);
      case ('GET', ['', 'vehicle-categories']):
        return jsonResponse([
          {'id': 'vc-1', 'title': 'самоскид', 'usageUnit': 'Kilometers'},
        ]);
      case ('GET', ['', 'vehicles', 'search']):
        final plate = request.url.queryParameters['plate']!.toUpperCase();
        return jsonResponse([
          for (final v in vehicles.values)
            if ((v['plateNumber']! as String).contains(plate))
              {
                'id': v['id'],
                'plateNumber': v['plateNumber'],
                'vin': v['vin'],
                'vehicleModelId': 'vm-1',
                'photoId': null,
              },
        ]);
      case ('GET', ['', 'vehicles', final id]):
        return jsonResponse(vehicles[id]);
      case ('GET', ['', 'vehicle-photos', 'vehicle', _]):
        return jsonResponse(const <Object?>[]);
      case ('GET', ['', 'vehicle-assignments', 'user', final userId]):
        return jsonResponse([
          for (final a in vehicleAssignments)
            if (a['userId'] == userId) a,
        ]);
      case ('POST', ['', 'vehicle-assignments']):
        final vehicleId = body['vehicleId']! as String;
        // Як справжній сервер: зайнятий транспорт узяти не можна.
        if (_vehicleBusy(vehicleId)) return http.Response('', 409);
        vehicleAssignments.add({
          'id': 'va-${vehicleAssignments.length + 1}',
          'vehicleId': vehicleId,
          'userId': body['userId'],
          'takenLocationId': body['takenLocationId'],
          'returnedLocationId': null,
          'takenAt': '2026-11-14T08:00:00Z',
          'returnedAt': null,
          'dueAt': body['dueAt'],
          'isOverdue': false,
        });
        return jsonResponse(vehicleAssignments.last, 201);
      case ('PATCH', ['', 'vehicle-assignments', final id, 'return']):
        final assignment = vehicleAssignments.firstWhere((a) => a['id'] == id);
        assignment['returnedAt'] = '2026-11-14T09:00:00Z';
        assignment['returnedLocationId'] = body['returnedLocationId'];
        return jsonResponse(assignment);
      case ('GET', ['', 'vehicle-transfers']):
        // Як і справжній сервер: працівник отримує лише свої передачі.
        return jsonResponse([
          for (final t in vehicleTransfers)
            if (t['fromUserId'] == meId || t['toUserId'] == meId) t,
        ]);
      case ('POST', ['', 'vehicle-transfers']):
        vehicleTransfers.add(
          vehicleTransfer(
            id: 'vt-${vehicleTransfers.length + 1}',
            vehicleId: body['vehicleId']! as String,
            from: body['fromUserId']! as String,
            to: body['toUserId']! as String,
          ),
        );
        return jsonResponse(vehicleTransfers.last, 201);
      case ('PATCH', ['', 'vehicle-transfers', final id, final action]):
        final transfer = vehicleTransfers.firstWhere((t) => t['id'] == id);
        transfer['status'] = switch (action) {
          'accept' => 'Accepted',
          'reject' => 'Rejected',
          _ => 'Cancelled',
        };
        return jsonResponse(transfer);
      case ('GET', ['', 'fuel-logs']):
        return jsonResponse([
          for (final log in fuelLogs)
            if (log['userId'] == meId) log,
        ]);
      case ('POST', ['', 'fuel-logs']):
        final raw = latin1.decode(request.bodyBytes);
        fuelForm = {
          for (final m in RegExp(
            r'name="(\w+)"\r\n\r\n([^\r]*)\r\n',
          ).allMatches(raw))
            m[1]!: m[2]!,
        };
        if (!raw.contains('name="File"')) return http.Response('', 400);
        fuelLogs.add({
          'id': 'fl-${fuelLogs.length + 1}',
          'vehicleId': fuelForm['VehicleId'],
          'userId': fuelForm['UserId'],
          'fuelKind': fuelForm['FuelKind'],
          'liters': num.parse(fuelForm['Liters']!),
          'amount': num.parse(fuelForm['Amount']!),
          'usageAtEvent': int.tryParse(fuelForm['UsageAtEvent'] ?? ''),
          'receiptFileId': 'file-1',
          'status': 'Pending',
          'note': fuelForm['Note'],
          'fueledAt': '2026-11-14T10:00:00Z',
          'approvedBy': null,
          'approvedAt': null,
        });
        return jsonResponse(fuelLogs.last, 201);
    }
    return null;
  }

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
    final path = request.url.path;
    // Multipart-тіло (завантаження фото) JSON-ом не є.
    final isJson =
        request.headers['content-type']?.contains('application/json') ?? false;
    final body = isJson
        ? jsonDecode(request.body) as Map<String, Object?>
        : const <String, Object?>{};
    if (isJson) bodies[path] = body;
    if (request.method != 'GET' && !path.startsWith('/auth/')) {
      writes.add('${request.method} $path');
    }

    final fleet = _fleet(request, path, body);
    if (fleet != null) return fleet;

    switch ((request.method, path)) {
      case ('POST', '/auth/login'):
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
      case ('GET', '/tool-types'):
        return jsonResponse([
          {'id': 'type-1', 'title': 'перфоратор'},
        ]);
      case ('GET', '/brands'):
        return jsonResponse([
          {'id': 'brand-1', 'title': 'bosch'},
        ]);
      case ('GET', '/models'):
        return jsonResponse([
          {
            'id': 'model-1',
            'title': 'bosch gbh 180',
            'brandId': 'brand-1',
            'toolTypeId': 'type-1',
            'toolSubtypeId': null,
            'isGeneric': false,
          },
        ]);
      case ('GET', '/users'):
        return jsonResponse([
          for (final (id, name, active) in [
            (meId, 'Олена Коваль', true),
            (ivanId, 'Іван Петренко', true),
            (
              '44444444-4444-4444-4444-444444444444',
              'Звільнений Працівник',
              false,
            ),
          ])
            {
              'id': id,
              'fullName': name,
              'email': '$id@example.com',
              'confirmedEmail': false,
              'roleId': 'role-1',
              'isActive': active,
              'createdAt': '2026-09-12T17:39:47.666699Z',
              'longitude': null,
              'latitude': null,
            },
        ]);
      case ('GET', '/tools'):
        return jsonResponse(_tools.values.toList());
      case ('GET', '/tools/not-returned/user/$meId'):
        return jsonResponse([for (final id in held) _tools[id]]);
      case ('GET', '/tool-assignments/user/$meId'):
        return jsonResponse([
          for (final a in assignments)
            // Термін перфоратора тести змінюють через [drillDueAt].
            a['id'] == 'as-1'
                ? {
                    ...a,
                    'dueAt': drillDueAt,
                    'isOverdue': drillDueAt == '2026-09-12T11:50:21.143352Z',
                  }
                : a,
        ]);
      case ('GET', '/tool-valuations/worker/$meId/liabilities'):
        return jsonResponse(liabilities);
      case ('GET', '/tool-photos/file'):
        return http.Response('', 404);
      case ('GET', '/tool-transfers/pending/to/$meId'):
        return jsonResponse([
          for (final t in transfers)
            if (t['toUserId'] == meId && t['status'] == 'Pending') t,
        ]);
      case ('GET', '/tool-transfers/initiated-by/$meId'):
        return jsonResponse([
          for (final t in transfers)
            if (t['fromUserId'] == meId) t,
        ]);
      case ('GET', '/tool-transfers/received-by/$meId'):
        return jsonResponse([
          for (final t in transfers)
            if (t['toUserId'] == meId) t,
        ]);
      case ('POST', '/tool-transfers'):
        final created = transfer(
          id: 'tr-new',
          from: body['fromUserId']! as String,
          to: body['toUserId']! as String,
          toolId: body['toolId']! as String,
        );
        transfers.add(created);
        return jsonResponse(created, 201);
      case ('GET', '/action-types/by-title/take') ||
          ('GET', '/action-types/by-title/return'):
        return jsonResponse({'id': 'action-1', 'title': path.split('/').last});
      case ('GET', '/tools/placements'):
        return jsonResponse([
          {'toolId': 'tool-9', 'locationId': 'loc-1', 'userId': null},
          {'toolId': 'tool-8', 'locationId': 'loc-1', 'userId': null},
          {'toolId': 'tool-1', 'locationId': null, 'userId': meId},
        ]);
      case ('GET', '/locations'):
        return failLocations ? http.Response('', 500) : jsonResponse(locations);
      case ('GET', '/locations/nearest'):
        return locationNearby
            ? jsonResponse({
                'id': 'loc-1',
                'name': 'Головний склад',
                'locationTypeId': 'lt-1',
                'address': null,
                'latitude': 50.4501,
                'longitude': 30.5234,
                'isActive': true,
                'createdAt': '2026-09-12T17:39:47.71986Z',
              })
            : http.Response('', 404);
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
        return jsonResponse({'detections': detections, 'detection': '{}'});
      case ('POST', '/detected-tools/batch'):
        final items = body['items']! as List<Object?>;
        return jsonResponse([
          for (var i = 0; i < items.length; i++) {'id': 'detected-$i'},
        ], 201);
      case ('GET', '/tools/search-available'):
        return jsonResponse([
          for (final tool in _tools.values)
            if (!held.contains(tool['id'])) tool,
        ]);
      case ('POST', '/tool-assignments/batch'):
        for (final item in body['items']! as List<Object?>) {
          final take = item! as Map<String, Object?>;
          final toolId = take['toolId']! as String;
          held.add(toolId);
          assignments.add({
            'id': 'as-${assignments.length + 1}',
            'toolId': toolId,
            'userId': meId,
            'takenAt': '2026-11-14T08:00:00Z',
            'returnedAt': null,
            'dueAt': take['dueAt'],
            'isOverdue': false,
          });
        }
        return jsonResponse(const <Object?>[], 201);
      case ('POST', '/tool-assignments/batch/return'):
        for (final item in body['items']! as List<Object?>) {
          final entry = item! as Map<String, Object?>;
          final id = entry['toolAssignmentId'];
          final assignment = assignments.firstWhere((a) => a['id'] == id);
          assignment['returnedAt'] = '2026-11-14T09:00:00Z';
          held.remove(assignment['toolId']);
          if (entry['damaged'] == true) {
            assignment['isDamaged'] = true;
            assignment['damageNote'] = entry['damageNote'];
          }
        }
        return jsonResponse(const <Object?>[], 201);
      case ('PATCH', '/users/$meId/fcm-token'):
        return jsonResponse(const <String, Object?>{});
      case ('PATCH', '/users/$meId/change-password'):
        if (body['currentPassword'] != password) return http.Response('', 400);
        password = body['newPassword']! as String;
        return jsonResponse(const <String, Object?>{});
    }

    // POST /tool-assignments/{id}/damage-photo — фото до пошкодженого повернення
    if (path.split('/') case [
      '',
      'tool-assignments',
      final id,
      'damage-photo',
    ]) {
      final assignment = assignments.firstWhere((a) => a['id'] == id);
      if (assignment['isDamaged'] != true || damagePhotoFails) {
        return http.Response('', 400);
      }
      damagePhotos.add(id);
      return jsonResponse(assignment);
    }

    // POST /tool-valuations/liabilities/{id}/claim — квитанція
    if (path.split('/') case [
      '',
      'tool-valuations',
      'liabilities',
      final id,
      'claim',
    ]) {
      final target = liabilities.firstWhere((l) => l['id'] == id);
      target['claim'] = {
        'id': 'claim-1',
        'status': 'Pending',
        'description': 'Оплатив на картку',
        'submittedAt': '2026-11-15T09:00:00Z',
        'resolutionNote': null,
        'fileName': 'camera.jpg',
      };
      return jsonResponse(target);
    }

    // PATCH /tool-transfers/{id}/accept|reject|cancel
    if (path.split('/') case ['', 'tool-transfers', final id, final action]) {
      final target = transfers.firstWhere((t) => t['id'] == id);
      target['status'] = switch (action) {
        'accept' => 'Accepted',
        'reject' => 'Rejected',
        _ => 'Cancelled',
      };
      return jsonResponse(target);
    }
    return http.Response('unexpected ${request.method} $path', 500);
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
  bool phoneSurface = true,
  bool autoPin = true,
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

  await tester.pumpWidget(
    MultiProvider(
      providers: buildProviders(
        api: api,
        auth: auth,
        prefs: prefs,
        geolocation: geolocation ?? FakeGeolocationService(),
        photoPicker: FakePhotoPickerService(),
        notifications: notifications ?? FakeNotificationService(),
        push: push ?? FakePushService(),
        mapTiles: const MapTileSource(null),
        geocoding:
            geocoding ??
            GeocodingService(
              client: MockClient((_) async => http.Response('[]', 200)),
            ),
      ),
      child: const ToolSnapApp(),
    ),
  );
  await tester.pumpAndSettle();
}

/// Відкриває бічне меню й переходить на екран [title].
Future<void> openFromDrawer(WidgetTester tester, String title) async {
  await tester.tap(find.byTooltip('Відкрити меню навігації'));
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(ListTile, title));
  await tester.pumpAndSettle();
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
