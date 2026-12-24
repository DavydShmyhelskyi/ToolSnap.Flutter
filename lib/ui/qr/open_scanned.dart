import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/strings.dart';
import '../../data/models/detection_models.dart';
import '../../data/models/work_models.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/detection_draft_store.dart';
import '../../data/repositories/subscription_repository.dart';
import '../../data/services/device_services.dart';
import '../../data/sync/sync_service.dart';
import '../../routing/routes.dart';
import '../../utils/tool_qr.dart';
import '../where/where_view_model.dart';

/// Чи ввімкнула компанія QR: без нього кнопок сканування немає.
bool qrEnabled(BuildContext context) =>
    context.watch<SubscriptionRepository>().modules.contains(Modules.toolQr);

/// Сканує наліпку й відкриває те, що з цим інструментом можна зробити: вільний — узяти,
/// свій — повернути, решту — картку з тим, у кого він. Інструмент шукаємо в копії на
/// телефоні, тож ні мережа, ні розпізнавання не потрібні. Поки людина наводить камеру,
/// копію оновлюємо: інструмент міг щойно взяти хтось інший.
Future<void> scanTool(BuildContext context) async {
  final fresh = context.read<SyncService>().sync();
  final raw = await context.read<PhotoPickerService>().scanQr(context);
  if (raw == null || !context.mounted) return;
  // Слабкий зв'язок не затримує: через три секунди беремо те, що є.
  await fresh.timeout(const Duration(seconds: 3), onTimeout: () => false);
  if (!context.mounted) return;

  final places = WhereViewModel(store: context.read(), catalog: context.read());
  await places.load();
  final id = parseToolQr(raw);
  final place = id == null ? null : places.byId(id);
  places.dispose();
  if (!context.mounted) return;

  if (place == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(id == null ? S.qrForeign : S.whereUnknown)),
    );
    return;
  }
  switch (nextStep(context, place)) {
    case final mode?:
      startWithTool(context, place, mode, viaQr: true);
    case null:
      context.push(Routes.toolPlaceOf(place.tool.id));
  }
}

/// Що працівник може зробити з цим інструментом просто зараз; `null` — нічого.
CaptureMode? nextStep(BuildContext context, ToolPlace place) {
  final me = context.read<AuthRepository>().user?.id;
  if (place.state == ToolPlaceState.held && place.holderId == me) {
    return CaptureMode.return_;
  }
  return place.state == ToolPlaceState.free &&
          context.read<SubscriptionRepository>().canCreate
      ? CaptureMode.take
      : null;
}

/// Відкриває зйомку, де інструмент уже відомий: лишається фото й підтвердження.
/// [viaQr] — з наліпки, а не з картки інструмента.
void startWithTool(
  BuildContext context,
  ToolPlace place,
  CaptureMode mode, {
  bool viaQr = false,
}) {
  context.read<DetectionDraftStore>().saveScanned(mode, (
    toolId: place.tool.id,
    // Номер — з нового рядка: інакше «S/N» розривалося б посередині.
    title:
        '${[place.title, if (place.subtitle.isNotEmpty) place.subtitle].join(' · ')}\n${S.serial(place.tool.serialNumber)}',
    viaQr: viaQr,
  ));
  context.push(mode == CaptureMode.take ? Routes.take : Routes.returnTool);
}
