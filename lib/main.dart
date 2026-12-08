import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'config/app_config.dart';
import 'config/strings.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/catalog_repository.dart';
import 'data/repositories/detection_repository.dart';
import 'data/repositories/inbox_repository.dart';
import 'data/repositories/liability_repository.dart';
import 'data/repositories/location_repository.dart';
import 'data/repositories/notification_repository.dart';
import 'data/repositories/settings_repository.dart';
import 'data/repositories/tool_repository.dart';
import 'data/repositories/transfer_repository.dart';
import 'data/repositories/user_repository.dart';
import 'data/repositories/vehicle_repository.dart';
import 'data/services/api_client.dart';
import 'data/services/app_lock_service.dart';
import 'data/services/biometric_service.dart';
import 'data/services/device_services.dart';
import 'data/services/geocoding_service.dart';
import 'data/services/notification_service.dart';
import 'data/services/push_service.dart';
import 'data/services/token_storage.dart';
import 'routing/router.dart';
import 'ui/map/map_screen.dart';
import 'routing/routes.dart';
import 'ui/core/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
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

  runApp(
    MultiProvider(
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
      ),
      child: const ToolSnapApp(),
    ),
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
}) {
  final catalog = CatalogRepository(api: api);
  final tools = ToolRepository(api: api);
  final transfers = TransferRepository(api: api);
  final vehicles = VehicleRepository(api: api);
  final users = UserRepository(api: api);
  final liabilities = LiabilityRepository(api: api);
  final inbox = InboxRepository(
    liabilities: liabilities,
    transfers: transfers,
    vehicles: vehicles,
    prefs: prefs,
  );
  final notificationRepository = NotificationRepository(
    local: notifications,
    push: push,
    users: users,
  );

  // Сповіщення: ініціалізація, реєстрація пристрою після входу
  // і відписка перед виходом.
  // З тимчасовим паролем сервер нічого, крім його зміни, не приймає.
  bool ready() =>
      auth.status == AuthStatus.signedIn && !auth.mustChangePassword;
  void registerDevice() {
    final userId = auth.user?.id;
    if (ready() && userId != null) {
      unawaited(notificationRepository.onSignedIn(userId));
    }
  }

  unawaited(notificationRepository.init().then((_) => registerDevice()));
  var wasReady = ready();
  auth.addListener(() {
    final isReady = ready();
    if (isReady && !wasReady) registerDevice();
    wasReady = isReady;
  });
  auth.onBeforeLogout = notificationRepository.onSigningOut;

  // Після виходу скидаємо кеші: наступний користувач може бути
  // з іншої компанії.
  auth.addListener(() {
    if (auth.status != AuthStatus.signedOut) return;
    catalog.clear();
    tools.clear();
    vehicles.clear();
    transfers.clear();
    inbox.clear();
  });

  return [
    ChangeNotifierProvider.value(value: auth),
    ChangeNotifierProvider(create: (_) => SettingsRepository(prefs)),
    ChangeNotifierProvider.value(value: transfers),
    Provider.value(value: catalog),
    Provider.value(value: tools),
    Provider.value(value: vehicles),
    Provider.value(value: users),
    Provider.value(value: liabilities),
    ChangeNotifierProvider.value(value: inbox),
    Provider.value(value: notificationRepository),
    Provider.value(value: notifications),
    Provider(create: (_) => DetectionRepository(api: api)),
    Provider(create: (_) => LocationRepository(api: api)),
    Provider.value(value: mapTiles),
    Provider.value(value: geocoding),
    Provider.value(value: geolocation),
    Provider.value(value: photoPicker),
  ];
}

class ToolSnapApp extends StatefulWidget {
  const ToolSnapApp({super.key});

  @override
  State<ToolSnapApp> createState() => _ToolSnapAppState();
}

class _ToolSnapAppState extends State<ToolSnapApp> with WidgetsBindingObserver {
  // Маршрутизатор створюється один раз, інакше зміна теми скидала б навігацію.
  late final GoRouter _router = createRouter(context.read<AuthRepository>());

  @override
  void initState() {
    super.initState();
    // Натискання на сповіщення відкриває екран з його payload.
    // Без сесії маршрутизатор сам перенаправить на вхід.
    context.read<NotificationService>().onOpen = _router.go;
    WidgetsBinding.instance.addObserver(this);
  }

  DateTime? _pausedAt;

  /// Після довгої паузи у фоні знову просимо PIN-код.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused:
        _pausedAt = DateTime.now();
      case AppLifecycleState.resumed:
        final pausedAt = _pausedAt;
        _pausedAt = null;
        if (pausedAt != null &&
            AppLockService.shouldLock(DateTime.now().difference(pausedAt))) {
          context.read<AuthRepository>().lock();
        }
      case AppLifecycleState.inactive ||
          AppLifecycleState.hidden ||
          AppLifecycleState.detached:
        break;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: S.appName,
      routerConfig: _router,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: context.watch<SettingsRepository>().themeMode,
      locale: const Locale('uk'),
      supportedLocales: const [Locale('uk')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
    );
  }
}
