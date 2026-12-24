/// Шляхи екранів.
abstract final class Routes {
  static const login = '/login';
  static const register = '/register';
  static const temporaryPassword = '/temporary-password';
  static const lock = '/lock';
  static const pinSetup = '/pin-setup';
  static const home = '/';
  static const profile = '/profile';
  static const myTools = '/tools';
  static const toolDetails = '/tools/details';

  /// «Де інструмент»: пошук і картка будь-якого інструмента компанії.
  static const where = '/where';
  static const toolPlace = '/where/:toolId';
  static String toolPlaceOf(String toolId) => '/where/$toolId';
  static const transferCreate = '/tools/transfer';
  static const transfers = '/transfers';
  static const history = '/history';
  static const map = '/map';
  static const queue = '/queue';
  static const damageReport = '/damage-report';
  static const subscription = '/subscription';
  static const showcase = '/showcase';
  static const adminLogin = '/admin-login';
  static const appIcon = '/app-icon';
  static const tour = '/tour';
  static const liability = '/liability';
  static const workTime = '/work-time';
  static const workReports = '/work-reports';
  static const workReportNew = '/work-reports/new';
  static const rentals = '/rentals';

  /// Сюди веде push про фото з іншим інструментом чи новим пошкодженням.
  static const photoChecks = '/photo-checks';
  static const notifications = '/notifications';
  static const vehicles = '/vehicles';
  static const vehicleSearch = '/vehicles/search';
  static const fuelLog = '/vehicles/fuel';
  static const take = '/take';
  static const returnTool = '/return';
  static const confirm = '/confirm';

  /// Підтвердження результату розпізнавання з черги; `:jobId` — завдання на сервері.
  static const detection = '/detection/:jobId';
}
