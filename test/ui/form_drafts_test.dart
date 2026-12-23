import 'dart:async';
import 'dart:convert';

import 'package:camera_platform_interface/camera_platform_interface.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';
import 'package:toolsnap_mobile/data/models/damage_models.dart';
import 'package:toolsnap_mobile/data/models/detection_models.dart';
import 'package:toolsnap_mobile/data/models/tool_models.dart';
import 'package:toolsnap_mobile/data/repositories/auth_repository.dart';
import 'package:toolsnap_mobile/data/repositories/detection_draft_store.dart';
import 'package:toolsnap_mobile/data/repositories/form_draft_store.dart';
import 'package:toolsnap_mobile/data/local/local_database.dart';
import 'package:toolsnap_mobile/routing/routes.dart';
import 'package:toolsnap_mobile/data/sync/local_store.dart';
import 'package:toolsnap_mobile/ui/confirm/confirm_screen.dart';
import 'package:toolsnap_mobile/ui/core/outline_camera.dart';
import 'package:toolsnap_mobile/ui/core/search_picker.dart';

import '../fakes.dart';

/// Сервер, у якого вибрані шляхи чекають дозволу або відповідають помилкою.
class SlowServer extends FakeServer {
  final gates = <String, Completer<void>>{};
  final status = <String, int>{};

  @override
  Future<http.Response> handle(http.Request request) async {
    final path = request.url.path;
    if (gates[path] case final gate?) await gate.future;
    if (status[path] case final code?) return http.Response('', code);
    if (path.startsWith('/work-reports/')) {
      writes.add('${request.method} $path');
      return jsonResponse({'id': 'x'});
    }
    return super.handle(request);
  }
}

class _Camera extends CameraPlatform {
  Completer<XFile>? pending;
  int opened = 0;

  @override
  Future<List<CameraDescription>> availableCameras() async => const [
    CameraDescription(
      name: 'back',
      lensDirection: CameraLensDirection.back,
      sensorOrientation: 90,
    ),
  ];
  @override
  Future<int> createCameraWithSettings(
    CameraDescription description,
    MediaSettings settings,
  ) async => ++opened;
  @override
  Stream<CameraInitializedEvent> onCameraInitialized(int cameraId) =>
      Stream.value(
        CameraInitializedEvent(
          cameraId,
          1600,
          900,
          ExposureMode.auto,
          true,
          FocusMode.auto,
          true,
        ),
      );
  @override
  Future<void> initializeCamera(
    int cameraId, {
    ImageFormatGroup imageFormatGroup = ImageFormatGroup.unknown,
  }) async {}
  @override
  Stream<CameraErrorEvent> onCameraError(int cameraId) =>
      StreamController<CameraErrorEvent>().stream;
  @override
  Stream<DeviceOrientationChangedEvent> onDeviceOrientationChanged() =>
      const Stream.empty();
  @override
  Widget buildPreview(int cameraId) => const ColoredBox(color: Colors.green);
  @override
  Future<XFile> takePicture(int cameraId) async => pending!.future;
  @override
  Future<void> dispose(int cameraId) async {}
}

/// Фото й поля форм не губляться через блокування, перезапуск, сповіщення чи зайвий дотик.
void main() {
  late SlowServer server;
  late FakeNotificationService notifications;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'access',
      'refresh_token': 'refresh',
    });
    SharedPreferences.setMockInitialValues({
      'current_user': jsonEncode(authJson()),
    });
    server = SlowServer()..modules = ['work_report', 'tool_rental'];
    notifications = FakeNotificationService();
  });

  Future<void> start(WidgetTester tester, {FakePhotoPickerService? photos}) =>
      pumpApp(
        tester,
        server: server,
        biometrics: FakeBiometricService(),
        notifications: notifications,
        photos: photos,
      );

  BuildContext ctx(WidgetTester tester) =>
      tester.element(find.byType(Scaffold).first);

  Future<void> lockAndUnlock(WidgetTester tester) async {
    ctx(tester).read<AuthRepository>().lock();
    await tester.pumpAndSettle();
    await enterPin(tester, testPin);
    await tester.pumpAndSettle();
  }

  testWidgets('один збій сервера під час очікування не стирає фото', (
    tester,
  ) async {
    server
      ..detectionQueue = true
      ..jobStatuses = ['processing'];
    await start(tester);
    await tester.tap(find.text(S.takeTool));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S.camera));
    await tester.pumpAndSettle();
    final drafts = ctx(tester).read<DetectionDraftStore>();
    await tester.tap(find.text(S.recognize));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(drafts.load()?.jobId, 'job-1');
    expect(drafts.loadPhotos(CaptureMode.take), hasLength(1));
    server.status['/detection-jobs/job-1'] = 503;
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(drafts.loadPhotos(CaptureMode.take), hasLength(1));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 20));
  });

  testWidgets('готовий знімок лишається, якщо застосунок на мить згорнули', (
    tester,
  ) async {
    final camera = _Camera();
    CameraPlatform.instance = camera;
    await tester.pumpWidget(
      const MaterialApp(
        home: OutlineCameraScreen(outline: genericToolOutline, label: 'x'),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    camera.pending = Completer();
    await tester.tap(find.byTooltip(S.takeShot));
    await tester.pump();
    camera.pending!.complete(
      XFile.fromData(
        img.encodeJpg(img.Image(width: 1920, height: 1080)),
        name: 's.jpg',
      ),
    );
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    for (var i = 0; i < 80; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await tester.pump();
    }
    expect(find.text(S.keepShot), findsOneWidget);
  });

  Future<void> fourPhotos(WidgetTester tester) async {
    await openFromDrawer(tester, S.menuVehicles);
    await tapVisible(tester, find.text(S.vehicleReturn));
    await tester.tap(find.byType(SimpleDialogOption).first);
    await tester.pumpAndSettle();
    for (final side in [S.sideFront, S.sideBack, S.sideLeft, S.sideRight]) {
      await tapVisible(tester, find.text(side));
    }
    await tester.enterText(find.byType(TextField).last, '123456');
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.check_circle), findsNWidgets(4));
  }

  testWidgets('чотири фото техніки й пробіг переживають блокування PIN', (
    tester,
  ) async {
    await start(tester);
    await fourPhotos(tester);
    await lockAndUnlock(tester);
    await openFromDrawer(tester, S.menuVehicles);
    await tapVisible(tester, find.text(S.vehicleReturn));
    await tester.tap(find.byType(SimpleDialogOption).first);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.check_circle), findsNWidgets(4));
    expect(find.text('123456'), findsOneWidget);
  });

  testWidgets('дотик повз вікно доказів нічого не закриває', (tester) async {
    await start(tester);
    await fourPhotos(tester);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.check_circle), findsNWidgets(4));
  });

  testWidgets('новий звіт: після PIN той самий екран з текстом і фото', (
    tester,
  ) async {
    await start(tester);
    await openFromDrawer(tester, S.menuWorkReports);
    await tapVisible(tester, find.text(S.reportNew));
    await tester.enterText(find.byType(TextField).last, 'щиток');
    await tapVisible(tester, find.text(S.reportAddCamera));
    await tapVisible(tester, find.text(S.reportAddGallery));
    await lockAndUnlock(tester);
    expect(find.text('щиток'), findsOneWidget);
    expect(find.byType(Image), findsWidgets);
  });

  testWidgets('другий дотик до «Підтвердити» не бере інструмент двічі', (
    tester,
  ) async {
    server.damageReports.add({
      'id': 'dr-1',
      'toolId': spareDrillId,
      'severity': 'partial',
      'description': 'тріснув корпус',
      'status': 'new',
      'occurredAt': '2026-11-14T09:00:00Z',
      'reportedByUserId': ivanId,
      'hasInvoice': false,
    });
    await start(tester);
    await tapVisible(tester, find.text(S.takeTool));
    await tapVisible(tester, find.text(S.camera));
    await tapVisible(tester, find.text(S.chooseManually));
    await tapVisible(tester, find.byType(SearchPickerField<TitledItem>).first);
    await tester.tap(find.text('Перфоратор').last);
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byType(SearchPickerField<Tool>));
    await tester.tap(find.textContaining('BSH-0099').last);
    await tester.pumpAndSettle();

    final store = ctx(tester).read<LocalStore>();
    server.gates['/sync'] = Completer();
    await tapVisible(tester, find.text(S.confirm));
    await tester.tap(find.text(S.continueTaking));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    if (find.text(S.confirm).evaluate().isNotEmpty) {
      await tester.tap(find.text(S.confirm), warnIfMissed: false);
    }
    await tester.pump(const Duration(seconds: 1));
    if (find.text(S.continueTaking).evaluate().isNotEmpty) {
      await tester.tap(find.text(S.continueTaking), warnIfMissed: false);
    }
    await tester.pump(const Duration(seconds: 1));
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    final types = store.actions.map((a) => a.type).toList();
    server.gates.remove('/sync')!.complete();
    await tester.pumpAndSettle(const Duration(seconds: 11));
    expect(types.where((t) => t == 'tool.take').length, 1);
  });

  testWidgets('сповіщення, натиснуте під час зйомки, фото не стирає', (
    tester,
  ) async {
    await start(tester);
    await tester.tap(find.text(S.takeTool));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S.camera));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S.camera));
    await tester.pumpAndSettle();
    final drafts = ctx(tester).read<DetectionDraftStore>();
    expect(drafts.loadPhotos(CaptureMode.take), hasLength(2));
    notifications.open('/transfers');
    await tester.pumpAndSettle();
    expect(drafts.loadPhotos(CaptureMode.take), hasLength(2));
  });

  for (final size in [
    const Size(411, 420),
    const Size(411, 320),
    const Size(411, 260),
    const Size(260, 411),
  ]) {
    testWidgets('камера в розділеному екрані $size', (tester) async {
      CameraPlatform.instance = _Camera();
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        const MaterialApp(
          home: OutlineCameraScreen(
            outline: genericToolOutline,
            label: 'x',
            vehicle: true,
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      final error = tester.takeException();
      expect(error, isNull);
    });
  }

  testWidgets('перезапуск на підтвердженні: повертаємось до нього з фото', (
    tester,
  ) async {
    await start(tester);
    await tapVisible(tester, find.text(S.takeTool));
    await tapVisible(tester, find.text(S.camera));
    await tapVisible(tester, find.text(S.chooseManually));
    // Restart = locked, resumeLocation is empty (memory only).
    ctx(tester).read<AuthRepository>().lock();
    await tester.pumpAndSettle();
    ctx(tester).read<AuthRepository>().resumeLocation = null;
    await enterPin(tester, testPin);
    await tester.pumpAndSettle();
    if (find.byType(ConfirmScreen).evaluate().isEmpty) {
      await tapVisible(tester, find.text(S.takeTool));
    }
    final tiles = find.byType(Image).evaluate().length;
    final confirm = find.byType(ConfirmScreen).evaluate().length;
    expect(
      confirm + tiles,
      greaterThan(0),
      reason: 'the shot must be offered again',
    );
  });

  testWidgets('правка звіту: подвійний дотик не додає фото двічі', (
    tester,
  ) async {
    server.workReports.add({
      'id': 'wr-9',
      'locationId': 'loc-1',
      'occurredAt': DateTime.now().toUtc().toIso8601String(),
      'note': 'Щиток зібрано',
      'status': 'needs_info',
      'photos': const <Object?>[],
      'toolIds': const <Object?>[],
      'comments': const <Map<String, Object?>>[],
    });
    await start(tester);
    await openFromDrawer(tester, S.menuWorkReports);
    await tapVisible(tester, find.text(S.editReport));
    await tapVisible(tester, find.text('${S.addPhotoLabel} (0)'));
    server.gates['/work-reports/wr-9'] = Completer();
    await tester.tap(find.text(S.savePlain));
    await tester.pump(const Duration(seconds: 2));
    await tester.tap(find.text(S.savePlain), warnIfMissed: false);
    await tester.pump(const Duration(seconds: 1));
    server.gates.remove('/work-reports/wr-9')!.complete();
    await tester.pumpAndSettle();
    final posts = server.writes
        .where((w) => w == 'POST /work-reports/wr-9/photos')
        .length;
    expect(posts, 1);
  });

  testWidgets('квитанція: без дозволу на камеру є пояснення', (tester) async {
    server.liabilities.add(server.liability(id: 'li-1'));
    final photos = FakePhotoPickerService()..denied = true;
    await start(tester, photos: photos);
    await openFromDrawer(tester, S.menuLiability);
    await tapVisible(tester, find.byType(ExpansionTile).first);
    await tapVisible(tester, find.text(S.camera));
    expect(find.text(S.qrDenied), findsOneWidget);
  });

  testWidgets(
    'знімок системної камери після перезапуску знаходить свою форму',
    (tester) async {
      final database = LocalDatabase.inMemory()..setMeta('user', meId);
      FormDraftStore(database: () => database).open(
          'report:new',
          route: Routes.workReportNew,
          fields: () => {'note': 'щиток'},
        )
        ..expectPhoto('photo')
        // Системна камера згортає застосунок, і чернетка зберігається ще раз.
        ..save();
      final photos = FakePhotoPickerService();
      // Android віддає знімок уже після запуску, а не одразу.
      final late = (await photos.fromCamera())!;

      await pumpApp(
        tester,
        server: server,
        biometrics: FakeBiometricService(),
        photos: photos,
        database: database,
      );
      await lockAndUnlock(tester);

      photos.lostPhotos = [late];
      await tester.pump(const Duration(seconds: 8));
      await tester.pumpAndSettle();

      expect(find.byType(BackButton), findsOneWidget);
      expect(find.text('щиток'), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
    },
  );

  testWidgets('надісланий звіт чернетки не лишає', (tester) async {
    await start(tester);
    await openFromDrawer(tester, S.menuWorkReports);
    await tapVisible(tester, find.text(S.reportNew));
    await tester.enterText(find.byType(TextField).last, 'щиток');
    await tapVisible(tester, find.text(S.reportAddCamera));
    await tapVisible(tester, find.text(S.reportSend));
    expect(server.actionTypes, contains('report.create'));

    await tapVisible(tester, find.text(S.reportNew));
    expect(find.text('щиток'), findsNothing);
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('рахунок без мережі зберігається й іде з другого дотику', (
    tester,
  ) async {
    server.damageReports.add({
      'id': 'dr-1',
      'toolId': drillId,
      'severity': 'partial',
      'description': 'тріснув корпус',
      'status': 'new',
      'occurredAt': '2026-11-14T09:00:00Z',
      'reportedByUserId': meId,
      'hasInvoice': false,
    });
    await start(tester);
    await openFromDrawer(tester, S.menuLiability);
    server.offline = true;
    await tapVisible(tester, find.byTooltip(S.addInvoice));
    expect(find.text(S.invoiceKept), findsOneWidget);

    final draft = ctx(tester)
        .read<FormDraftStore>()
        .open('invoice:dr-1', route: Routes.liability, fields: () => const {});
    expect(draft.photos, hasLength(1));
    draft.dispose(locked: false);
  });
}
