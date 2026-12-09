import '../local/local_database.dart';
import '../models/detection_models.dart';
import '../sync/overlay.dart';
import '../sync/pending_action.dart';
import '../sync/sections.dart';

/// Демо-пісочниця повністю на телефоні: набір даних і «сервер», що виконує дії
/// локально. Нічого не йде в мережу й не змішується зі справжніми даними.
abstract final class DemoData {
  static const toolDrill = 'demo-tool-drill';
  static const toolScrewdriver = 'demo-tool-screwdriver';
  static const toolGrinder = 'demo-tool-grinder';
  static const toolSaw = 'demo-tool-saw';
  static const toolSpareDrill = 'demo-tool-drill-2';
  static const toolColleague = 'demo-tool-colleague';
  static const locationMain = 'demo-loc-main';
  static const locationSite = 'demo-loc-site';
  static const colleague = 'demo-user-ivan';
  static const colleagueSecond = 'demo-user-maria';

  static const _now = '2026-01-01T09:00:00Z';

  /// Розпізнавання «готовими прикладами»: Gemini не викликається.
  static List<Detection> detections(CaptureMode mode) => switch (mode) {
    CaptureMode.take => const [
      Detection(
        toolType: 'шліфмашина',
        brand: 'dewalt',
        model: 'dwe4157',
        confidence: 0.94,
        redFlagged: false,
      ),
    ],
    CaptureMode.return_ => const [
      Detection(
        toolType: 'перфоратор',
        brand: 'bosch',
        model: 'gbh 180',
        confidence: 0.92,
        redFlagged: false,
      ),
    ],
  };

  /// Наповнює порожню базу прикладами для користувача [me].
  static void seed(
    LocalDatabase db, {
    required String me,
    required String name,
  }) {
    final due = DateTime.now().toUtc().add(const Duration(days: 1));
    void put(String section, List<Record> records) {
      for (final record in records) {
        db.putRecord(section, record);
      }
    }

    Record tool(
      String id,
      String type,
      String model,
      String serial,
      num price, {
      String? holder,
      String? location,
    }) => {
      'id': id,
      'toolTypeId': type,
      'brandId': model.split('-').first,
      'modelId': model,
      'serialNumber': serial,
      'toolStatusId': 'demo-status',
      'price': price,
      'createdAt': _now,
      'holderId': holder,
      'locationId': holder == null ? (location ?? locationMain) : null,
    };

    put(Sections.toolTypes, [
      {'id': 'type-drill', 'title': 'перфоратор'},
      {'id': 'type-screwdriver', 'title': 'шуруповерт'},
      {'id': 'type-grinder', 'title': 'шліфмашина'},
      {'id': 'type-saw', 'title': 'пила'},
    ]);
    put(Sections.brands, [
      {'id': 'bosch', 'title': 'bosch'},
      {'id': 'makita', 'title': 'makita'},
      {'id': 'dewalt', 'title': 'dewalt'},
    ]);
    put(Sections.models, [
      _model('bosch-gbh', 'bosch gbh 180', 'bosch', 'type-drill'),
      _model('makita-ddf', 'makita ddf482', 'makita', 'type-screwdriver'),
      _model('dewalt-dwe', 'dewalt dwe4157', 'dewalt', 'type-grinder'),
      _model('bosch-gks', 'bosch gks 190', 'bosch', 'type-saw'),
    ]);
    put(Sections.locations, [
      _location(locationMain, 'Головний склад (демо)', 50.4501, 30.5234),
      _location(locationSite, 'Об\'єкт «Демо»', 50.4530, 30.5270),
    ]);
    put(Sections.users, [
      {'id': me, 'fullName': name, 'isActive': true},
      {'id': colleague, 'fullName': 'Іван Петренко', 'isActive': true},
      {'id': colleagueSecond, 'fullName': 'Марія Коваль', 'isActive': true},
    ]);
    put(Sections.tools, [
      tool(toolDrill, 'type-drill', 'bosch-gbh', 'DEMO-0001', 7400, holder: me),
      tool(
        toolScrewdriver,
        'type-screwdriver',
        'makita-ddf',
        'DEMO-0002',
        4300,
        holder: me,
      ),
      tool(toolGrinder, 'type-grinder', 'dewalt-dwe', 'DEMO-0003', 3200),
      tool(toolSaw, 'type-saw', 'bosch-gks', 'DEMO-0004', 5600),
      tool(toolSpareDrill, 'type-drill', 'bosch-gbh', 'DEMO-0005', 7400),
      tool(
        toolColleague,
        'type-saw',
        'bosch-gks',
        'DEMO-0006',
        5600,
        holder: colleague,
      ),
    ]);
    put(Sections.assignments, [
      {
        'id': 'demo-as-1',
        'toolId': toolDrill,
        'userId': me,
        'takenAt': _now,
        'returnedAt': null,
        'dueAt': due.toIso8601String(),
        'isOverdue': false,
      },
      {
        'id': 'demo-as-2',
        'toolId': toolScrewdriver,
        'userId': me,
        'takenAt': _now,
        'returnedAt': null,
        'dueAt': null,
        'isOverdue': false,
      },
    ]);
    // Вхідна передача: Іван пропонує пилку.
    put(Sections.transfers, [
      {
        'id': 'demo-transfer-in',
        'toolId': toolColleague,
        'toolAssignmentId': 'demo-as-3',
        'fromUserId': colleague,
        'toUserId': me,
        'status': 'Pending',
        'initiatedAt': _now,
        'respondedAt': null,
      },
    ]);
    put(Sections.liabilities, [
      {
        'id': 'demo-liability',
        'toolId': toolGrinder,
        'status': 'Damaged',
        'isDebt': true,
        'priceAtAssignment': 3200,
        'compensationAmount': 640,
        'note': 'Демо: приклад боргу за пошкодження',
        'damageNote': 'Тріснув кожух',
        'createdAt': _now,
        'claim': null,
      },
    ]);
    put(Sections.vehicleBrands, [
      {'id': 'vb-man', 'title': 'man'},
    ]);
    put(Sections.vehicleCategories, [
      {'id': 'vc-truck', 'title': 'самоскид', 'usageUnit': 'Kilometers'},
    ]);
    put(Sections.vehicleModels, [
      {
        'id': 'vm-tgs',
        'title': 'man tgs',
        'vehicleBrandId': 'vb-man',
        'vehicleCategoryId': 'vc-truck',
        'isGeneric': false,
      },
    ]);
    put(Sections.vehicles, [
      {
        'id': 'demo-veh-1',
        'vehicleModelId': 'vm-tgs',
        'plateNumber': 'AA0001DM',
        'vin': 'DEMOVIN0001',
        'yearMade': 2021,
        'price': 2500000,
        'holderId': me,
        'photoId': null,
      },
      {
        'id': 'demo-veh-2',
        'vehicleModelId': 'vm-tgs',
        'plateNumber': 'KA0002DM',
        'vin': 'DEMOVIN0002',
        'yearMade': 2020,
        'price': 2400000,
        'holderId': null,
        'photoId': null,
      },
    ]);
    put(Sections.vehicleAssignments, [
      {
        'id': 'demo-va-1',
        'vehicleId': 'demo-veh-1',
        'userId': me,
        'takenAt': _now,
        'returnedAt': null,
        'dueAt': null,
        'isOverdue': false,
      },
    ]);
    put(Sections.fuelLogs, [
      {
        'id': 'demo-fuel-1',
        'vehicleId': 'demo-veh-1',
        'userId': me,
        'fuelKind': 'Diesel',
        'liters': 60,
        'amount': 3300,
        'usageAtEvent': 120500,
        'status': 'Approved',
        'note': null,
        'fueledAt': _now,
      },
    ]);
    db.setMeta('cursor', 'demo');
    db.setMeta('user', me);
  }

  static Record _model(String id, String title, String brand, String type) => {
    'id': id,
    'title': title,
    'brandId': brand,
    'toolTypeId': type,
    'isGeneric': false,
  };

  static Record _location(String id, String name, double lat, double lon) => {
    'id': id,
    'name': name,
    'locationTypeId': 'demo-lt',
    'address': null,
    'latitude': lat,
    'longitude': lon,
    'isActive': true,
    'createdAt': _now,
  };

  /// Виконує чергу дій над демо-даними — так, як це зробив би сервер.
  /// Повертає причини відмов за номерами дій.
  static Map<String, String> run(
    LocalDatabase db,
    List<PendingAction> actions,
  ) {
    final failures = <String, String>{};
    for (final action in actions.where((a) => !a.failed)) {
      final error = _apply(db, action);
      if (error != null) failures[action.id] = error;
      db.removeAction(action.id);
    }
    return failures;
  }

  static String? _apply(LocalDatabase db, PendingAction action) {
    final data = action.data;
    final me = action.userId;
    final at = action.occurredAt.toUtc().toIso8601String();

    Record? find(String section, Object? id) {
      for (final r in db.records(section)) {
        if (r['id'] == id) return r;
      }
      return null;
    }

    void update(String section, Object? id, Record values) {
      final record = find(section, id);
      if (record != null) db.putRecord(section, {...record, ...values});
    }

    Record? active(String section, String key, Object? id) {
      for (final r in db.records(section)) {
        if (r[key] == id && r['returnedAt'] == null) return r;
      }
      return null;
    }

    switch (action.type) {
      case ActionType.toolTake:
        final tool = find(Sections.tools, data['toolId']);
        if (tool == null) return 'Інструмент не знайдено.';
        if (tool['holderId'] != null) return 'Інструмент уже взято.';
        update(Sections.tools, tool['id'], {
          'holderId': me,
          'locationId': null,
        });
        db.putRecord(Sections.assignments, {
          'id': action.id,
          'toolId': tool['id'],
          'userId': me,
          'takenAt': at,
          'returnedAt': null,
          'dueAt': data['dueAt'],
          'isOverdue': false,
        });
      case ActionType.toolReturn:
        final assignment = active(
          Sections.assignments,
          'toolId',
          data['toolId'],
        );
        if (assignment == null) return 'Інструмент уже не числиться за вами.';
        db.putRecord(Sections.assignments, {
          ...assignment,
          'returnedAt': at,
          'isDamaged': data['damaged'] ?? false,
          'damageNote': data['damageNote'],
        });
        update(Sections.tools, data['toolId'], {
          'holderId': null,
          'locationId': data['locationId'],
        });
      case ActionType.toolTransfer:
        db.putRecord(Sections.transfers, {
          'id': action.id,
          'toolId': data['toolId'],
          'toolAssignmentId': action.id,
          'fromUserId': me,
          'toUserId': data['toUserId'],
          'status': 'Pending',
          'initiatedAt': at,
          'respondedAt': null,
        });
      case ActionType.transferAccept:
        final transfer = find(Sections.transfers, data['transferId']);
        if (transfer == null) return 'Передачу не знайдено.';
        update(Sections.transfers, transfer['id'], {
          'status': 'Accepted',
          'respondedAt': at,
        });
        update(Sections.tools, transfer['toolId'], {'holderId': me});
        db.putRecord(Sections.assignments, {
          'id': action.id,
          'toolId': transfer['toolId'],
          'userId': me,
          'takenAt': at,
          'returnedAt': null,
          'dueAt': null,
          'isOverdue': false,
        });
      case ActionType.transferReject || ActionType.transferCancel:
        update(Sections.transfers, data['transferId'] ?? action.dependsOn, {
          'status': action.type == ActionType.transferReject
              ? 'Rejected'
              : 'Cancelled',
          'respondedAt': at,
        });
      case ActionType.vehicleTake:
        if (find(Sections.vehicles, data['vehicleId'])?['holderId'] != null) {
          return 'Техніку вже взято.';
        }
        update(Sections.vehicles, data['vehicleId'], {'holderId': me});
        db.putRecord(Sections.vehicleAssignments, {
          'id': action.id,
          'vehicleId': data['vehicleId'],
          'userId': me,
          'takenAt': at,
          'returnedAt': null,
          'dueAt': data['dueAt'],
          'isOverdue': false,
        });
      case ActionType.vehicleReturn:
        final assignment = active(
          Sections.vehicleAssignments,
          'vehicleId',
          data['vehicleId'],
        );
        if (assignment == null) return 'Техніка вже не числиться за вами.';
        db.putRecord(Sections.vehicleAssignments, {
          ...assignment,
          'returnedAt': at,
        });
        update(Sections.vehicles, data['vehicleId'], {'holderId': null});
      case ActionType.vehicleTransfer:
        db.putRecord(Sections.vehicleTransfers, {
          'id': action.id,
          'vehicleId': data['vehicleId'],
          'fromUserId': me,
          'toUserId': data['toUserId'],
          'status': 'Pending',
          'initiatedAt': at,
          'respondedAt': null,
        });
      case ActionType.vehicleTransferAccept ||
          ActionType.vehicleTransferReject ||
          ActionType.vehicleTransferCancel:
        final status = switch (action.type) {
          ActionType.vehicleTransferAccept => 'Accepted',
          ActionType.vehicleTransferReject => 'Rejected',
          _ => 'Cancelled',
        };
        update(
          Sections.vehicleTransfers,
          data['transferId'] ?? action.dependsOn,
          {'status': status, 'respondedAt': at},
        );
      case ActionType.fuelAdd:
        db.putRecord(Sections.fuelLogs, {
          'id': action.id,
          'vehicleId': data['vehicleId'],
          'userId': me,
          'fuelKind': data['fuelKind'],
          'liters': data['liters'],
          'amount': data['amount'],
          'usageAtEvent': data['usage'],
          'status': 'Pending',
          'note': data['note'],
          'fueledAt': at,
        });
      case ActionType.liabilityClaim:
        update(Sections.liabilities, data['liabilityId'], {
          'claim': {
            'id': action.id,
            'status': 'Pending',
            'description': data['description'],
            'submittedAt': at,
            'resolutionNote': null,
            'fileName': data['fileName'],
          },
        });
    }
    return null;
  }
}
