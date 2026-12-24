import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../data/repositories/auth_repository.dart';
import '../data/repositories/detection_draft_store.dart';
import '../data/repositories/form_draft_store.dart';
import '../data/models/detection_models.dart';
import '../ui/auth/login_screen.dart';
import '../ui/auth/register_screen.dart';
import '../ui/auth/temporary_password_screen.dart';
import '../ui/capture/capture_screen.dart';
import '../ui/core/home_back_scope.dart';
import '../ui/confirm/confirm_screen.dart';
import '../ui/confirm/detection_resume_screen.dart';
import '../ui/history/history_screen.dart';
import '../ui/home/home_screen.dart';
import '../ui/liability/liability_screen.dart';
import '../ui/lock/lock_screen.dart';
import '../ui/lock/pin_setup_screen.dart';
import '../ui/map/map_screen.dart';
import '../ui/notifications/notifications_screen.dart';
import '../ui/profile/profile_screen.dart';
import '../ui/damage/report_screen.dart';
import '../ui/queue/queue_screen.dart';
import '../ui/admin_login/admin_login_screen.dart';
import '../ui/app_icon/app_icon_screen.dart';
import '../ui/showcase/showcase_screen.dart';
import '../ui/subscription/subscription_screen.dart';
import '../ui/tour/tour_screen.dart';
import '../ui/tools/my_tools_screen.dart';
import '../ui/tools/my_tools_view_model.dart';
import '../ui/tools/tool_details_screen.dart';
import '../ui/transfers/transfer_create_screen.dart';
import '../ui/transfers/transfers_screen.dart';
import '../ui/vehicles/fuel_log_screen.dart';
import '../ui/vehicles/vehicle_search_screen.dart';
import '../ui/vehicles/vehicles_screen.dart';
import '../ui/vehicles/vehicles_view_model.dart';
import '../ui/photo_checks/photo_checks_screen.dart';
import '../ui/rentals/rentals_screen.dart';
import '../ui/where/where_screen.dart';
import '../ui/work_reports/work_reports_screen.dart';
import '../ui/work_time/work_time_screen.dart';
import 'routes.dart';

/// Маршрути застосунку. Перенаправлення залежить від стану сесії:
/// без входу доступний лише екран логіну, із закритою сесією — екран PIN.
GoRouter createRouter(
  AuthRepository auth,
  DetectionDraftStore drafts,
  FormDraftStore forms,
) {
  late final GoRouter router;
  return router = GoRouter(
    initialLocation: Routes.home,
    refreshListenable: auth.routeChanges,
    redirect: (context, state) {
      final location = state.matchedLocation;
      // Без сесії доступний лише вхід, із закритою сесією — лише екран PIN.
      switch (auth.status) {
        case AuthStatus.signedOut:
          return location == Routes.login || location == Routes.register
              ? null
              : Routes.login;
        case AuthStatus.locked:
          if (location == Routes.lock) return null;
          // Після PIN повертаємо на той самий екран зйомки чи підтвердження: їхній стан
          // збережено в чернетці (docs/ui-ux.md, К1).
          // Екрани зйомки й підтвердження відкриваються через push(), а redirect бачить
          // лише базовий маршрут, тож верхній екран беремо з поточного стеку.
          var top = _topLocation(router);
          if (top == Routes.damageReport) {
            // Репорт поверх зйомки чи підтвердження: повертаємось туди, а той екран
            // сам відкриє репорт із чернетки. Інакше — одразу на репорт.
            final below = _below(router);
            if (_resumable(below)) top = below;
          }
          if (_resumable(top) || top == Routes.damageReport) {
            auth.resumeLocation = top;
          }
          return Routes.lock;
        case AuthStatus.signedIn:
          // Спершу тимчасовий пароль: доки він є, сервер нічого іншого не дає.
          if (auth.mustChangePassword) {
            return location == Routes.temporaryPassword
                ? null
                : Routes.temporaryPassword;
          }
          // PIN обов'язковий: без нього доступне лише його створення.
          if (!auth.hasPin) {
            return location == Routes.pinSetup ? null : Routes.pinSetup;
          }
          if (location == Routes.lock) {
            // Натиснуте сповіщення важливіше за екран, на якому застосунок закрився.
            // Незавершену зйомку чи форму знаходимо й після закриття застосунку.
            final target =
                auth.notificationTarget ??
                auth.resumeLocation ??
                forms.activeRoute ??
                drafts.unfinishedRoute;
            auth.notificationTarget = null;
            auth.resumeLocation = null;
            return target ?? Routes.home;
          }
          if (location == Routes.login ||
              location == Routes.register ||
              location == Routes.temporaryPassword) {
            return Routes.home;
          }
      }
      // Режим презентації — лише для розробника застосунку, зокрема й за прямим маршрутом.
      if (location == Routes.showcase &&
          !(auth.account?.isDeveloper ?? false)) {
        return Routes.home;
      }
      // Оренда й перевірки фото — лише для власника компанії й адміністратора. Сюди міг би привести й не меню, а
      // незавершена форма, збережена до зміни ролі чи оновлення застосунку.
      if ((location == Routes.rentals || location == Routes.photoChecks) &&
          !(auth.user?.isManager ?? false)) {
        return Routes.home;
      }
      // Екрани деталей і передачі отримують інструмент через extra;
      // без нього (наприклад, після відновлення стану) повертаємо до списку.
      final needsTool =
          location == Routes.toolDetails || location == Routes.transferCreate;
      if (needsTool && state.extra is! MyToolItem) return Routes.myTools;
      // Заправка стосується конкретного транспорту з «Мого транспорту».
      if (location == Routes.fuelLog && state.extra is! MyVehicleItem) {
        return Routes.vehicles;
      }
      // Підтвердження неможливе без результату розпізнавання.
      final needsResult = location == Routes.confirm;
      // Після PIN результат береться зі сховища: extra маршрут не переживає.
      return needsResult &&
              state.extra is! DetectionResult &&
              !drafts.hasPendingConfirm
          ? Routes.home
          : null;
    },
    routes: [
      GoRoute(
        path: Routes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: Routes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: Routes.temporaryPassword,
        builder: (context, state) => const TemporaryPasswordScreen(),
      ),
      GoRoute(
        path: Routes.lock,
        builder: (context, state) => const LockScreen(),
      ),
      GoRoute(
        path: Routes.pinSetup,
        builder: (context, state) => const PinSetupScreen(),
      ),
      GoRoute(
        path: Routes.home,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: Routes.profile,
        builder: (context, state) => _backHome(const ProfileScreen()),
      ),
      GoRoute(
        path: Routes.myTools,
        builder: (context, state) => _backHome(const MyToolsScreen()),
      ),
      GoRoute(
        path: Routes.showcase,
        builder: (context, state) => _backHome(const ShowcaseScreen()),
      ),
      GoRoute(
        path: Routes.where,
        builder: (context, state) => _backHome(const WhereScreen()),
      ),
      GoRoute(
        path: Routes.toolPlace,
        builder: (context, state) =>
            ToolPlaceScreen(toolId: state.pathParameters['toolId']!),
      ),
      GoRoute(
        path: Routes.toolDetails,
        builder: (context, state) =>
            ToolDetailsScreen(item: state.extra! as MyToolItem),
      ),
      GoRoute(
        path: Routes.damageReport,
        redirect: (context, state) =>
            state.extra is DamageTarget || drafts.savedReport != null
            ? null
            : Routes.home,
        builder: (context, state) => _backHome(
          DamageReportScreen(
            target:
                state.extra as DamageTarget? ??
                DamageTarget.fromJson(drafts.savedReport!),
          ),
        ),
      ),
      GoRoute(
        path: Routes.transferCreate,
        builder: (context, state) =>
            TransferCreateScreen(item: state.extra! as MyToolItem),
      ),
      GoRoute(
        path: Routes.transfers,
        builder: (context, state) => _backHome(const TransfersScreen()),
      ),
      GoRoute(
        path: Routes.take,
        builder: (context, state) =>
            const CaptureScreen(mode: CaptureMode.take),
      ),
      GoRoute(
        path: Routes.returnTool,
        builder: (context, state) =>
            const CaptureScreen(mode: CaptureMode.return_),
      ),
      GoRoute(
        path: Routes.confirm,
        builder: (context, state) => ConfirmScreen(
          result: state.extra as DetectionResult? ?? drafts.savedConfirm!,
        ),
      ),
      GoRoute(
        path: Routes.detection,
        builder: (context, state) =>
            DetectionResumeScreen(jobId: state.pathParameters['jobId']!),
      ),
      GoRoute(
        path: Routes.vehicles,
        builder: (context, state) => _backHome(const VehiclesScreen()),
      ),
      GoRoute(
        path: Routes.vehicleSearch,
        builder: (context, state) => _backHome(const VehicleSearchScreen()),
      ),
      GoRoute(
        path: Routes.fuelLog,
        builder: (context, state) =>
            FuelLogScreen(item: state.extra! as MyVehicleItem),
      ),
      GoRoute(
        path: Routes.subscription,
        builder: (context, state) => _backHome(const SubscriptionScreen()),
      ),
      GoRoute(
        path: Routes.appIcon,
        builder: (context, state) => const AppIconScreen(),
      ),
      GoRoute(
        path: Routes.adminLogin,
        builder: (context, state) => const AdminLoginScreen(),
      ),
      GoRoute(
        path: Routes.tour,
        builder: (context, state) => const TourScreen(),
      ),
      GoRoute(
        path: Routes.queue,
        builder: (context, state) => const QueueScreen(),
      ),
      GoRoute(
        path: Routes.map,
        builder: (context, state) => _backHome(const MapScreen()),
      ),
      GoRoute(
        path: Routes.liability,
        builder: (context, state) => _backHome(const LiabilityScreen()),
      ),
      GoRoute(
        path: Routes.workTime,
        builder: (context, state) => _backHome(const WorkTimeScreen()),
      ),
      GoRoute(
        path: Routes.workReports,
        builder: (context, state) => _backHome(const WorkReportsScreen()),
      ),
      GoRoute(
        path: Routes.workReportNew,
        builder: (context, state) => _backHome(const WorkReportCreateScreen()),
      ),
      GoRoute(
        path: Routes.rentals,
        builder: (context, state) => _backHome(const RentalsScreen()),
      ),
      GoRoute(
        path: Routes.photoChecks,
        builder: (context, state) => _backHome(const PhotoChecksScreen()),
      ),
      GoRoute(
        path: Routes.notifications,
        builder: (context, state) => _backHome(const NotificationsScreen()),
      ),
      GoRoute(
        path: Routes.history,
        builder: (context, state) => _backHome(const HistoryScreen()),
      ),
    ],
  );
}

/// Екран зі сповіщення стоїть у стеку сам: системна «Назад» веде з нього на головну,
/// а не закриває застосунок.
Widget _backHome(Widget screen) => HomeBackScope(builder: (_, _) => screen);

/// Екрани, до яких повертаємось після PIN: їхній стан переживає блокування.
bool _resumable(String location) =>
    location == Routes.take ||
    location == Routes.returnTool ||
    location == Routes.confirm ||
    location.startsWith('/detection/');

/// Адреса екрана під верхнім.
String _below(GoRouter router) {
  final matches = router.routerDelegate.currentConfiguration.matches;
  return matches.length < 2 ? '' : matches[matches.length - 2].matchedLocation;
}

/// Адреса верхнього екрана стеку (з урахуванням відкритих через push()).
String _topLocation(GoRouter router) {
  final matches = router.routerDelegate.currentConfiguration.matches;
  return matches.isEmpty ? '' : matches.last.matchedLocation;
}
