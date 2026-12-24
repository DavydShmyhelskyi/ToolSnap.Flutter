import 'dart:async';
import 'dart:math';

import 'package:camera/camera.dart' show CameraPreview;
import 'package:camera_platform_interface/camera_platform_interface.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:toolsnap_mobile/config/strings.dart';
import 'package:toolsnap_mobile/data/models/damage_models.dart';
import 'package:toolsnap_mobile/data/models/detection_models.dart';
import 'package:toolsnap_mobile/data/services/photo_resize.dart';
import 'package:toolsnap_mobile/ui/core/outline_camera.dart';

/// Камера без пристрою: рахує відкриття й закриття, знімок може не вдатися.
class _FakeCamera extends CameraPlatform {
  int opened = 0;
  int closed = 0;
  bool denied = false;

  /// Скільки разів питали дозвіл і чи вікно запиту ще на екрані.
  int asked = 0;
  Completer<void>? prompt;
  bool shotFails = false;

  /// Знімок зависає, доки не завершать.
  Completer<XFile>? pending;
  final flash = <FlashMode>[];
  final focus = <Point<double>?>[];
  final exposure = <Point<double>?>[];

  static final _jpeg = img.encodeJpg(img.Image(width: 8, height: 6));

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
  ) async {
    asked++;
    await prompt?.future;
    if (denied) throw PlatformException(code: 'CameraAccessDenied');
    return ++opened;
  }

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
  Future<XFile> takePicture(int cameraId) async {
    if (pending case final shot?) return shot.future;
    if (shotFails) throw PlatformException(code: 'capture');
    return XFile.fromData(_jpeg, name: 'shot.jpg');
  }

  @override
  Future<void> setFlashMode(int cameraId, FlashMode mode) async =>
      flash.add(mode);

  @override
  Future<void> setFocusPoint(int cameraId, Point<double>? point) async =>
      focus.add(point);

  @override
  Future<void> setExposurePoint(int cameraId, Point<double>? point) async =>
      exposure.add(point);

  @override
  Future<void> dispose(int cameraId) async => closed++;
}

void main() {
  late _FakeCamera camera;
  PickedPhoto? result;
  var unavailable = false;

  setUp(() {
    camera = _FakeCamera();
    CameraPlatform.instance = camera;
    result = null;
    unavailable = false;
  });

  Future<void> open(
    WidgetTester tester, {
    Size size = const Size(411, 914),
    bool vehicle = false,
    bool framed = true,
    double textScale = 1,
    VoidCallback? onDenied,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await Navigator.push<PickedPhoto>(
              context,
              MaterialPageRoute(
                builder: (_) => OutlineCameraScreen(
                  outline: !framed
                      ? null
                      : vehicle
                      ? genericVehicleOutline
                      : genericToolOutline,
                  label: 'Спереду',
                  vehicle: vehicle,
                  onUnavailable: () => unavailable = true,
                  onDenied: onDenied,
                ),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
  }

  Finder shutter() => find.byTooltip(S.takeShot);
  bool enabled(WidgetTester tester) =>
      tester
          .widget<FloatingActionButton>(find.byType(FloatingActionButton))
          .onPressed !=
      null;

  /// Зменшення знімка йде в окремому ізоляті — потрібен справжній час.
  Future<void> shoot(WidgetTester tester) async {
    await tester.tap(shutter());
    for (var i = 0; i < 50 && find.text(S.keepShot).evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await tester.pump();
      if (find.text(S.shotFailed).evaluate().isNotEmpty) return;
    }
  }

  testWidgets('без контуру та сама камера знімає без рамки', (tester) async {
    Finder frame() => find.byWidgetPredicate(
      (w) => w is CustomPaint && w.painter is OutlinePainter,
    );
    await open(tester, vehicle: true);
    expect(frame(), findsOneWidget);
    expect(find.text(S.rotatePhoneHint), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await open(tester, vehicle: true, framed: false);
    expect(frame(), findsNothing);
    expect(find.text(S.rotatePhoneHint), findsNothing);
    await shoot(tester);
    await tester.tap(find.text(S.keepShot));
    await tester.pumpAndSettle();
    expect(result, isNotNull);
  });

  testWidgets('невдалий знімок показує повідомлення, і кнопка знову працює', (
    tester,
  ) async {
    await open(tester);
    camera.shotFails = true;
    await shoot(tester);
    expect(find.text(S.shotFailed), findsOneWidget);
    expect(enabled(tester), isTrue);

    camera.shotFails = false;
    await shoot(tester);
    expect(find.text(S.keepShot), findsOneWidget);
  });

  testWidgets('знімок можна перезняти або залишити', (tester) async {
    await open(tester);
    await shoot(tester);
    await tester.tap(find.text(S.retakeShot));
    await tester.pump();
    expect(result, isNull);
    expect(shutter(), findsOneWidget);

    await shoot(tester);
    await tester.tap(find.text(S.keepShot));
    await tester.pumpAndSettle();
    expect(result?.bytes, isNotEmpty);
    expect(find.byType(OutlineCameraScreen), findsNothing);
  });

  testWidgets(
    'згорнутий застосунок відпускає камеру, після повернення відкриває знову',
    (tester) async {
      await open(tester);
      expect((camera.opened, camera.closed), (1, 0));
      // Згорнули посеред знімка, який так і не завершився.
      camera.pending = Completer();
      await tester.tap(shutter());
      await tester.pump();
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pump();
      expect((camera.opened, camera.closed), (1, 1));

      camera.pending = null;
      for (final state in [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pump();
      await tester.pump();
      expect((camera.opened, camera.closed), (2, 1));
      expect(enabled(tester), isTrue);

      // Час старого знімка вичерпано: нової камери це не стосується.
      await tester.pump(const Duration(seconds: 16));
      expect(find.text(S.shotFailed), findsNothing);
      expect(enabled(tester), isTrue);
    },
  );

  testWidgets('камера зависла на знімку: кнопка повертається', (tester) async {
    await open(tester);
    camera.pending = Completer();
    await tester.tap(shutter());
    await tester.pump();
    expect(enabled(tester), isFalse);

    await tester.pump(const Duration(seconds: 16));
    await tester.pump();
    expect(find.text(S.shotFailed), findsOneWidget);
    expect((camera.opened, camera.closed), (2, 1));
    expect(enabled(tester), isTrue);

    camera.pending = null;
    await shoot(tester);
    expect(find.text(S.keepShot), findsOneWidget);
  });

  testWidgets('камера зникла, поки дивилися знімок: «Перезняти» не зависає', (
    tester,
  ) async {
    await open(tester);
    await shoot(tester);
    camera.denied = true;
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
      await tester.pump();
    }
    // Зроблений знімок лишається.
    expect(find.text(S.keepShot), findsOneWidget);

    await tester.tap(find.text(S.retakeShot));
    await tester.pumpAndSettle();
    expect(unavailable, isTrue);
    expect(find.byType(OutlineCameraScreen), findsNothing);
  });

  testWidgets('без дозволу екран закривається, далі працює системна камера', (
    tester,
  ) async {
    camera.denied = true;
    await open(tester);
    await tester.pumpAndSettle();
    expect(unavailable, isTrue);
    expect(find.byType(OutlineCameraScreen), findsNothing);
  });

  testWidgets('відмову в дозволі не плутаємо зі збоєм: другого запиту немає', (
    tester,
  ) async {
    camera.denied = true;
    var denied = false;
    await open(tester, onDenied: () => denied = true);
    await tester.pumpAndSettle();
    // Системна камера питала б дозвіл удруге, а друга відмова в Android остаточна.
    expect((denied, unavailable), (true, false));
    expect(find.byType(OutlineCameraScreen), findsNothing);
  });

  testWidgets(
    'застосунок повернувся під час закриття екрана: дозвіл не питаємо',
    (tester) async {
      final prompt = camera.prompt = Completer<void>();
      camera.denied = true;
      await open(tester, onDenied: () {});
      // Вікно дозволу згортає застосунок і зникає трохи згодом після відповіді.
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      prompt.complete();
      await tester.pump();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      expect(camera.asked, 1);
      expect(find.byType(OutlineCameraScreen), findsNothing);
    },
  );

  testWidgets('ліхтарик і фокус дотиком', (tester) async {
    await open(tester);
    await tester.tap(find.byTooltip(S.torchOn));
    await tester.pump();
    await tester.tap(find.byTooltip(S.torchOff));
    await tester.pump();
    expect(camera.flash, [FlashMode.torch, FlashMode.auto]);

    await tester.tapAt(tester.getCenter(find.byType(CameraPreview)));
    await tester.pump();
    expect(camera.focus.single!.x, closeTo(0.5, 0.01));
    expect(camera.exposure.single!.y, closeTo(0.5, 0.01));
  });

  for (final (name, size) in [
    ('портрет', const Size(411, 914)),
    ('ландшафт', const Size(914, 411)),
  ]) {
    testWidgets('$name: кнопки не перекривають кадр, шрифт 2,0', (
      tester,
    ) async {
      await open(tester, size: size, vehicle: true, textScale: 2);
      final frame = tester.getRect(find.byType(CameraPreview));
      expect(frame.overlaps(tester.getRect(shutter())), isFalse);
      expect(
        frame.overlaps(tester.getRect(find.byTooltip(S.torchOn))),
        isFalse,
      );

      await shoot(tester);
      final shot = tester.getRect(find.byType(Image));
      expect(shot.overlaps(tester.getRect(find.text(S.keepShot))), isFalse);
      expect(shot.overlaps(tester.getRect(find.text(S.retakeShot))), isFalse);
      expect(tester.takeException(), isNull);
    });
  }

  test('контур заповнює кадр у будь-якій орієнтації', () {
    for (final (data, turn) in [
      (genericToolOutline, true),
      (genericVehicleOutline, false),
    ]) {
      final bounds = outlinePath(data).getBounds();
      for (final size in [const Size(400, 700), const Size(700, 400)]) {
        final (rect, _) = OutlinePainter.place(bounds, size, turn: turn);
        expect(
          max(rect.width / size.width, rect.height / size.height),
          closeTo(0.88, 0.001),
        );
        expect((Offset.zero & size).contains(rect.topLeft), isTrue);
        expect((Offset.zero & size).contains(rect.bottomRight), isTrue);
      }
    }
    // Довгий інструмент у портреті стає вертикально, техніка — ні.
    const long = Rect.fromLTWH(0, 0, 100, 30);
    expect(
      OutlinePainter.place(long, const Size(400, 700), turn: true).$2,
      isTrue,
    );
    expect(
      OutlinePainter.place(long, const Size(400, 700), turn: false).$2,
      isFalse,
    );
  });

  test('знімок зменшується до 1600 пікселів і стає рівно', () async {
    final big = img.Image(width: 1920, height: 1080);
    big.exif.imageIfd.orientation = 6;
    final small = img.decodeJpg(await shrinkPhoto(img.encodeJpg(big)))!;
    expect((small.width, small.height), (900, 1600));

    final fits = img.encodeJpg(img.Image(width: 800, height: 600));
    expect(await shrinkPhoto(fits), fits);
    final broken = Uint8List.fromList([1, 2, 3]);
    expect(await shrinkPhoto(broken), broken);
  });
}
