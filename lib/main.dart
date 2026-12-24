import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'config/app_config.dart';
import 'config/strings.dart';
import 'data/local/local_database.dart';
import 'data/models/work_models.dart' show Modules;
import 'data/repositories/auth_repository.dart';
import 'data/repositories/detection_draft_store.dart';
import 'data/repositories/catalog_repository.dart';
import 'data/repositories/detection_repository.dart';
import 'data/repositories/form_draft_store.dart';
import 'data/repositories/inbox_repository.dart';
import 'data/repositories/liability_repository.dart';
import 'data/repositories/location_repository.dart';
import 'data/repositories/notification_repository.dart';
import 'data/repositories/settings_repository.dart';
import 'data/repositories/admin_login_repository.dart';
import 'data/repositories/app_icon_repository.dart';
import 'data/services/app_icon_service.dart';
import 'data/repositories/photo_check_repository.dart';
import 'data/repositories/rental_repository.dart';
import 'data/repositories/damage_repository.dart';
import 'data/repositories/work_edit_repository.dart';
import 'data/repositories/language_repository.dart';
import 'data/repositories/showcase_repository.dart';
import 'data/repositories/subscription_repository.dart';
import 'data/repositories/work_report_repository.dart';
import 'data/repositories/work_time_repository.dart';
import 'data/repositories/tool_repository.dart';
import 'data/repositories/transfer_repository.dart';
import 'data/repositories/user_repository.dart';
import 'data/repositories/vehicle_repository.dart';
import 'data/services/api_client.dart';
import 'data/services/app_lock_service.dart';
import 'data/services/biometric_service.dart';
import 'data/services/connectivity_service.dart';
import 'data/services/device_services.dart';
import 'data/services/geocoding_service.dart';
import 'data/services/notification_service.dart';
import 'data/services/push_service.dart';
import 'data/services/token_storage.dart';
import 'data/sync/local_store.dart';
import 'data/sync/sync_service.dart';
import 'routing/router.dart';
import 'ui/map/map_screen.dart';
import 'routing/routes.dart';
import 'ui/core/startup_failure.dart';
import 'utils/off_thread.dart';
import 'ui/core/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  useIsolates = true;
  await _start();
}

/// Без цієї перевірки помилка до першого кадру лишила б порожній екран назавжди.
Future<void> _start() async {
  Widget app;
  try {
    app = await _build();
  } on Object catch (e) {
    debugPrint('Старт: ${e.runtimeType}');
    app = StartupFailure(
      onRetry: () => unawaited(_start()),
      onStartOver: () async {
        await LocalDatabase.startOver();
        await _start();
      },
    );
  }
  runApp(app);
}

Future<Widget> _build() async {
  final prefs = await SharedPreferences.getInstance();
  S.use(prefs.getString(LanguageRepository.languageKey) ?? 'uk');
  const tokens = TokenStorage();
  final api = ApiClient(baseUrl: AppConfig.apiBaseUrl, tokens: tokens);
  final auth = AuthRepository(
    api: api,
    tokens: tokens,
    prefs: prefs,
    biometrics: BiometricService(),
    lock: const AppLockService(),
  );
  // Читає лише локальне сховище, тому не затримує перший кадр.
  await auth.restore();
  final database = await LocalDatabase.openForApp();

  return MultiProvider(
    providers: buildProviders(
      api: api,
      auth: auth,
      prefs: prefs,
      geolocation: GeolocationService(),
      photoPicker: PhotoPickerService(),
      notifications: NotificationService(),
      push: PushService(defaultRoute: Routes.myTools),
      mapTiles: MapTileSource.openStreetMap,
      geocoding: GeocodingService(),
      appIcons: AppIconService.platform(),
      database: database,
      connectivity: ConnectivityService(),
    ),
    child: const ToolSnapApp(),
  );
}

/// Репозиторії застосунку. Окрема функція, щоб тести збирали
/// той самий набір поверх підробленого HTTP-клієнта.
List<SingleChildWidget> buildProviders({
  required ApiClient api,
  required AuthRepository auth,
  required SharedPreferences prefs,
  required GeolocationService geolocation,
  required PhotoPickerService photoPicker,
  required NotificationService notifications,
  required PushService push,
  required MapTileSource mapTiles,
  required GeocodingService geocoding,
  required LocalDatabase database,
  required ConnectivityService connectivity,
  required AppIconService appIcons,
}) {
  final store = LocalStore(real: database, auth: auth);
  final subscription = SubscriptionRepository(api: api, prefs: prefs);
  photoPicker.showOutlines = () =>
      subscription.modules.contains(Modules.cameraContours);
  api.onPaymentRequired = () => unawaited(subscription.refresh());
  final sync = SyncService(
    api: api,
    auth: auth,
    store: store,
    subscription: subscription,
  );
  final language = LanguageRepository(api: api, prefs: prefs);
  // Мову й словник звіряємо після входу, а не на кожне блокування чи оновлення токена.
  String? greeted;
  auth.addListener(() {
    if (auth.inShowcase || store.demo) return;
    final id = auth.status == AuthStatus.signedOut ? null : auth.user?.id;
    if (id != null && id != greeted) unawaited(language.sync());
    greeted = id;
  });
  final damage = DamageRepository(api: api, store: store, sync: sync);
  final workEdits = WorkEditRepository(
    api: api,
    store: store,
    sync: sync,
    prefs: prefs,
  );
  final catalog = CatalogRepository(store: store);
  final tools = ToolRepository(api: api, store: store);
  final transfers = TransferRepository(store: store, sync: sync);
  final vehicles = VehicleRepository(api: api, store: store, sync: sync);
  final users = UserRepository(api: api, store: store);
  final liabilities = LiabilityRepository(store: store, sync: sync);
  final inbox = InboxRepository(
    liabilities: liabilities,
    transfers: transfers,
    vehicles: vehicles,
    prefs: prefs,
    store: store,
    manager: () => auth.user?.isManager ?? false,
  );
  final drafts = DetectionDraftStore(
    prefs: prefs,
    database: () => store.database,
  );
  final forms = FormDraftStore(database: () => store.database);
  // Спершу повертаємо знімок, який зробили, поки Android закрив застосунок, і лише тоді
  // прибираємо тимчасові файли попередніх запусків.
  unawaited(
    forms.recover(photoPicker.lost).then((_) async {
      // Знімок ще може надійти: його файл не чіпаємо до наступного запуску.
      if (!forms.expecting) await photoPicker.sweep();
    }),
  );
  final detection = DetectionRepository(api: api, store: store, sync: sync);
  final showcase = ShowcaseRepository(
    api: api,
    auth: auth,
    store: store,
    sync: sync,
    subscription: subscription,
    drafts: drafts,
    geolocation: geolocation,
  );
  api.onShowcaseEnded = () => unawaited(showcase.leave());
  auth.onDropShowcase = showcase.drop;
  // Вимкнений пристрій здає справжню чергу, а не вигадану.
  api.onSessionRevoked = (token) {
    if (auth.inShowcase) showcase.drop();
    return sync.surrender(token);
  };
  final notificationRepository = NotificationRepository(
    local: notifications,
    push: push,
    users: users,
    prefs: prefs,
  );

  // Сповіщення: ініціалізація, реєстрація пристрою після входу
  // і відписка перед виходом.
  // З тимчасовим паролем сервер нічого, крім його зміни, не приймає.
  bool ready() =>
      auth.status == AuthStatus.signedIn && !auth.mustChangePassword;
  String? registered;
  void registerDevice() {
    // Пристрій належить власникові сесії, а не людині з презентації. Раз за запуск: кожне
    // розблокування запитів не потребує.
    final userId = auth.account?.id;
    if (ready() && userId != null && userId != registered && !auth.inShowcase) {
      registered = userId;
      unawaited(notificationRepository.onSignedIn(userId));
    }
  }

  // Без оплати власник компанії бачить лише демо на телефоні; після оплати демо зникає
  // і застосунок працює зі справжніми даними.
  void applyMode() {
    if (auth.inShowcase) return;
    final owner = auth.user?.role == 'owner';
    if (subscription.isDemo && owner && ready()) {
      store.enterDemo();
    } else if (store.demo && subscription.state != SubscriptionState.unknown) {
      store.leaveDemo();
      unawaited(sync.sync());
    }
  }

  subscription.addListener(applyMode);

  // Після входу чи розблокування: відправити чергу, забрати зміни.
  Future<void> startSync() async {
    // Розробнику застосунку дані компаній закриті (сервер — 403): він лише підтверджує вхід
    // у панель, підписку й синхронізацію не запитуємо.
    if (auth.user?.isDeveloper ?? false) return;
    // Щойно синхронізувалися (наприклад, поки був екран PIN), і відправляти нічого.
    final last = sync.lastSyncAt;
    if (last != null &&
        store.hasData &&
        !store.demo &&
        store.pendingCount == 0 &&
        DateTime.now().difference(last) < const Duration(minutes: 1)) {
      return;
    }
    await subscription.refresh();
    applyMode();
    // У демо нічого не питаємо в сервера.
    if (store.demo) return;

    // Незадовго до кінця сесії продовжуємо її, щойно є зв'язок.
    if (auth.sessionExpiringSoon) {
      try {
        await api.extendSession();
      } on Exception {
        // Без мережі нагадування лишається.
      }
    }
    await sync.sync();
    final ends = auth.sessionEndsAt;
    if (ends != null) {
      await notificationRepository.remindSessionEnd(
        ends,
        AuthRepository.sessionWarning,
      );
    }
  }

  notificationRepository
    ..hideWhileShowing = drafts.isShowing
    ..paused = () => auth.inShowcase;
  unawaited(
    notificationRepository.init(onPush: () => unawaited(sync.sync())).then((_) {
      registerDevice();
      if (ready()) unawaited(startSync());
    }),
  );
  var wasReady = ready();
  auth.addListener(() {
    final isReady = ready();
    if (isReady && !wasReady) {
      registerDevice();
      unawaited(startSync());
    }
    wasReady = isReady;
  });
  auth.onRoleChanged = () {
    store.needsFull();
    unawaited(sync.sync());
  };
  // Вихід з власної волі: копію даних стираємо, черга чекає входу.
  auth.onBeforeLogout = (userId) async {
    await notificationRepository.onSigningOut(userId);
    store.clearCache();
    unawaited(photoPicker.sweep());
  };
  auth.addListener(() {
    if (auth.status != AuthStatus.signedOut) return;
    registered = null;
    inbox.clear();
    unawaited(subscription.clear());
    // Сесію могли закрити й з панелі: нагадування з назвами інструментів теж прибираємо.
    unawaited(notifications.clear());
  });

  // Після кожної вдалої синхронізації донесемо серверу ідентифікатор пристрою,
  // якщо раніше не було зв'язку.
  sync.addListener(() {
    final userId = auth.account?.id;
    if (!sync.syncing &&
        !sync.offline &&
        userId != null &&
        !auth.inShowcase &&
        ready()) {
      unawaited(notificationRepository.flush(userId));
      // Скасування розпізнавання, натиснуті без мережі.
      unawaited(drafts.flushCancels(detection.cancelJob));
    }
  });

  // Мережа з'явилася — відправляємо чергу.
  // Чернетки правок самі не надсилаються: лише нагадуємо їх підтвердити.
  connectivity.restored.listen((_) {
    if (!ready()) return;
    unawaited(sync.sync());
    if (auth.user != null && workEdits.hasDrafts) {
      unawaited(
        notifications.show(
          title: S.confirmEdits,
          body: S.confirmEditsHint,
          route: Routes.workTime,
        ),
      );
    }
  }, onError: (Object _) {});

  return [
    ChangeNotifierProvider<LanguageRepository>.value(value: language),
    Provider<DamageRepository>.value(value: damage),
    ChangeNotifierProvider<WorkEditRepository>.value(value: workEdits),
    ChangeNotifierProvider.value(value: auth),
    ChangeNotifierProvider.value(value: store),
    ChangeNotifierProvider.value(value: subscription),
    ChangeNotifierProvider.value(value: sync),
    ChangeNotifierProvider(create: (_) => SettingsRepository(prefs)),
    ChangeNotifierProvider(
      create: (_) =>
          AppIconRepository(service: appIcons, prefs: prefs)..restore(),
    ),
    ChangeNotifierProvider.value(value: transfers),
    Provider(create: (_) => AdminLoginRepository(api: api)),
    Provider.value(value: catalog),
    Provider.value(value: tools),
    Provider.value(value: vehicles),
    Provider.value(value: users),
    Provider.value(value: liabilities),
    Provider(
      create: (_) => WorkTimeRepository(store: store, sync: sync),
    ),
    Provider(
      create: (_) => WorkReportRepository(store: store, sync: sync),
    ),
    Provider(
      create: (_) => RentalRepository(store: store, sync: sync),
    ),
    Provider(create: (_) => PhotoCheckRepository(api: api)),
    ChangeNotifierProvider.value(value: inbox),
    Provider.value(value: notificationRepository),
    Provider.value(value: drafts),
    Provider.value(value: forms),
    Provider.value(value: notifications),
    Provider.value(value: detection),
    Provider.value(value: showcase),
    Provider(create: (_) => LocationRepository(store: store)),
    Provider.value(value: mapTiles),
    Provider.value(value: geocoding),
    Provider.value(value: geolocation),
    Provider.value(value: photoPicker),
  ];
}

class ToolSnapApp extends StatefulWidget {
  const ToolSnapApp({super.key, this.clock = DateTime.now});

  /// Для тестів паузи у фоні.
  final DateTime Function() clock;

  @override
  State<ToolSnapApp> createState() => _ToolSnapAppState();
}

class _ToolSnapAppState extends State<ToolSnapApp> with WidgetsBindingObserver {
  // Маршрутизатор створюється один раз, інакше зміна теми скидала б навігацію.
  late final GoRouter _router = createRouter(
    context.read<AuthRepository>(),
    context.read<DetectionDraftStore>(),
    context.read<FormDraftStore>(),
  );

  @override
  void initState() {
    super.initState();
    // Натискання на сповіщення відкриває екран з його payload.
    // Без сесії маршрутизатор сам перенаправить на вхід.
    context.read<NotificationService>().onOpen = _openFromNotification;
    WidgetsBinding.instance.addObserver(this);
    _sync = context.read<SyncService>();
    _language = context.read<LanguageRepository>()..addListener(_rebuildAll);
    if (context.read<AuthRepository>().user != null) {
      unawaited(_language.sync());
    }
  }

  late final LanguageRepository _language;
  late final SyncService _sync;

  /// Рядки читаються під час побудови, тому після зміни мови перемальовуємо все дерево.
  void _rebuildAll() {
    void mark(Element element) {
      element.markNeedsBuild();
      element.visitChildren(mark);
    }

    (context as Element).visitChildren(mark);
  }

  void _openFromNotification(String route) {
    // Після довгої паузи натискання приходить раніше за «resumed»: спершу блокуємо,
    // інакше екран відкрився б і одразу загубився за PIN-кодом.
    _lockIfStale();
    context.read<AuthRepository>().openFromNotification(route);
    _router.go(route);
  }

  void _lockIfStale() {
    final pausedAt = _pausedAt;
    if (pausedAt != null &&
        AppLockService.shouldLock(widget.clock().difference(pausedAt))) {
      _pausedAt = null;
      context.read<AuthRepository>().lock();
    }
  }

  DateTime? _pausedAt;

  /// Повертаючись після довгої перерви, оновлюємо дані.
  static const _staleAfter = Duration(minutes: 5);

  /// Після довгої паузи у фоні знову просимо PIN-код.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused:
        // Лік іде від першого згортання: повернення без фокуса його не починає заново.
        _pausedAt ??= widget.clock();
        _sync.pause();
        context.read<LocalStore>().compact();
      case AppLifecycleState.resumed:
        _lockIfStale();
        _pausedAt = null;
        final last = _sync.lastSyncAt;
        _sync.resume(
          stale: last == null || DateTime.now().difference(last) > _staleAfter,
        );
      case AppLifecycleState.inactive:
        // Після фону екран уже видно, хоч фокуса ще немає (розділений екран, вікно
        // поверх): дані без PIN не показуємо й тут.
        _lockIfStale();
      case AppLifecycleState.hidden || AppLifecycleState.detached:
        break;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _sync.pause();
    _language.removeListener(_rebuildAll);
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: S.appName,
      routerConfig: _router,
      theme: AppTheme.build(
        Brightness.light,
        header: context.watch<SettingsRepository>().headerColor,
      ),
      darkTheme: AppTheme.build(
        Brightness.dark,
        header: context.watch<SettingsRepository>().headerColor,
      ),
      themeMode: context.watch<SettingsRepository>().themeMode,
      locale: Locale(context.watch<LanguageRepository>().code),
      supportedLocales: const [Locale('uk'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
    );
  }
}
