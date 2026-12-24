import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/strings.dart';
import '../../utils/result.dart';
import '../../data/sync/local_store.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/damage_repository.dart';
import '../../data/models/damage_models.dart';
import '../../data/models/detection_models.dart';
import '../../data/models/liability_models.dart';
import '../../data/repositories/form_draft_store.dart';
import '../../data/repositories/liability_repository.dart';
import '../../data/services/device_services.dart';
import '../../utils/json.dart';
import '../core/app_drawer.dart';
import '../core/reload_on_sync.dart';
import '../core/notification_bell.dart';
import '../core/widgets.dart';
import 'liability_view_model.dart';
import '../core/section_tabs.dart';
import '../../routing/routes.dart';

/// Борги за пошкоджені та втрачені інструменти й квитанції по них.
class LiabilityScreen extends StatefulWidget {
  const LiabilityScreen({super.key});

  @override
  State<LiabilityScreen> createState() => _LiabilityScreenState();
}

class _LiabilityScreenState extends State<LiabilityScreen> {
  late final LiabilityViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = LiabilityViewModel(
      auth: context.read(),
      liabilities: context.read(),
      tools: context.read(),
      catalog: context.read(),
    )..load();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: ScreenTitle(S.menuLiability),
        actions: const [NotificationBell()],
        bottom: const SectionTabs(current: Routes.liability),
      ),
      drawer: const AppDrawer(),
      body: ReloadOnSync(
        onChanged: _viewModel.load,
        child: ListenableBuilder(
          listenable: _viewModel,
          builder: (context, _) => AsyncBody(
            loading: _viewModel.loading,
            error: _viewModel.error,
            onRefresh: _viewModel.load,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (_viewModel.totalDebt > 0)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      S.debtTotal(formatPrice(_viewModel.totalDebt)),
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                if (_viewModel.items.isEmpty) EmptyListMessage(S.noLiabilities),
                const _MyReports(),
                for (final item in _viewModel.items)
                  _LiabilityCard(
                    key: ValueKey(item.liability.id),
                    item: item,
                    onSend: (description, file, saved) => _viewModel.send(
                      item.liability,
                      description,
                      file,
                      saved: saved,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LiabilityCard extends StatefulWidget {
  const _LiabilityCard({super.key, required this.item, required this.onSend});

  final LiabilityItem item;
  final Future<String?> Function(
    String description,
    PickedPhoto file,
    VoidCallback saved,
  )
  onSend;

  @override
  State<_LiabilityCard> createState() => _LiabilityCardState();
}

class _LiabilityCardState extends State<_LiabilityCard> {
  final _description = TextEditingController();
  PickedPhoto? get _file => _draft.photos.firstOrNull?.photo;
  bool _sending = false;
  String? _error;

  /// Чернетка: файл і опис переживають блокування й закриття застосунку.
  late FormDraft _draft;
  late final AuthRepository _auth;

  void _open() {
    _draft = context.read<FormDraftStore>().open(
      'receipt:${widget.item.liability.id}',
      route: Routes.liability,
      fields: () => {'description': _description.text},
    );
    _description.text = _draft.restored?['description'] as String? ?? '';
    _draft
      ..onRecovered = (() => setState(() {}))
      ..ready();
  }

  @override
  void initState() {
    super.initState();
    _auth = context.read();
    _open();
  }

  @override
  void dispose() {
    _draft.dispose(locked: _auth.status == AuthStatus.locked);
    _description.dispose();
    super.dispose();
  }

  Future<void> _pick(Future<PickedPhoto?> Function() source) async {
    final PickedPhoto? file;
    _draft.expectPhoto('file', single: true);
    try {
      file = await source();
    } on Exception catch (e) {
      if (mounted) setState(() => _error = photoError(e));
      return;
    }
    if (file == null) return;
    final fits =
        LiabilityRepository.receiptType(file.name) != null &&
        file.bytes.length <= LiabilityRepository.maxReceiptBytes;
    // Одразу в базу: поки працювала камера, екран міг закритися за PIN-кодом.
    if (fits) _draft.setPhotos([(slot: 'file', photo: file)]);
    if (!mounted) return;
    setState(() {
      if (LiabilityRepository.receiptType(file!.name) == null) {
        _error = S.receiptWrongType;
      } else if (file.bytes.length > LiabilityRepository.maxReceiptBytes) {
        _error = S.receiptTooLarge;
      } else {
        _error = null;
      }
    });
  }

  Future<void> _send() async {
    if (_sending) return;
    final file = _file;
    final description = _description.text.trim();
    if (file == null || description.isEmpty) {
      setState(() => _error = S.receiptIncomplete);
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _sending = true;
      _error = null;
    });
    final error = await widget.onSend(description, file, _draft.finish);
    if (error == null) {
      messenger.showSnackBar(SnackBar(content: Text(S.receiptSent)));
    }
    if (!mounted) return;
    setState(() {
      _sending = false;
      _error = error;
      if (error == null) {
        // Для того самого боргу можна надіслати ще одну квитанцію.
        _draft.dispose(locked: false);
        _open();
      } else {
        _draft.reopen();
      }
    });
  }

  String get _statusText {
    final liability = widget.item.liability;
    return switch ((liability.status, liability.claim?.status)) {
      ('Compensated', _) => S.liabilityPaid,
      ('WrittenOff', _) => S.liabilityWrittenOff,
      (_, ClaimStatus.pending) => S.liabilityPending,
      (_, ClaimStatus.rejected) => S.liabilityRejected,
      ('Lost', _) => S.liabilityLost,
      _ => S.liabilityDamaged,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final liability = widget.item.liability;
    final claim = liability.claim;
    final picker = context.read<PhotoPickerService>();

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        title: Text(widget.item.toolLabel),
        subtitle: Text(_statusText),
        trailing: Text(
          formatPrice(liability.amount),
          style: theme.textTheme.titleMedium?.copyWith(
            color: liability.isDebt ? colors.error : colors.outline,
          ),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (liability.damageNote case final note?) Text(S.damageLine(note)),
          if (liability.note case final note? when note != liability.damageNote)
            Text(S.adminNote(note)),
          Text(formatDateTime(liability.createdAt)),
          if (claim != null) ...[
            const SizedBox(height: 8),
            Text(
              S.receiptSentAt(formatDateTime(claim.submittedAt)),
              style: theme.textTheme.labelLarge,
            ),
            Text(claim.description),
            if (claim.fileName case final name?) Text(name),
            if (claim.resolutionNote case final note?)
              Text(S.adminNote(note), style: TextStyle(color: colors.error)),
          ],
          if (liability.canSendReceipt) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: _sending ? null : () => _pick(picker.fromCamera),
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: Text(S.camera),
                ),
                OutlinedButton.icon(
                  onPressed: _sending ? null : () => _pick(picker.document),
                  icon: const Icon(Icons.attach_file),
                  label: Text(S.receiptChooseFile),
                ),
              ],
            ),
            if (_file case final file?) Text(S.receiptAttached(file.name)),
            const SizedBox(height: 8),
            TextField(
              controller: _description,
              enabled: !_sending,
              maxLength: 1000,
              minLines: 2,
              maxLines: 4,
              decoration: InputDecoration(
                label: FieldLabel(S.receiptDescription),
                border: OutlineInputBorder(),
              ),
            ),
            if (_error case final error?)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(error, style: TextStyle(color: colors.error)),
              ),
            if (needsAppSettings(_error)) const OpenSettingsButton(),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: _sending ? null : _send,
              icon: const Icon(Icons.send),
              label: Text(S.receiptSend),
            ),
          ],
        ],
      ),
    );
  }
}

/// Репорти, подані мною чи на мене: борг за техніку видно тут, рахунок за ремонт
/// можна додати пізніше.
class _MyReports extends StatelessWidget {
  const _MyReports();

  /// Рахунки, які зараз надсилаються: другий дотик не шле того самого ще раз.
  static final _sending = <String>{};

  Future<void> _invoice(BuildContext context, DamageReport report) async {
    if (!_sending.add(report.id)) return;
    try {
      await _sendInvoice(context, report);
    } finally {
      _sending.remove(report.id);
    }
  }

  Future<void> _sendInvoice(BuildContext context, DamageReport report) async {
    final messenger = ScaffoldMessenger.of(context);
    final repository = context.read<DamageRepository>();
    final picker = context.read<PhotoPickerService>();
    // Рахунок іде одразу на сервер, без черги: знімок, який не відправився, чекає тут.
    final draft = context.read<FormDraftStore>().open(
      'invoice:${report.id}',
      route: Routes.liability,
      fields: () => const {},
    )..ready();
    var photo = draft.photos.firstOrNull?.photo;
    if (photo == null) {
      draft.expectPhoto('file', single: true);
      try {
        photo = await picker.fromCamera();
      } on Exception catch (e) {
        draft.dispose(locked: false);
        messenger.showSnackBar(SnackBar(content: Text(photoError(e))));
        return;
      }
      if (photo != null) draft.setPhotos([(slot: 'file', photo: photo)]);
    }
    final result = photo == null
        ? null
        : await repository.addInvoice(report.id, photo);
    final offline = result is Err<void> && result.message == S.noConnection;
    if (!offline) draft.finish();
    draft.dispose(locked: false);
    if (result == null) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(switch (result) {
          Ok() => S.invoiceAdded,
          Err() when offline => S.invoiceKept,
          Err(:final message) => message,
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    context.watch<LocalStore>();
    final me = context.read<AuthRepository>().user?.id;
    final mine = [
      for (final r in context.read<DamageRepository>().all)
        if (r.responsibleUserId == me || r.reportedByUserId == me) r,
    ];
    if (mine.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(S.myReports, style: Theme.of(context).textTheme.titleMedium),
        for (final report in mine)
          Card(
            child: ListTile(
              title: Text(report.description),
              subtitle: Text(
                [
                  S.severityName(report.severity),
                  formatDateTime(report.occurredAt),
                  if (report.vehicleId != null &&
                      report.responsibleUserId == me &&
                      report.amount != null)
                    '${S.vehicleDebt}: ${formatPrice(report.amount!)}'
                        '${report.paidAt == null ? '' : ' (${S.paidMark})'}',
                ].join('\n'),
              ),
              trailing: report.reportedByUserId == me && !report.hasInvoice
                  ? IconButton(
                      tooltip: S.addInvoice,
                      icon: const Icon(Icons.receipt_long_outlined),
                      onPressed: () => _invoice(context, report),
                    )
                  : null,
            ),
          ),
        const SizedBox(height: 16),
      ],
    );
  }
}
