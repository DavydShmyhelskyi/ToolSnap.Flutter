// Знімки всіх екранів у всіх темах, кольорах і мовах — для візуальної перевірки.
//
// Застосунок справжній, дані з тестового сервера (не робочого!), камера й геолокація
// підроблені. Кожен знімок разом зі знайденими вадами (переповнення, обрізаний чи надто
// зменшений текст, слабкий контраст) іде на SHOTS_SINK звичайним POST.
//
// Збирають один раз, далі лише запускають: що знімати, застосунок питає в SHOTS_SINK/config
// (login, password, size: portrait|landscape|small|font, accents: all|two|one, only):
//   flutter build apk --debug -t integration_test/screens_test.dart
//     --dart-define=SHOTS_API=http://10.0.2.2:5121 --dart-define=SHOTS_SINK=http://10.0.2.2:5122

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';
import 'package:toolsnap_mobile/data/models/detection_models.dart';
import 'package:toolsnap_mobile/data/repositories/auth_repository.dart';
import 'package:toolsnap_mobile/data/repositories/catalog_repository.dart';
import 'package:toolsnap_mobile/data/repositories/damage_repository.dart';
import 'package:toolsnap_mobile/data/repositories/language_repository.dart';
import 'package:toolsnap_mobile/data/repositories/settings_repository.dart';
import 'package:toolsnap_mobile/data/repositories/showcase_repository.dart';
import 'package:toolsnap_mobile/data/repositories/vehicle_repository.dart';
import 'package:toolsnap_mobile/data/sync/local_store.dart';
import 'package:toolsnap_mobile/data/sync/pending_action.dart';
import 'package:toolsnap_mobile/data/sync/sync_service.dart';
import 'package:toolsnap_mobile/routing/routes.dart';
import 'package:toolsnap_mobile/ui/capture/scan_view.dart';
import 'package:toolsnap_mobile/ui/core/startup_failure.dart';
import 'package:toolsnap_mobile/ui/core/theme.dart';
import 'package:toolsnap_mobile/ui/damage/report_screen.dart';
import 'package:toolsnap_mobile/ui/tools/my_tools_view_model.dart';
import 'package:toolsnap_mobile/ui/vehicles/vehicles_view_model.dart';
import 'package:toolsnap_mobile/utils/result.dart';

import '../test/fakes.dart';

const _api = String.fromEnvironment('SHOTS_API');
const _sink = String.fromEnvironment('SHOTS_SINK');
String _login = '';
String _password = '';
String _size = 'portrait';
String _accents = 'all';
String _only = '';

/// Справжній тестовий сервер за [_api], крім того, що залежить від часу чи змінює вигляд.
class _LiveServer extends FakeServer {
  final _http = http.Client();

  /// Застосунок бачить порожні списки / збій.
  bool empty = false;
  bool broken = false;

  @override
  Future<http.Response> handle(http.Request request) async {
    final path = request.url.path;
    if (offline) throw http.ClientException('без мережі');
    if (path.startsWith('/translations/')) return http.Response('', 304);
    if (path == '/auth/preferences') return jsonResponse(const {});
    if (path.contains('fcm-token')) return http.Response('', 204);
    if (broken) return http.Response('', 503);
    final copy =
        http.Request(
            request.method,
            Uri.parse(
              '$_api$path${request.url.hasQuery ? '?${request.url.query}' : ''}',
            ),
          )
          ..headers.addAll(request.headers)
          ..bodyBytes = request.bodyBytes;
    if (hang) await Completer<void>().future;
    final answer = await http.Response.fromStream(await _http.send(copy));
    return path == '/sync' && answer.statusCode == 200
        ? jsonResponse(_enrich(jsonDecode(utf8.decode(answer.bodyBytes))))
        : answer;
  }

  /// Відповіді не буде: екрани показують завантаження.
  bool hang = false;

  /// Стани, яких у прикладах сервера немає: борг, уточнення до звіту, оренда до видачі.
  Object? _enrich(Object? body) {
    final json = body! as Map<String, Object?>;
    if (json['full'] != true) return json;
    final changed = json['changed']! as Map<String, Object?>;
    List<Object?> list(String name) => [
      ...changed[name] as List<Object?>? ?? const [],
    ];
    final place = (list('locations').firstOrNull as Map?)?['id'];
    final tool = (list('tools').firstOrNull as Map?)?['id'];
    if (place == null || tool == null) return json;
    return {
      ...json,
      'changed': {
        ...changed,
        'liabilities': [
          ...list('liabilities'),
          {...liability(id: 'li-shot'), 'toolId': tool},
        ],
        'workReports': [
          ...list('workReports'),
          {
            'id': 'wr-shot',
            'locationId': place,
            'occurredAt': '2026-12-20T10:00:00Z',
            'note': 'Прокладено кабель у коридорі',
            'status': 'needs_info',
            'photos': const <Object?>[],
            'toolIds': const <Object?>[],
            'comments': [
              {
                'id': 'c-shot',
                'authorName': 'Тарас Бойко',
                'text': 'Додайте фото щитка.',
                'createdAt': '2026-12-20T12:00:00Z',
              },
            ],
          },
        ],
        'rentals': [
          ...list('rentals'),
          {
            'id': 'rent-shot',
            'renterName': 'ФОП Коваленко',
            'dueAt': '2027-01-10T10:00:00Z',
            'isOverdue': false,
            'items': [
              {
                'id': 'ri-shot',
                'toolId': tool,
                'serialNumber': 'MAK-1',
                'toolTitle': 'Makita HR2811',
                'handedOverAt': null,
                'returnedAt': null,
              },
            ],
          },
        ],
      },
    };
  }
}

extension<T> on Result<T> {
  T get value => (this as Ok<T>).value;
}

final _root = GlobalKey();

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized()
    ..framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;
  if (_api.isEmpty || _sink.isEmpty) return;

  testWidgets('екрани', (tester) async {
    final config = jsonDecode(
      (await http.get(Uri.parse('$_sink/config'))).body,
    ) as Map<String, Object?>;
    _login = config['login']! as String;
    _password = config['password']! as String;
    _size = config['size']! as String;
    _accents = config['accents']! as String;
    _only = config['only']! as String;
    await _Shots(tester).run();
  }, timeout: const Timeout(Duration(minutes: 60)));
  binding.reportData = {};
}

class _Shots {
  _Shots(this.tester);

  final WidgetTester tester;
  final _server = _LiveServer();
  final _photos = FakePhotoPickerService();
  final _faults = <String>[];
  String _role = '';
  int _count = 0;

  BuildContext get context => tester.element(find.byType(Scaffold).first);

  T read<T>() => context.read<T>();

  /// Чекаємо на мережу й анімації, але не вічно: кружечок крутиться без кінця.
  Future<void> settle([int ms = 600]) async {
    final end = DateTime.now().add(Duration(milliseconds: ms));
    while (DateTime.now().isBefore(end)) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> run() async {
    timeDilation = 0.05;
    final onError = FlutterError.onError;
    FlutterError.onError = (details) =>
        _faults.add(details.exceptionAsString().split('\n').first);
    final (width, height, scale) = switch (_size) {
      'landscape' => (914.0, 411.0, 1.0),
      'small' => (320.0, 568.0, 1.0),
      'font' => (411.0, 914.0, 1.5),
      _ => (411.0, 914.0, 1.0),
    };
    tester.view
      ..devicePixelRatio = 1.5
      ..physicalSize = Size(width * 1.5, height * 1.5)
      // Рядок стану й смуга жестів, як на телефоні.
      ..padding = const FakeViewPadding(top: 36, bottom: 24)
      ..viewPadding = const FakeViewPadding(top: 36, bottom: 24)
      // Справжня клавіатура емулятора має інший масштаб, ніж задане вікно.
      ..viewInsets = FakeViewPadding.zero;
    WidgetsApp.debugAllowBannerOverride = false;
    tester.platformDispatcher.textScaleFactorTestValue = scale;

    await _signedOut();
    await _signIn();
    await _screens();
    await _send('done', null);
    // ignore: avoid_print
    print('SHOTS $_role $_size: $_count');
    FlutterError.onError = onError;
    timeDilation = 1;
    tester.platformDispatcher.clearAllTestValues();
    tester.view.reset();
  }

  // ------------------------------------------------------------- вхід

  Future<void> _start({bool pin = true}) async {
    await pumpApp(
      tester,
      server: _server,
      biometrics: FakeBiometricService(available: true),
      photos: _photos,
      phoneSurface: false,
      autoPin: pin,
      wrap: (app) => RepaintBoundary(key: _root, child: app),
    );
    await settle();
  }

  Future<void> _signedOut() async {
    _role = 'guest';
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
    await _start(pin: false);
    await _shoot('01-login');
    await tester.tap(find.widgetWithText(FilledButton, S.signIn));
    await _shoot('01-login-errors');
    GoRouter.of(context).go(Routes.register);
    await settle();
    await _shoot('02-register');
    await tester.pumpWidget(
      RepaintBoundary(
        key: _root,
        child: StartupFailure(onRetry: () {}, onStartOver: () {}),
      ),
    );
    await settle();
    await _shoot('03-startup-failure', variants: false);
  }

  Future<void> _signIn() async {
    final response = await http.post(
      Uri.parse('$_api/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'login': _login, 'password': _password}),
    );
    final json =
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, Object?>;
    _role = json['role']! as String;
    FlutterSecureStorage.setMockInitialValues({
      'access_token': json['accessToken']! as String,
      'refresh_token': json['refreshToken']! as String,
    });
    SharedPreferences.setMockInitialValues({
      'current_user': jsonEncode({...json, 'mustChangePassword': false}),
      'tour_seen_${json['id']}': true,
    });
    await tester.pumpWidget(const SizedBox());
    await _start(pin: false);
    await _shoot('04-pin-setup');
    await enterPin(tester, testPin);
    await _shoot('04-pin-repeat');
    await enterPin(tester, testPin);
    await settle();
    await _shoot('04-biometric-offer');
    await _tap(find.text(S.no));
    read<AuthRepository>().lock();
    await settle();
    await enterPin(tester, '9999');
    await _shoot('05-lock');
    await enterPin(tester, testPin);
    await settle(2500);
  }

  // ------------------------------------------------------------ екрани

  Future<void> _tap(Finder finder) async {
    // Нижче краю екрана елементів списку ще немає: шукаємо, гортаючи.
    for (var page = 0; finder.evaluate().isEmpty && page < 8; page++) {
      final position = _scroll();
      if (position == null || position.pixels >= position.maxScrollExtent - 4) {
        break;
      }
      position.jumpTo(
        (position.pixels + position.viewportDimension * 0.7).clamp(
          0,
          position.maxScrollExtent,
        ),
      );
      await settle(200);
    }
    if (finder.evaluate().isEmpty) {
      _faults.add('не знайдено: $finder');
      return;
    }
    await tester.ensureVisible(finder.first);
    await settle(150);
    await tester.tap(finder.first, warnIfMissed: false);
    await settle();
  }

  Future<void> _go(String route, {Object? extra}) async {
    Navigator.of(context, rootNavigator: true).popUntil((r) => r is PageRoute);
    for (final element in find.byType(Scaffold).evaluate()) {
      ((element as StatefulElement).state as ScaffoldState).closeDrawer();
    }
    ScaffoldMessenger.of(context).clearSnackBars();
    GoRouter.of(context).go(Routes.home);
    await settle(200);
    if (route != Routes.home) {
      unawaited(GoRouter.of(context).push(route, extra: extra));
    }
    await settle(900);
  }

  /// Найбільша вертикальна прокрутка на видимому екрані.
  ScrollPosition? _scroll() {
    ScrollPosition? position;
    for (final element in find.byType(Scrollable).evaluate()) {
      final state = (element as StatefulElement).state as ScrollableState;
      if (state.position.axis == Axis.vertical &&
          state.position.maxScrollExtent > 4 &&
          (position == null ||
              state.position.viewportDimension > position.viewportDimension)) {
        position = state.position;
      }
    }
    return position;
  }

  /// Екран і його продовження нижче, якщо він гортається.
  Future<void> _long(String name, {int max = 3}) async {
    await _shoot(name);
    for (var page = 2; page <= max; page++) {
      final position = _scroll();
      if (position == null || position.pixels >= position.maxScrollExtent - 4) {
        return;
      }
      position.jumpTo(
        (position.pixels + position.viewportDimension * 0.85).clamp(
          0,
          position.maxScrollExtent,
        ),
      );
      await settle(300);
      await _shoot('$name-$page');
    }
  }

  Future<void> _screens() async {
    final steps = <(String, Future<void> Function())>[
      ('10-home', _home),
      ('11-tools', _tools),
      ('12-where', _where),
      ('13-capture', _capture),
      ('14-transfers', _transfers),
      ('15-vehicles', _vehicles),
      ('16-work', _work),
      ('17-rentals', _rentals),
      ('18-debts', _debts),
      ('19-map', _map),
      ('20-damage', _damage),
      ('21-profile', _profile),
      ('22-queue', _queue),
      ('23-states', _states),
    ];
    for (final (name, step) in steps) {
      if (_only.isNotEmpty && !_only.split(',').any(name.contains)) continue;
      try {
        await step();
      } on Object catch (e, trace) {
        await _send('failed', {
          'name': name,
          'faults': [
            '${'$e'.split('\n').first} '
                '${'$trace'.split('\n').where((l) => l.contains('screens_test')).take(2)}',
          ],
        });
      }
    }
  }

  Future<void> _home() async {
    await _go(Routes.home);
    await _long('10-home');
    await _go(Routes.home);
    tester.state<ScaffoldState>(find.byType(Scaffold).first).openDrawer();
    await settle();
    await _shoot('10-menu');
    await _go(Routes.notifications);
    await _long('10-notifications', max: 2);
    await _go(Routes.tour);
    await _shoot('10-tour');
  }

  Future<void> _tools() async {
    await _go(Routes.myTools);
    await _long('11-tools');
    final model = MyToolsViewModel(
      auth: read(),
      tools: read(),
      catalog: read(),
      notifications: read(),
    );
    await model.load();
    if (model.items.firstOrNull case final item?) {
      await _go(Routes.toolDetails, extra: item);
      await _long('11-tool-details', max: 2);
      await _go(Routes.transferCreate, extra: item);
      await _shoot('11-transfer-create');
      await _tap(find.text(S.chooseRecipient));
      await _shoot('11-recipient-picker');
    }
    await _go(Routes.history);
    await _long('11-history', max: 2);
  }

  Future<void> _where() async {
    await _go(Routes.where);
    await _long('12-where', max: 2);
    final tools = read<LocalStore>().section('tools');
    for (final (label, match)
        in <(String, bool Function(Map<String, Object?>))>[
          ('free', (t) => t['holderId'] == null && t['mark'] == null),
          ('held', (t) => t['holderId'] != null),
          ('marked', (t) => t['mark'] != null),
        ]) {
      final tool = tools.where(match).firstOrNull;
      if (tool == null) continue;
      await _go(Routes.toolPlaceOf(tool['id']! as String));
      await _shoot('12-place-$label');
    }
  }

  DetectionResult _result(CaptureMode mode, List<Detection> detections) {
    final location = read<LocalStore>()
        .section('locations')
        .map(Location.fromJson)
        .firstWhere((l) => l.name.contains('Головний'));
    return DetectionResult(
      mode: mode,
      location: location,
      session: detections.isEmpty
          ? null
          : PhotoSession(
              id: 's',
              latitude: location.latitude,
              longitude: location.longitude,
              actionTypeId: 'a',
            ),
      detections: detections,
      photos: [_photo!],
    );
  }

  PickedPhoto? _photo;

  Future<void> _capture() async {
    // Справжнє фото інструмента з тестового сервера замість порожнього пікселя.
    final tool = read<LocalStore>().section('tools').firstOrNull;
    _photo = await _photos.fromCamera();
    await _go(Routes.take);
    await _shoot('13-take-empty');
    await _tap(find.text(S.camera));
    await _shoot('13-take-photo');
    await _go(Routes.returnTool);
    await _shoot('13-return-empty');
    // У розробника й порожньої компанії інструментів немає.
    if (tool == null) return;

    final catalog = (await read<CatalogRepository>().load()).value;
    final model = catalog.models.firstWhere((m) => m.id == tool['modelId']);
    String title(List<dynamic> list, String? id) =>
        list.firstWhere((t) => t.id == id).title as String;
    final sure = Detection(
      toolType: title(catalog.toolTypes, model.toolTypeId),
      brand: title(catalog.brands, model.brandId),
      model: model.title,
      confidence: 0.92,
      redFlagged: false,
    );
    const unsure = Detection(
      toolType: 'перфоратор',
      brand: 'BOSCH',
      confidence: 0.41,
      redFlagged: true,
    );
    await _go(Routes.confirm, extra: _result(CaptureMode.take, [sure, unsure]));
    await _long('13-confirm-take', max: 3);
    await _go(Routes.confirm, extra: _result(CaptureMode.return_, [unsure]));
    await _tap(find.text(S.damaged));
    await _long('13-confirm-return', max: 2);
    await _go(Routes.confirm, extra: _result(CaptureMode.take, const []));
    await _tap(find.text(S.confirm));
    await _shoot('13-confirm-manual');
    await _tap(find.text(S.toolType));
    await _shoot('13-type-picker');
    await _go('/detection/unknown');
    await settle(1500);
    await _shoot('13-detection-missing');
    // Промінь розпізнавання: сам екран існує лише поки відповідає сервер.
    unawaited(
      Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute<void>(
          builder: (_) => Scaffold(
            appBar: AppBar(title: Text(S.takeTitle)),
            body: ListView(
              padding: const EdgeInsets.all(16),
              children: [ScanView(photo: _photo!, stage: S.stageDetect)],
            ),
          ),
        ),
      ),
    );
    await settle();
    await _shoot('13-scanning');
  }

  Future<void> _transfers() async {
    await _go(Routes.transfers);
    await _long('14-transfers', max: 2);
    await _tap(find.widgetWithText(FilledButton, S.accept));
    await _shoot('14-evidence-tool');
  }

  Future<void> _vehicles() async {
    await _go(Routes.vehicles);
    await _long('15-vehicles', max: 2);
    await _go(Routes.vehicles);
    await _tap(find.text(S.vehicleReturn));
    await settle(900);
    await _shoot('15-return-where');
    await _tap(find.byType(SimpleDialogOption));
    await _shoot('15-evidence');
    await _tap(find.text(S.evidenceConfirm));
    await _shoot('15-evidence-error');
    await _go(Routes.vehicles);
    await _tap(find.text(S.transferTool));
    await _shoot('15-recipient');
    for (final (label, tab) in [
      ('transfers', S.menuTransfers),
      ('fuel', S.fuelLogs),
    ]) {
      await _go(Routes.vehicles);
      await _tap(
        find.descendant(of: find.byType(TabBar), matching: find.text(tab)),
      );
      await _shoot('15-vehicles-$label');
    }
    final model = VehiclesViewModel(
      auth: read(),
      vehicles: read(),
      users: read(),
      locations: read(),
      geolocation: read(),
    );
    await model.load();
    if (model.mine.firstOrNull case final item?) {
      await _go(Routes.fuelLog, extra: item);
      await _long('15-fuel', max: 2);
      await _go(Routes.fuelLog, extra: item);
      await _tap(find.text(S.camera));
      await _tap(find.text(S.fuelSubmit));
      await _long('15-fuel-errors', max: 2);
    }
    await _go(Routes.vehicleSearch);
    await _shoot('15-search');
    await tester.enterText(find.byType(TextField), 'zzzz');
    await settle();
    await _shoot('15-search-none');
    final cards = (await read<VehicleRepository>().search('')).value;
    final free = cards.where((c) => c.plateNumber != null).toList();
    if (free.isEmpty) return;
    await tester.enterText(
      find.byType(TextField),
      free.first.plateNumber!.substring(0, 2),
    );
    await settle(1200);
    await _shoot('15-search-found');
    await _tap(find.byType(ListTile));
    await settle(900);
    await _shoot('15-take-sheet');
  }

  Future<void> _work() async {
    await _go(Routes.workTime);
    await _long('16-work-time', max: 2);
    await _tap(find.text(S.addShift));
    await _tap(find.text(S.savePlain));
    await _shoot('16-shift-edit');
    await _tap(find.text(S.shiftTo));
    await _shoot('16-date-picker');
    await _go(Routes.workReports);
    await _long('16-reports', max: 2);
    await _go(Routes.workReports);
    await _tap(find.text(S.editReport));
    await _shoot('16-report-edit');
    await _go(Routes.workReports);
    await _tap(find.text(S.reportAnswer));
    await _shoot('16-report-answer');
    await _go(Routes.workReportNew);
    await _tap(find.text(S.reportAddGallery));
    await _long('16-report-new', max: 2);
  }

  /// Оренду бачать лише власник компанії й адміністратор: працівника маршрут веде на головну.
  bool get _manager => read<AuthRepository>().user?.isManager ?? false;

  Future<void> _rentals() async {
    if (!_manager) return;
    await _go(Routes.rentals);
    await _long('17-rentals', max: 2);
    await _go(Routes.rentals);
    await _tap(find.widgetWithText(TextButton, S.rentalHandover));
    await _shoot('17-handover');
    await _go(Routes.rentals);
    await _tap(find.widgetWithText(FilledButton, S.rentalReturn));
    await _tap(find.text(S.rentalDamaged));
    await _shoot('17-return');
  }

  Future<void> _debts() async {
    await _go(Routes.liability);
    await _long('18-debts', max: 2);
    await _go(Routes.liability);
    await _tap(find.byType(ExpansionTile));
    await _long('18-debt-open', max: 2);
  }

  Future<void> _map() async {
    await _go(Routes.map);
    await settle(900);
    await _shoot('19-map');
    await _tap(find.byIcon(Icons.location_on));
    await _shoot('19-map-selected');
    if (find.byTooltip(S.mapList).evaluate().isNotEmpty) {
      await _tap(find.byTooltip(S.mapList));
      await _shoot('19-map-list');
    }
  }

  Future<void> _damage() async {
    final tool = read<LocalStore>().section('tools').firstOrNull;
    if (tool == null) return;
    await _go(
      Routes.damageReport,
      extra: DamageTarget(
        title: 'Перфоратор · S/N: ${tool['serialNumber']}',
        stage: 'card',
        toolId: tool['id']! as String,
      ),
    );
    await _tap(find.byIcon(Icons.photo_camera_outlined));
    await _tap(find.text(S.damageSend));
    await _long('20-damage-tool', max: 2);
    final vehicle = read<LocalStore>().section('vehicles').first;
    await _go(
      Routes.damageReport,
      extra: DamageTarget(
        title: '${vehicle['plateNumber']}',
        stage: 'card',
        vehicleId: vehicle['id']! as String,
      ),
    );
    await _long('20-damage-vehicle', max: 2);
    // Попередження перед взяттям пошкодженого.
    final open = read<DamageRepository>().all.where((r) => r.open).firstOrNull;
    if (open != null) {
      await _go(Routes.home);
      unawaited(
        confirmDamaged(
          tester.element(find.byType(Scaffold).last),
          toolId: open.toolId,
          vehicleId: open.vehicleId,
        ),
      );
      await settle(1200);
      await _shoot('20-damaged-warning');
    }
  }

  Future<void> _profile() async {
    await _go(Routes.profile);
    await _long('21-profile', max: 3);
    await _tap(find.widgetWithText(ExpansionTile, S.changePassword));
    await _shoot('21-password');
    await _go(Routes.pinSetup);
    await _shoot('21-pin-change');
    await _go(Routes.appIcon);
    await _shoot('21-app-icon');
    await _tap(find.byKey(const ValueKey('app-icon-dark')));
    await _shoot('21-app-icon-confirm');
    if (_role != 'worker') {
      await _go(Routes.adminLogin);
      await _tap(find.text(S.adminLoginFind));
      await _shoot('21-admin-login');
    }
    if (_role == 'owner') {
      await _go(Routes.subscription);
      await _shoot('21-subscription');
    }
    if (_role == 'appdeveloper') {
      await _go(Routes.showcase);
      await _shoot('21-showcase-off');
      await read<ShowcaseRepository>().enter();
      await _go(Routes.home);
      await settle(1500);
      await _long('21-showcase-home', max: 2);
      await _go(Routes.showcase);
      await _long('21-showcase-on', max: 2);
      await _tap(find.text(S.showcaseReset));
      await _shoot('21-showcase-reset');
      Navigator.of(context, rootNavigator: true).pop();
      await read<ShowcaseRepository>().leave();
      await settle();
    }
  }

  /// Черга: одна дія чекає, другу відхилено.
  Future<void> _queue() async {
    if (_role == 'appdeveloper') return;
    final store = read<LocalStore>();
    _server.offline = true;
    store.add(
      ActionType.reportComment,
      const {},
      label: 'Взяти: Перфоратор · MAK-1084',
    );
    final refused = store.add(
      ActionType.fuelAdd,
      const {},
      label: 'Заправка: AA1247OP',
    );
    store.database.updateAction(
      refused.rejected(
        error: 'Інструмент уже взято.',
        holderName: 'Іван Петренко',
        holderSince: DateTime.now().toUtc(),
      ),
    );
    await read<SyncService>().sync();
    await _go(Routes.queue);
    await _shoot('22-queue');
    await _go(Routes.home);
    await _shoot('22-home-failed');
    store.dismiss(refused.id);
    await _go(Routes.myTools);
    await _shoot('22-tools-pending');
    await _go(Routes.profile);
    await _tap(find.widgetWithText(OutlinedButton, S.signOut));
    await _shoot('22-logout-pending');
    for (final action in store.actions) {
      store.dismiss(action.id);
    }
    await _go(Routes.home);
    await _shoot('22-home-offline');
    _server.offline = false;
    await read<SyncService>().sync();
  }

  /// Порожні списки, завантаження й помилка: копії даних на телефоні ще немає.
  Future<void> _states() async {
    final store = read<LocalStore>();
    final lists = [
      Routes.myTools,
      Routes.where,
      Routes.vehicles,
      Routes.liability,
      Routes.history,
      Routes.transfers,
      Routes.notifications,
      Routes.map,
      Routes.workTime,
      Routes.workReports,
      if (_manager) Routes.rentals,
      Routes.queue,
    ];
    final user = store.userId!;
    for (final (label, prepare) in <(String, void Function())>[
      (
        'empty',
        () {
          store.database
            ..clearCache()
            ..setMeta('user', user)
            ..setMeta('cursor', '1');
          _server.offline = true;
        },
      ),
      (
        'error',
        () {
          store.database.clearCache();
          _server.offline = true;
        },
      ),
      (
        'loading',
        () {
          store.database.clearCache();
          _server
            ..offline = false
            ..hang = true;
        },
      ),
    ]) {
      prepare();
      for (final route in lists) {
        if (label != 'empty' && route == Routes.queue) continue;
        await _go(route);
        await _shoot('23-$label${route.replaceAll('/', '-')}');
      }
    }
  }

  // ------------------------------------------------------------- знімок

  Future<void> _shoot(String name, {bool variants = true}) async {
    // Вхід і PIN знімаємо лише коли їх замовлено: інакше кожна частина проходу повторювала б їх.
    if (name.startsWith('0') &&
        _only.isNotEmpty &&
        !_only.split(',').contains('01-login')) {
      return;
    }
    if (!variants) return _capture1(name, 'light', 'default', S.language);
    final settings = context.read<SettingsRepository>();
    final language = context.read<LanguageRepository>();
    final colors = <Color?>[
      null,
      ...switch (_accents) {
        'all' => AppTheme.headerColors,
        'two' => [AppTheme.headerColors.last],
        _ => const <Color>[],
      },
    ];
    for (final code in LanguageRepository.codes) {
      await language.choose(code);
      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        await settings.setThemeMode(mode);
        for (final color in colors) {
          // Від кольору розмітка не залежить: англійською досить стандартного.
          if (color != null && code != 'uk') continue;
          await settings.setHeaderColor(color);
          await settle(120);
          // Кнопки й написи перефарбовуються другою хвилею, коли тема вже змінилася.
          if (color == null) await settle(400);
          await _capture1(
            name,
            mode.name,
            color == null
                ? 'default'
                : color.toARGB32().toRadixString(16).substring(2),
            code,
          );
        }
      }
    }
    await language.choose('uk');
    await settings.setThemeMode(ThemeMode.light);
    await settings.setHeaderColor(null);
    await settle(120);
  }

  Future<void> _capture1(
    String name,
    String theme,
    String accent,
    String language,
  ) async {
    _texts();
    final boundary =
        _root.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 1.5);
    final raw = await image.toByteData();
    _contrast(raw!, image.width, image.height, boundary);
    final (width, height) = (image.width, image.height);
    image.dispose();
    final faults = {..._faults}.take(12).toList();
    _faults.clear();
    _count++;
    await _send('shot', {
      'name': name,
      'role': _role,
      'size': _size,
      'theme': theme,
      'accent': accent,
      'language': language,
      'faults': faults,
      'width': width,
      'height': height,
    }, raw.buffer.asUint8List());
  }

  /// Напис справді видно: нижні екрани й те, що під вікном, не перевіряємо.
  bool _onTop(RenderParagraph text) {
    final result = HitTestResult();
    WidgetsBinding.instance.hitTestInView(
      result,
      text.localToGlobal(text.size.center(Offset.zero)),
      tester.view.viewId,
    );
    return result.path.any((entry) => identical(entry.target, text));
  }

  /// Обрізаний або надто зменшений текст.
  void _texts() {
    void visit(RenderObject object, double scale) {
      var own = scale;
      if (object is RenderFittedBox && object.child != null && object.hasSize) {
        final child = object.child!.size;
        if (child.width > 0 && object.size.width < child.width) {
          own = scale * object.size.width / child.width;
        }
      }
      if (object is RenderParagraph && object.hasSize && _onTop(object)) {
        final text = object.text.toPlainText();
        if (object.didExceedMaxLines) _faults.add('обрізано: $text');
        if (own < 0.7) {
          _faults.add('зменшено до ${(own * 100).round()} %: $text');
        }
      }
      object.visitChildren((child) => visit(child, own));
    }

    visit(_root.currentContext!.findRenderObject()!, 1);
  }

  /// Контраст тексту з тим, що під ним: тло — найчастіший колір у межах напису.
  void _contrast(ByteData raw, int width, int height, RenderObject root) {
    double luminance(int rgb) => Color(0xFF000000 | rgb).computeLuminance();
    void visit(RenderObject object) {
      if (object is RenderParagraph &&
          object.hasSize &&
          !object.size.isEmpty &&
          object.text.style?.fontFamily != 'MaterialIcons' &&
          _onTop(object)) {
        final style = object.text.style;
        final color = style?.color;
        final text = object.text.toPlainText().trim();
        final area = MatrixUtils.transformRect(
          object.getTransformTo(root),
          Offset.zero & object.size,
        );
        final left = (area.left * 1.5).round().clamp(0, width);
        final right = (area.right * 1.5).round().clamp(0, width);
        final top = (area.top * 1.5).round().clamp(0, height);
        final bottom = (area.bottom * 1.5).round().clamp(0, height);
        if (color != null &&
            text.isNotEmpty &&
            right - left > 4 &&
            bottom - top > 4) {
          final seen = <int, int>{};
          for (var y = top; y < bottom; y += 2) {
            for (var x = left; x < right; x += 2) {
              final i = (y * width + x) * 4;
              final rgb =
                  raw.getUint8(i) << 16 |
                  raw.getUint8(i + 1) << 8 |
                  raw.getUint8(i + 2);
              seen[rgb] = (seen[rgb] ?? 0) + 1;
            }
          }
          final back = seen.entries
              .reduce((a, b) => a.value >= b.value ? a : b)
              .key;
          final ink = Color.alphaBlend(color, Color(0xFF000000 | back));
          final a = ink.computeLuminance() + 0.05;
          final b = luminance(back) + 0.05;
          final ratio = a > b ? a / b : b / a;
          final size = style?.fontSize ?? 14;
          if (ratio < (size >= 24 ? 3 : 4.5)) {
            _faults.add('контраст ${ratio.toStringAsFixed(1)}: $text');
          }
        }
      }
      object.visitChildren(visit);
    }

    visit(root);
  }

  Future<void> _send(String kind, Object? meta, [List<int>? png]) async {
    await http.post(
      Uri.parse('$_sink/$kind'),
      headers: {
        if (meta != null)
          'x-meta': base64Url.encode(utf8.encode(jsonEncode(meta))),
      },
      body: png ?? const <int>[],
    );
  }
}
