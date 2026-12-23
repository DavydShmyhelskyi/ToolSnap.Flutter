import 'dart:async';
import 'dart:convert';
import 'dart:ui';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/data/local/local_database.dart';
import 'package:toolsnap_mobile/data/repositories/auth_repository.dart';
import 'package:toolsnap_mobile/data/repositories/detection_draft_store.dart';
import 'package:toolsnap_mobile/data/services/api_client.dart';
import 'package:toolsnap_mobile/data/services/app_lock_service.dart';
import 'package:toolsnap_mobile/data/services/token_storage.dart';
import 'package:toolsnap_mobile/data/sync/sync_service.dart';
import 'package:toolsnap_mobile/ui/home/home_screen.dart';
import 'package:toolsnap_mobile/ui/lock/lock_screen.dart';

import '../fakes.dart';

/// Системне вікно біометрії, яке чекає на палець.
class _SlowBiometrics extends FakeBiometricService {
  _SlowBiometrics() : super(available: true);
  Completer<bool>? c;
  @override
  Future<bool> authenticate(String reason) =>
      c == null ? Future.value(true) : c!.future;
}

/// Блокування PIN не обійти, а дані не лишаються після кінця сесії.
void main() {
  late FakeServer server;
  late FakeNotificationService notifications;
  late DateTime now;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'access',
      'refresh_token': 'refresh',
    });
    SharedPreferences.setMockInitialValues({
      'current_user': jsonEncode(authJson()),
    });
    server = FakeServer();
    notifications = FakeNotificationService();
    now = DateTime(2026, 12, 13, 12);
  });

  Future<void> start(WidgetTester t) => pumpApp(
    t,
    server: server,
    biometrics: FakeBiometricService(),
    notifications: notifications,
    clock: () => now,
  );

  Future<void> life(WidgetTester t, List<AppLifecycleState> s) async {
    for (final x in s) {
      t.binding.handleAppLifecycleStateChanged(x);
    }
    await t.pumpAndSettle();
  }

  const down = [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
  ];
  const unfocused = [AppLifecycleState.hidden, AppLifecycleState.inactive];

  testWidgets('10 хвилин у фоні — PIN', (t) async {
    await start(t);
    await life(t, down);
    now = now.add(const Duration(minutes: 10));
    await life(t, [...unfocused, AppLifecycleState.resumed]);
    expect(find.byType(LockScreen), findsOneWidget);
  });

  testWidgets('екран видно без фокуса після фону — теж PIN', (t) async {
    await start(t);
    await life(t, down);
    now = now.add(const Duration(minutes: 10));
    await life(t, unfocused);
    expect(find.byType(LockScreen), findsOneWidget);
  });

  testWidgets('коротке повернення без фокуса лік часу не скидає', (t) async {
    await start(t);
    await life(t, down);
    now = now.add(const Duration(minutes: 10));
    await life(t, unfocused);
    await life(t, [AppLifecycleState.hidden, AppLifecycleState.paused]);
    now = now.add(const Duration(seconds: 5));
    await life(t, [...unfocused, AppLifecycleState.resumed]);
    expect(find.byType(HomeScreen), findsNothing);
    expect(find.byType(LockScreen), findsOneWidget);
  });

  testWidgets('годинник перевели назад — PIN', (t) async {
    await start(t);
    await life(t, down);
    now = now.subtract(const Duration(hours: 1));
    await life(t, [...unfocused, AppLifecycleState.resumed]);
    expect(find.byType(LockScreen), findsOneWidget);
  });

  test('відбиток, прикладений після кінця сесії, нікого не впускає', () async {
    const tokens = TokenStorage();
    final bio = _SlowBiometrics();
    final api = ApiClient(
      baseUrl: 'http://api.test',
      tokens: tokens,
      httpClient: MockClient((r) async => http.Response('', 401)),
    );
    final auth = AuthRepository(
      api: api,
      tokens: tokens,
      prefs: await SharedPreferences.getInstance(),
      biometrics: bio,
      lock: const AppLockService(),
    );
    await const AppLockService().setPin(testPin);
    await const AppLockService().setBiometricEnabled(true);
    await auth.restore();
    expect(auth.status, AuthStatus.locked);
    bio.c = Completer();
    final unlocking = auth.unlockWithBiometrics();
    await expectLater(api.get('x'), throwsA(isA<ApiException>()));
    await pumpEventQueue();
    expect(auth.status, AuthStatus.signedOut);
    bio.c!.complete(true);
    await unlocking;
    expect(auth.status, AuthStatus.signedOut);
  });

  test('паралельні перевірки PIN рахуються кожна', () async {
    const lock = AppLockService();
    await lock.setPin('0055');
    final r = await Future.wait([
      for (var i = 0; i < 60; i++) lock.verify('$i'.padLeft(4, '0')),
    ]);
    expect(r, isNot(contains(PinCheck.correct)));
  });

  test('незашифрована чернетка попередньої версії переїздить у базу', () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('detection_draft', '{}');
    final database = LocalDatabase.inMemory();

    DetectionDraftStore(prefs: prefs, database: () => database);

    expect(prefs.getString('detection_draft'), isNull);
    expect(database.meta('detection_draft'), '{}');
    // Вихід з облікового запису стирає її разом з рештою даних.
    database.clearCache();
    expect(database.meta('detection_draft'), isNull);
  });

  testWidgets('сесію закрито з панелі: нагадування прибрано', (t) async {
    await start(t);
    final auth = t.element(find.byType(HomeScreen)).read<AuthRepository>();
    final sync = t.element(find.byType(HomeScreen)).read<SyncService>();
    server.disabled = true;
    await sync.sync();
    await t.pumpAndSettle();
    expect(auth.status, AuthStatus.signedOut);
    expect(notifications.cleared, isTrue);
  });
}
