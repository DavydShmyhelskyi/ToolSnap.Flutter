import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/strings.dart';
import '../../data/repositories/photo_check_repository.dart';
import '../../utils/json.dart';
import '../../utils/result.dart';
import '../core/app_drawer.dart';
import '../core/notification_bell.dart';
import '../core/widgets.dart';

/// «Перевірки фото»: ШІ помітив інший інструмент чи нове пошкодження, рішення — за адміністрацією.
/// Сюди веде push. Ні статусу інструмента, ні боргу рішення не змінює.
class PhotoChecksScreen extends StatefulWidget {
  const PhotoChecksScreen({super.key});

  @override
  State<PhotoChecksScreen> createState() => _PhotoChecksScreenState();
}

class _PhotoChecksScreenState extends State<PhotoChecksScreen> {
  bool _loading = true;
  String? _error;
  List<PhotoCheck> _checks = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final result = await context.read<PhotoCheckRepository>().open();
    if (!mounted) return;
    setState(() {
      _loading = false;
      switch (result) {
        case Ok(:final value):
          _checks = value;
          _error = null;
        case Err(:final message):
          _error = message;
      }
    });
  }

  Future<void> _open(PhotoCheck check) async {
    final decided = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _CheckSheet(check: check),
    );
    if (decided ?? false) await _load();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: ScreenTitle(S.menuPhotoChecks),
      actions: const [NotificationBell()],
    ),
    drawer: const AppDrawer(),
    body: AsyncBody(
      loading: _loading,
      error: _error,
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(S.photoChecksHint, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 12),
          if (_checks.isEmpty) EmptyListMessage(S.photoChecksEmpty),
          for (final check in _checks)
            SizedBox(
              width: double.infinity,
              child: StripeCard(
                stripe: check.mismatch
                    ? Theme.of(context).colorScheme.error
                    : null,
                onTap: () => _open(check),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: _Summary(check: check),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

class _Summary extends StatelessWidget {
  const _Summary({required this.check});

  final PhotoCheck check;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          check.tool.isEmpty ? '—' : check.tool,
          style: theme.textTheme.titleMedium,
        ),
        Text(
          '${S.photoCheckAction(check.action)} · ${check.person} · '
          '${formatDateTime(check.createdAt)}',
          style: theme.textTheme.bodySmall,
        ),
        StatusPill(
          check.mismatch ? S.photoCheckMismatch : S.photoCheckDamaged,
          alert: check.mismatch,
        ),
      ],
    );
  }
}

class _CheckSheet extends StatefulWidget {
  const _CheckSheet({required this.check});

  final PhotoCheck check;

  @override
  State<_CheckSheet> createState() => _CheckSheetState();
}

class _CheckSheetState extends State<_CheckSheet> {
  final _note = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _decide({required bool confirmed}) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final result = await context.read<PhotoCheckRepository>().decide(
      widget.check.id,
      confirmed: confirmed,
      note: _note.text.trim(),
    );
    if (!mounted) return;
    switch (result) {
      case Ok():
        Navigator.pop(context, true);
      case Err(:final message):
        setState(() {
          _busy = false;
          _error = message;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final check = widget.check;
    final theme = Theme.of(context);
    final previous = check.previousSessionId;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Summary(check: check),
          const SizedBox(height: 8),
          if (check.mismatch) Text(S.photoCheckSeen(check.seenTool ?? '—')),
          for (final finding in check.findings)
            Text(
              '• ${S.language == 'en' ? finding.en : finding.uk} (${finding.percent} %)',
            ),
          const SizedBox(height: 12),
          if (previous == null)
            Text(S.photoCheckNoPrevious, style: theme.textTheme.bodySmall)
          else
            _SessionPhotos(sessionId: previous, title: S.photoCheckBefore),
          const SizedBox(height: 12),
          _SessionPhotos(
            sessionId: check.photoSessionId,
            title: S.photoCheckAfter,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _note,
            maxLength: 1000,
            minLines: 1,
            maxLines: 3,
            decoration: InputDecoration(labelText: S.photoCheckNote),
          ),
          if (_error case final error?)
            Text(error, style: TextStyle(color: theme.colorScheme.error)),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: _busy ? null : () => _decide(confirmed: true),
            child: Text(S.confirm),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: _busy ? null : () => _decide(confirmed: false),
            child: Text(S.reject),
          ),
        ],
      ),
    );
  }
}

/// Усі фото однієї дії; гортаються вбік.
class _SessionPhotos extends StatefulWidget {
  const _SessionPhotos({required this.sessionId, required this.title});

  final String sessionId;
  final String title;

  @override
  State<_SessionPhotos> createState() => _SessionPhotosState();
}

class _SessionPhotosState extends State<_SessionPhotos> {
  late final Future<Result<List<Uint8List>>> _photos = context
      .read<PhotoCheckRepository>()
      .photos(widget.sessionId);

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(widget.title, style: Theme.of(context).textTheme.titleSmall),
      const SizedBox(height: 4),
      SizedBox(
        height: 220,
        child: FutureBuilder(
          future: _photos,
          builder: (context, snapshot) => switch (snapshot.data) {
            null => const Center(child: CircularProgressIndicator()),
            Ok(value: final photos) when photos.isNotEmpty =>
              ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: photos.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, index) => ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.memory(
                    photos[index],
                    // До розкодування знімок не має розміру: стала ширина не дає списку стрибати.
                    width: 240,
                    height: 220,
                    fit: BoxFit.contain,
                    semanticLabel: widget.title,
                  ),
                ),
              ),
            _ => Center(child: Text(S.photoCheckNoPhoto)),
          },
        ),
      ),
    ],
  );
}
