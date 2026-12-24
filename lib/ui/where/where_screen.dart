import 'dart:typed_data';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/strings.dart';
import '../../data/models/detection_models.dart';
import '../../data/repositories/tool_repository.dart';
import '../../routing/routes.dart';
import '../../utils/json.dart';
import '../core/app_drawer.dart';
import '../core/notification_bell.dart';
import '../core/reload_on_sync.dart';
import '../core/sync_banner.dart';
import '../core/widgets.dart';
import '../qr/open_scanned.dart';
import '../tools/tool_details_screen.dart';
import 'where_view_model.dart';

/// Пошук інструмента компанії: хто тримає, на якому об'єкті й коли звільниться.
class WhereScreen extends StatefulWidget {
  const WhereScreen({super.key});

  @override
  State<WhereScreen> createState() => _WhereScreenState();
}

class _WhereScreenState extends State<WhereScreen> {
  late final WhereViewModel _viewModel = WhereViewModel(
    store: context.read(),
    catalog: context.read(),
  )..load();

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: ScreenTitle(S.whereTitle),
      actions: [
        if (qrEnabled(context))
          IconButton(
            tooltip: S.qrScan,
            onPressed: () => scanTool(context),
            icon: const Icon(Icons.qr_code_scanner),
          ),
        const NotificationBell(),
      ],
    ),
    drawer: const AppDrawer(),
    bottomNavigationBar: const SafeArea(child: SyncBanner()),
    body: ReloadOnSync(
      onChanged: _viewModel.load,
      child: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          final items = _viewModel.items;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: TextField(
                  onChanged: _viewModel.search,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    label: FieldLabel(S.whereSearch),
                    prefixIcon: const Icon(Icons.search),
                  ),
                ),
              ),
              Expanded(
                child: AsyncBody(
                  loading: _viewModel.loading,
                  error: _viewModel.error,
                  onRefresh: _viewModel.load,
                  child: items.isEmpty
                      ? ListView(
                          padding: const EdgeInsets.all(16),
                          children: [
                            EmptyListMessage(
                              S.whereNothing,
                              icon: Icons.search_off,
                            ),
                          ],
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          itemCount: items.length,
                          itemBuilder: (context, i) => _PlaceCard(
                            key: ValueKey(items[i].tool.id),
                            place: items[i],
                          ),
                        ),
                ),
              ),
            ],
          );
        },
      ),
    ),
  );
}

class _PlaceCard extends StatelessWidget {
  const _PlaceCard({super.key, required this.place});

  final ToolPlace place;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(Routes.toolPlaceOf(place.tool.id)),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ToolPhoto(toolId: place.tool.id),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(place.title, style: theme.textTheme.titleMedium),
                    Text(
                      [
                        if (place.subtitle.isNotEmpty) place.subtitle,
                        S.serial(place.tool.serialNumber),
                      ].join(' · '),
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    PlaceStateLine(place: place),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Стан одним поглядом: піктограма, хто й де, коли звільниться.
class PlaceStateLine extends StatelessWidget {
  const PlaceStateLine({super.key, required this.place});

  final ToolPlace place;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final (icon, text) = switch (place.state) {
      ToolPlaceState.free => (
        Icons.check_circle_outline,
        place.location == null ? S.whereFree : S.whereFreeAt(place.location!),
      ),
      ToolPlaceState.held => (
        Icons.person_outline,
        [place.holder, place.location].nonNulls.join(' · '),
      ),
      ToolPlaceState.rented => (
        Icons.handshake_outlined,
        // Кому здано, знає лише адміністрація.
        switch (place.holder) {
          null => S.whereRentedOut,
          final renter => S.whereRented(renter),
        },
      ),
      ToolPlaceState.service => (Icons.build_outlined, S.whereService),
      ToolPlaceState.lost => (Icons.help_outline, S.whereLost),
      ToolPlaceState.writtenOff => (Icons.block, S.whereWrittenOff),
    };
    final free = place.state == ToolPlaceState.free;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 20,
          color: free ? colors.primary : colors.onSurfaceVariant,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                text,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (place.busy)
                Text(
                  switch (place.freeAt) {
                    null => S.whereNoTerm,
                    final at when place.overdue => S.whereLate(
                      formatDateTime(at),
                    ),
                    final at => S.whereFreeOn(formatDateTime(at)),
                  },
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: place.overdue ? colors.error : null,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Мініатюра з бази телефона; вантажиться, коли рядок з'явився на екрані.
class ToolPhoto extends StatefulWidget {
  const ToolPhoto({super.key, required this.toolId, this.size = 56});

  final String toolId;
  final double size;

  @override
  State<ToolPhoto> createState() => _ToolPhotoState();
}

class _ToolPhotoState extends State<ToolPhoto> {
  late final Future<Uint8List?> _photo = context
      .read<ToolRepository>()
      .frontPhoto(widget.toolId);

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _photo,
    builder: (context, snapshot) =>
        ToolThumbnail(photo: snapshot.data, size: widget.size),
  );
}

/// Картка будь-якого інструмента компанії: стан, дані й останні, хто тримав.
class ToolPlaceScreen extends StatefulWidget {
  const ToolPlaceScreen({super.key, required this.toolId});

  final String toolId;

  @override
  State<ToolPlaceScreen> createState() => _ToolPlaceScreenState();
}

class _ToolPlaceScreenState extends State<ToolPlaceScreen> {
  late final WhereViewModel _viewModel = WhereViewModel(
    store: context.read(),
    catalog: context.read(),
  )..load();

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: ScreenTitle(S.toolDetails)),
    body: ReloadOnSync(
      onChanged: _viewModel.load,
      child: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) => AsyncBody(
          loading: _viewModel.loading,
          error: _viewModel.error,
          onRefresh: _viewModel.load,
          child: _body(context, _viewModel.byId(widget.toolId)),
        ),
      ),
    ),
  );

  Widget _body(BuildContext context, ToolPlace? place) {
    if (place == null) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [EmptyListMessage(S.whereUnknown, icon: Icons.search_off)],
      );
    }
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 16),
      children: [
        Center(child: ToolPhoto(toolId: place.tool.id, size: 200)),
        const SizedBox(height: 16),
        ListTile(
          title: Text(place.title, style: theme.textTheme.headlineSmall),
          subtitle: place.subtitle.isEmpty ? null : Text(place.subtitle),
        ),
        Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: PlaceStateLine(place: place),
          ),
        ),
        ListTile(
          title: Text(S.serialNumber),
          trailing: Text(
            place.tool.serialNumber ?? '—',
            style: theme.textTheme.bodyLarge,
          ),
        ),
        LastHolders(toolId: place.tool.id),
        if (nextStep(context, place) case final mode?)
          Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton(
              onPressed: () => startWithTool(context, place, mode),
              child: Text(mode == CaptureMode.take ? S.takeTool : S.returnTool),
            ),
          ),
      ],
    );
  }
}
