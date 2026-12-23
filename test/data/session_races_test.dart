import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:toolsnap_mobile/data/local/local_database.dart';
import 'package:toolsnap_mobile/data/models/detection_models.dart';
import 'package:toolsnap_mobile/data/repositories/form_draft_store.dart';
import 'package:toolsnap_mobile/data/repositories/work_edit_repository.dart';
import 'package:toolsnap_mobile/data/services/token_storage.dart';
import 'package:toolsnap_mobile/data/sync/pending_action.dart';
import 'package:toolsnap_mobile/utils/result.dart';

import '../fakes.dart';
import 'sync_rig.dart';

EditDraft report(List<String> photos, {String note = 'n'}) => EditDraft(
  id: 'rep',
  kind: EditDraft.report,
  title: 'Звіт',
  deadline: DateTime.utc(2026, 12, 30),
  data: {
    'reportId': 'rep',
    'note': note,
    'added': [
      for (final n in photos)
        WorkEditRepository.photoData(
          PickedPhoto(name: n, bytes: utf8.encode(n)),
        ),
    ],
    'removed': <String>[],
  },
);

WorkEditRepository editsOf(SyncRig rig) => WorkEditRepository(
  api: rig.api,
  store: rig.store,
  sync: rig.sync,
  prefs: rig.prefs,
);

String nameOf(http.Request q) =>
    RegExp(r'filename="([^"]+)"')
        .firstMatch(utf8.decode(q.bodyBytes, allowMalformed: true))!
        .group(1)!;

void main() {
  for (final dismissParent in [false, true]) {
    test(
      'залежну дію надіслано знову: не чекає вічно (попередню прибрано: $dismissParent)',
      () async {
        var refuse = true;
        final applied = <Object?>{};
        final rig = await syncRig(
          MockClient((q) async {
            final sent = sentActions(q);
            if (refuse && sent.isNotEmpty) return http.Response('', 400);
            // як сервер: невідома попередня дія -> retry
            return jsonResponse({
              'cursor': 1,
              'full': true,
              'changed': <String, Object?>{},
              'results': [
                for (final a in sent)
                  {
                    'id': a['id'],
                    'status':
                        a['dependsOn'] != null &&
                            !applied.contains(a['dependsOn'])
                        ? 'retry'
                        : (applied.add(a['id']), 'applied').$2,
                  },
              ],
            });
          }),
        );
        final take = rig.store.add(ActionType.toolTake, {
          'toolId': 't',
        }, label: '1');
        final back = rig.store.add(ActionType.toolReturn, {
          'toolId': 't',
        }, label: '2');
        await rig.sync.sync();
        expect(rig.store.failedCount, 2);
        refuse = false;
        if (dismissParent) rig.store.dismiss(take.id);
        rig.store.requeue(back.id);
        for (var i = 0; i < 5; i++) {
          await rig.sync.sync();
        }
        expect(rig.store.pendingCount, 0);
      },
    );
  }

  test('відповідь синхронізації, що прийшла під час виходу, копії даних не повертає', () async {
    final answer = Completer<http.Response>();
    final revoke = Completer<http.Response>();
    final rig = await syncRig(
      MockClient((q) async {
        if (q.url.path == '/auth/revoke') return revoke.future;
        return answer.future;
      }),
    );
    rig.auth.onBeforeLogout = (_) async => rig.store.clearCache();
    final sync = rig.sync.sync();
    await pumpEventQueue();
    final out = rig.auth.logout();
    await pumpEventQueue();
    answer.complete(
      jsonResponse({
        'cursor': 5,
        'full': true,
        'results': <Object?>[],
        'changed': {
          'tools': [
            {'id': 't1', 'price': 1},
          ],
        },
      }),
    );
    await sync;
    revoke.complete(http.Response('', 204));
    await out;
    expect(rig.auth.user, isNull);
    expect(rig.db.records('tools'), isEmpty);
  });

  for (final code in [200, 401, 403]) {
    test('запізніле оновлення токенів А ($code) не чіпає сесії Б', () async {
      final refresh = Completer<http.Response>();
      final rig = await syncRig(
        MockClient((q) async {
          switch (q.url.path) {
            case '/auth/refresh':
              return refresh.future;
            case '/auth/revoke':
              return http.Response('', 204);
            case '/auth/login':
              return jsonResponse({
                ...authJson(),
                'accessToken': 'B-access',
                'refreshToken': 'B-refresh',
                'id': 'user-b',
              });
            case '/sync/review':
              return http.Response('', 204);
          }
          return http.Response('', 401);
        }),
      );
      unawaited(rig.sync.sync());
      await pumpEventQueue();
      await rig.auth.logout();
      expect(await rig.auth.login('b', 'x'), isA<Ok<Object?>>());
      rig.auth.enterApp();
      rig.store.add(ActionType.reportComment, {'n': 1}, label: 'B');
      refresh.complete(
        code == 200
            ? jsonResponse({
                ...authJson(),
                'accessToken': 'A2',
                'refreshToken': 'A2r',
              })
            : http.Response('', code),
      );
      await pumpEventQueue();
      expect(await const TokenStorage().readAccessToken(), 'B-access');
      expect(rig.auth.user?.id, 'user-b');
      expect(rig.db.actions('user-b'), hasLength(1));
    });
  }

  test(
    'вимкнений пристрій віддає адміністратору й відкинуті на телефоні дії',
    () async {
      var disabled = false;
      final reviewed = <Object?>[];
      final rig = await syncRig(
        MockClient((q) async {
          if (q.url.path == '/auth/refresh') return http.Response('', 403);
          if (q.url.path == '/sync/review') {
            reviewed.addAll(sentActions(q).map((a) => a['id']));
            return http.Response('', 204);
          }
          if (disabled) return http.Response('', 401);
          return sentActions(q).isNotEmpty
              ? http.Response('', 400)
              : accepted(q);
        }),
      );
      final a = rig.store.add(ActionType.reportCreate, {
        'note': 'x',
      }, label: '1');
      await rig.sync.sync();
      expect(rig.store.actions.single.resendable, isTrue);
      disabled = true;
      await rig.sync.sync();
      expect([
        ...reviewed,
        ...rig.db.actions(meId).map((x) => x.id),
      ], contains(a.id));
    },
  );

  test(
    'сесія закінчилась під час збереження правки: чернетка лишилась',
    () async {
      final rig = await syncRig(
        MockClient((q) async => http.Response('', 401)),
      );
      final edits = editsOf(rig);
      await edits.save(report(['a.jpg']));
      await pumpEventQueue();
      expect(rig.db.editDraftCount(meId), 1);
    },
  );

  test('правку відхилено посередині: вдруге фото не йде', () async {
    final uploaded = <String>[];
    var reject = true;
    final rig = await syncRig(
      MockClient((q) async {
        if (q.url.path == '/sync') return accepted(q);
        if (q.url.path.endsWith('/photos')) {
          final name = nameOf(q);
          if (name == 'b.jpg' && reject) return http.Response('', 400);
          uploaded.add(name);
        }
        return http.Response('', 204);
      }),
    );
    final edits = editsOf(rig);
    final draft = report(['a.jpg', 'b.jpg']);
    // Форма лишилася на екрані й викреслює фото, яке вже на сервері.
    final left = [...draft.data['added']! as List<Object?>];
    expect(await edits.save(draft, uploaded: left.remove), isA<Err<bool>>());
    reject = false;
    await edits.save(draft.withData({...draft.data, 'added': left}));
    expect(uploaded, ['a.jpg', 'b.jpg']);
  });

  test('подвійний дотик на «Підтвердити» шле фото один раз', () async {
    final uploaded = <String>[];
    var offline = true;
    final rig = await syncRig(
      MockClient((q) async {
        if (offline) throw http.ClientException('x');
        if (q.url.path == '/sync') return accepted(q);
        if (q.url.path.endsWith('/photos')) uploaded.add(nameOf(q));
        return http.Response('', 204);
      }),
    );
    final edits = editsOf(rig);
    await edits.save(report(['a.jpg']));
    offline = false;
    final draft = edits.drafts.single;
    await Future.wait([edits.confirm(draft), edits.confirm(draft)]);
    expect(uploaded, ['a.jpg']);
  });

  test('друга правка звіту без мережі зберігає фото першої', () async {
    final rig = await syncRig(
      MockClient((q) async => throw http.ClientException('x')),
    );
    final edits = editsOf(rig);
    await edits.save(report(['a.jpg'], note: 'перша'));
    await edits.save(report(['b.jpg'], note: 'друга'));
    expect(
      jsonEncode([for (final d in edits.drafts) d.toJson()]),
      contains('a.jpg'),
    );
  });

  for (final code in [204, 400]) {
    test('правка з мережею після чернетки не губить її фото ($code)', () async {
      final uploaded = <String>[];
      var offline = true;
      final rig = await syncRig(
        MockClient((q) async {
          if (offline) throw http.ClientException('x');
          if (q.url.path == '/sync') return accepted(q);
          if (code == 400) return http.Response('', 400);
          if (q.url.path.endsWith('/photos')) uploaded.add(nameOf(q));
          return http.Response('', 204);
        }),
      );
      final edits = editsOf(rig);
      await edits.save(report(['a.jpg']));
      offline = false;
      await edits.save(report(['b.jpg']));
      expect(
        '$uploaded ${jsonEncode([for (final d in edits.drafts) d.toJson()])}',
        contains('a.jpg'),
      );
    });
  }

  test('відмова пристрою А не віддає й не стирає черги Б', () async {
    final refresh = Completer<http.Response>();
    final review = <Object?>[];
    final rig = await syncRig(
      MockClient((q) async {
        switch (q.url.path) {
          case '/auth/refresh':
            return refresh.future;
          case '/auth/revoke':
            return http.Response('', 204);
          case '/auth/login':
            return jsonResponse({
              ...authJson(),
              'accessToken': 'B',
              'refreshToken': 'Br',
              'id': 'user-b',
            });
          case '/sync/review':
            review.add((jsonDecode(q.body) as Map)['refreshToken']);
            return http.Response('', 204);
        }
        return http.Response('', 401);
      }),
    );
    unawaited(rig.sync.sync());
    await pumpEventQueue();
    await rig.auth.logout();
    await rig.auth.login('b', 'x');
    rig.auth.enterApp();
    rig.store.add(ActionType.reportComment, {'n': 1}, label: 'B');
    refresh.complete(http.Response('', 403));
    await pumpEventQueue();
    expect(rig.db.actions('user-b'), hasLength(1));
    expect(review, isEmpty);
  });

  test('запізнілі токени після виходу не зберігаються', () async {
    final refresh = Completer<http.Response>();
    final rig = await syncRig(
      MockClient(
        (q) async => switch (q.url.path) {
          '/auth/refresh' => await refresh.future,
          '/auth/revoke' => http.Response('', 204),
          _ => http.Response('', 401),
        },
      ),
    );
    unawaited(rig.sync.sync());
    await pumpEventQueue();
    await rig.auth.logout();
    refresh.complete(
      jsonResponse({...authJson(), 'accessToken': 'A2', 'refreshToken': 'A2r'}),
    );
    await pumpEventQueue();
    expect(await const TokenStorage().readRefreshToken(), isNull);
  });

  test('обриви на великих пакетах: далі по одній дії', () async {
    final sizes = <int>[];
    final rig = await syncRig(
      MockClient((q) async {
        sizes.add(sentActions(q).length);
        if (sentActions(q).length > 1) throw http.ClientException('reset');
        return accepted(q);
      }),
    );
    for (var i = 0; i < 5; i++) {
      rig.store.add(ActionType.reportComment, {'n': i}, label: '$i');
    }
    for (var i = 0; i < 8; i++) {
      await rig.sync.sync();
    }
    expect(rig.store.pendingCount, 0, reason: '$sizes');
  });

  test('чернетка форми після браку місця зберігає всі фото', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final raw = sqlite3.openInMemory();
    final db = LocalDatabase.inMemory(raw);
    final forms = FormDraftStore(database: () => db);
    FormDraft open() =>
        forms.open('f', route: '/', fields: () => {'n': '1'})..ready();
    final draft = open();
    final pages = raw.select('pragma page_count').first.values.first! as int;
    raw.execute('pragma max_page_count = ${pages + 30}');
    DraftPhoto photo(String n) =>
        (slot: n, photo: PickedPhoto(name: n, bytes: Uint8List(80000)));
    draft.setPhotos([photo('a'), photo('b')]);
    expect(
      db.meta('form:f'),
      isNull,
      reason: 'перше збереження мало не вміститися',
    );
    raw.execute('pragma max_page_count = 100000');
    draft.save();
    draft.dispose(locked: true);
    expect(open().photos.map((p) => p.slot), ['a', 'b']);
  });

  test('роль змінили в панелі: нова роль, повний набір, черга ціла', () async {
    var token = 'old';
    final cursors = <Object?>[];
    var online = false;
    final rig = await syncRig(
      MockClient((q) async {
        if (!online) throw http.ClientException('x');
        if (q.url.path == '/auth/refresh') {
          token = 'new';
          return jsonResponse({
            ...authJson(),
            'role': 'admin',
            'accessToken': 'new',
            'refreshToken': 'new-r',
          });
        }
        if (token == 'old') return http.Response('', 401);
        final cursor = (jsonDecode(q.body) as Map<String, Object?>)['cursor'];
        cursors.add(cursor);
        // Повний набір сервер дає лише без позначки.
        final answer = jsonDecode(accepted(q).body) as Map<String, Object?>;
        return jsonResponse({...answer, 'full': cursor == null, 'cursor': 8});
      }),
    );
    rig.auth.onRoleChanged = () {
      rig.store.needsFull();
      unawaited(rig.sync.sync());
    };
    rig.db
      ..setMeta('user', meId)
      ..setMeta('cursor', '7')
      ..setMeta('format', '2');
    rig.store.add(ActionType.reportComment, {'n': 1}, label: '1');
    await rig.sync.sync();
    expect(rig.store.pendingCount, 1);
    online = true;
    await rig.sync.sync();
    expect(rig.auth.user?.role, 'admin');
    expect(rig.store.pendingCount, 0);
    expect(cursors, [7, null]);
  });
}
