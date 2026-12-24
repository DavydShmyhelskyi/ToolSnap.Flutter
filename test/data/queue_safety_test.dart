import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:toolsnap_mobile/data/local/local_database.dart';
import 'package:toolsnap_mobile/data/models/auth_models.dart';
import 'package:toolsnap_mobile/data/models/detection_models.dart';
import 'package:toolsnap_mobile/data/models/tool_models.dart';
import 'package:toolsnap_mobile/data/repositories/catalog_repository.dart';
import 'package:toolsnap_mobile/data/repositories/detection_draft_store.dart';
import 'package:toolsnap_mobile/data/repositories/detection_repository.dart';
import 'package:toolsnap_mobile/data/repositories/tool_repository.dart';
import 'package:toolsnap_mobile/data/services/token_storage.dart';
import 'package:toolsnap_mobile/data/sync/pending_action.dart';
import 'package:toolsnap_mobile/data/sync/sections.dart';
import 'package:toolsnap_mobile/ui/confirm/confirm_view_model.dart';

import '../fakes.dart';
import 'sync_rig.dart';

const _otherId = '99999999-9999-9999-9999-999999999999';

class _Paths extends PathProviderPlatform with MockPlatformInterfaceMixin {
  _Paths(this.path);

  final String path;

  @override
  Future<String?> getApplicationSupportPath() async => path;
}

PendingAction _action(String id, {String userId = meId}) => PendingAction(
  id: id,
  userId: userId,
  type: ActionType.toolReturn,
  occurredAt: DateTime.now().toUtc(),
  data: const {},
  label: id,
);

ActionFile _photo([int size = 10]) => ActionFile(
  kind: ActionFile.photo,
  name: 'p.jpg',
  contentType: 'image/jpeg',
  bytes: Uint8List(size),
);

/// Далі база не росте: будь-який запис фото — «немає місця».
void _fillUp(Database raw) => raw.execute('pragma max_page_count = 1');

DetectionDraftStore _drafts(SyncRig rig) =>
    DetectionDraftStore(prefs: rig.prefs, database: () => rig.store.database);

/// Екран підтвердження з [count] вибраними інструментами й одним фото.
(ConfirmViewModel, DetectionDraftStore) _confirm(SyncRig rig, int count) {
  final result = DetectionResult(
    mode: CaptureMode.take,
    location: const Location(id: 'l', name: 'L', latitude: 1, longitude: 1),
    detections: const [],
    photos: [PickedPhoto(name: 'a.jpg', bytes: Uint8List(90000))],
  );
  final drafts = _drafts(rig)..startConfirm(result);
  final viewModel = ConfirmViewModel(
    result: result,
    auth: rig.auth,
    catalogRepository: CatalogRepository(store: rig.store),
    detection: DetectionRepository(
      api: rig.api,
      store: rig.store,
      sync: rig.sync,
    ),
    tools: ToolRepository(api: rig.api, store: rig.store),
    photos: FakePhotoPickerService(),
    drafts: drafts,
  );
  viewModel.items = [
    for (var i = 0; i < count; i++)
      ConfirmItem(
          const Detection(toolType: '', confidence: 0, redFlagged: false),
        )
        ..tool = Tool.fromJson({
          'id': 'tool-$i',
          'modelId': 'm',
          'toolStatusId': 's',
          'price': 1,
          'createdAt': '2026-01-01T00:00:00Z',
        }),
  ];
  return (viewModel, drafts);
}

/// Жодна дія й жодне фото не губляться, що б не сталося з мережею, базою чи застосунком.
void main() {
  group('підтвердження кількох інструментів', () {
    test('усі дії в черзі ще до відповіді сервера', () async {
      final rig = await syncRig(
        MockClient((_) => Completer<http.Response>().future),
      );
      final (viewModel, drafts) = _confirm(rig, 3);

      unawaited(viewModel.confirm());
      await pumpEventQueue();

      // Застосунок можна закрити просто зараз: три дії з фото вже записано.
      final queued = rig.db.actions(meId);
      expect(queued.map((a) => a.data['toolId']), [
        'tool-0',
        'tool-1',
        'tool-2',
      ]);
      for (final action in queued) {
        expect(rig.db.actionFiles(action.id), hasLength(1));
      }
      expect(drafts.hasPendingConfirm, isFalse);
    });

    test('другий дотик не створює других дій', () async {
      final sent = <Object?>[];
      final rig = await syncRig(
        MockClient((q) async {
          sent.addAll(sentActions(q));
          return accepted(q);
        }),
      );
      final (viewModel, _) = _confirm(rig, 2);

      expect(await Future.wait([viewModel.confirm(), viewModel.confirm()]), [
        true,
        false,
      ]);
      expect(sent, hasLength(2));
      expect(rig.db.actions(meId), isEmpty);
    });

    test('сесія закінчилась посеред відправлення — дії лишаються', () async {
      final rig = await syncRig(
        MockClient((_) async => http.Response('', 401)),
      );
      final (viewModel, _) = _confirm(rig, 3);

      await viewModel.confirm();

      expect(rig.db.actions(meId), hasLength(3));
      expect(viewModel.saving, isFalse);
    });

    test(
      'немає місця: нічого не записано, чернетка ціла, є пояснення',
      () async {
        final raw = sqlite3.openInMemory();
        final rig = await syncRig(
          MockClient((q) async => accepted(q)),
          raw: raw,
        );
        final (viewModel, drafts) = _confirm(rig, 2);
        _fillUp(raw);

        expect(await viewModel.confirm(), isFalse);

        expect(viewModel.saving, isFalse);
        expect(viewModel.error, isNotNull);
        expect(viewModel.items, hasLength(2));
        expect(rig.db.actions(meId), isEmpty);
        expect(drafts.hasPendingConfirm, isTrue);
      },
    );
  });

  group('файл бази', () {
    late Directory directory;
    late String path;
    final key = 'a1' * 32;

    setUp(() {
      directory = Directory.systemTemp.createTempSync('toolsnap_open');
      path = '${directory.path}/toolsnap.db';
      PathProviderPlatform.instance = _Paths(directory.path);
      FlutterSecureStorage.setMockInitialValues({'local_db_key': key});
      LocalDatabase.open(path, key)
        ..addAction(_action('a'), [_photo()])
        ..close();
    });

    tearDown(() => directory.deleteSync(recursive: true));

    test('тимчасова помилка відкриття черги не стирає', () async {
      final other = sqlite3.open(path)..execute("pragma key = \"x'$key'\"");
      other.execute('begin exclusive');

      await expectLater(
        LocalDatabase.openForApp(),
        throwsA(isA<SqliteException>()),
      );
      other
        ..execute('rollback')
        ..close();

      final again = await LocalDatabase.openForApp();
      expect(again.actions(meId).single.id, 'a');
      expect(again.actionFiles('a'), hasLength(1));
      again.close();
    });

    test('ключ загублено: файл відкладено, а не стерто', () async {
      FlutterSecureStorage.setMockInitialValues({});

      final database = await LocalDatabase.openForApp();
      expect(database.actions(meId), isEmpty);
      database.close();

      final kept = LocalDatabase.open('$path.unreadable', key);
      expect(kept.actions(meId).single.id, 'a');
      kept.close();
    });

    test('пошкоджений файл відкладено, застосунок відкривається', () async {
      File(path).writeAsBytesSync(List.filled(8192, 7));

      final database = await LocalDatabase.openForApp();
      expect(database.actions(meId), isEmpty);
      database.close();
      expect(File('$path.unreadable').lengthSync(), 8192);
    });
  });

  test('вимкнений пристрій: чужа черга на цьому телефоні лишається', () async {
    final reviewed = <int>[];
    final rig = await syncRig(
      MockClient((q) async {
        if (q.url.path == '/sync') return http.Response('', 401);
        if (q.url.path == '/auth/refresh') return http.Response('', 403);
        reviewed.add(sentActions(q).length);
        return http.Response('', 204);
      }),
    );
    rig.db.addAction(_action('other', userId: _otherId), [_photo()]);
    for (var i = 0; i < 12; i++) {
      rig.store.add(ActionType.reportComment, {'n': i}, label: '$i');
    }

    await rig.sync.sync();

    // Порціями, як і синхронізація: сервер приймає не більше 50 дій за раз.
    expect(reviewed, [10, 2]);
    expect(rig.db.actions(meId), isEmpty);
    expect(rig.db.actions(_otherId), hasLength(1));
    expect(rig.db.actionFiles('other'), hasLength(1));
  });

  test('відповідь, що обірвалася посередині, не зупиняє чергу назавжди', () {
    fakeAsync((async) {
      var calls = 0;
      late SyncRig rig;
      syncRig(
        MockClient.streaming((_, _) async {
          calls++;
          return http.StreamedResponse(
            StreamController<List<int>>().stream,
            200,
          );
        }),
      ).then((value) => rig = value);
      async.flushMicrotasks();
      rig.store.add(ActionType.toolReturn, {'toolId': 't'}, label: 'x');

      rig.sync.sync();
      async.elapse(const Duration(minutes: 2, seconds: 1));
      expect(rig.sync.syncing, isFalse);
      expect(rig.sync.offline, isTrue);

      async.elapse(const Duration(hours: 1));
      expect(calls, greaterThan(2), reason: 'повтори, поки черга не порожня');
      rig.sync.pause();
    });
  });

  test('після збою черга йде сама, а без черги фонових запитів немає', () {
    fakeAsync((async) {
      var broken = true;
      var calls = 0;
      late SyncRig rig;
      syncRig(
        MockClient((q) async {
          calls++;
          return broken ? http.Response('', 503) : accepted(q);
        }),
      ).then((value) => rig = value);
      async.flushMicrotasks();
      rig.store.add(ActionType.toolReturn, {'toolId': 't'}, label: 'x');
      rig.sync.sync();
      async.elapse(const Duration(minutes: 1));
      expect(rig.store.pendingCount, 1);

      broken = false;
      async.elapse(const Duration(minutes: 5));
      expect(rig.store.pendingCount, 0);

      final settled = calls;
      async.elapse(const Duration(hours: 6));
      expect(calls, settled);
      expect(async.pendingTimers, isEmpty);
    });
  });

  test('у згорнутому застосунку повторів немає, після повернення — одразу', () {
    fakeAsync((async) {
      var broken = true;
      var calls = 0;
      late SyncRig rig;
      syncRig(
        MockClient((q) async {
          calls++;
          return broken ? http.Response('', 503) : accepted(q);
        }),
      ).then((value) => rig = value);
      async.flushMicrotasks();
      rig.store.add(ActionType.toolReturn, {'toolId': 't'}, label: 'x');
      rig.sync.sync();
      async.flushMicrotasks();
      rig.sync.pause();
      async.elapse(const Duration(hours: 6));
      expect(calls, 1);

      broken = false;
      rig.sync.resume(stale: false);
      async.flushMicrotasks();
      expect(rig.store.pendingCount, 0);
    });
  });

  test('повільний зв\'язок: пакет меншає, і черга доходить', () {
    fakeAsync((async) {
      final sizes = <int>[];
      late SyncRig rig;
      // 0,1 Мбіт/с угору.
      syncRig(
        MockClient((q) async {
          sizes.add(sentActions(q).length);
          await Future<void>.delayed(
            Duration(milliseconds: q.bodyBytes.length * 8 ~/ 100),
          );
          return accepted(q);
        }),
      ).then((value) => rig = value);
      async.flushMicrotasks();
      for (var i = 0; i < 10; i++) {
        rig.store.add(
          ActionType.reportCreate,
          {'n': i},
          label: '$i',
          files: [_photo(700 * 1024)],
        );
      }

      rig.sync.sync();
      async.elapse(const Duration(minutes: 40));

      expect(sizes.first, 10);
      expect(sizes.skip(1), everyElement(1));
      expect(rig.store.pendingCount, 0);
    });
  });

  test('запит, на який не дочекалися відповіді, скасовано', () {
    fakeAsync((async) {
      http.BaseRequest? sent;
      late SyncRig rig;
      syncRig(
        MockClient.streaming((request, _) {
          sent = request;
          return Completer<http.StreamedResponse>().future;
        }),
      ).then((value) => rig = value);
      async.flushMicrotasks();

      rig.sync.sync();
      async.flushMicrotasks();
      var aborted = false;
      (sent! as http.Abortable).abortTrigger!.then((_) => aborted = true);
      async.elapse(const Duration(minutes: 1));
      expect(aborted, isFalse);
      async.elapse(const Duration(minutes: 2));
      expect(aborted, isTrue);
    });
  });

  test('відкинуту дію можна надіслати ще раз разом із залежною', () async {
    var refuse = true;
    final rig = await syncRig(
      MockClient(
        (q) async => refuse && sentActions(q).any((a) => a['type'] != 'x')
            ? http.Response('', 400)
            : accepted(q),
      ),
    );
    final take = rig.store.add(ActionType.toolTake, {
      'toolId': 't',
    }, label: '1');
    rig.store.add(ActionType.toolReturn, {'toolId': 't'}, label: '2');
    await rig.sync.sync();
    expect(rig.store.failedCount, 2);
    expect(rig.store.actions.every((a) => a.resendable), isTrue);

    refuse = false;
    rig.store.requeue(take.id);
    expect(rig.store.pendingCount, 2);
    await rig.sync.sync();
    expect(rig.store.actions, isEmpty);
  });

  test('фото їде на сервер у base64', () async {
    final sent = <Map<String, Object?>>[];
    final rig = await syncRig(
      MockClient((q) async {
        sent.addAll(sentActions(q));
        return accepted(q);
      }),
    );
    rig.store.add(
      ActionType.toolReturn,
      {'toolId': 't'},
      label: 'x',
      files: [_photo(3)],
    );

    await rig.sync.sync();

    expect(sent.single['files'], [
      {
        'kind': 'photo',
        'name': 'p.jpg',
        'contentType': 'image/jpeg',
        'content': 'AAAA',
      },
    ]);
  });

  test('дія, яку сервер щоразу відкладає, не тримає решту черги', () async {
    final rig = await syncRig(
      MockClient(
        (q) async =>
            accepted(q, postpone: {ActionType.fuelAdd, ActionType.shiftStart}),
      ),
    );
    for (var i = 0; i < 10; i++) {
      rig.store.add(ActionType.fuelAdd, {'vehicleId': '$i'}, label: 'f$i');
    }
    rig.store
      ..add(ActionType.shiftStart, {}, label: 'початок')
      ..add(ActionType.reportComment, {}, label: 'коментар')
      ..add(ActionType.shiftEnd, {}, label: 'кінець');

    expect(await rig.sync.sync(), isTrue);

    // Кінець зміни чекає свого початку: окремо сервер його відхилив би.
    expect(rig.store.actions.map((a) => a.type).toSet(), {
      ActionType.fuelAdd,
      ActionType.shiftStart,
      ActionType.shiftEnd,
    });
    rig.sync.pause();
  });

  for (final (name, body) in [
    ('порожнє тіло', ''),
    ('список замість об\'єкта', '[]'),
    ('сторінка проксі', '<html>login</html>'),
  ]) {
    test('відповідь 200 не того вигляду ($name) не ламає екран', () async {
      final rig = await syncRig(
        MockClient((_) async => http.Response(body, 200)),
      );
      final (viewModel, _) = _confirm(rig, 2);

      expect(await viewModel.confirm(), isTrue);

      expect(viewModel.saving, isFalse);
      expect(rig.db.actions(meId), hasLength(2));
      expect(rig.sync.syncing, isFalse);
      rig.sync.pause();
    });
  }

  test('відповідь прийшла вже іншій людині: дія не йде від її імені', () async {
    final gate = Completer<void>();
    final sent = <String?>[];
    final rig = await syncRig(
      MockClient((q) async {
        if (q.url.path == '/auth/refresh') {
          return jsonResponse({
            ...authJson(access: 'token-of-B'),
            'id': _otherId,
          });
        }
        sent.add(q.headers['Authorization']);
        await gate.future;
        return http.Response('', 401);
      }),
    );
    rig.store.add(ActionType.toolTake, {'toolId': 't'}, label: 'A');
    final run = rig.sync.sync();
    await pumpEventQueue();

    rig.api.sessionChanged();
    await const TokenStorage().save(accessToken: 'B', refreshToken: 'of-B');
    gate.complete();
    await run;

    expect(sent, ['Bearer access']);
    expect(rig.db.actions(meId), hasLength(1));
    rig.sync.pause();
  });

  test(
    'вихід із презентації посеред синхронізації відправляє справжню чергу',
    () async {
      final gate = Completer<void>();
      var calls = 0;
      final rig = await syncRig(
        MockClient((q) async {
          if (++calls == 1) await gate.future;
          return accepted(q);
        }),
      );
      rig.store.add(ActionType.toolReturn, {'toolId': 't'}, label: 'справжня');
      rig.auth.enterShowcase(
        const SessionUser(
          id: 'show',
          fullName: 'S',
          email: null,
          role: 'worker',
          isActive: true,
          emailConfirmed: true,
          companyId: '',
        ),
      );
      rig.store.enterShowcase();
      unawaited(rig.sync.sync());
      await pumpEventQueue();

      rig.store.leaveShowcase();
      rig.auth.leaveShowcase();
      final after = rig.sync.sync();
      gate.complete();

      expect(await after, isTrue);
      expect(calls, 2);
      expect(rig.store.pendingCount, 0);
    },
  );

  group('залежності', () {
    late SyncRig rig;

    setUp(() async {
      rig = await syncRig(MockClient((_) async => http.Response('', 503)));
    });

    PendingAction add(String type, Map<String, Object?> data) =>
        rig.store.add(type, data, label: type);

    test('заправка й репорт не тягнуть за собою повернення', () {
      final take = add(ActionType.vehicleTake, {'vehicleId': 'v'});
      final fuel = add(ActionType.fuelAdd, {'vehicleId': 'v'});
      final report = add(ActionType.damageReport, {'vehicleId': 'v'});
      final back = add(ActionType.vehicleReturn, {'vehicleId': 'v'});

      expect(fuel.dependsOn, isNull);
      // Репорт із картки сервер приймає лише від того, хто тримає техніку.
      expect(report.dependsOn, take.id);
      expect(back.dependsOn, take.id);
    });

    test('повернення чекає прийнятої передачі, скасування — створеної', () {
      rig.db.putRecord(Sections.transfers, {'id': 'tr', 'toolId': 't'});
      final accept = add(ActionType.transferAccept, {'transferId': 'tr'});
      final back = add(ActionType.toolReturn, {'toolId': 't'});
      expect(back.dependsOn, accept.id);

      final transfer = add(ActionType.toolTransfer, {'toolId': 'other'});
      final cancel = add(ActionType.transferCancel, {
        'transferId': transfer.id,
      });
      expect(cancel.dependsOn, transfer.id);
      expect(cancel.data, isNot(contains('transferId')));
    });
  });

  test('новий набір фото не вмістився — попередні на місці', () async {
    final raw = sqlite3.openInMemory();
    final rig = await syncRig(MockClient((q) async => accepted(q)), raw: raw);
    final drafts = _drafts(rig);
    PickedPhoto photo(int size) =>
        PickedPhoto(name: '$size.jpg', bytes: Uint8List(size));

    drafts.savePhotos(CaptureMode.take, [photo(1)]);
    _fillUp(raw);
    expect(
      () => drafts.savePhotos(CaptureMode.take, [photo(1), photo(900000)]),
      throwsA(isA<SqliteException>()),
    );

    expect(drafts.loadPhotos(CaptureMode.take), hasLength(1));
  });
}
