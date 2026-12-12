/// Розділи локальної бази — назви з відповіді `POST sync`.
abstract final class Sections {
  static const toolTypes = 'toolTypes';
  static const brands = 'brands';
  static const models = 'models';
  static const vehicleBrands = 'vehicleBrands';
  static const vehicleCategories = 'vehicleCategories';
  static const vehicleModels = 'vehicleModels';
  static const locations = 'locations';
  static const users = 'users';
  static const tools = 'tools';
  static const assignments = 'assignments';
  static const transfers = 'transfers';
  static const liabilities = 'liabilities';
  static const vehicles = 'vehicles';
  static const vehicleAssignments = 'vehicleAssignments';
  static const vehicleTransfers = 'vehicleTransfers';
  static const fuelLogs = 'fuelLogs';
  static const workShifts = 'workShifts';
  static const workReports = 'workReports';
  static const rentals = 'rentals';
  static const damageReports = 'damageReports';

  /// Розділи, що щоразу приходять повністю.
  static const replaced = [damageReports];

  static const all = [
    toolTypes,
    brands,
    models,
    vehicleBrands,
    vehicleCategories,
    vehicleModels,
    locations,
    users,
    tools,
    assignments,
    transfers,
    liabilities,
    vehicles,
    vehicleAssignments,
    vehicleTransfers,
    fuelLogs,
    workShifts,
    workReports,
    rentals,
    damageReports,
  ];
}
