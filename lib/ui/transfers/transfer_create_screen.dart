import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/strings.dart';
import '../../data/models/transfer_models.dart';
import '../core/widgets.dart';
import '../tools/my_tools_view_model.dart';
import 'transfer_create_view_model.dart';

/// Вибір отримувача й надсилання запиту на передачу інструменту.
/// Закривається з результатом `true`, якщо запит створено.
class TransferCreateScreen extends StatefulWidget {
  const TransferCreateScreen({super.key, required this.item});

  final MyToolItem item;

  @override
  State<TransferCreateScreen> createState() => _TransferCreateScreenState();
}

class _TransferCreateScreenState extends State<TransferCreateScreen> {
  late final TransferCreateViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = TransferCreateViewModel(
      auth: context.read(),
      users: context.read(),
      transfers: context.read(),
      toolId: widget.item.tool.id,
    )..load();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final messenger = ScaffoldMessenger.of(context);
    final recipient = _viewModel.selected;
    if (!await _viewModel.send() || recipient == null) return;
    messenger.showSnackBar(
      SnackBar(content: Text(S.transferSent(recipient.fullName))),
    );
    if (mounted) context.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final item = widget.item;

    return Scaffold(
      appBar: AppBar(title: const Text(S.transferTitle)),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          if (_viewModel.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: ListTile(
                  leading: ToolThumbnail(photo: item.photo),
                  title: Text(item.title),
                  subtitle: Text(S.serial(item.tool.serialNumber)),
                ),
              ),
              const SizedBox(height: 24),
              if (_viewModel.recipients.isEmpty && _viewModel.error == null)
                const Text(S.noRecipients)
              else
                DropdownButtonFormField<AppUser>(
                  initialValue: _viewModel.selected,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: S.recipient),
                  hint: const Text(S.chooseRecipient),
                  items: [
                    for (final user in _viewModel.recipients)
                      DropdownMenuItem(value: user, child: Text(user.fullName)),
                  ],
                  onChanged: _viewModel.select,
                ),
              if (_viewModel.error case final error?) ...[
                const SizedBox(height: 16),
                Text(error, style: TextStyle(color: theme.colorScheme.error)),
              ],
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _viewModel.canSend ? _send : null,
                child: const Text(S.sendTransfer),
              ),
            ],
          );
        },
      ),
    );
  }
}
