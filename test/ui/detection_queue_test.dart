import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';
import 'package:toolsnap_mobile/data/local/local_database.dart';
import 'package:toolsnap_mobile/data/models/detection_draft.dart';
import 'package:toolsnap_mobile/data/models/detection_models.dart';
import 'package:toolsnap_mobile/data/repositories/auth_repository.dart';
import 'package:toolsnap_mobile/data/repositories/detection_draft_store.dart';
import 'package:toolsnap_mobile/ui/confirm/confirm_screen.dart';

import '../fakes.dart';

/// Кроки 6–7 docs/services.md і U3 docs/ui-ux.md: черга розпізнавання в застосунку.
void main() {
  late FakeServer server;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'access',
      'refresh_token': 'refresh',
    });
    SharedPreferences.setMockInitialValues({
      'current_user': jsonEncode(authJson()),
    });
    server = FakeServer()..detectionQueue = true;
  });

  /// Головна → «Взяти» → фото → «Розпізнати»; далі сервер відповідає 202.
  Future<void> startRecognition(WidgetTester tester) async {
    await pumpApp(tester, server: server, biometrics: FakeBiometricService());
    await tester.tap(find.text(S.takeTool));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S.camera));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S.recognize));
    // Не pumpAndSettle: індикатор очікування анімується, доки йде опитування.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  /// Інструмент, що прийшов у результаті на екран підтвердження.
  String confirmedTool(WidgetTester tester) => tester
      .widget<ConfirmScreen>(find.byType(ConfirmScreen))
      .result
      .detections
      .single
      .toolType;

  DetectionDraftStore drafts(WidgetTester tester) =>
      tester.element(find.byType(Scaffold).first).read<DetectionDraftStore>();

  testWidgets('очікування: пояснення, «Скасувати», потім той самий результат', (
    tester,
  ) async {
    await startRecognition(tester);

    expect(find.text(S.stageDetectWaiting), findsOneWidget);
    expect(find.text(S.cancelDetection), findsOneWidget);
    expect(drafts(tester).load()?.jobId, 'job-1');

    // Перша перевірка (через 2 с) — ще триває, друга (ще через 3 с) — готово.
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.byType(ConfirmScreen), findsOneWidget);
    expect(confirmedTool(tester), 'Перфоратор');
    expect(server.jobPolls, 2);
    expect(drafts(tester).load()?.ready, isTrue);
  });

  testWidgets('після PIN — той самий екран підтвердження з результатом (К1)', (
    tester,
  ) async {
    server.jobStatuses = ['succeeded'];
    await startRecognition(tester);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.byType(ConfirmScreen), findsOneWidget);

    final auth = tester
        .element(find.byType(ConfirmScreen))
        .read<AuthRepository>();
    auth.lock();
    await tester.pumpAndSettle();
    expect(find.byType(ConfirmScreen), findsNothing);

    await enterPin(tester, testPin);
    await tester.pumpAndSettle();

    expect(find.byType(ConfirmScreen), findsOneWidget);
    expect(confirmedTool(tester), 'Перфоратор');
    // Результат узято з чернетки: сервер вдруге не питали.
    expect(server.jobPolls, 1);
  });

  testWidgets(
    'блокування під час очікування: після PIN чекаємо далі на зйомці',
    (tester) async {
      server.jobStatuses = ['processing', 'processing', 'succeeded'];
      await startRecognition(tester);

      final auth = tester
          .element(find.byType(Scaffold).first)
          .read<AuthRepository>();
      auth.lock();
      await tester.pumpAndSettle();
      await enterPin(tester, testPin);
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(seconds: 5));
      }
      await tester.pumpAndSettle();

      // Після PIN знову екран зйомки продовжив чекати ту саму чернетку й дочекався.
      expect(server.jobPolls, greaterThanOrEqualTo(3));
      expect(confirmedTool(tester), 'Перфоратор');
      expect(find.byType(ConfirmScreen), findsOneWidget);
    },
  );

  testWidgets('«Скасувати» зупиняє очікування й забуває чернетку', (
    tester,
  ) async {
    server.jobStatuses = ['processing'];
    await startRecognition(tester);

    await tester.tap(find.text(S.cancelDetection));
    await tester.pumpAndSettle();

    expect(find.text(S.detectionCancelled), findsOneWidget);
    expect(find.text(S.chooseManually), findsOneWidget);
    // Фото лишилось на екрані: «Розпізнати» можна натиснути ще раз.
    expect(find.byTooltip(S.removePhoto), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, S.recognize))
          .enabled,
      isTrue,
    );
    expect(drafts(tester).load(), isNull);
    // Скасування дійшло до сервера: Gemini не працюватиме далі, push не прийде.
    expect(server.cancelledJobs, ['job-1']);
    expect(drafts(tester).pendingCancels, isEmpty);
    final polls = server.jobPolls;
    await tester.pump(const Duration(seconds: 20));
    expect(server.jobPolls, polls);
  });

  testWidgets('розпізнавання не вдалося: фото лишається для ручного вибору', (
    tester,
  ) async {
    server.jobStatuses = ['processing', 'dead'];
    await startRecognition(tester);
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(seconds: 5));
    }
    await tester.pumpAndSettle();

    expect(find.text(S.detectionFailed), findsOneWidget);
    expect(find.byTooltip(S.removePhoto), findsOneWidget);
    expect(find.text(S.manualNeedsPhoto), findsNothing);
  });

  testWidgets(
    '«Скасувати» без мережі: екран закривається, скасування піде пізніше',
    (tester) async {
      final connectivity = FakeConnectivity();
      server.jobStatuses = ['processing'];
      await pumpApp(
        tester,
        server: server,
        biometrics: FakeBiometricService(),
        connectivity: connectivity,
      );
      await tester.tap(find.text(S.takeTool));
      await tester.pumpAndSettle();
      await tester.tap(find.text(S.camera));
      await tester.pumpAndSettle();
      await tester.tap(find.text(S.recognize));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      server.offline = true;
      await tester.tap(find.text(S.cancelDetection));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text(S.detectionCancelled), findsOneWidget);
      expect(drafts(tester).load(), isNull);
      expect(drafts(tester).pendingCancels, ['job-1']);
      expect(server.cancelledJobs, isEmpty);

      // Мережа з'явилася: після синхронізації скасування відправляється.
      server.offline = false;
      connectivity.restore();
      await tester.pumpAndSettle();

      expect(server.cancelledJobs, ['job-1']);
      expect(drafts(tester).pendingCancels, isEmpty);
      // Перерване опитування завершується саме (його таймер).
      await tester.pump(const Duration(seconds: 10));
    },
  );

  testWidgets(
    'вийшли з екрана — push відкриває підтвердження за адресою завдання',
    (tester) async {
      server.jobStatuses = ['processing'];
      await startRecognition(tester);
      final router = GoRouter.of(tester.element(find.byType(Scaffold).first));

      // Пішли на головну, поки сервер ще розпізнає; потім «прийшов push».
      router.go('/');
      await tester.pumpAndSettle();
      expect(drafts(tester).load()?.ready, isFalse);
      server.jobStatuses = ['succeeded'];
      router.go(detectionRoute('job-1'));
      await tester.pumpAndSettle();

      expect(find.byType(ConfirmScreen), findsOneWidget);
      expect(confirmedTool(tester), 'Перфоратор');
      // Опитування з покинутого екрана зйомки завершується саме (його таймер).
      await tester.pump(const Duration(seconds: 10));
    },
  );

  testWidgets('відкрите з push: системна «Назад» веде на головну', (
    tester,
  ) async {
    await pumpApp(tester, server: server, biometrics: FakeBiometricService());
    GoRouter.of(tester.element(find.byType(Scaffold).first))
        .go(detectionRoute('job-unknown'));
    await tester.pumpAndSettle();
    expect(find.byType(BackButton), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text(S.takeTool), findsOneWidget);
  });

  testWidgets(
    'чернетки немає — пояснення й «На головну», а не порожній екран',
    (tester) async {
      await pumpApp(tester, server: server, biometrics: FakeBiometricService());
      final router = GoRouter.of(tester.element(find.byType(Scaffold).first));

      router.go(detectionRoute('job-unknown'));
      await tester.pumpAndSettle();

      expect(find.text(S.detectionDraftMissing), findsOneWidget);
      expect(find.text(S.toHome), findsOneWidget);
    },
  );

  testWidgets('дотик по push скасованого розпізнавання — «скасовано»', (
    tester,
  ) async {
    server.jobStatuses = ['cancelled'];
    await pumpApp(tester, server: server, biometrics: FakeBiometricService());
    final router = GoRouter.of(tester.element(find.byType(Scaffold).first));

    router.go(detectionRoute('job-1'));
    await tester.pumpAndSettle();

    expect(find.text(S.detectionCancelled), findsOneWidget);
    expect(find.text(S.toHome), findsOneWidget);
  });

  testWidgets('денний ліміт: ручний вибір і пояснення', (tester) async {
    server
      ..detectionQueue = false
      ..detectionLimit = true;
    await startRecognition(tester);
    await tester.pumpAndSettle();

    expect(find.byType(ConfirmScreen), findsOneWidget);
    expect(find.text(S.manualHint), findsOneWidget);
    expect(find.text(S.detectionLimitReached), findsOneWidget);
  });

  testWidgets('нічого не розпізнано — підказка обрати вручну, помилка вгорі', (
    tester,
  ) async {
    server
      ..detectionQueue = false
      ..detections = [];
    await startRecognition(tester);
    await tester.pumpAndSettle();

    final error = find.text(S.nothingDetected);
    expect(error, findsOneWidget);
    expect(S.nothingDetected, contains('оберіть вручну'));
    // Помилка оголошується скрінрідером і стоїть над підказкою зйомки (В2).
    final semantics = tester.getSemantics(error);
    expect(semantics.flagsCollection.isLiveRegion, isTrue);
    expect(
      tester.getTopLeft(error).dy,
      lessThan(tester.getTopLeft(find.text(S.captureHint)).dy),
    );
  });

  group('чернетка', () {
    late LocalDatabase database;
    setUp(() => database = LocalDatabase.inMemory());

    DetectionDraft draft(DateTime createdAt) => DetectionDraft(
      jobId: 'job-9',
      mode: CaptureMode.return_,
      session: const PhotoSession(
        id: 's-9',
        latitude: 50.45,
        longitude: 30.52,
        actionTypeId: 'a',
      ),
      location: const Location(
        id: 'l',
        name: 'Склад',
        latitude: 50.45,
        longitude: 30.52,
      ),
      latitude: 50.45,
      longitude: 30.52,
      createdAt: createdAt,
    );

    test('переживає збереження й читання', () async {
      final store = DetectionDraftStore(
        prefs: await SharedPreferences.getInstance(),
        database: () => database,
      );
      final ready = draft(DateTime.now()).withDetections(const [
        Detection(toolType: 'Дриль', confidence: 0.8, redFlagged: false),
      ]);

      await store.save(ready);
      final loaded = store.load()!;

      expect(loaded.jobId, 'job-9');
      expect(loaded.mode, CaptureMode.return_);
      expect(loaded.location.name, 'Склад');
      expect(loaded.detections!.single.toolType, 'Дриль');
      expect(loaded.toResult().jobId, 'job-9');
    });

    test('застаріла чернетка забувається', () async {
      final prefs = await SharedPreferences.getInstance();
      final store = DetectionDraftStore(prefs: prefs, database: () => database);

      await store.save(
        draft(DateTime.now().subtract(const Duration(hours: 1))),
      );

      expect(store.load(), isNull);
      expect(database.meta('detection_draft'), isNull);
    });

    test('push про відкритий екран завдання не показуємо', () async {
      final store = DetectionDraftStore(
        prefs: await SharedPreferences.getInstance(),
        database: () => database,
      );

      expect(store.isShowing('/detection/job-1'), isFalse);
      store.activeJobId = 'job-1';

      expect(store.isShowing('/detection/job-1'), isTrue);
      expect(store.isShowing('/detection/job-2'), isFalse);
      expect(store.isShowing('/tools'), isFalse);
    });
  });
}
