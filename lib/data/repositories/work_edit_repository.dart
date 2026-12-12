import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http_parser/http_parser.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
    required this._prefs,
  });

  final ApiClient _api;
  final LocalStore _store;
  final SyncService _sync;
  final SharedPreferences _prefs;

  String get _key => 'edit_drafts_${_store.userId}';

  List<EditDraft> get drafts => [
    for (final raw in _prefs.getStringList(_key) ?? const <String>[])
      EditDraft.fromJson(jsonDecode(raw) as Map<String, Object?>),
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
      if (close.weekday <= DateTime.friday && ++working >= closeWorkingDay) break;
      close = DateTime(close.year, close.month, close.day + 1);
    }
    close = DateTime(close.year, close.month, close.day, closeHour);
    return byDays.isBefore(close) ? byDays : close;
  }

  /// Надсилає правку; без мережі зберігає чернеткою.
  /// `Ok(true)` — надіслано, `Ok(false)` — чернетка.
  Future<Result<bool>> save(EditDraft draft) async {
    final result = await _send(draft);
    if (result case Err(:final message) when message == S.noConnection) {
      await _write([...drafts.where((d) => d.id != draft.id), draft]);
      return const Ok(false);
    }
    return switch (result) {
      Ok() => const Ok(true),
      Err(:final message) => Err(message),
    };
  }

  /// Підтвердження чернетки: лише тепер вона йде на сервер.
  Future<Result<void>> confirm(EditDraft draft) async {
    final result = await _send(draft);
    if (result is Ok) await discard(draft.id);
    return result;
  }

  Future<void> discard(String id) =>
      _write([...drafts.where((d) => d.id != id)]);

  Future<void> _write(List<EditDraft> value) async {
    await _prefs.setStringList(_key, [
      for (final d in value) jsonEncode(d.toJson()),
    ]);
    notifyListeners();
    _store.changed();
  }

  Future<Result<void>> _send(EditDraft draft) async {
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
          for (final photo in data['added'] as List<Object?>? ?? const []) {
            final map = photo! as Map<String, Object?>;
            await _api.postFile(
              'work-reports/$id/photos',
              fields: const {},
              fileField: 'File',
              fileName: map['name']! as String,
              bytes: base64Decode(map['content']! as String),
              contentType: MediaType.parse(map['contentType']! as String),
            );
          }
          for (final photoId in data['removed'] as List<Object?>? ?? const []) {
            await _api.delete('work-reports/$id/photos/$photoId');
          }
      }
    } on ApiException catch (e) {
      // Відмова за правилами — текст сервера (строк, перетин тощо).
      return Err(_message(e.body));
    } on Exception {
      return Err(S.noConnection);
    }
    await _sync.sync();
    return const Ok(null);
  }

  static String _message(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is String) return decoded;
      if (decoded case {'message': final String message}) return message;
    } on FormatException {
      if (body.isNotEmpty && body.length < 300) return body;
    }
    return S.requestFailed;
  }

  static Map<String, Object?> photoData(PickedPhoto photo) => {
    'name': photo.name,
    'contentType': photo.contentType,
    'content': base64Encode(photo.bytes),
  };
}
