import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/strings.dart';
import '../../data/models/detection_models.dart';
import '../../data/models/liability_models.dart';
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
        title: Text(S.menuLiability),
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
                if (_viewModel.items.isEmpty)
                  EmptyListMessage(S.noLiabilities),
                for (final item in _viewModel.items)
                  _LiabilityCard(
                    key: ValueKey(item.liability.id),
                    item: item,
                    onSend: (description, file) =>
                        _viewModel.send(item.liability, description, file),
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
  final Future<String?> Function(String description, PickedPhoto file) onSend;

  @override
  State<_LiabilityCard> createState() => _LiabilityCardState();
}

class _LiabilityCardState extends State<_LiabilityCard> {
  final _description = TextEditingController();
  PickedPhoto? _file;
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  Future<void> _pick(Future<PickedPhoto?> Function() source) async {
    final file = await source();
    if (file == null || !mounted) return;
    setState(() {
      if (LiabilityRepository.receiptType(file.name) == null) {
        _error = S.receiptWrongType;
      } else if (file.bytes.length > LiabilityRepository.maxReceiptBytes) {
        _error = S.receiptTooLarge;
      } else {
        _file = file;
        _error = null;
      }
    });
  }

  Future<void> _send() async {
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
    final error = await widget.onSend(description, file);
    if (error == null) {
      messenger.showSnackBar(SnackBar(content: Text(S.receiptSent)));
    }
    if (!mounted) return;
    setState(() {
      _sending = false;
      _error = error;
      if (error == null) {
        _file = null;
        _description.clear();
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
                labelText: S.receiptDescription,
                border: OutlineInputBorder(),
              ),
            ),
            if (_error case final error?)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(error, style: TextStyle(color: colors.error)),
              ),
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
