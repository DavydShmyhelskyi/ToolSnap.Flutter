import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http_parser/http_parser.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite3/sqlite3.dart' show SqliteException;

import '../../config/strings.dart';
import '../../utils/result.dart';
import '../models/detection_models.dart';
import '../services/api_client.dart';
import '../sync/local_store.dart';
import '../sync/sync_service.dart';

/// Правка своєї зміни чи фотозвіту, яку ще не надіслано.
class EditDraft {
  const EditDraft({
    required this.id,
    required this.kind,
    required this.title,
    required this.deadline,
    required this.data,
  });

  factory EditDraft.fromJson(Map<String, Object?> json) => EditDraft(
    id: json['id']! as String,
    kind: json['kind']! as String,
    title: json['title']! as String,
    deadline: DateTime.parse(json['deadline']! as String),
    data: json['data']! as Map<String, Object?>,
  );

  static const shiftAdd = 'shiftAdd';
  static const shiftEdit = 'shiftEdit';
  static const report = 'report';

  final String id;
  final String kind;
  final String title;

  /// Після цього часу сервер правку не прийме.
  final DateTime deadline;
  final Map<String, Object?> data;

  EditDraft withData(Map<String, Object?> value) => EditDraft(
    id: id,
    kind: kind,
    title: title,
    deadline: deadline,
    data: value,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'kind': kind,
    'title': title,
    'deadline': deadline.toUtc().toIso8601String(),
    'data': data,
  };
}

/// Правки без підтвердження адміністратора. Без мережі вони стають чернетками;
/// нічого не надсилається, доки працівник сам не підтвердить.
class WorkEditRepository extends ChangeNotifier {
  WorkEditRepository({
    required this._api,
    required this._store,
    required this._sync,
    required SharedPreferences prefs,
  }) {
    _import(prefs);
  }

  final ApiClient _api;
  final LocalStore _store;
  final SyncService _sync;

  static const _oldKey = 'edit_drafts_';

  /// Попередні версії тримали чернетки з фото незашифрованими в налаштуваннях: один раз
  /// переносимо їх у базу.
  void _import(SharedPreferences prefs) {
    for (final key in prefs.getKeys().where((k) => k.startsWith(_oldKey))) {
      for (final raw in prefs.getStringList(key) ?? const <String>[]) {
        _store.database.putEditDraft(
          key.substring(_oldKey.length),
          jsonDecode(raw) as Map<String, Object?>,
        );
      }
      unawaited(prefs.remove(key));
    }
  }

  /// Чи є що підтверджувати — без читання самих чернеток із фото.
  bool get hasDrafts => switch (_store.userId) {
    final user? => _store.database.editDraftCount(user) > 0,
    null => false,
  };

  List<EditDraft> get drafts => [
    if (_store.userId case final user?)
      for (final json in _store.database.editDrafts(user))
        EditDraft.fromJson(json),
  ];

  /// Крайній термін за правилом компанії: раніша з двох меж — N днів від події
  /// та N-й робочий день наступного місяця. Час — телефона (київський).
  DateTime deadlineFor(DateTime event) {
    final stored = _store.database.meta(LocalStore.editPolicyKey);
    final policy = stored == null
        ? const <String, Object?>{}
        : jsonDecode(stored) as Map<String, Object?>;
    return deadline(
      event.toLocal(),
      maxDays: policy['maxDays'] as int? ?? 7,
      closeWorkingDay: policy['closeWorkingDay'] as int? ?? 1,
      closeHour: policy['closeHour'] as int? ?? 9,
    );
  }

  static DateTime deadline(
    DateTime event, {
    required int maxDays,
    required int closeWorkingDay,
    required int closeHour,
  }) {
    final byDays = DateTime(
      event.year,
      event.month,
      event.day + maxDays,
      23,
      59,
      59,
    );
    var close = DateTime(event.year, event.month + 1);
    var working = 0;
    while (true) {
      if (close.weekday <= DateTime.friday && ++working >= closeWorkingDay) {
        break;
      }
      close = DateTime(close.year, close.month, close.day + 1);
    }
    close = DateTime(close.year, close.month, close.day, closeHour);
    return byDays.isBefore(close) ? byDays : close;
  }

  /// Надсилає правку; без мережі зберігає чернеткою.
  /// `Ok(true)` — надіслано, `Ok(false)` — чернетка.
  ///
  /// Чернетку записуємо ще до відправлення: закритий посеред нього застосунок не загубить
  /// ні тексту, ні фото, які ще не дійшли.
  /// Правка, що вже чекає, не зникає: її фото їдуть разом із новими.
  /// [uploaded] — фото з `added` уже на сервері, форма більше не повинна його слати.
  Future<Result<bool>> save(
    EditDraft draft, {
    void Function(Object? photo)? uploaded,
  }) async {
    // Те саме саме зараз надсилає «Підтвердити»: спершу дочекаємося, що лишиться.
    await _sending[draft.id];
    final earlier = waiting(draft.id);
    final merged = _merge(earlier, draft);
    try {
      _write(merged);
    } on SqliteException {
      return Err(S.notSavedOnPhone);
    }
    final sent = <Object?>[];
    final result = await _start(merged, (photo) {
      sent.add(photo);
      uploaded?.call(photo);
    });
    if (result case Err(:final message)) {
      if (message == S.noConnection) return const Ok(false);
      // Відмова за правилами: форма лишається на екрані, виправляють у ній. Правка, що
      // чекала раніше, чекає далі, але без уже відправлених фото.
      if (earlier == null) {
        discard(draft.id);
      } else {
        final gone = {for (final photo in sent) _content(photo)};
        _write(
          earlier.withData({
            ...earlier.data,
            if (earlier.data['added'] case final List<Object?> added)
              'added': [
                for (final photo in added)
                  if (!gone.contains(_content(photo))) photo,
              ],
          }),
        );
      }
      return Err(message);
    }
    return const Ok(true);
  }

  static Object? _content(Object? photo) =>
      (photo! as Map<String, Object?>)['content'];

  /// Прибрані фото беремо лише з нової правки: форма починається з позначок попередньої, і
  /// людина могла їх зняти.
  static EditDraft _merge(EditDraft? earlier, EditDraft draft) {
    if (earlier == null || draft.kind != EditDraft.report) return draft;
    List<Object?> list(EditDraft of, String key) =>
        of.data[key] as List<Object?>? ?? const [];
    final fresh = {for (final p in list(draft, 'added')) _content(p)};
    return draft.withData({
      ...draft.data,
      'added': [
        for (final photo in list(earlier, 'added'))
          if (!fresh.contains(_content(photo))) photo,
        ...list(draft, 'added'),
      ],
    });
  }

  /// Правка, що чекає підтвердження.
  EditDraft? waiting(String id) => drafts.where((d) => d.id == id).firstOrNull;

  /// Правки, які зараз надсилаються: другий дотик не шле тих самих фото вдруге.
  final _sending = <String, Future<Result<void>>>{};

  Future<Result<void>> _start(
    EditDraft draft, [
    void Function(Object? photo)? uploaded,
  ]) => _sending[draft.id] ??= _send(draft, uploaded).whenComplete(() {
    _sending.remove(draft.id);
  });

  /// Підтвердження чернетки: лише тепер вона йде на сервер.
  Future<Result<void>> confirm(EditDraft draft) => _start(draft);

  void discard(String id) {
    if (_store.userId case final user?) {
      _store.database.deleteEditDraft(user, id);
    }
    _changed();
  }

  void _write(EditDraft draft) {
    if (_store.userId case final user?) {
      _store.database.putEditDraft(user, draft.toJson());
    }
    _changed();
  }

  void _changed() {
    notifyListeners();
    _store.changed();
  }

  Future<Result<void>> _send(
    EditDraft draft,
    void Function(Object? photo)? uploaded,
  ) async {
    try {
      final data = draft.data;
      switch (draft.kind) {
        case EditDraft.shiftAdd:
          await _api.post('work-shifts/manual', body: data);
        case EditDraft.shiftEdit:
          await _api.patch('work-shifts/${data['shiftId']}/own', body: data);
        default:
          final id = data['reportId'];
          await _api.patch('work-reports/$id', body: {'note': data['note']});
          final added = [...data['added'] as List<Object?>? ?? const []];
          final removed = [...data['removed'] as List<Object?>? ?? const []];
          // Відправлене одразу прибираємо з чернетки: повтор не додасть того самого фото
          // вдруге.
          void sent(List<Object?> list) {
            list.removeAt(0);
            _write(
              draft.withData({...data, 'added': added, 'removed': removed}),
            );
          }

          while (added.isNotEmpty) {
            final photo = added.first;
            final map = photo! as Map<String, Object?>;
            await _api.postFile(
              'work-reports/$id/photos',
              fields: const {},
              fileField: 'File',
              fileName: map['name']! as String,
              bytes: base64Decode(map['content']! as String),
              contentType: MediaType.parse(map['contentType']! as String),
            );
            sent(added);
            uploaded?.call(photo);
          }
          while (removed.isNotEmpty) {
            try {
              await _api.delete('work-reports/$id/photos/${removed.first}');
            } on ApiException catch (e) {
              // Уже прибрано попередньою спробою.
              if (e.statusCode != 404) rethrow;
            }
            sent(removed);
          }
      }
    } on ApiException catch (e) {
      // Збій самого сервера чи кінець сесії минає: чернетка чекає, як і без мережі.
      if (e.statusCode >= 500 || const {401, 408, 429}.contains(e.statusCode)) {
        return Err(S.noConnection);
      }
      // Відмова за правилами — текст сервера (строк, перетин тощо).
      return Err(_message(e.body));
    } on Exception {
      return Err(S.noConnection);
    }
    discard(draft.id);
    await _sync.sync();
    return const Ok(null);
  }

  static String _message(String body) =>
      S.serverErrorBody(body) ?? S.requestFailed;

  static Map<String, Object?> photoData(PickedPhoto photo) => {
    'name': photo.name,
    'contentType': photo.contentType,
    'content': base64Encode(photo.bytes),
  };
}
