import 'dart:convert';
import 'dart:typed_data';

import '../../config/strings.dart';
import '../../utils/json.dart';
import '../../utils/result.dart';
import '../services/api_client.dart';
import 'guard.dart';

/// Перевірка фото взяття чи повернення, яка чекає рішення адміністрації.
class PhotoCheck {
  const PhotoCheck({
    required this.id,
    required this.action,
    required this.tool,
    required this.person,
    required this.createdAt,
    required this.photoSessionId,
    this.previousSessionId,
    this.mismatch = false,
    this.seenTool,
    this.findings = const [],
  });

  factory PhotoCheck.fromJson(Map<String, Object?> json) => PhotoCheck(
    id: json['id']! as String,
    action: json['action']! as String,
    tool: [
      json['toolTitle'],
      json['serialNumber'],
    ].whereType<String>().join(' · '),
    person: json['userName'] as String? ?? S.unknownUser,
    createdAt: parseUtc(json['createdAt']! as String),
    photoSessionId: json['photoSessionId']! as String,
    previousSessionId: json['previousSessionId'] as String?,
    mismatch: json['mismatch'] as bool? ?? false,
    seenTool: json['seenTool'] as String?,
    findings: [
      for (final f
          in (json['findings'] as List<Object?>? ?? const [])
              .cast<Map<String, Object?>>())
        (
          uk: f['uk']! as String,
          en: f['en']! as String,
          percent: ((f['confidence']! as num) * 100).round(),
        ),
    ],
  );

  final String id;

  /// `take`, `return` або `accept`.
  final String action;
  final String tool;
  final String person;
  final DateTime createdAt;
  final String photoSessionId;

  /// Попереднє фото того самого інструмента.
  final String? previousSessionId;
  final bool mismatch;
  final String? seenTool;
  final List<({String uk, String en, int percent})> findings;
}

/// Перевірки фото для власника компанії й адміністратора. Лише з мережею: рішення ухвалюють за
/// свіжими даними, а колега міг уже вирішити з панелі.
class PhotoCheckRepository {
  const PhotoCheckRepository({required this._api});

  final ApiClient _api;

  Future<Result<List<PhotoCheck>>> open() => guard(() async {
    final rows = await _api.get('photo-checks?open=true') as List<Object?>;
    return [
      for (final row in rows.cast<Map<String, Object?>>())
        PhotoCheck.fromJson(row),
    ];
  });

  Future<Result<List<Uint8List>>> photos(String sessionId) => guard(() async {
    final files = await _api.get(
      'photos-for-detection/session/$sessionId/files',
    ) as List<Object?>;
    return [
      for (final file in files.cast<Map<String, Object?>>())
        base64Decode(file['contentBase64']! as String),
    ];
  });

  Future<Result<void>> decide(
    String id, {
    required bool confirmed,
    required String note,
  }) async {
    try {
      await _api.patch(
        'photo-checks/$id/decide',
        body: {'confirmed': confirmed, 'note': note.isEmpty ? null : note},
      );
      return const Ok(null);
    } on ApiException catch (e) {
      return Err(S.serverErrorBody(e.body) ?? S.requestFailed);
    } on Exception {
      return Err(S.noConnection);
    }
  }
}
