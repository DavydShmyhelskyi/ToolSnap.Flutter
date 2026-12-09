import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/sync/local_store.dart';

/// Перечитує екран, коли локальні дані змінилися (синхронізація або дія).
class ReloadOnSync extends StatefulWidget {
  const ReloadOnSync({super.key, required this.onChanged, required this.child});

  final Future<void> Function() onChanged;
  final Widget child;

  @override
  State<ReloadOnSync> createState() => _ReloadOnSyncState();
}

class _ReloadOnSyncState extends State<ReloadOnSync> {
  late final LocalStore _store;

  @override
  void initState() {
    super.initState();
    _store = context.read<LocalStore>()..addListener(_reload);
  }

  void _reload() => unawaited(widget.onChanged());

  @override
  void dispose() {
    _store.removeListener(_reload);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
