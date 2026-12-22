import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/strings.dart';
import 'edit_screens.dart';
import '../../data/models/work_models.dart';
import '../../utils/json.dart';
import '../core/app_drawer.dart';
import '../core/notification_bell.dart';
import '../core/reload_on_sync.dart';
import '../core/widgets.dart';
import 'work_time_view_model.dart';
import '../core/section_tabs.dart';
import '../../routing/routes.dart';

/// «Робочий час»: почати й закінчити зміну, перерва, мій табель.
class WorkTimeScreen extends StatefulWidget {
  const WorkTimeScreen({super.key});

  @override
  State<WorkTimeScreen> createState() => _WorkTimeScreenState();
}

class _WorkTimeScreenState extends State<WorkTimeScreen> {
  late final WorkTimeViewModel _viewModel;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _viewModel = WorkTimeViewModel(
      workTime: context.read(),
      locations: context.read(),
      geolocation: context.read(),
    )..load();
    // Таймер зміни оновлюється щохвилини.
    _ticker = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _run(Future<String?> Function() action) async {
    final error = await action();
    if (!mounted || error == null) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
  }

  Future<void> _end() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(S.shiftEnd),
        content: Text(S.shiftEndConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(S.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(S.shiftEnd),
          ),
        ],
      ),
    );
    if (confirmed ?? false) await _run(_viewModel.end);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: FieldLabel(S.menuWorkTime),
      actions: const [NotificationBell()],
      bottom: const SectionTabs(current: Routes.workTime),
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
              _StatusCard(
                viewModel: _viewModel,
                onStart: () => _run(_viewModel.start),
                onEnd: _end,
                onBreak: () => _run(_viewModel.toggleBreak),
              ),
              const SizedBox(height: 16),
              _Timesheet(viewModel: _viewModel),
            ],
          ),
        ),
      ),
    ),
  );
}

String _time(DateTime value) {
  final local = value.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(local.hour)}:${two(local.minute)}';
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.viewModel,
    required this.onStart,
    required this.onEnd,
    required this.onBreak,
  });

  final WorkTimeViewModel viewModel;
  final VoidCallback onStart;
  final VoidCallback onEnd;
  final VoidCallback onBreak;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final open = viewModel.open;
    final on = open == null
        ? null
        : open.onBreak
        ? colors.onTertiaryContainer
        : colors.onPrimaryContainer;
    final theme = tintedTheme(Theme.of(context), on);
    final busy = viewModel.busy;
    final now = DateTime.now().toUtc();

    return Card(
      color: open == null
          ? null
          : open.onBreak
          ? colors.tertiaryContainer
          : colors.primaryContainer,
      child: OnTint(
        color: on,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                open == null
                    ? S.shiftNotStarted
                    : open.onBreak
                    ? S.shiftOnBreak
                    : S.shiftSince(
                        _time(open.startedAt),
                        viewModel.locationName(open.locationId),
                      ),
                style: theme.textTheme.titleMedium,
              ),
              if (open != null) ...[
                const SizedBox(height: 8),
                Text(
                  formatDuration(open.worked(now)),
                  style: theme.textTheme.displaySmall,
                ),
                Text(S.shiftWorked, style: theme.textTheme.bodySmall),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: busy ? null : onBreak,
                  icon: Icon(
                    open.onBreak ? Icons.play_arrow : Icons.coffee_outlined,
                  ),
                  label: Text(open.onBreak ? S.breakEnd : S.breakStart),
                ),
                const SizedBox(height: 8),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.error,
                    foregroundColor: colors.onError,
                    minimumSize: const Size.fromHeight(52),
                  ),
                  onPressed: busy ? null : onEnd,
                  icon: const Icon(Icons.stop_circle_outlined),
                  label: Text(S.shiftEnd),
                ),
              ] else ...[
                const SizedBox(height: 12),
                if (viewModel.locations.isEmpty)
                  Text(S.shiftNoLocations)
                else
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: viewModel.selectedLocationId,
                    decoration: InputDecoration(
                      label: FieldLabel(S.shiftChooseLocation),
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      for (final location in viewModel.locations)
                        DropdownMenuItem(
                          value: location.id,
                          child: Text(
                            location.name,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: busy ? null : viewModel.selectLocation,
                  ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  onPressed: busy || viewModel.selectedLocationId == null
                      ? null
                      : onStart,
                  icon: busy
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.play_circle_outline),
                  label: Text(S.shiftStart),
                ),
                const SizedBox(height: 8),
                Text(S.shiftLocationHint, style: theme.textTheme.bodySmall),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Timesheet extends StatelessWidget {
  const _Timesheet({required this.viewModel});

  final WorkTimeViewModel viewModel;

  void _open(BuildContext context, WorkShift? shift) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) =>
              ShiftEditScreen(shift: shift, locations: viewModel.locationNames),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now().toUtc();
    final shifts = viewModel.shifts;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const EditDrafts(),
        Text(S.myTimesheet, style: theme.textTheme.titleLarge),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => _open(context, null),
            icon: const Icon(Icons.add),
            label: Text(S.addShift),
          ),
        ),
        Text(
          '${S.shiftMonthTotal}: ${formatDuration(viewModel.monthTotal(now))}',
          style: theme.textTheme.labelLarge,
        ),
        const SizedBox(height: 8),
        if (shifts.isEmpty) EmptyListMessage(S.shiftsEmpty),
        for (final shift in shifts)
          Card(
            child: ListTile(
              // Свою завершену зміну можна виправити, доки не минув строк.
              onTap: shift.isOpen || shift.pending
                  ? null
                  : () => _open(context, shift),
              title: Text(
                '${formatDateTime(shift.startedAt).split(' ').first} · '
                '${viewModel.locationName(shift.locationId)}',
              ),
              subtitle: Text(
                [
                  '${_time(shift.startedAt)} – '
                      '${shift.endedAt == null ? S.shiftOpen : _time(shift.endedAt!)}',
                  if (shift.breaks.isNotEmpty)
                    S.shiftBreaks(shift.breaks.length),
                  if (shift.pending) S.shiftPending,
                  if (shift.needsReview) S.shiftForgotten,
                  if (shift.manual) S.markManual,
                  if (shift.edited) S.markEdited,
                ].join(' · '),
              ),
              trailing: Text(
                formatDuration(
                  shift.workedMinutes != null
                      ? Duration(minutes: shift.workedMinutes!)
                      : shift.worked(now),
                ),
                style: theme.textTheme.titleSmall,
              ),
            ),
          ),
      ],
    );
  }
}
