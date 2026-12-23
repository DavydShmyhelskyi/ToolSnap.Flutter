import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart' show FontLoader, ByteData;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';
import 'package:toolsnap_mobile/data/models/detection_models.dart';
import 'package:toolsnap_mobile/data/repositories/language_repository.dart';
import 'package:toolsnap_mobile/routing/routes.dart';

import 'package:camera_platform_interface/camera_platform_interface.dart';
import 'package:toolsnap_mobile/data/repositories/work_edit_repository.dart';
import 'package:toolsnap_mobile/ui/core/outline_camera.dart';
import 'package:toolsnap_mobile/ui/damage/report_screen.dart';

import 'dart:async';

import 'package:image/image.dart' as img;

import '../fakes.dart';

class Cam extends CameraPlatform {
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
    CameraDescription d,
    MediaSettings s,
  ) async => ++opened;
  @override
  Stream<CameraInitializedEvent> onCameraInitialized(int id) => Stream.value(
    CameraInitializedEvent(
      id,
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
    int id, {
    ImageFormatGroup imageFormatGroup = ImageFormatGroup.unknown,
  }) async {}
  @override
  Stream<CameraErrorEvent> onCameraError(int id) =>
      StreamController<CameraErrorEvent>().stream;
  @override
  Stream<DeviceOrientationChangedEvent> onDeviceOrientationChanged() =>
      const Stream.empty();
  @override
  Widget buildPreview(int id) => const ColoredBox(color: Colors.green);
  @override
  Future<XFile> takePicture(int id) async => XFile.fromData(
    img.encodeJpg(img.Image(width: 1920, height: 1080)),
    name: 's.jpg',
  );
  @override
  Future<void> dispose(int id) async {}
}

class RealOutline extends FakePhotoPickerService {
  @override
  Future<PickedPhoto?> withOutline(
    BuildContext context,
    String outline,
    String label, {
    bool vehicle = false,
  }) => Navigator.of(context).push<PickedPhoto>(
    MaterialPageRoute(
      builder: (_) =>
          OutlineCameraScreen(outline: outline, label: label, vehicle: vehicle),
    ),
  );
}

void main() {
  late FakeServer server;
  setUpAll(() async {
    for (final f in Directory(
      'assets/fonts',
    ).listSync().whereType<File>().where((f) => f.path.endsWith('.ttf'))) {
      await (FontLoader('Manrope')
            ..addFont(Future.value(ByteData.sublistView(f.readAsBytesSync()))))
          .load();
    }
  });

  setUp(() {
    S.use('uk');
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'access',
      'refresh_token': 'refresh',
    });
    SharedPreferences.setMockInitialValues({
      'current_user': jsonEncode({...authJson(), 'role': 'owner'}),
    });
    final now = DateTime.now().toUtc();
    server = FakeServer()
      ..modules = ['work_time', 'work_report', 'tool_rental'];
    server.liabilities.add(server.liability(id: 'li-1', note: 'Удар об бетон'));
    server.transfers
      ..add(server.transfer(id: 'tr-1', from: ivanId, to: meId))
      ..add(server.transfer(id: 'tr-2', from: meId, to: ivanId));
    server.workReports.add({
      'id': 'wr-9',
      'locationId': 'loc-1',
      'occurredAt': now.toIso8601String(),
      'note': 'Щиток зібрано',
      'status': 'needs_info',
      'photos': const <Object?>[],
      'toolIds': const <Object?>[],
      'comments': const <Map<String, Object?>>[],
    });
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
    server.workShifts.add({
      'id': 'ws-1',
      'userId': meId,
      'locationId': 'loc-1',
      'startedAt': now.subtract(const Duration(hours: 30)).toIso8601String(),
      'endedAt': now.subtract(const Duration(hours: 22)).toIso8601String(),
      'breaks': <Object?>[],
    });
    server.rentals.add({
      'id': 'rent-1',
      'renterName': 'ТОВ «Будмайстер»',
      'dueAt': '2026-01-01T00:00:00Z',
      'isOverdue': true,
      'items': <Map<String, Object?>>[
        {
          'id': 'ri-1',
          'toolId': 'tool-9',
          'serialNumber': 'DWT-1',
          'toolTitle': 'Перфоратор',
          'handedOverAt': '2026-01-01T00:00:00Z',
          'returnedAt': null,
        },
        {
          'id': 'ri-2',
          'toolId': 'tool-8',
          'serialNumber': 'DWT-2',
          'toolTitle': 'Перфоратор',
          'handedOverAt': null,
          'returnedAt': null,
        },
      ],
    });
  });

  tearDown(() => S.use('uk'));

  Future<void> begin(
    WidgetTester tester,
    Size size,
    double scale,
    String lang,
  ) async {
    await pumpApp(tester, server: server, biometrics: FakeBiometricService());
    tester
        .element(find.byType(Scaffold).first)
        .read<LanguageRepository>()
        .choose(lang);
    await tester.pumpAndSettle();
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.view.reset);
    await tester.pumpAndSettle();
  }

  final found = <String>[];
  void check(WidgetTester tester, String where) {
    Object? e;
    while ((e = tester.takeException()) != null) {
      found.add('$where: ${e.toString().split('\n').first}');
    }
  }

  for (final size in const [Size(320, 568), Size(740, 360)]) {
    for (final scale in const [1.0, 1.5, 2.0]) {
      for (final lang in const ['uk', 'en']) {
        testWidgets('форми вміщаються: $size $scale $lang', (tester) async {
          found.clear();
          server.detectionQueue = false;
          final tag = '${size.width.toInt()} x$scale $lang';
          await begin(tester, size, scale, lang);
          BuildContext c() => tester.element(find.byType(Scaffold).first);
          Future<void> go(String r) async {
            GoRouter.of(c()).go(r);
            await tester.pumpAndSettle();
          }

          Future<void> sweep(String name) async {
            check(tester, '$tag $name');
            for (var i = 0; i < 8; i++) {
              final list = find.byType(Scrollable);
              if (list.evaluate().isEmpty) break;
              await tester.drag(
                list.last,
                const Offset(0, -200),
                warnIfMissed: false,
              );
              await tester.pumpAndSettle();
              check(tester, '$tag $name scrolled');
            }
          }

          Future<void> step(String name, Future<void> Function() run) async {
            try {
              await run();
            } catch (e) {
              found.add('$tag $name FAILED ${e.toString().split('\n').first}');
            }
          }

          await step('return', () async {
            await go(Routes.returnTool);
            await tapVisible(tester, find.text(S.camera));
            await sweep('capture');
            await tapVisible(tester, find.text(S.recognize));
            await sweep('confirm');
          });
          await step('damage', () async {
            unawaited(
              openDamageReport(
                c(),
                const DamageTarget(
                  title: 'MAN TGS дуже довга назва',
                  stage: 'card',
                  vehicleId: 'v-1',
                ),
              ),
            );
            await tester.pumpAndSettle();
            await sweep('damage');
          });
          await step('vehicles', () async {
            await go(Routes.vehicles);
            await tapVisible(
              tester,
              find.byIcon(Icons.local_gas_station_outlined).first,
            );
            await sweep('fuel');
            await go(Routes.vehicles);
            await tapVisible(tester, find.text(S.vehicleReturn));
            check(tester, '$tag where');
            await tester.tap(find.byType(SimpleDialogOption).first);
            await tester.pumpAndSettle();
            await sweep('evidence');
            tester.view.viewInsets = FakeViewPadding(
              bottom: size.height * 0.45,
            );
            await tester.pumpAndSettle();
            check(tester, '$tag evidence keyboard');
            tester.view.viewInsets = FakeViewPadding.zero;
            await tester.pumpAndSettle();
            await tester.tap(find.text(S.cancel));
            await tester.pumpAndSettle();
          });
          await step('take', () async {
            await go(Routes.vehicleSearch);
            await tester.enterText(find.byType(TextField), '5521');
            await tester.pumpAndSettle();
            await tapVisible(tester, find.text('KA5521BX'));
            await sweep('take sheet');
            Navigator.of(tester.element(find.text(S.vehicleTakeConfirm))).pop();
            await tester.pumpAndSettle();
          });
          await step('liability', () async {
            await go(Routes.liability);
            await tester.scrollUntilVisible(
              find.byType(ExpansionTile),
              100,
              scrollable: find
                  .byWidgetPredicate(
                    (w) =>
                        w is Scrollable &&
                        w.axisDirection == AxisDirection.down,
                  )
                  .last,
            );
            await tapVisible(tester, find.byType(ExpansionTile));
            await sweep('receipt');
          });
          await step('edit report', () async {
            await go(Routes.workReports);
            await tapVisible(tester, find.text(S.editReport));
            await sweep('edit report');
          });
          await step('shift', () async {
            await go(Routes.workTime);
            await tapVisible(tester, find.text(S.addShift));
            await sweep('shift');
          });
          expect(found.toSet().join('\n'), '');
        });
      }
    }
  }

  testWidgets('вікно про оплату в ландшафті', (tester) async {
    found.clear();
    server.subscriptionState = 'demo';
    await begin(tester, const Size(740, 360), 1, 'uk');
    if (find.text(S.tourSkip).evaluate().isNotEmpty) {
      await tester.tap(find.text(S.tourSkip));
    }
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(Scaffold).first))
        .go(Routes.subscription);
    await tester.pumpAndSettle();
    check(tester, 'sub');
    await tapVisible(tester, find.widgetWithText(FilledButton, S.pay).first);
    check(tester, 'paid');
    expect(find.text(S.paymentDoneTitle), findsOneWidget);
    expect(found.toSet().join('\n'), '');
  });

  testWidgets('видалення правки перепитує', (tester) async {
    await pumpApp(tester, server: server, biometrics: FakeBiometricService());
    final c = tester.element(find.byType(Scaffold).first);
    final edits = c.read<WorkEditRepository>();
    server.offline = true;
    await edits.save(
      EditDraft(
        id: 'e1',
        kind: EditDraft.shiftAdd,
        title: 'Зміна',
        deadline: DateTime.now().add(const Duration(days: 2)),
        data: const {'reason': 'x'},
      ),
    );
    expect(edits.hasDrafts, isTrue);
    GoRouter.of(c).go(Routes.workTime);
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byIcon(Icons.delete_outline));
    expect(edits.hasDrafts, isTrue);
  });

  testWidgets('перерва лише з початком: пояснення, а не тихе зникнення', (
    tester,
  ) async {
    await pumpApp(tester, server: server, biometrics: FakeBiometricService());
    server.offline = true;
    final edits = tester
        .element(find.byType(Scaffold).first)
        .read<WorkEditRepository>();
    GoRouter.of(tester.element(find.byType(Scaffold).first))
        .go(Routes.workTime);
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text(S.addShift));
    await tapVisible(tester, find.text(S.breakFrom));
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byType(TextButton).last);
      await tester.pumpAndSettle();
    }
    final set = find.descendant(
      of: find.widgetWithText(ListTile, S.breakFrom),
      matching: find.text('—'),
    );
    expect(set, findsNothing);
    await tester.enterText(find.byType(TextField).last, 'забув');
    await tapVisible(tester, find.text(S.savePlain));
    expect(
      edits.hasDrafts && (edits.drafts.single.data['breaks']! as List).isEmpty,
      isFalse,
    );
  });
}
