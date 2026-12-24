// ignore_for_file: unnecessary_brace_in_string_interps, unnecessary_string_interpolations
import 'dart:convert';
import 'dart:ui' show Locale;

import '../l10n/gen/app_localizations.dart';
import '../l10n/server_errors.dart';
import '../data/models/vehicle_models.dart';
import '../utils/json.dart' show formatMoney, formatNumber;

/// Усі рядки інтерфейсу. Вбудовані переклади — у `lib/l10n/app_uk.arb` та `app_en.arb`;
/// переклад із бази сервера перекриває вбудований. Типова й запасна мова — українська.
abstract final class S {
  static AppLocalizations l = lookupAppLocalizations(const Locale('uk'));
  static Map<String, String> _overrides = const {};

  /// Вибрана мова інтерфейсу.
  static String get language => l.localeName;

  /// Перемикає мову; [overrides] — словник із сервера.
  static void use(String language, [Map<String, String> overrides = const {}]) {
    l = lookupAppLocalizations(Locale(language == 'en' ? 'en' : 'uk'));
    _overrides = overrides;
  }

  /// Системні записи довідників перекладаються за ідентифікатором.
  static String get languageTitle => _t('languageTitle', () => l.languageTitle);

  /// Відмова сервера за кодом; невідомий код — текст сервера.
  static String? serverError(
    String? code,
    String? fallback, [
    Map<String, Object?>? params,
  ]) =>
      serverErrorText(l, code, {
        for (final entry in (params ?? const {}).entries)
          entry.key: '${entry.value}',
      }, _t) ??
      fallback;

  static String _fieldRefusals(Object? fields) => [
    for (final item in fields is List ? fields : const [])
      if (item is Map)
        if (fieldText(l, item['field'] as String?) case final name?)
          fieldRuleText(
            l,
            name,
            item['rule'] as String?,
            (item['params'] as Map?)?.cast<String, Object?>() ?? const {},
          ),
  ].join('; ');

  /// Тіло відмови API (`{code, params, message}`) — текст мовою користувача.
  static String? serverErrorBody(String body) {
    try {
      final json = jsonDecode(body);
      if (json is String) return json;
      if (json is Map<String, Object?>) {
        if (json['code'] == 'validation_failed') {
          final reasons = _fieldRefusals(json['fields']);
          if (reasons.isNotEmpty) return reasons;
        }
        return serverError(
          json['code'] as String?,
          json['message'] as String?,
          json['params'] as Map<String, Object?>?,
        );
      }
    } on FormatException {
      if (body.isNotEmpty && body.length < 300) return body;
    }
    return null;
  }

  static String durationMinutesText(String minutes) => _t(
    'durationMinutes',
    () => l.durationMinutes(minutes),
    {'minutes': minutes},
  );

  static String durationHoursText(String hours) =>
      _t('durationHours', () => l.durationHours(hours), {'hours': hours});

  static String durationBothText(String hours, String minutes) => _t(
    'durationBoth',
    () => l.durationBoth(hours, minutes),
    {'hours': hours, 'minutes': minutes},
  );

  static String metersText(String value) =>
      _t('meters', () => l.meters(value), {'value': value});

  static String kilometersText(String value) =>
      _t('kilometers', () => l.kilometers(value), {'value': value});

  static String priceText(String value) =>
      _t('priceAmount', () => l.priceAmount(value), {'value': value});

  static String litresText(String value) =>
      _t('litres', () => l.litres(value), {'value': value});

  static String get deadlineChannel =>
      _t('deadlineChannel', () => l.deadlineChannel);

  static String get deadlineChannelHint =>
      _t('deadlineChannelHint', () => l.deadlineChannelHint);

  static String get menuWork => _t('menuWork', () => l.menuWork);

  static String get menuHistoryDebts =>
      _t('menuHistoryDebts', () => l.menuHistoryDebts);

  static String get tabTools => _t('tabTools', () => l.tabTools);

  static String get tabHistory => _t('tabHistory', () => l.tabHistory);

  static String get tabDebts => _t('tabDebts', () => l.tabDebts);

  static String get headerColor => _t('headerColor', () => l.headerColor);

  static String get headerColorDefault =>
      _t('headerColorDefault', () => l.headerColorDefault);

  static String get reportDamage => _t('reportDamage', () => l.reportDamage);

  static String get damagePhotoRequired =>
      _t('damagePhotoRequired', () => l.damagePhotoRequired);

  static String get damageSent => _t('damageSent', () => l.damageSent);

  static String get damageKnown => _t('damageKnown', () => l.damageKnown);

  static String get damagePhotoLabel =>
      _t('damagePhotoLabel', () => l.damagePhotoLabel);

  static String get damageType => _t('damageType', () => l.damageType);

  static String get damagePlace => _t('damagePlace', () => l.damagePlace);

  static String get severityTitle => _t('severityTitle', () => l.severityTitle);

  static String get damageSend => _t('damageSend', () => l.damageSend);

  static String get damagedWarningTitle =>
      _t('damagedWarningTitle', () => l.damagedWarningTitle);
  static String get conditionAdminsTold =>
      _t('conditionAdminsTold', () => l.conditionAdminsTold);
  static String get conditionNoReason =>
      _t('conditionNoReason', () => l.conditionNoReason);
  static String get vehicleWrittenOff =>
      _t('vehicleWrittenOff', () => l.vehicleWrittenOff);
  static String get vehicleInService =>
      _t('vehicleInService', () => l.vehicleInService);
  static String get vehicleInRepair =>
      _t('vehicleInRepair', () => l.vehicleInRepair);

  static String get continueTaking =>
      _t('continueTaking', () => l.continueTaking);

  static String get lastHolders => _t('lastHolders', () => l.lastHolders);

  static String get severityMinor => _t('severityMinor', () => l.severityMinor);

  static String get severityPartial =>
      _t('severityPartial', () => l.severityPartial);

  static String get severityBroken =>
      _t('severityBroken', () => l.severityBroken);

  static String get typeFailure => _t('typeFailure', () => l.typeFailure);

  static String get typeAccident => _t('typeAccident', () => l.typeAccident);

  static String get typeEngine => _t('typeEngine', () => l.typeEngine);

  static String get typeTires => _t('typeTires', () => l.typeTires);

  static String get typeOther => _t('typeOther', () => l.typeOther);

  static String get vehicleDebt => _t('vehicleDebt', () => l.vehicleDebt);

  static String get addInvoice => _t('addInvoice', () => l.addInvoice);

  static String get invoiceAdded => _t('invoiceAdded', () => l.invoiceAdded);

  static String get myReports => _t('myReports', () => l.myReports);

  static String get noticeReportConfirmed =>
      _t('noticeReportConfirmed', () => l.noticeReportConfirmed);

  static String get noticeReportRejected =>
      _t('noticeReportRejected', () => l.noticeReportRejected);

  static String get tooManyAttempts =>
      _t('err_too_many_attempts', () => l.err_too_many_attempts);

  static String get noticeCriticalTool =>
      _t('noticeCriticalTool', () => l.noticeCriticalTool);

  static String get noticeCriticalVehicle =>
      _t('noticeCriticalVehicle', () => l.noticeCriticalVehicle);

  static String get paidMark => _t('paidMark', () => l.paidMark);

  static String severityName(String severity) => switch (severity) {
    'minor' => severityMinor,
    'broken' => severityBroken,
    _ => severityPartial,
  };

  static String damageTypeName(String type) => switch (type) {
    'failure' => typeFailure,
    'accident' => typeAccident,
    'engine' => typeEngine,
    'tires' => typeTires,
    _ => typeOther,
  };

  static String get takeShot => _t('takeShot', () => l.takeShot);
  static String get homeHello => _t('homeHello', () => l.homeHello);
  static String get homeHeld => _t('homeHeld', () => l.homeHeld);
  static String get homeOverdue => _t('homeOverdue', () => l.homeOverdue);
  static String get homeTransfers => _t('homeTransfers', () => l.homeTransfers);
  static String get homeRecent => _t('homeRecent', () => l.homeRecent);
  static String get whereTitle => _t('whereTitle', () => l.whereTitle);
  static String get whereHint => _t('whereHint', () => l.whereHint);
  static String get whereSearch => _t('whereSearch', () => l.whereSearch);
  static String get whereNothing => _t('whereNothing', () => l.whereNothing);
  static String get whereUnknown => _t('whereUnknown', () => l.whereUnknown);
  static String get whereFree => _t('whereFree', () => l.whereFree);
  static String get whereService => _t('whereService', () => l.whereService);
  static String get whereLost => _t('whereLost', () => l.whereLost);
  static String get whereWrittenOff =>
      _t('whereWrittenOff', () => l.whereWrittenOff);
  static String get whereNoTerm => _t('whereNoTerm', () => l.whereNoTerm);
  static String whereFreeAt(String place) =>
      _t('whereFreeAt', () => l.whereFreeAt(place), {'place': place});
  static String get whereRentedOut =>
      _t('whereRentedOut', () => l.whereRentedOut);
  static String whereRented(String name) =>
      _t('whereRented', () => l.whereRented(name), {'name': name});
  static String whereFreeOn(String date) =>
      _t('whereFreeOn', () => l.whereFreeOn(date), {'date': date});
  static String whereLate(String date) =>
      _t('whereLate', () => l.whereLate(date), {'date': date});
  static String get qrScan => _t('qrScan', () => l.qrScan);
  static String get qrScanHint => _t('qrScanHint', () => l.qrScanHint);
  static String get qrTorch => _t('qrTorch', () => l.qrTorch);
  static String get qrHint => _t('qrHint', () => l.qrHint);
  static String get qrDenied => _t('qrDenied', () => l.qrDenied);
  static String get qrForeign => _t('qrForeign', () => l.qrForeign);
  static String get qrForget => _t('qrForget', () => l.qrForget);
  static String get knownToolHint => _t('knownToolHint', () => l.knownToolHint);
  static String get chosenFromCard =>
      _t('chosenFromCard', () => l.chosenFromCard);
  static String get qrNext => _t('qrNext', () => l.qrNext);
  static String get qrFound => _t('qrFound', () => l.qrFound);
  static String get showcaseTitle => _t('showcaseTitle', () => l.showcaseTitle);
  static String get showcasePreparing =>
      _t('showcasePreparing', () => l.showcasePreparing);
  static String get showcaseBanner =>
      _t('showcaseBanner', () => l.showcaseBanner);
  static String get showcaseManage =>
      _t('showcaseManage', () => l.showcaseManage);
  static String get showcaseAbout => _t('showcaseAbout', () => l.showcaseAbout);
  static String get showcaseSafe => _t('showcaseSafe', () => l.showcaseSafe);
  static String get showcaseAs => _t('showcaseAs', () => l.showcaseAs);
  static String get showcaseReset => _t('showcaseReset', () => l.showcaseReset);
  static String get showcaseResetTitle =>
      _t('showcaseResetTitle', () => l.showcaseResetTitle);
  static String get showcaseResetText =>
      _t('showcaseResetText', () => l.showcaseResetText);
  static String get manualNeedsPhoto =>
      _t('manualNeedsPhoto', () => l.manualNeedsPhoto);
  static String get notificationNew =>
      _t('notificationNew', () => l.notificationNew);
  static String get homeAll => _t('homeAll', () => l.homeAll);
  static String get homeShiftOff => _t('homeShiftOff', () => l.homeShiftOff);
  static String get homeShiftOn => _t('homeShiftOn', () => l.homeShiftOn);
  static String get confirmOther => _t('confirmOther', () => l.confirmOther);
  static String get genericBrand => _t('genericBrand', () => l.genericBrand);
  static String get decimalMark => _t('decimalMark', () => l.decimalMark);
  static String genericModel(String name) =>
      _t('genericModel', () => l.genericModel(name), {'name': name});
  static String get shotFailed => _t('shotFailed', () => l.shotFailed);
  static String get torchOn => _t('torchOn', () => l.torchOn);
  static String get torchOff => _t('torchOff', () => l.torchOff);
  static String get torchFailed => _t('torchFailed', () => l.torchFailed);
  static String get retakeShot => _t('retakeShot', () => l.retakeShot);
  static String get keepShot => _t('keepShot', () => l.keepShot);
  static String get rotatePhoneHint =>
      _t('rotatePhoneHint', () => l.rotatePhoneHint);

  static String get editSent => _t('editSent', () => l.editSent);

  static String get editShift => _t('editShift', () => l.editShift);

  static String get addShift => _t('addShift', () => l.addShift);

  static String get editReport => _t('editReport', () => l.editReport);

  static String get confirmEdits => _t('confirmEdits', () => l.confirmEdits);

  static String get confirmEditsHint =>
      _t('confirmEditsHint', () => l.confirmEditsHint);

  static String get editReason => _t('editReason', () => l.editReason);

  static String get editReasonRequired =>
      _t('editReasonRequired', () => l.editReasonRequired);

  static String get breakIncomplete =>
      _t('breakIncomplete', () => l.breakIncomplete);

  static String get editDiscardTitle =>
      _t('editDiscardTitle', () => l.editDiscardTitle);

  static String get editDiscardText =>
      _t('editDiscardText', () => l.editDiscardText);

  static String get shiftFrom => _t('shiftFrom', () => l.shiftFrom);

  static String get shiftTo => _t('shiftTo', () => l.shiftTo);

  static String get breakFrom => _t('breakFrom', () => l.breakFrom);

  static String get breakTo => _t('breakTo', () => l.breakTo);

  static String get savePlain => _t('savePlain', () => l.savePlain);

  static String get markManual => _t('markManual', () => l.markManual);

  static String get markEdited => _t('markEdited', () => l.markEdited);

  static String get markRevised => _t('markRevised', () => l.markRevised);

  static String get addPhotoLabel => _t('addPhotoLabel', () => l.addPhotoLabel);

  static String editDrafted(String date) =>
      _t('editDrafted', () => l.editDrafted(date), {'date': date});

  static String editDeadline(String date) =>
      _t('editDeadline', () => l.editDeadline(date), {'date': date});

  static String removePhotoNumber(int number) => _t(
    'removePhotoNumber',
    () => l.removePhotoNumber('$number'),
    {'number': '$number'},
  );

  /// Є кличка — показуємо її, серійний номер поряд.
  static String toolName(String? nickname, String? serialNumber) =>
      nickname == null
      ? serial(serialNumber)
      : '$nickname · ${serial(serialNumber)}';

  static String dictName(String id, String title) =>
      _overrides['dict.$id'] ?? title;

  static String _t(
    String key,
    String Function() builtIn, [
    Map<String, String> values = const {},
  ]) {
    final override = _overrides[key];
    if (override == null) return builtIn();
    return values.entries.fold(
      override,
      (text, value) => text.replaceAll('{${value.key}}', value.value),
    );
  }

  static const appName = 'ToolSnap';

  // Загальні
  static String get ok => _t('ok', () => l.ok);
  static String get noConnection => _t('noConnection', () => l.noConnection);

  static String get requestFailed => _t('requestFailed', () => l.requestFailed);

  static String get notSavedOnPhone =>
      _t('notSavedOnPhone', () => l.notSavedOnPhone);

  static String get startupFailed => _t('startupFailed', () => l.startupFailed);

  static String get startupFailedHint =>
      _t('startupFailedHint', () => l.startupFailedHint);

  static String get startOver => _t('startOver', () => l.startOver);

  static String get startOverText => _t('startOverText', () => l.startOverText);
  static String get retry => _t('retry', () => l.retry);
  static String get loading => _t('loading', () => l.loading);
  static String get cancel => _t('cancel', () => l.cancel);

  // Вхід
  static String get loginTitle => _t('loginTitle', () => l.loginTitle);
  static String get email => _t('email', () => l.email);
  static String get password => _t('password', () => l.password);
  static String get showPassword => _t('showPassword', () => l.showPassword);
  static String get hidePassword => _t('hidePassword', () => l.hidePassword);
  static String get signIn => _t('signIn', () => l.signIn);
  static String get signInWithBiometrics =>
      _t('signInWithBiometrics', () => l.signInWithBiometrics);
  static String get forgotPin => _t('forgotPin', () => l.forgotPin);
  static String get emailRequired => _t('emailRequired', () => l.emailRequired);
  static String get loginField => _t('loginField', () => l.loginField);
  static String get loginRequired => _t('loginRequired', () => l.loginRequired);
  static String get passwordRequired =>
      _t('passwordRequired', () => l.passwordRequired);
  static String get loginWrongCredentials =>
      _t('loginWrongCredentials', () => l.loginWrongCredentials);
  static String get loginFailed => _t('loginFailed', () => l.loginFailed);
  static String welcomeBack(String name) =>
      _t('welcomeBack', () => l.welcomeBack('${name}'), {'name': '${name}'});

  // Реєстрація власника компанії та тимчасовий пароль
  static String get registerCompany =>
      _t('registerCompany', () => l.registerCompany);
  static String get registerTitle => _t('registerTitle', () => l.registerTitle);
  static String get registerHint => _t('registerHint', () => l.registerHint);
  static String get registerAction =>
      _t('registerAction', () => l.registerAction);
  static String get registerEmailTaken =>
      _t('registerEmailTaken', () => l.registerEmailTaken);
  static String get registerFailed =>
      _t('registerFailed', () => l.registerFailed);
  static String get fullName => _t('fullName', () => l.fullName);
  static String get companyName => _t('companyName', () => l.companyName);
  static String get repeatPassword =>
      _t('repeatPassword', () => l.repeatPassword);
  static String get temporaryPasswordTitle =>
      _t('temporaryPasswordTitle', () => l.temporaryPasswordTitle);
  static String get temporaryPasswordHint =>
      _t('temporaryPasswordHint', () => l.temporaryPasswordHint);
  static String get temporaryPassword =>
      _t('temporaryPassword', () => l.temporaryPassword);
  static String get passwordSameAsTemporary =>
      _t('passwordSameAsTemporary', () => l.passwordSameAsTemporary);
  static String get savePassword => _t('savePassword', () => l.savePassword);

  // Швидкий вхід (PIN)
  static String get quickLogin => _t('quickLogin', () => l.quickLogin);
  static String get pinEnter => _t('pinEnter', () => l.pinEnter);
  static String get pinCurrent => _t('pinCurrent', () => l.pinCurrent);
  static String get pinCreate => _t('pinCreate', () => l.pinCreate);
  static String get pinRepeat => _t('pinRepeat', () => l.pinRepeat);
  static String get pinHint => _t('pinHint', () => l.pinHint);
  static String get pinMismatch => _t('pinMismatch', () => l.pinMismatch);
  static String get pinCreated => _t('pinCreated', () => l.pinCreated);
  static String get pinChanged => _t('pinChanged', () => l.pinChanged);
  static String get pinBackspace => _t('pinBackspace', () => l.pinBackspace);
  static String pinEntered(int entered, int total) => _t(
    'pinEntered',
    () => l.pinEntered('${entered}', '${total}'),
    {'entered': '${entered}', 'total': '${total}'},
  );
  static String pinWrong(int attemptsLeft) => _t(
    'pinWrong',
    () => l.pinWrong('${attemptsLeft}'),
    {'attemptsLeft': '${attemptsLeft}'},
  );
  static String get pinChangeAction =>
      _t('pinChangeAction', () => l.pinChangeAction);

  // Біометрія
  static String get biometricReason =>
      _t('biometricReason', () => l.biometricReason);
  static String get biometricOfferTitle =>
      _t('biometricOfferTitle', () => l.biometricOfferTitle);
  static String get biometricOfferText =>
      _t('biometricOfferText', () => l.biometricOfferText);

  // Меню
  static String get menuHome => _t('menuHome', () => l.menuHome);
  static String get menuProfile => _t('menuProfile', () => l.menuProfile);

  // Головна
  static String get takeTool => _t('takeTool', () => l.takeTool);
  static String get returnTool => _t('returnTool', () => l.returnTool);

  // Профіль
  static String get profileTitle => _t('profileTitle', () => l.profileTitle);
  static String get role => _t('role', () => l.role);
  static String get emailConfirmed =>
      _t('emailConfirmed', () => l.emailConfirmed);
  static String get accountStatus => _t('accountStatus', () => l.accountStatus);
  static String get yes => _t('yes', () => l.yes);
  static String get no => _t('no', () => l.no);
  static String get active => _t('active', () => l.active);
  static String get inactive => _t('inactive', () => l.inactive);
  static String get theme => _t('theme', () => l.theme);
  static String get themeLight => _t('themeLight', () => l.themeLight);
  static String get themeDark => _t('themeDark', () => l.themeDark);
  static String get themeSystem => _t('themeSystem', () => l.themeSystem);
  static String get biometricLogin =>
      _t('biometricLogin', () => l.biometricLogin);
  static String get signOut => _t('signOut', () => l.signOut);

  static String get changePassword =>
      _t('changePassword', () => l.changePassword);
  static String get currentPassword =>
      _t('currentPassword', () => l.currentPassword);
  static String get newPassword => _t('newPassword', () => l.newPassword);
  static String get confirmPassword =>
      _t('confirmPassword', () => l.confirmPassword);
  static String get fieldRequired => _t('fieldRequired', () => l.fieldRequired);
  static String get passwordTooShort =>
      _t('passwordTooShort', () => l.passwordTooShort);
  static String get passwordsDiffer =>
      _t('passwordsDiffer', () => l.passwordsDiffer);
  static String get passwordChanged =>
      _t('passwordChanged', () => l.passwordChanged);
  static String get passwordChangeFailed =>
      _t('passwordChangeFailed', () => l.passwordChangeFailed);

  // Мої інструменти
  static String get menuMyTools => _t('menuMyTools', () => l.menuMyTools);
  static String get unknownTool => _t('unknownTool', () => l.unknownTool);
  static String get noTools => _t('noTools', () => l.noTools);
  static String get totalLiability =>
      _t('totalLiability', () => l.totalLiability);
  static String toolCount(int count) =>
      _t('toolCount', () => l.toolCount('${count}'), {'count': '${count}'});
  static String serial(String? number) => 'S/N: ${number ?? '—'}';
  static String get overdue => _t('overdue', () => l.overdue);
  static String get dueSoon => _t('dueSoon', () => l.dueSoon);
  static String dueAt(String date) =>
      _t('dueAt', () => l.dueAt('${date}'), {'date': '${date}'});

  // Деталі інструменту
  static String get toolDetails => _t('toolDetails', () => l.toolDetails);
  static String get serialNumber => _t('serialNumber', () => l.serialNumber);
  static String get price => _t('price', () => l.price);
  static String get takenAt => _t('takenAt', () => l.takenAt);
  static String get deadline => _t('deadline', () => l.deadline);
  static String get noDeadline => _t('noDeadline', () => l.noDeadline);
  static String get transferTool => _t('transferTool', () => l.transferTool);

  // Передачі
  static String get menuTransfers => _t('menuTransfers', () => l.menuTransfers);
  static String get transferTitle => _t('transferTitle', () => l.transferTitle);
  static String get recipient => _t('recipient', () => l.recipient);
  static String get chooseRecipient =>
      _t('chooseRecipient', () => l.chooseRecipient);
  static String get chooseTool => _t('chooseTool', () => l.chooseTool);
  static String get nothingFound => _t('nothingFound', () => l.nothingFound);
  static String searchIn(String what) => _t(
    'searchIn',
    () => l.searchIn('${what.toLowerCase()}'),
    {'p1': '${what.toLowerCase()}'},
  );
  static String get noRecipients => _t('noRecipients', () => l.noRecipients);
  static String get sendTransfer => _t('sendTransfer', () => l.sendTransfer);
  static String transferSent(String name) =>
      _t('transferSent', () => l.transferSent('${name}'), {'name': '${name}'});
  static String get transferCreateFailed =>
      _t('transferCreateFailed', () => l.transferCreateFailed);
  static String get transferActionFailed =>
      _t('transferActionFailed', () => l.transferActionFailed);
  static String get incoming => _t('incoming', () => l.incoming);
  static String get outgoing => _t('outgoing', () => l.outgoing);
  static String get noIncoming => _t('noIncoming', () => l.noIncoming);
  static String get noOutgoing => _t('noOutgoing', () => l.noOutgoing);
  static String fromUser(String name) =>
      _t('fromUser', () => l.fromUser('${name}'), {'name': '${name}'});
  static String toUser(String name) =>
      _t('toUser', () => l.toUser('${name}'), {'name': '${name}'});
  static String get accept => _t('accept', () => l.accept);
  static String get reject => _t('reject', () => l.reject);
  static String get cancelTransfer =>
      _t('cancelTransfer', () => l.cancelTransfer);
  static String get transferAccepted =>
      _t('transferAccepted', () => l.transferAccepted);
  static String get transferRejected =>
      _t('transferRejected', () => l.transferRejected);
  static String get transferCancelled =>
      _t('transferCancelled', () => l.transferCancelled);
  static String get unknownUser => _t('unknownUser', () => l.unknownUser);
  static String get statusPending => _t('statusPending', () => l.statusPending);
  static String get statusAccepted =>
      _t('statusAccepted', () => l.statusAccepted);
  static String get statusRejected =>
      _t('statusRejected', () => l.statusRejected);
  static String get statusCancelled =>
      _t('statusCancelled', () => l.statusCancelled);
  static String get statusUnknown => _t('statusUnknown', () => l.statusUnknown);

  // Історія
  static String get menuHistory => _t('menuHistory', () => l.menuHistory);
  static String get noHistory => _t('noHistory', () => l.noHistory);
  static String historyShowMore(int left) => _t(
    'historyShowMore',
    () => l.historyShowMore('${left}'),
    {'left': '${left}'},
  );
  static String get historyTook => _t('historyTook', () => l.historyTook);
  static String get historyReturned =>
      _t('historyReturned', () => l.historyReturned);
  static String get historySent => _t('historySent', () => l.historySent);
  static String get historyReceived =>
      _t('historyReceived', () => l.historyReceived);
  static String get historyVehicleTook =>
      _t('historyVehicleTook', () => l.historyVehicleTook);
  static String get historyVehicleReturned =>
      _t('historyVehicleReturned', () => l.historyVehicleReturned);
  static String get historyVehicleSent =>
      _t('historyVehicleSent', () => l.historyVehicleSent);
  static String get historyVehicleReceived =>
      _t('historyVehicleReceived', () => l.historyVehicleReceived);

  // Зйомка
  static String get takeTitle => _t('takeTitle', () => l.takeTitle);
  static String get returnTitle => _t('returnTitle', () => l.returnTitle);
  static String get captureHint => _t('captureHint', () => l.captureHint);
  static String get camera => _t('camera', () => l.camera);
  static String get gallery => _t('gallery', () => l.gallery);

  // ---------------------------------------------------------- фото як доказ
  static String get takePhotoFirst =>
      _t('takePhotoFirst', () => l.takePhotoFirst);
  static String get photoTooSmall => _t('photoTooSmall', () => l.photoTooSmall);
  static String get photoTooDark => _t('photoTooDark', () => l.photoTooDark);
  static String get photoBlurry => _t('photoBlurry', () => l.photoBlurry);
  static String get evidenceTitle => _t('evidenceTitle', () => l.evidenceTitle);
  static String get evidenceConfirm =>
      _t('evidenceConfirm', () => l.evidenceConfirm);
  static String get takeAllPhotos => _t('takeAllPhotos', () => l.takeAllPhotos);
  static String get enterUsage => _t('enterUsage', () => l.enterUsage);
  static String get usageLabel => _t('usageLabel', () => l.usageLabel);
  static String get photoOfTool => _t('photoOfTool', () => l.photoOfTool);
  static String get sideFront => _t('sideFront', () => l.sideFront);
  static String get sideBack => _t('sideBack', () => l.sideBack);
  static String get sideLeft => _t('sideLeft', () => l.sideLeft);
  static String get sideRight => _t('sideRight', () => l.sideRight);
  static String get sideDashboard => _t('sideDashboard', () => l.sideDashboard);
  static String get recognize => _t('recognize', () => l.recognize);
  static String get removePhoto => _t('removePhoto', () => l.removePhoto);
  static String get stageLocation => _t('stageLocation', () => l.stageLocation);
  static String get stageSession => _t('stageSession', () => l.stageSession);
  static String stageUpload(int done, int total) => _t(
    'stageUpload',
    () => l.stageUpload('${done}', '${total}'),
    {'done': '${done}', 'total': '${total}'},
  );
  static String get stageDetect => _t('stageDetect', () => l.stageDetect);
  static String get locationServiceOff =>
      _t('locationServiceOff', () => l.locationServiceOff);
  static String get locationDenied =>
      _t('locationDenied', () => l.locationDenied);
  static String get locationUnavailable =>
      _t('locationUnavailable', () => l.locationUnavailable);
  static String get noLocationNearby =>
      _t('noLocationNearby', () => l.noLocationNearby);
  static String nearestLocationDistance(String name, int meters) => _t(
    'nearestLocationDistance',
    () => l.nearestLocationDistance('${name}', '${meters}'),
    {'name': '${name}', 'meters': '${meters}'},
  );
  static String gpsAccuracy(int meters) => _t(
    'gpsAccuracy',
    () => l.gpsAccuracy('${meters}'),
    {'meters': '${meters}'},
  );
  static String get gpsAccuracyUnknown =>
      _t('gpsAccuracyUnknown', () => l.gpsAccuracyUnknown);
  static String get noActiveLocations =>
      _t('noActiveLocations', () => l.noActiveLocations);
  static String get refreshLocation =>
      _t('refreshLocation', () => l.refreshLocation);
  static String locationFoundNearby(String name) => _t(
    'locationFoundNearby',
    () => l.locationFoundNearby('${name}'),
    {'name': '${name}'},
  );
  static String get photoUploadFailed =>
      _t('photoUploadFailed', () => l.photoUploadFailed);
  static String get detectionFailed =>
      _t('detectionFailed', () => l.detectionFailed);
  static String get nothingDetected =>
      _t('nothingDetected', () => l.nothingDetected);
  static String get detectionLimitReached =>
      _t('detectionLimitReached', () => l.detectionLimitReached);
  static String get stageDetectWaiting =>
      _t('stageDetectWaiting', () => l.stageDetectWaiting);
  static String get detectionTakesLong =>
      _t('detectionTakesLong', () => l.detectionTakesLong);
  static String get cancelDetection =>
      _t('cancelDetection', () => l.cancelDetection);
  static String get detectionCancelled =>
      _t('detectionCancelled', () => l.detectionCancelled);
  static String get detectionDraftMissing =>
      _t('detectionDraftMissing', () => l.detectionDraftMissing);
  static String get detectionResumeTitle =>
      _t('detectionResumeTitle', () => l.detectionResumeTitle);
  static String get toHome => _t('toHome', () => l.toHome);
  static String get cameraFailed => _t('cameraFailed', () => l.cameraFailed);
  static String get openAppSettings =>
      _t('openAppSettings', () => l.openAppSettings);
  static String get locationApproximate =>
      _t('locationApproximate', () => l.locationApproximate);

  static String get photoUnsupported =>
      _t('photoUnsupported', () => l.photoUnsupported);

  static String get photosCut => _t('photosCut', () => l.photosCut);

  static String get invoiceKept => _t('invoiceKept', () => l.invoiceKept);

  // Підтвердження
  static String get confirmTitle => _t('confirmTitle', () => l.confirmTitle);
  static String atLocation(String name) =>
      _t('atLocation', () => l.atLocation('${name}'), {'name': '${name}'});
  static String get toolType => _t('toolType', () => l.toolType);
  static String get brand => _t('brand', () => l.brand);
  static String get model => _t('model', () => l.model);
  static String get tool => _t('tool', () => l.tool);
  static String get any => _t('any', () => l.any);
  static String get noMatchingTools =>
      _t('noMatchingTools', () => l.noMatchingTools);
  static String confidence(int percent) => _t(
    'confidence',
    () => l.confidence('${percent}'),
    {'percent': '${percent}'},
  );
  static String get redFlagged => _t('redFlagged', () => l.redFlagged);
  static String get setDeadline => _t('setDeadline', () => l.setDeadline);
  static String get removeItem => _t('removeItem', () => l.removeItem);
  static String get confirm => _t('confirm', () => l.confirm);
  static String get chooseToolForEach =>
      _t('chooseToolForEach', () => l.chooseToolForEach);
  static String get duplicateTool => _t('duplicateTool', () => l.duplicateTool);
  static String get noActiveAssignment =>
      _t('noActiveAssignment', () => l.noActiveAssignment);
  static String get confirmFailed => _t('confirmFailed', () => l.confirmFailed);
  static String get takeDone => _t('takeDone', () => l.takeDone);
  static String get returnDone => _t('returnDone', () => l.returnDone);

  // Карта
  static String get menuMap => _t('menuMap', () => l.menuMap);
  static String get mapSearchHint => _t('mapSearchHint', () => l.mapSearchHint);
  static String get mapSearchAddress =>
      _t('mapSearchAddress', () => l.mapSearchAddress);
  static String get mapNoLocationMatch =>
      _t('mapNoLocationMatch', () => l.mapNoLocationMatch);
  static String get mapAddressNotFound =>
      _t('mapAddressNotFound', () => l.mapAddressNotFound);
  static String get mapAddressFailed =>
      _t('mapAddressFailed', () => l.mapAddressFailed);
  static String get mapClearSearch =>
      _t('mapClearSearch', () => l.mapClearSearch);
  static String get mapList => _t('mapList', () => l.mapList);
  static String get mapMyPosition => _t('mapMyPosition', () => l.mapMyPosition);
  static String get mapCloseCard => _t('mapCloseCard', () => l.mapCloseCard);
  static String get mapNoLocations =>
      _t('mapNoLocations', () => l.mapNoLocations);
  static String get mapNothingFound =>
      _t('mapNothingFound', () => l.mapNothingFound);
  static String mapDistance(String distance) => _t(
    'mapDistance',
    () => l.mapDistance('${distance}'),
    {'distance': '${distance}'},
  );
  static String mapToolsHere(int count) => _t(
    'mapToolsHere',
    () => l.mapToolsHere('${count}'),
    {'count': '${count}'},
  );
  static String get mapWithinRange =>
      _t('mapWithinRange', () => l.mapWithinRange);

  // Пошкодження
  static String get damaged => _t('damaged', () => l.damaged);
  static String get damageNote => _t('damageNote', () => l.damageNote);
  static String get damageNoteRequired =>
      _t('damageNoteRequired', () => l.damageNoteRequired);
  static String get damageHint => _t('damageHint', () => l.damageHint);
  static String get damagePhotoAdd =>
      _t('damagePhotoAdd', () => l.damagePhotoAdd);
  static String get damagePhotoRetake =>
      _t('damagePhotoRetake', () => l.damagePhotoRetake);
  static String get damagePhotoRemove =>
      _t('damagePhotoRemove', () => l.damagePhotoRemove);
  static String get damagePhotoFailed =>
      _t('damagePhotoFailed', () => l.damagePhotoFailed);
  static String get historyReturnedDamaged =>
      _t('historyReturnedDamaged', () => l.historyReturnedDamaged);
  static String get historyCancelled =>
      _t('historyCancelled', () => l.historyCancelled);
  static String cancelReasonLine(String reason) => _t(
    'cancelReasonLine',
    () => l.cancelReasonLine('${reason}'),
    {'reason': '${reason}'},
  );
  static String damageLine(String note) =>
      _t('damageLine', () => l.damageLine('${note}'), {'note': '${note}'});

  // Матеріальна відповідальність
  static String get menuLiability => _t('menuLiability', () => l.menuLiability);
  static String get noLiabilities => _t('noLiabilities', () => l.noLiabilities);
  static String debtTotal(String amount) =>
      _t('debtTotal', () => l.debtTotal('${amount}'), {'amount': '${amount}'});
  static String get liabilityDamaged =>
      _t('liabilityDamaged', () => l.liabilityDamaged);
  static String get liabilityLost => _t('liabilityLost', () => l.liabilityLost);
  static String get liabilityPending =>
      _t('liabilityPending', () => l.liabilityPending);
  static String get liabilityRejected =>
      _t('liabilityRejected', () => l.liabilityRejected);
  static String get liabilityPaid => _t('liabilityPaid', () => l.liabilityPaid);
  static String get liabilityWrittenOff =>
      _t('liabilityWrittenOff', () => l.liabilityWrittenOff);
  static String adminNote(String note) =>
      _t('adminNote', () => l.adminNote('${note}'), {'note': '${note}'});
  static String get receiptChooseFile =>
      _t('receiptChooseFile', () => l.receiptChooseFile);
  static String receiptAttached(String name) => _t(
    'receiptAttached',
    () => l.receiptAttached('${name}'),
    {'name': '${name}'},
  );
  static String get receiptDescription =>
      _t('receiptDescription', () => l.receiptDescription);
  static String get receiptSend => _t('receiptSend', () => l.receiptSend);
  static String get receiptSent => _t('receiptSent', () => l.receiptSent);
  static String receiptSentAt(String date) => _t(
    'receiptSentAt',
    () => l.receiptSentAt('${date}'),
    {'date': '${date}'},
  );
  static String get receiptIncomplete =>
      _t('receiptIncomplete', () => l.receiptIncomplete);
  static String get receiptWrongType =>
      _t('receiptWrongType', () => l.receiptWrongType);
  static String get receiptTooLarge =>
      _t('receiptTooLarge', () => l.receiptTooLarge);
  static String get receiptSendFailed =>
      _t('receiptSendFailed', () => l.receiptSendFailed);

  // Сповіщення під дзвіночком
  static String get notifications => _t('notifications', () => l.notifications);

  /// «Сповіщення: 3 нові» — підпис дзвіночка для скрінрідера (docs/ui-ux.md, В10).
  static String notificationsWithCount(int count) {
    if (count <= 0) {
      return _t('notificationsWithCount', () => l.notificationsWithCount);
    }
    final lastTwo = count % 100;
    final last = count % 10;
    final word = last == 1 && lastTwo != 11
        ? _t('notificationsWithCount2', () => l.notificationsWithCount2)
        : last >= 2 && last <= 4 && (lastTwo < 12 || lastTwo > 14)
        ? _t('notificationsWithCount3', () => l.notificationsWithCount3)
        : _t('notificationsWithCount4', () => l.notificationsWithCount4);
    return _t(
      'notificationsWithCount5',
      () => l.notificationsWithCount5('${count}', '${word}'),
      {'count': '${count}', 'word': '${word}'},
    );
  }

  static String get noNotifications =>
      _t('noNotifications', () => l.noNotifications);
  static String noticeDebt(String amount) => _t(
    'noticeDebt',
    () => l.noticeDebt('${amount}'),
    {'amount': '${amount}'},
  );
  static String get noticeDebtHint =>
      _t('noticeDebtHint', () => l.noticeDebtHint);
  static String get noticeReceiptAccepted =>
      _t('noticeReceiptAccepted', () => l.noticeReceiptAccepted);
  static String get noticeReceiptRejected =>
      _t('noticeReceiptRejected', () => l.noticeReceiptRejected);
  static String get noticeToolTransfer =>
      _t('noticeToolTransfer', () => l.noticeToolTransfer);
  static String get noticeVehicleTransfer =>
      _t('noticeVehicleTransfer', () => l.noticeVehicleTransfer);
  static String get noticeRespond => _t('noticeRespond', () => l.noticeRespond);

  // Транспорт
  static String get menuVehicles => _t('menuVehicles', () => l.menuVehicles);
  static String get vehiclesMine => _t('vehiclesMine', () => l.vehiclesMine);
  static String get unknownVehicle =>
      _t('unknownVehicle', () => l.unknownVehicle);
  static String get noPlate => _t('noPlate', () => l.noPlate);
  static String get noVehicles => _t('noVehicles', () => l.noVehicles);
  static String get vehicleTake => _t('vehicleTake', () => l.vehicleTake);
  static String get vehicleTakeConfirm =>
      _t('vehicleTakeConfirm', () => l.vehicleTakeConfirm);
  static String get vehicleTakeWhere =>
      _t('vehicleTakeWhere', () => l.vehicleTakeWhere);
  static String get vehicleTaken => _t('vehicleTaken', () => l.vehicleTaken);
  static String get vehicleTakeFailed =>
      _t('vehicleTakeFailed', () => l.vehicleTakeFailed);
  static String get vehicleReturn => _t('vehicleReturn', () => l.vehicleReturn);
  static String get vehicleReturnWhere =>
      _t('vehicleReturnWhere', () => l.vehicleReturnWhere);
  static String get vehicleReturned =>
      _t('vehicleReturned', () => l.vehicleReturned);
  static String get vehicleReturnFailed =>
      _t('vehicleReturnFailed', () => l.vehicleReturnFailed);
  static String get vehicleTransferAccepted =>
      _t('vehicleTransferAccepted', () => l.vehicleTransferAccepted);
  static String get nearestMark => _t('nearestMark', () => l.nearestMark);
  static String get plateSearch => _t('plateSearch', () => l.plateSearch);
  static String get plateSearchHint =>
      _t('plateSearchHint', () => l.plateSearchHint);
  static String get plateSearchStart =>
      _t('plateSearchStart', () => l.plateSearchStart);
  static String get plateSearchEmpty =>
      _t('plateSearchEmpty', () => l.plateSearchEmpty);

  // Заправки
  static String get fuelLogs => _t('fuelLogs', () => l.fuelLogs);
  static String get noFuelLogs => _t('noFuelLogs', () => l.noFuelLogs);
  static String get fuelAdd => _t('fuelAdd', () => l.fuelAdd);
  static String get fuelKindLabel => _t('fuelKindLabel', () => l.fuelKindLabel);
  static String get fuelLiters => _t('fuelLiters', () => l.fuelLiters);
  static String get fuelAmount => _t('fuelAmount', () => l.fuelAmount);
  static String get fuelUsage => _t('fuelUsage', () => l.fuelUsage);
  static String get fuelUsageInvalid =>
      _t('fuelUsageInvalid', () => l.fuelUsageInvalid);
  static String get fuelNumberRequired =>
      _t('fuelNumberRequired', () => l.fuelNumberRequired);
  static String get note => _t('note', () => l.note);
  static String get fuelReceipt => _t('fuelReceipt', () => l.fuelReceipt);
  static String get fuelReceiptRequired =>
      _t('fuelReceiptRequired', () => l.fuelReceiptRequired);
  static String get fuelSubmit => _t('fuelSubmit', () => l.fuelSubmit);
  static String get fuelSaved => _t('fuelSaved', () => l.fuelSaved);
  static String get fuelLogFailed => _t('fuelLogFailed', () => l.fuelLogFailed);
  static String get fuelApprovalNote =>
      _t('fuelApprovalNote', () => l.fuelApprovalNote);
  static String get fuelPending => _t('fuelPending', () => l.fuelPending);
  static String get fuelApproved => _t('fuelApproved', () => l.fuelApproved);
  static String get fuelRejected => _t('fuelRejected', () => l.fuelRejected);
  static String fuelKind(FuelKind kind) => switch (kind) {
    FuelKind.diesel => _t('fuelKind', () => l.fuelKind),
    FuelKind.petrol => _t('fuelKind2', () => l.fuelKind2),
    FuelKind.gas => _t('fuelKind3', () => l.fuelKind3),
    FuelKind.electric => _t('fuelKind4', () => l.fuelKind4),
    FuelKind.adBlue => 'AdBlue',
  };

  // Сповіщення
  static String get reminderTitle => _t('reminderTitle', () => l.reminderTitle);
  static String reminderBody(String tool, String due) => _t(
    'reminderBody',
    () => l.reminderBody('${tool}', '${due}'),
    {'tool': '${tool}', 'due': '${due}'},
  );

  // Синхронізація та черга дій
  static String get menuQueue => _t('menuQueue', () => l.menuQueue);
  static String get queueEmpty => _t('queueEmpty', () => l.queueEmpty);
  static String get queuePending => _t('queuePending', () => l.queuePending);
  static String get queueFailed => _t('queueFailed', () => l.queueFailed);
  static String get queueSync => _t('queueSync', () => l.queueSync);
  static String get queueDismiss => _t('queueDismiss', () => l.queueDismiss);

  static String get queueResend => _t('queueResend', () => l.queueResend);

  static String get queueDismissTitle =>
      _t('queueDismissTitle', () => l.queueDismissTitle);

  static String get queueDismissText =>
      _t('queueDismissText', () => l.queueDismissText);
  static String queueSyncedAt(String date) => _t(
    'queueSyncedAt',
    () => l.queueSyncedAt('${date}'),
    {'date': '${date}'},
  );
  static String bannerPending(int count) => _t(
    'bannerPending',
    () => l.bannerPending('${count}'),
    {'count': '${count}'},
  );
  static String bannerFailed(int count) => _t(
    'bannerFailed',
    () => l.bannerFailed('${count}'),
    {'count': '${count}'},
  );
  static String get bannerOffline => _t('bannerOffline', () => l.bannerOffline);
  static String bannerSession(String date) => _t(
    'bannerSession',
    () => l.bannerSession('${date}'),
    {'date': '${date}'},
  );
  static String get bannerConfirmIdentity =>
      _t('bannerConfirmIdentity', () => l.bannerConfirmIdentity);
  static String get sessionReminderTitle =>
      _t('sessionReminderTitle', () => l.sessionReminderTitle);
  static String sessionReminderBody(String date) => _t(
    'sessionReminderBody',
    () => l.sessionReminderBody('${date}'),
    {'date': '${date}'},
  );
  static String get logoutPendingTitle =>
      _t('logoutPendingTitle', () => l.logoutPendingTitle);
  static String logoutPendingText(int count) => _t(
    'logoutPendingText',
    () => l.logoutPendingText('${count}'),
    {'count': '${count}'},
  );
  static String get actionTake => _t('actionTake', () => l.actionTake);
  static String get actionReturn => _t('actionReturn', () => l.actionReturn);
  static String get actionTransfer =>
      _t('actionTransfer', () => l.actionTransfer);
  static String get actionReceipt => _t('actionReceipt', () => l.actionReceipt);
  static String actionOn(String action, String item) => '$action: $item';
  static String get chooseManually =>
      _t('chooseManually', () => l.chooseManually);
  static String get manualItem => _t('manualItem', () => l.manualItem);
  static String get manualHint => _t('manualHint', () => l.manualHint);
  static String get addAnotherTool =>
      _t('addAnotherTool', () => l.addAnotherTool);

  // Модуль «Робочий час»
  static String get menuWorkTime => _t('menuWorkTime', () => l.menuWorkTime);
  static String get shiftStart => _t('shiftStart', () => l.shiftStart);
  static String get shiftEnd => _t('shiftEnd', () => l.shiftEnd);
  static String get breakStart => _t('breakStart', () => l.breakStart);
  static String get breakEnd => _t('breakEnd', () => l.breakEnd);
  static String get shiftNotStarted =>
      _t('shiftNotStarted', () => l.shiftNotStarted);
  static String get shiftOnBreak => _t('shiftOnBreak', () => l.shiftOnBreak);
  static String shiftSince(String time, String place) => _t(
    'shiftSince',
    () => l.shiftSince('${time}', '${place}'),
    {'time': '${time}', 'place': '${place}'},
  );
  static String get shiftChooseLocation =>
      _t('shiftChooseLocation', () => l.shiftChooseLocation);
  static String get shiftNoLocations =>
      _t('shiftNoLocations', () => l.shiftNoLocations);
  static String get shiftEndConfirm =>
      _t('shiftEndConfirm', () => l.shiftEndConfirm);
  static String get shiftWorked => _t('shiftWorked', () => l.shiftWorked);
  static String get shiftMonthTotal =>
      _t('shiftMonthTotal', () => l.shiftMonthTotal);
  static String get shiftsEmpty => _t('shiftsEmpty', () => l.shiftsEmpty);
  static String get shiftPending => _t('shiftPending', () => l.shiftPending);
  static String get shiftForgotten =>
      _t('shiftForgotten', () => l.shiftForgotten);
  static String get shiftOpen => _t('shiftOpen', () => l.shiftOpen);
  static String get myTimesheet => _t('myTimesheet', () => l.myTimesheet);
  static String get shiftLocationHint =>
      _t('shiftLocationHint', () => l.shiftLocationHint);
  static String shiftBreaks(int count) =>
      _t('shiftBreaks', () => l.shiftBreaks('${count}'), {'count': '${count}'});

  // Модуль «Фотозвіт»
  static String get menuWorkReports =>
      _t('menuWorkReports', () => l.menuWorkReports);
  static String get reportNew => _t('reportNew', () => l.reportNew);
  static String get reportNote => _t('reportNote', () => l.reportNote);
  static String get reportNoteHint =>
      _t('reportNoteHint', () => l.reportNoteHint);
  static String get reportPhotos => _t('reportPhotos', () => l.reportPhotos);
  static String get reportAddCamera =>
      _t('reportAddCamera', () => l.reportAddCamera);
  static String get reportAddGallery =>
      _t('reportAddGallery', () => l.reportAddGallery);
  static String get reportTools => _t('reportTools', () => l.reportTools);
  static String get reportSend => _t('reportSend', () => l.reportSend);
  static String get reportSent => _t('reportSent', () => l.reportSent);
  static String get reportNeedPhoto =>
      _t('reportNeedPhoto', () => l.reportNeedPhoto);
  static String get reportNeedNote =>
      _t('reportNeedNote', () => l.reportNeedNote);
  static String get reportsEmpty => _t('reportsEmpty', () => l.reportsEmpty);
  static String get reportSubmitted =>
      _t('reportSubmitted', () => l.reportSubmitted);
  static String get reportAccepted =>
      _t('reportAccepted', () => l.reportAccepted);
  static String get reportNeedsInfo =>
      _t('reportNeedsInfo', () => l.reportNeedsInfo);
  static String get reportPending => _t('reportPending', () => l.reportPending);
  static String get reportAnswer => _t('reportAnswer', () => l.reportAnswer);
  static String get reportAnswerHint =>
      _t('reportAnswerHint', () => l.reportAnswerHint);
  static String reportPhotoCount(int count) => _t(
    'reportPhotoCount',
    () => l.reportPhotoCount('${count}'),
    {'count': '${count}'},
  );
  static String get reportLabel => _t('reportLabel', () => l.reportLabel);
  static String get reportCommentLabel =>
      _t('reportCommentLabel', () => l.reportCommentLabel);

  // «Перевірки фото»
  static String get menuPhotoChecks =>
      _t('menuPhotoChecks', () => l.menuPhotoChecks);
  static String get photoChecksHint =>
      _t('photoChecksHint', () => l.photoChecksHint);
  static String get photoChecksEmpty =>
      _t('photoChecksEmpty', () => l.photoChecksEmpty);
  static String get photoCheckMismatch =>
      _t('photoCheckMismatch', () => l.photoCheckMismatch);
  static String get photoCheckDamaged =>
      _t('photoCheckDamaged', () => l.photoCheckDamaged);
  static String photoCheckSeen(String seen) =>
      _t('photoCheckSeen', () => l.photoCheckSeen(seen), {'seen': seen});
  static String get photoCheckTake =>
      _t('photoCheckTake', () => l.photoCheckTake);
  static String get photoCheckReturn =>
      _t('photoCheckReturn', () => l.photoCheckReturn);
  static String get photoCheckAccept =>
      _t('photoCheckAccept', () => l.photoCheckAccept);
  static String get photoCheckBefore =>
      _t('photoCheckBefore', () => l.photoCheckBefore);
  static String get photoCheckAfter =>
      _t('photoCheckAfter', () => l.photoCheckAfter);
  static String get photoCheckNoPrevious =>
      _t('photoCheckNoPrevious', () => l.photoCheckNoPrevious);
  static String get photoCheckNoPhoto =>
      _t('photoCheckNoPhoto', () => l.photoCheckNoPhoto);
  static String get photoCheckNote =>
      _t('photoCheckNote', () => l.photoCheckNote);
  static String photoCheckAction(String action) => switch (action) {
    'take' => photoCheckTake,
    'return' => photoCheckReturn,
    _ => photoCheckAccept,
  };

  // Модуль «Оренда»
  static String get menuRentals => _t('menuRentals', () => l.menuRentals);
  static String get rentalsEmpty => _t('rentalsEmpty', () => l.rentalsEmpty);
  static String get rentalHandover =>
      _t('rentalHandover', () => l.rentalHandover);
  static String get rentalReturn => _t('rentalReturn', () => l.rentalReturn);
  static String get rentalHanded => _t('rentalHanded', () => l.rentalHanded);
  static String get rentalReturned =>
      _t('rentalReturned', () => l.rentalReturned);
  static String get rentalWaiting => _t('rentalWaiting', () => l.rentalWaiting);
  static String get rentalOverdue => _t('rentalOverdue', () => l.rentalOverdue);
  static String rentalDue(String date) =>
      _t('rentalDue', () => l.rentalDue('${date}'), {'date': '${date}'});
  static String get rentalDamaged => _t('rentalDamaged', () => l.rentalDamaged);
  static String get rentalDamageNote =>
      _t('rentalDamageNote', () => l.rentalDamageNote);
  static String get rentalPhotoHint =>
      _t('rentalPhotoHint', () => l.rentalPhotoHint);
  static String get rentalTakePhoto =>
      _t('rentalTakePhoto', () => l.rentalTakePhoto);
  static String get rentalRetakePhoto =>
      _t('rentalRetakePhoto', () => l.rentalRetakePhoto);
  static String get rentalNeedNote =>
      _t('rentalNeedNote', () => l.rentalNeedNote);

  // Демо, підписка, оплата
  static String get menuSubscription =>
      _t('menuSubscription', () => l.menuSubscription);
  static String get menuTour => _t('menuTour', () => l.menuTour);
  static String get demoBanner => _t('demoBanner', () => l.demoBanner);
  static String get demoPay => _t('demoPay', () => l.demoPay);
  static String get demoPayHint => _t('demoPayHint', () => l.demoPayHint);
  static String get subscriptionTitle =>
      _t('subscriptionTitle', () => l.subscriptionTitle);
  static String get subscriptionDemo =>
      _t('subscriptionDemo', () => l.subscriptionDemo);
  static String subscriptionActive(String date) => _t(
    'subscriptionActive',
    () => l.subscriptionActive('${date}'),
    {'date': '${date}'},
  );
  static String subscriptionGrace(String date) => _t(
    'subscriptionGrace',
    () => l.subscriptionGrace('${date}'),
    {'date': '${date}'},
  );
  static String get subscriptionRestricted =>
      _t('subscriptionRestricted', () => l.subscriptionRestricted);
  static String get subscriptionWorkerHint =>
      _t('subscriptionWorkerHint', () => l.subscriptionWorkerHint);
  static String planName(String period) => switch (period) {
    'month' => _t('planName', () => l.planName),
    'quarter' => _t('planName2', () => l.planName2),
    'year' => _t('planName3', () => l.planName3),
    _ => period,
  };
  static String planPrice(num price, String currency) => currency == 'UAH'
      ? formatMoney(price)
      : '${formatNumber(price)} $currency';
  static String get pay => _t('pay', () => l.pay);
  static String get paymentFailed => _t('paymentFailed', () => l.paymentFailed);
  static String get paymentDone => _t('paymentDone', () => l.paymentDone);
  static String get paymentDoneTitle =>
      _t('paymentDoneTitle', () => l.paymentDoneTitle);
  static String get adminPanel => _t('adminPanel', () => l.adminPanel);
  // Вхід у панель
  static String get menuAdminLogin =>
      _t('menuAdminLogin', () => l.menuAdminLogin);
  static String get adminLoginIntro =>
      _t('adminLoginIntro', () => l.adminLoginIntro);
  static String get adminLoginCode =>
      _t('adminLoginCode', () => l.adminLoginCode);
  static String get adminLoginCodeHint =>
      _t('adminLoginCodeHint', () => l.adminLoginCodeHint);
  static String get adminLoginFind =>
      _t('adminLoginFind', () => l.adminLoginFind);
  static String get adminLoginRequest =>
      _t('adminLoginRequest', () => l.adminLoginRequest);
  static String adminLoginBrowser(String browser) => _t(
    'adminLoginBrowser',
    () => l.adminLoginBrowser('${browser}'),
    {'browser': '${browser}'},
  );
  static String adminLoginWhen(String date) => _t(
    'adminLoginWhen',
    () => l.adminLoginWhen('${date}'),
    {'date': '${date}'},
  );
  static String get adminLoginWarning =>
      _t('adminLoginWarning', () => l.adminLoginWarning);
  static String get adminLoginApprove =>
      _t('adminLoginApprove', () => l.adminLoginApprove);
  static String get adminLoginDeny =>
      _t('adminLoginDeny', () => l.adminLoginDeny);
  static String get adminLoginApproved =>
      _t('adminLoginApproved', () => l.adminLoginApproved);
  static String get adminLoginDenied =>
      _t('adminLoginDenied', () => l.adminLoginDenied);
  static String get adminLoginNotFound =>
      _t('adminLoginNotFound', () => l.adminLoginNotFound);
  static String get adminLoginPayFirst =>
      _t('adminLoginPayFirst', () => l.adminLoginPayFirst);
  static String get adminLoginForbidden =>
      _t('adminLoginForbidden', () => l.adminLoginForbidden);
  static String get adminLoginTooMany =>
      _t('adminLoginTooMany', () => l.adminLoginTooMany);

  static String get adminPanelHow => _t('adminPanelHow', () => l.adminPanelHow);
  static String get adminPanelNoUrl =>
      _t('adminPanelNoUrl', () => l.adminPanelNoUrl);
  static String bannerSubscriptionEnds(int days) => days <= 0
      ? _t('bannerSubscriptionEnds', () => l.bannerSubscriptionEnds)
      : _t(
          'bannerSubscriptionEnds2',
          () => l.bannerSubscriptionEnds2('${days}'),
          {'days': '${days}'},
        );
  static String bannerGrace(String date) =>
      _t('bannerGrace', () => l.bannerGrace('${date}'), {'date': '${date}'});
  static String get bannerRestricted =>
      _t('bannerRestricted', () => l.bannerRestricted);
  static String get bannerRestrictedWorker =>
      _t('bannerRestrictedWorker', () => l.bannerRestrictedWorker);
  static String get restrictedHint =>
      _t('restrictedHint', () => l.restrictedHint);

  // Піктограма застосунку
  static String get appIconTitle => _t('appIconTitle', () => l.appIconTitle);
  static String get appIconIntro => _t('appIconIntro', () => l.appIconIntro);
  static String get appIconWarning =>
      _t('appIconWarning', () => l.appIconWarning);
  static String get appIconConfirmTitle =>
      _t('appIconConfirmTitle', () => l.appIconConfirmTitle);
  static String get appIconApply => _t('appIconApply', () => l.appIconApply);
  static String get appIconChanged =>
      _t('appIconChanged', () => l.appIconChanged);
  static String get appIconFailed => _t('appIconFailed', () => l.appIconFailed);
  static String get appIconUnsupported =>
      _t('appIconUnsupported', () => l.appIconUnsupported);
  static String appIconName(String variant) => switch (variant) {
    'dark' => _t('appIconName', () => l.appIconName),
    'light' => _t('appIconName2', () => l.appIconName2),
    'mono' => _t('appIconName3', () => l.appIconName3),
    _ => _t('appIconName4', () => l.appIconName4),
  };

  // Інструктаж
  static String get tourTitle => _t('tourTitle', () => l.tourTitle);
  static String get tourSkip => _t('tourSkip', () => l.tourSkip);
  static String get tourNext => _t('tourNext', () => l.tourNext);
  static String get tourDone => _t('tourDone', () => l.tourDone);
  static List<(String, String)> get tourSteps => <(String, String)>[
    (_t('tourSteps', () => l.tourSteps), _t('tourSteps2', () => l.tourSteps2)),
    (
      _t('tourSteps3', () => l.tourSteps3),
      _t('tourSteps4', () => l.tourSteps4),
    ),
    (
      _t('tourSteps5', () => l.tourSteps5),
      _t('tourSteps6', () => l.tourSteps6),
    ),
    (
      _t('tourSteps7', () => l.tourSteps7),
      _t('tourSteps8', () => l.tourSteps8),
    ),
    (
      _t('tourSteps9', () => l.tourSteps9),
      _t('tourSteps10', () => l.tourSteps10),
    ),
    (
      _t('tourSteps11', () => l.tourSteps11),
      _t('tourSteps12', () => l.tourSteps12),
    ),
    (
      _t('tourSteps13', () => l.tourSteps13),
      _t('tourSteps14', () => l.tourSteps14),
    ),
  ];

  static String roleTitle(String role) => switch (role) {
    'owner' => _t('roleTitle', () => l.roleTitle),
    'admin' => _t('roleTitle2', () => l.roleTitle2),
    'worker' => _t('roleTitle3', () => l.roleTitle3),
    'appdeveloper' => _t('roleTitle4', () => l.roleTitle4),
    _ => role,
  };
}
