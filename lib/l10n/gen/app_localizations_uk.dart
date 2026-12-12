// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Ukrainian (`uk`).
class AppLocalizationsUk extends AppLocalizations {
  AppLocalizationsUk([String locale = 'uk']) : super(locale);

  @override
  String get ok => 'Гаразд';

  @override
  String get noConnection =>
      'Немає зв\'язку з сервером. Перевірте інтернет і спробуйте ще раз.';

  @override
  String get requestFailed => 'Не вдалося виконати запит. Спробуйте ще раз.';

  @override
  String get retry => 'Повторити';

  @override
  String get loading => 'Завантаження…';

  @override
  String get cancel => 'Скасувати';

  @override
  String get loginTitle => 'Вхід';

  @override
  String get email => 'Електронна пошта';

  @override
  String get password => 'Пароль';

  @override
  String get showPassword => 'Показати пароль';

  @override
  String get hidePassword => 'Сховати пароль';

  @override
  String get signIn => 'Увійти';

  @override
  String get signInWithBiometrics => 'Увійти за біометрією';

  @override
  String get forgotPin => 'Забули PIN? Увійти паролем';

  @override
  String get emailRequired => 'Вкажіть електронну пошту';

  @override
  String get loginField => 'Пошта, телефон або логін';

  @override
  String get loginRequired => 'Вкажіть пошту, телефон або логін';

  @override
  String get passwordRequired => 'Вкажіть пароль';

  @override
  String get loginWrongCredentials => 'Невірний логін або пароль.';

  @override
  String get loginFailed => 'Не вдалося увійти. Спробуйте ще раз.';

  @override
  String welcomeBack(String name) {
    return 'З поверненням, $name!';
  }

  @override
  String get registerCompany => 'Зареєструвати компанію';

  @override
  String get registerTitle => 'Реєстрація замовника';

  @override
  String get registerHint =>
      'Буде створено окрему компанію. Працівникам реєструватися не треба: логін і пароль їм видає замовник.';

  @override
  String get registerAction => 'Зареєструватися';

  @override
  String get registerEmailTaken => 'Така пошта вже зареєстрована.';

  @override
  String get registerFailed =>
      'Не вдалося зареєструватися. Перевірте дані та спробуйте ще раз.';

  @override
  String get fullName => 'Ім\'я та прізвище';

  @override
  String get companyName => 'Назва компанії (необов\'язково)';

  @override
  String get repeatPassword => 'Повторіть пароль';

  @override
  String get temporaryPasswordTitle => 'Новий пароль';

  @override
  String get temporaryPasswordHint =>
      'Ви увійшли з тимчасовим паролем. Задайте власний, щоб продовжити.';

  @override
  String get temporaryPassword => 'Тимчасовий пароль';

  @override
  String get passwordSameAsTemporary => 'Придумайте інший пароль';

  @override
  String get savePassword => 'Зберегти пароль';

  @override
  String get quickLogin => 'Швидкий вхід';

  @override
  String get pinEnter => 'Введіть PIN-код';

  @override
  String get pinCurrent => 'Введіть поточний PIN-код';

  @override
  String get pinCreate => 'Створіть PIN-код';

  @override
  String get pinRepeat => 'Повторіть PIN-код';

  @override
  String get pinHint =>
      'Чотири цифри. Ними ви відкриватимете застосунок замість пароля.';

  @override
  String get pinMismatch => 'Коди не збігаються. Спробуйте ще раз.';

  @override
  String get pinCreated => 'PIN-код створено.';

  @override
  String get pinChanged => 'PIN-код змінено.';

  @override
  String get pinBackspace => 'Стерти цифру';

  @override
  String pinEntered(String entered, String total) {
    return 'Введено цифр: $entered з $total';
  }

  @override
  String pinWrong(String attemptsLeft) {
    return 'Неправильний PIN. Залишилось спроб: $attemptsLeft';
  }

  @override
  String get pinChangeAction => 'Змінити PIN-код';

  @override
  String get biometricReason => 'Підтвердьте особу для входу в ToolSnap';

  @override
  String get biometricOfferTitle =>
      'Використовувати відбиток / Face ID для входу?';

  @override
  String get biometricOfferText =>
      'Замість PIN-коду можна буде входити за відбитком пальця або Face ID.';

  @override
  String get menuHome => 'Головна';

  @override
  String get menuProfile => 'Профіль';

  @override
  String get homeSubtitle => 'Оберіть дію';

  @override
  String get takeTool => 'Взяти інструмент';

  @override
  String get returnTool => 'Повернути інструмент';

  @override
  String get profileTitle => 'Профіль';

  @override
  String get role => 'Роль';

  @override
  String get emailConfirmed => 'Пошту підтверджено';

  @override
  String get accountStatus => 'Обліковий запис';

  @override
  String get yes => 'Так';

  @override
  String get no => 'Ні';

  @override
  String get active => 'Активний';

  @override
  String get inactive => 'Неактивний';

  @override
  String get theme => 'Тема';

  @override
  String get themeLight => 'Світла';

  @override
  String get themeDark => 'Темна';

  @override
  String get themeSystem => 'Системна';

  @override
  String get biometricLogin => 'Вхід за біометрією';

  @override
  String get signOut => 'Вийти';

  @override
  String get changePassword => 'Змінити пароль';

  @override
  String get currentPassword => 'Поточний пароль';

  @override
  String get newPassword => 'Новий пароль';

  @override
  String get confirmPassword => 'Повторіть новий пароль';

  @override
  String get fieldRequired => 'Заповніть поле';

  @override
  String get passwordTooShort => 'Щонайменше 6 символів';

  @override
  String get passwordsDiffer => 'Паролі не збігаються';

  @override
  String get passwordChanged => 'Пароль змінено.';

  @override
  String get passwordChangeFailed =>
      'Не вдалося змінити пароль. Перевірте поточний пароль.';

  @override
  String get menuMyTools => 'Мої інструменти';

  @override
  String get unknownTool => 'Інструмент';

  @override
  String get noTools => 'У вас немає взятих інструментів.';

  @override
  String get totalLiability => 'Вартість інструментів на руках';

  @override
  String toolCount(String count) {
    return 'Інструментів: $count';
  }

  @override
  String get overdue => 'ПРОСТРОЧЕНО';

  @override
  String get dueSoon => 'СКОРО ТЕРМІН';

  @override
  String dueAt(String date) {
    return 'Повернути до $date';
  }

  @override
  String get toolDetails => 'Інструмент';

  @override
  String get serialNumber => 'Серійний номер';

  @override
  String get price => 'Вартість';

  @override
  String get takenAt => 'Взято';

  @override
  String get deadline => 'Повернути до';

  @override
  String get noDeadline => 'Без терміну';

  @override
  String get transferTool => 'Передати';

  @override
  String get menuTransfers => 'Передачі';

  @override
  String get transferTitle => 'Передача інструменту';

  @override
  String get recipient => 'Отримувач';

  @override
  String get chooseRecipient => 'Оберіть отримувача';

  @override
  String get chooseTool => 'Оберіть інструмент';

  @override
  String get nothingFound => 'Нічого не знайдено';

  @override
  String searchIn(String p1) {
    return 'Пошук: $p1';
  }

  @override
  String get noRecipients => 'Немає інших активних працівників.';

  @override
  String get sendTransfer => 'Надіслати запит';

  @override
  String transferSent(String name) {
    return 'Запит на передачу надіслано: $name.';
  }

  @override
  String get transferCreateFailed =>
      'Не вдалося створити передачу. Можливо, запит на цей інструмент уже є.';

  @override
  String get transferActionFailed =>
      'Не вдалося виконати дію. Можливо, передачу вже опрацьовано.';

  @override
  String get incoming => 'Вхідні';

  @override
  String get outgoing => 'Мої запити';

  @override
  String get noIncoming => 'Немає вхідних запитів.';

  @override
  String get noOutgoing => 'Ви ще нічого не передавали.';

  @override
  String fromUser(String name) {
    return 'Від: $name';
  }

  @override
  String toUser(String name) {
    return 'Кому: $name';
  }

  @override
  String get accept => 'Прийняти';

  @override
  String get reject => 'Відхилити';

  @override
  String get cancelTransfer => 'Скасувати запит';

  @override
  String get transferAccepted => 'Передачу прийнято. Інструмент тепер ваш.';

  @override
  String get transferRejected => 'Передачу відхилено.';

  @override
  String get transferCancelled => 'Запит скасовано.';

  @override
  String get unknownUser => 'Невідомий користувач';

  @override
  String get statusPending => 'Очікує';

  @override
  String get statusAccepted => 'Прийнято';

  @override
  String get statusRejected => 'Відхилено';

  @override
  String get statusCancelled => 'Скасовано';

  @override
  String get statusUnknown => 'Невідомо';

  @override
  String get menuHistory => 'Історія дій';

  @override
  String get noHistory => 'Історія порожня.';

  @override
  String historyShowMore(String left) {
    return 'Показати ще (лишилось $left)';
  }

  @override
  String get historyTook => 'Взято інструмент';

  @override
  String get historyReturned => 'Повернено інструмент';

  @override
  String get historySent => 'Надіслано передачу';

  @override
  String get historyReceived => 'Отримано передачу';

  @override
  String get historyVehicleTook => 'Взято транспорт';

  @override
  String get historyVehicleReturned => 'Повернено транспорт';

  @override
  String get historyVehicleSent => 'Надіслано передачу транспорту';

  @override
  String get historyVehicleReceived => 'Отримано передачу транспорту';

  @override
  String get takeTitle => 'Взяти інструмент';

  @override
  String get returnTitle => 'Повернути інструмент';

  @override
  String get captureHint =>
      'Сфотографуйте інструмент або оберіть фото з галереї. Можна додати кілька фото.';

  @override
  String get camera => 'Камера';

  @override
  String get gallery => 'Галерея';

  @override
  String get takePhotoFirst => 'Спершу зробіть фото інструмента.';

  @override
  String get photoTooSmall => 'Знімок замалий. Перезніміть.';

  @override
  String get photoTooDark => 'Знімок темний. Перезніміть зі світлом.';

  @override
  String get photoBlurry => 'Знімок розмитий. Перезніміть.';

  @override
  String get evidenceTitle => 'Фото для підтвердження';

  @override
  String get evidenceConfirm => 'Підтвердити';

  @override
  String get takeAllPhotos => 'Зробіть усі потрібні фото.';

  @override
  String get enterUsage => 'Введіть пробіг або мотогодини числом.';

  @override
  String get usageLabel => 'Пробіг (км) або мотогодини';

  @override
  String get photoOfTool => 'Фото інструмента';

  @override
  String get sideFront => 'Спереду';

  @override
  String get sideBack => 'Ззаду';

  @override
  String get sideLeft => 'Зліва';

  @override
  String get sideRight => 'Справа';

  @override
  String get sideDashboard => 'Панель з пробігом';

  @override
  String get recognize => 'Розпізнати';

  @override
  String get removePhoto => 'Прибрати фото';

  @override
  String get stageLocation => 'Визначаємо місце…';

  @override
  String get stageSession => 'Готуємо сесію…';

  @override
  String stageUpload(String done, String total) {
    return 'Завантажуємо фото $done з $total…';
  }

  @override
  String get stageDetect => 'Розпізнаємо інструменти…';

  @override
  String get locationServiceOff =>
      'Геолокацію вимкнено. Увімкніть її, щоб визначити місце.';

  @override
  String get locationDenied =>
      'Немає дозволу на геолокацію. Надайте його в налаштуваннях застосунку.';

  @override
  String get locationUnavailable =>
      'Не вдалося визначити місце. Спробуйте ще раз.';

  @override
  String get noLocationNearby =>
      'Поруч немає жодної локації компанії (у радіусі 50 м).';

  @override
  String nearestLocationDistance(String name, String meters) {
    return 'Найближча локація — «$name», за $meters м від вас.';
  }

  @override
  String gpsAccuracy(String meters) {
    return 'Точність геопозиції: ±$meters м.';
  }

  @override
  String get gpsAccuracyUnknown => 'Точність геопозиції невідома.';

  @override
  String get noActiveLocations => 'У компанії немає жодної активної локації.';

  @override
  String get refreshLocation => 'Оновити геопозицію';

  @override
  String locationFoundNearby(String name) {
    return 'Тепер ви поруч із локацією «$name». Можна продовжувати.';
  }

  @override
  String get photoUploadFailed => 'Не вдалося завантажити фото.';

  @override
  String get detectionFailed => 'Не вдалося розпізнати фото. Спробуйте ще раз.';

  @override
  String get nothingDetected =>
      'На фото не розпізнано жодного інструменту. Спробуйте інше фото або оберіть вручну.';

  @override
  String get detectionLimitReached =>
      'Денний ліміт розпізнавань вичерпано. Оберіть інструмент вручну.';

  @override
  String get stageDetectWaiting =>
      'Розпізнаємо… зазвичай до хвилини. Можна вийти з екрана — результат збережеться й прийде сповіщенням.';

  @override
  String get detectionTakesLong =>
      'Розпізнавання триває довше звичайного. Результат прийде сповіщенням, або оберіть інструмент вручну.';

  @override
  String get cancelDetection => 'Скасувати';

  @override
  String get detectionCancelled =>
      'Розпізнавання скасовано. Можна зняти ще раз або обрати вручну.';

  @override
  String get detectionDraftMissing =>
      'Результат цієї зйомки на телефоні не знайдено. Почніть зйомку ще раз.';

  @override
  String get detectionResumeTitle => 'Результат розпізнавання';

  @override
  String get toHome => 'На головну';

  @override
  String get cameraFailed => 'Не вдалося відкрити камеру або галерею.';

  @override
  String get confirmTitle => 'Підтвердження';

  @override
  String atLocation(String name) {
    return 'Локація: $name';
  }

  @override
  String get toolType => 'Тип';

  @override
  String get brand => 'Бренд';

  @override
  String get model => 'Модель';

  @override
  String get tool => 'Інструмент';

  @override
  String get any => 'Будь-який';

  @override
  String get noMatchingTools => 'Немає відповідних інструментів.';

  @override
  String confidence(String percent) {
    return 'Впевненість: $percent%';
  }

  @override
  String get redFlagged => 'Розпізнавання сумнівне — перевірте вибір.';

  @override
  String get setDeadline => 'Встановити термін повернення';

  @override
  String get removeItem => 'Прибрати';

  @override
  String get confirm => 'Підтвердити';

  @override
  String get chooseToolForEach => 'Оберіть інструмент у кожній картці.';

  @override
  String get duplicateTool => 'Один інструмент обрано двічі.';

  @override
  String get noActiveAssignment =>
      'Для обраного інструмента немає активного взяття.';

  @override
  String get confirmFailed => 'Не вдалося зберегти. Спробуйте ще раз.';

  @override
  String get takeDone => 'Інструменти взято.';

  @override
  String get returnDone => 'Інструменти повернено.';

  @override
  String get menuMap => 'Карта';

  @override
  String get mapSearchHint => 'Локація або адреса';

  @override
  String get mapSearchAddress => 'Шукати за адресою';

  @override
  String get mapNoLocationMatch =>
      'Серед локацій немає. Натисніть пошук, щоб знайти за адресою.';

  @override
  String get mapAddressNotFound =>
      'Адресу не знайдено. Уточніть місто або вулицю.';

  @override
  String get mapAddressFailed => 'Не вдалося знайти адресу. Спробуйте ще раз.';

  @override
  String get mapClearSearch => 'Очистити пошук';

  @override
  String get mapList => 'Список локацій';

  @override
  String get mapMyPosition => 'Моє місце';

  @override
  String get mapCloseCard => 'Закрити';

  @override
  String get mapNoLocations => 'У компанії ще немає локацій.';

  @override
  String get mapNothingFound => 'Нічого не знайдено.';

  @override
  String mapDistance(String distance) {
    return 'Відстань: $distance';
  }

  @override
  String mapToolsHere(String count) {
    return 'Інструментів на локації: $count';
  }

  @override
  String get mapWithinRange =>
      'Ви поруч — тут можна взяти або повернути інструмент.';

  @override
  String get damaged => 'Інструмент пошкоджено';

  @override
  String get damageNote => 'Що саме пошкоджено';

  @override
  String get damageNoteRequired => 'Опишіть пошкодження інструмента.';

  @override
  String get damageHint =>
      'Адміністратор побачить опис і вирішить щодо компенсації.';

  @override
  String get damagePhotoAdd => 'Сфотографувати пошкодження';

  @override
  String get damagePhotoRetake => 'Перезняти';

  @override
  String get damagePhotoRemove => 'Прибрати фото';

  @override
  String get damagePhotoFailed =>
      'Інструмент повернено, але фото пошкодження не надіслалось.';

  @override
  String get historyReturnedDamaged => 'Повернено з пошкодженням';

  @override
  String get historyCancelled => 'Скасовано';

  @override
  String cancelReasonLine(String reason) {
    return 'Причина: $reason';
  }

  @override
  String damageLine(String note) {
    return 'Пошкодження: $note';
  }

  @override
  String get menuLiability => 'Матеріальна відповідальність';

  @override
  String get noLiabilities => 'Заборгованостей немає.';

  @override
  String debtTotal(String amount) {
    return 'До відшкодування: $amount';
  }

  @override
  String get liabilityDamaged => 'Борг за пошкодження';

  @override
  String get liabilityLost => 'Борг за втрату';

  @override
  String get liabilityPending => 'Квитанція на розгляді';

  @override
  String get liabilityRejected => 'Квитанцію відхилено';

  @override
  String get liabilityPaid => 'Відшкодовано';

  @override
  String get liabilityWrittenOff => 'Списано';

  @override
  String adminNote(String note) {
    return 'Адміністратор: $note';
  }

  @override
  String get receiptChooseFile => 'Вибрати файл';

  @override
  String receiptAttached(String name) {
    return 'Файл: $name';
  }

  @override
  String get receiptDescription => 'Опис';

  @override
  String get receiptSend => 'Відправити';

  @override
  String get receiptSent => 'Квитанцію надіслано.';

  @override
  String receiptSentAt(String date) {
    return 'Надіслано $date';
  }

  @override
  String get receiptIncomplete => 'Додайте файл квитанції та опис.';

  @override
  String get receiptWrongType => 'Підходять лише фото та PDF.';

  @override
  String get receiptTooLarge => 'Файл більший за 10 МБ.';

  @override
  String get receiptSendFailed => 'Не вдалося надіслати квитанцію.';

  @override
  String get notifications => 'Сповіщення';

  @override
  String get notificationsWithCount => 'Сповіщення: нових немає';

  @override
  String get notificationsWithCount2 => 'нове';

  @override
  String get notificationsWithCount3 => 'нові';

  @override
  String get notificationsWithCount4 => 'нових';

  @override
  String notificationsWithCount5(String count, String word) {
    return 'Сповіщення: $count $word';
  }

  @override
  String get noNotifications => 'Сповіщень немає.';

  @override
  String noticeDebt(String amount) {
    return 'Нараховано борг: $amount';
  }

  @override
  String get noticeDebtHint => 'Відкрийте, щоб надіслати квитанцію.';

  @override
  String get noticeReceiptAccepted => 'Квитанцію прийнято';

  @override
  String get noticeReceiptRejected => 'Квитанцію відхилено';

  @override
  String get noticeToolTransfer => 'Вам передають інструмент';

  @override
  String get noticeVehicleTransfer => 'Вам передають транспорт';

  @override
  String get noticeRespond => 'Прийміть або відхиліть передачу.';

  @override
  String get menuVehicles => 'Транспорт';

  @override
  String get vehiclesMine => 'Мій транспорт';

  @override
  String get unknownVehicle => 'Транспорт';

  @override
  String get noPlate => 'Без номера';

  @override
  String get noVehicles => 'У вас немає взятого транспорту.';

  @override
  String get vehicleTake => 'Взяти транспорт';

  @override
  String get vehicleTakeConfirm => 'Взяти';

  @override
  String get vehicleTakeWhere => 'Де берете';

  @override
  String get vehicleTaken => 'Транспорт узято.';

  @override
  String get vehicleTakeFailed =>
      'Не вдалося взяти транспорт. Можливо, він уже зайнятий.';

  @override
  String get vehicleReturn => 'Повернути';

  @override
  String get vehicleReturnWhere => 'Куди повертаєте?';

  @override
  String get vehicleReturned => 'Транспорт повернено.';

  @override
  String get vehicleReturnFailed => 'Не вдалося повернути транспорт.';

  @override
  String get vehicleTransferAccepted =>
      'Передачу прийнято. Транспорт тепер ваш.';

  @override
  String get nearestMark => '(найближча)';

  @override
  String get plateSearch => 'Номерний знак';

  @override
  String get plateSearchHint => 'Наприклад: 1247';

  @override
  String get plateSearchStart =>
      'Введіть щонайменше два символи номера або VIN.';

  @override
  String get plateSearchEmpty => 'Транспорт із таким номером не знайдено.';

  @override
  String get fuelLogs => 'Заправки';

  @override
  String get noFuelLogs => 'Ви ще не додавали заправок.';

  @override
  String get fuelAdd => 'Заправка';

  @override
  String get fuelKindLabel => 'Вид пального';

  @override
  String get fuelLiters => 'Літри';

  @override
  String get fuelAmount => 'Сума, грн';

  @override
  String get fuelUsage => 'Пробіг або мотогодини (необов\'язково)';

  @override
  String get fuelUsageInvalid => 'Введіть ціле число';

  @override
  String get fuelNumberRequired => 'Введіть число більше нуля';

  @override
  String get note => 'Примітка';

  @override
  String get fuelReceipt => 'Фото чека (обов\'язково)';

  @override
  String get fuelReceiptRequired => 'Додайте фото чека.';

  @override
  String get fuelSubmit => 'Зберегти заправку';

  @override
  String get fuelSaved => 'Заправку збережено. Вона чекає підтвердження.';

  @override
  String get fuelLogFailed => 'Не вдалося зберегти заправку.';

  @override
  String get fuelApprovalNote =>
      'Заправку враховують у витратах після підтвердження адміністратором.';

  @override
  String get fuelPending => 'Очікує';

  @override
  String get fuelApproved => 'Підтверджено';

  @override
  String get fuelRejected => 'Відхилено';

  @override
  String get fuelKind => 'Дизель';

  @override
  String get fuelKind2 => 'Бензин';

  @override
  String get fuelKind3 => 'Газ';

  @override
  String get fuelKind4 => 'Електрика';

  @override
  String get reminderTitle => 'Час повертати інструмент';

  @override
  String reminderBody(String tool, String due) {
    return '$tool: повернути до $due.';
  }

  @override
  String get menuQueue => 'Черга дій';

  @override
  String get queueEmpty => 'Усі дії відправлено.';

  @override
  String get queuePending => 'Чекають на відправлення';

  @override
  String get queueFailed => 'Не пройшли';

  @override
  String get queueSync => 'Синхронізувати';

  @override
  String get queueDismiss => 'Прибрати';

  @override
  String queueSyncedAt(String date) {
    return 'Оновлено $date';
  }

  @override
  String bannerPending(String count) {
    return 'Не відправлено дій: $count';
  }

  @override
  String bannerFailed(String count) {
    return 'Не пройшли дії: $count';
  }

  @override
  String get bannerOffline => 'Немає зв\'язку. Показано збережені дані.';

  @override
  String bannerSession(String date) {
    return 'Сесія діє до $date. Підтвердьте особу й підключіться до інтернету.';
  }

  @override
  String get bannerConfirmIdentity => 'Підтвердити';

  @override
  String get sessionReminderTitle => 'Підтвердьте вхід у ToolSnap';

  @override
  String sessionReminderBody(String date) {
    return 'Сесія закінчиться $date. Відкрийте застосунок з інтернетом.';
  }

  @override
  String get logoutPendingTitle => 'Є невідправлені дії';

  @override
  String logoutPendingText(String count) {
    return 'Дій у черзі: $count. Вони залишаться на телефоні й відправляться після вашого наступного входу.';
  }

  @override
  String get actionTake => 'Взяти';

  @override
  String get actionReturn => 'Повернути';

  @override
  String get actionTransfer => 'Передати';

  @override
  String get actionReceipt => 'Квитанція про відшкодування';

  @override
  String get chooseManually => 'Обрати вручну';

  @override
  String get manualItem => 'Інструмент';

  @override
  String get manualHint =>
      'Без розпізнавання: оберіть тип і конкретний інструмент.';

  @override
  String get addAnotherTool => 'Додати ще інструмент';

  @override
  String get menuWorkTime => 'Робочий час';

  @override
  String get shiftStart => 'Почати зміну';

  @override
  String get shiftEnd => 'Закінчити зміну';

  @override
  String get breakStart => 'Почати перерву';

  @override
  String get breakEnd => 'Закінчити перерву';

  @override
  String get shiftNotStarted => 'Зміну не розпочато';

  @override
  String get shiftOnBreak => 'Перерва';

  @override
  String shiftSince(String time, String place) {
    return 'На зміні з $time · $place';
  }

  @override
  String get shiftChooseLocation => 'Об\'єкт';

  @override
  String get shiftNoLocations => 'У компанії ще немає об\'єктів.';

  @override
  String get shiftEndConfirm =>
      'Закінчити зміну? Час кінця запишеться зараз; виправити його зможе лише адміністратор.';

  @override
  String get shiftWorked => 'Відпрацьовано';

  @override
  String get shiftMonthTotal => 'За цей місяць';

  @override
  String get shiftsEmpty => 'Змін ще не було.';

  @override
  String get shiftPending => 'чекає відправлення';

  @override
  String get shiftForgotten => 'забута — адміністратор закриє';

  @override
  String get shiftOpen => 'триває';

  @override
  String get myTimesheet => 'Мій табель';

  @override
  String get shiftLocationHint =>
      'Координати записуються лише в мить позначки, якщо дозволено геолокацію.';

  @override
  String shiftBreaks(String count) {
    return 'перерв: $count';
  }

  @override
  String get menuWorkReports => 'Фотозвіти';

  @override
  String get reportNew => 'Новий звіт';

  @override
  String get reportNote => 'Що зроблено';

  @override
  String get reportNoteHint => 'Напр.: змонтовано 12 м кабелю';

  @override
  String get reportPhotos => 'Фото (від 1 до 10)';

  @override
  String get reportAddCamera => 'Камера';

  @override
  String get reportAddGallery => 'Галерея';

  @override
  String get reportTools => 'Інструмент, яким працювали';

  @override
  String get reportSend => 'Надіслати звіт';

  @override
  String get reportSent =>
      'Звіт збережено: він піде на сервер, щойно буде зв\'язок.';

  @override
  String get reportNeedPhoto => 'Додайте хоча б одне фото.';

  @override
  String get reportNeedNote => 'Опишіть виконану роботу.';

  @override
  String get reportsEmpty => 'Звітів ще немає.';

  @override
  String get reportSubmitted => 'Надіслано';

  @override
  String get reportAccepted => 'Прийнято';

  @override
  String get reportNeedsInfo => 'Потрібні уточнення';

  @override
  String get reportPending => 'Чекає відправлення';

  @override
  String get reportAnswer => 'Відповісти';

  @override
  String get reportAnswerHint => 'Ваша відповідь адміністратору';

  @override
  String reportPhotoCount(String count) {
    return 'фото: $count';
  }

  @override
  String get reportLabel => 'Фотозвіт';

  @override
  String get reportCommentLabel => 'Коментар до звіту';

  @override
  String get menuRentals => 'Оренда';

  @override
  String get rentalsEmpty => 'Відкритих оренд немає.';

  @override
  String get rentalHandover => 'Видати клієнту';

  @override
  String get rentalReturn => 'Прийняти';

  @override
  String get rentalHanded => 'видано';

  @override
  String get rentalReturned => 'повернуто';

  @override
  String get rentalWaiting => 'чекає видачі';

  @override
  String get rentalOverdue => 'прострочено';

  @override
  String rentalDue(String date) {
    return 'повернути до $date';
  }

  @override
  String get rentalDamaged => 'Пошкоджено';

  @override
  String get rentalDamageNote => 'Що пошкоджено';

  @override
  String get rentalPhotoHint => 'Сфотографуйте стан інструменту.';

  @override
  String get rentalTakePhoto => 'Зробити фото';

  @override
  String get rentalRetakePhoto => 'Перезняти';

  @override
  String get rentalNeedNote => 'Опишіть пошкодження.';

  @override
  String get menuSubscription => 'Підписка';

  @override
  String get menuTour => 'Інструктаж';

  @override
  String get demoBanner =>
      'Демо-режим: приклади даних, усе лише на цьому телефоні.';

  @override
  String get demoPay => 'Оплатити';

  @override
  String get demoPayHint => 'Після оплати з\'являться ваші справжні дані.';

  @override
  String get subscriptionTitle => 'Підписка';

  @override
  String get subscriptionDemo =>
      'Ви користуєтесь демо: приклади даних лише на телефоні. Оплатіть підписку, щоб вести справжній облік, додавати працівників і відкрити панель адміністратора.';

  @override
  String subscriptionActive(String date) {
    return 'Оплачено до $date.';
  }

  @override
  String subscriptionGrace(String date) {
    return 'Період закінчився. Ще до $date усе працює повністю, потім доступ буде обмежено.';
  }

  @override
  String get subscriptionRestricted =>
      'Доступ обмежено: можна переглядати дані й повертати інструмент. Нові видачі, передачі та зміни в панелі — після оплати. Ваші дані збережено.';

  @override
  String get subscriptionWorkerHint =>
      'Підписку оплачує замовник. Зверніться до нього.';

  @override
  String get planName => 'Місяць';

  @override
  String get planName2 => 'Квартал';

  @override
  String get planName3 => 'Рік';

  @override
  String get pay => 'Оплатити';

  @override
  String get paymentFailed =>
      'Оплата не пройшла або недоступна. Гроші не списано.';

  @override
  String get paymentDone => 'Оплачено';

  @override
  String get paymentDoneTitle => 'Дякуємо, підписку оплачено';

  @override
  String get adminPanel => 'Панель адміністратора';

  @override
  String get menuAdminLogin => 'Вхід у панель';

  @override
  String get adminLoginIntro =>
      'Панель показує код. Введіть його тут, перевірте, звідки запит, і підтвердіть: панель відкриється сама.';

  @override
  String get adminLoginCode => 'Код із панелі';

  @override
  String get adminLoginCodeHint => 'Код складається з шести цифр.';

  @override
  String get adminLoginFind => 'Знайти запит';

  @override
  String get adminLoginRequest => 'Хтось просить вхід у панель';

  @override
  String adminLoginBrowser(String browser) {
    return 'Браузер: $browser';
  }

  @override
  String adminLoginWhen(String date) {
    return 'Запит надіслано: $date';
  }

  @override
  String get adminLoginWarning =>
      'Підтверджуйте, лише якщо це ви щойно відкрили панель.';

  @override
  String get adminLoginApprove => 'Підтвердити вхід';

  @override
  String get adminLoginDeny => 'Відхилити';

  @override
  String get adminLoginApproved =>
      'Вхід підтверджено. Панель відкриється сама.';

  @override
  String get adminLoginDenied => 'Вхід відхилено.';

  @override
  String get adminLoginNotFound =>
      'Такого коду немає або він уже прострочений (код діє дві хвилини).';

  @override
  String get adminLoginPayFirst =>
      'Панель відкривається після оплати підписки.';

  @override
  String get adminLoginForbidden =>
      'Підтверджувати вхід може лише замовник чи адміністратор.';

  @override
  String get adminLoginTooMany => 'Забагато спроб. Спробуйте за кілька хвилин.';

  @override
  String get adminPanelHow =>
      'Відкрийте цю адресу в браузері на комп\'ютері й натисніть «Увійти через застосунок». Тут, у меню «Вхід у панель», введіть код з екрана й підтвердіть. У розділі «Люди» додавайте працівників: вони отримають логін і тимчасовий пароль.';

  @override
  String get adminPanelNoUrl =>
      'Адресу панелі повідомить той, хто налаштував сервер.';

  @override
  String get bannerSubscriptionEnds =>
      'Підписка закінчується сьогодні. Продовжіть її.';

  @override
  String bannerSubscriptionEnds2(String days) {
    return 'Підписка закінчується через $days дн. Продовжіть її.';
  }

  @override
  String bannerGrace(String date) {
    return 'Підписка закінчилась. Усе працює до $date, далі доступ буде обмежено.';
  }

  @override
  String get bannerRestricted =>
      'Доступ обмежено: перегляд і повернення. Оплатіть, щоб продовжити.';

  @override
  String get bannerRestrictedWorker =>
      'Доступ обмежено: перегляд і повернення. Підписку оплачує замовник.';

  @override
  String get restrictedHint =>
      'Нові видачі й передачі недоступні, доки не оплачено підписку.';

  @override
  String get appIconTitle => 'Піктограма застосунку';

  @override
  String get appIconIntro =>
      'Оберіть вигляд піктограми на екрані телефона. Вибір зберігається на телефоні, інтернет не потрібен.';

  @override
  String get appIconWarning =>
      'Лаунчер може оновити піктограму із затримкою, а застосунок на мить закритися. Якщо піктограма не змінилась, зачекайте або перезапустіть головний екран.';

  @override
  String get appIconConfirmTitle => 'Змінити піктограму?';

  @override
  String get appIconApply => 'Змінити';

  @override
  String get appIconChanged => 'Піктограму змінено';

  @override
  String get appIconFailed => 'Не вдалося змінити піктограму';

  @override
  String get appIconUnsupported =>
      'На цьому пристрої вибір піктограми недоступний.';

  @override
  String get appIconName => 'Темна';

  @override
  String get appIconName2 => 'Світла';

  @override
  String get appIconName3 => 'Одноколірна';

  @override
  String get appIconName4 => 'Основна';

  @override
  String get tourTitle => 'Як користуватись ToolSnap';

  @override
  String get tourSkip => 'Пропустити';

  @override
  String get tourNext => 'Далі';

  @override
  String get tourDone => 'Зрозуміло';

  @override
  String get tourSteps => 'Це демо';

  @override
  String get tourSteps2 =>
      'Ви бачите приклади: інструменти, транспорт, борги. Усе, що ви тут робите, лишається на телефоні й нікуди не надсилається.';

  @override
  String get tourSteps3 => 'Взяти інструмент';

  @override
  String get tourSteps4 =>
      'Натисніть «Взяти інструмент», сфотографуйте його. Застосунок розпізнає тип і модель, а ви оберете конкретний екземпляр і за потреби термін повернення. У демо розпізнавання — готовий приклад.';

  @override
  String get tourSteps5 => 'Повернути інструмент';

  @override
  String get tourSteps6 =>
      'Натисніть «Повернути інструмент» і сфотографуйте. Якщо інструмент пошкоджено, увімкніть позначку й опишіть, що сталося — рішення ухвалить адміністратор.';

  @override
  String get tourSteps7 => 'Передати колезі';

  @override
  String get tourSteps8 =>
      'Відкрийте «Мої інструменти», оберіть інструмент і «Передати». Колега побачить запит у «Передачах» і прийме його або відхилить.';

  @override
  String get tourSteps9 => 'Транспорт і заправки';

  @override
  String get tourSteps10 =>
      'У «Транспорті» беріть техніку за номером, повертайте її та вносьте заправки з фото чека.';

  @override
  String get tourSteps11 => 'Без інтернету';

  @override
  String get tourSteps12 =>
      'Усе, що ви робите без зв\'язку, зберігається й відправляється, щойно інтернет з\'явиться. Подивитись або прибрати невдалі дії можна в «Черзі дій».';

  @override
  String get tourSteps13 => 'Далі — справжній облік';

  @override
  String get tourSteps14 =>
      'Коли будете готові, оплатіть підписку в розділі «Підписка». Демо зміниться вашими даними, а в профілі з\'явиться адреса панелі адміністратора. Цей інструктаж можна відкрити знову в меню.';

  @override
  String get roleTitle => 'Замовник';

  @override
  String get roleTitle2 => 'Адміністратор';

  @override
  String get roleTitle3 => 'Працівник';

  @override
  String get languageTitle => 'Мова';

  @override
  String get errorPhotoRequired => 'Додайте фото: без нього дію не приймаємо.';

  @override
  String get errorPhotoForeign => 'Ці фото зробив інший користувач.';

  @override
  String get errorPhotoUsed => 'Ці фото вже використані для іншої дії.';

  @override
  String get errorUsageRequired => 'Введіть пробіг або мотогодини.';

  @override
  String get errorToolAlreadyTaken => 'Інструмент уже взято.';

  @override
  String get errorToolRented => 'Інструмент в оренді в клієнта.';

  @override
  String get errorToolUnavailable =>
      'Інструмент втрачено або він на обслуговуванні.';

  @override
  String get errorToolReturned => 'Інструмент уже повернуто.';

  @override
  String get errorTransferClosed =>
      'Це вже повернуто: прийняти передачу не можна.';

  @override
  String get errorTransferDone => 'Передачу вже опрацьовано або скасовано.';

  @override
  String get errorVehicleTaken => 'Техніку вже взято.';

  @override
  String durationMinutes(String minutes) {
    return '$minutes хв';
  }

  @override
  String durationHours(String hours) {
    return '$hours год';
  }

  @override
  String durationBoth(String hours, String minutes) {
    return '$hours год $minutes хв';
  }

  @override
  String meters(String value) {
    return '$value м';
  }

  @override
  String kilometers(String value) {
    return '$value км';
  }

  @override
  String litres(String value) {
    return '$value л';
  }

  @override
  String get deadlineChannel => 'Терміни повернення';

  @override
  String get deadlineChannelHint => 'Нагадування про повернення інструменту';

  @override
  String priceAmount(String value) {
    return '$value грн';
  }

  @override
  String get menuWork => 'Робота';

  @override
  String get menuHistoryDebts => 'Історія та борги';

  @override
  String get tabTools => 'Інструменти';

  @override
  String get tabHistory => 'Історія';

  @override
  String get tabDebts => 'Борги';

  @override
  String get headerColor => 'Колір шапки';

  @override
  String get headerColorDefault => 'Стандартний';

  @override
  String get reportDamage => 'Повідомити про пошкодження';

  @override
  String get damagePhotoRequired => 'Зробіть фото пошкодження.';

  @override
  String get damageSent => 'Репорт збережено.';

  @override
  String get damageKnown => 'Працівник знав про пошкодження';

  @override
  String get damageType => 'Тип';

  @override
  String get damagePlace => 'Місце';

  @override
  String get severityTitle => 'Критичність';

  @override
  String get damageSend => 'Надіслати репорт';

  @override
  String get damagedWarningTitle => 'Є пошкодження';

  @override
  String get continueTaking => 'Продовжити взяття';

  @override
  String get lastHolders => 'Останні, хто тримав';

  @override
  String get severityMinor => 'Дрібне, працює';

  @override
  String get severityPartial => 'Працює частково';

  @override
  String get severityBroken => 'Не працює';

  @override
  String get typeFailure => 'Несправність';

  @override
  String get typeAccident => 'ДТП';

  @override
  String get typeEngine => 'Двигун';

  @override
  String get typeTires => 'Шини';

  @override
  String get typeOther => 'Інше';

  @override
  String get vehicleDebt => 'Борг за техніку';

  @override
  String get addInvoice => 'Додати рахунок за ремонт';

  @override
  String get invoiceAdded => 'Рахунок додано.';

  @override
  String get myReports => 'Мої репорти';

  @override
  String get noticeReportConfirmed => 'Репорт про пошкодження підтверджено';

  @override
  String get noticeReportRejected => 'Репорт про пошкодження відхилено';

  @override
  String get paidMark => 'Сплачено';

  @override
  String get takeShot => 'Зробити знімок';

  @override
  String get editSent => 'Зміни надіслано.';

  @override
  String get editShift => 'Виправити зміну';

  @override
  String get addShift => 'Додати зміну';

  @override
  String get editReport => 'Редагувати звіт';

  @override
  String get confirmEdits => 'Підтвердіть ваші редагування';

  @override
  String get confirmEditsHint => 'Без підтвердження нічого не надсилається.';

  @override
  String get editReason => 'Причина';

  @override
  String get editReasonRequired => 'Вкажіть причину.';

  @override
  String get shiftFrom => 'Початок';

  @override
  String get shiftTo => 'Кінець';

  @override
  String get breakFrom => 'Початок перерви';

  @override
  String get breakTo => 'Кінець перерви';

  @override
  String get savePlain => 'Зберегти';

  @override
  String get markManual => 'додано вручну';

  @override
  String get markEdited => 'змінено';

  @override
  String get markRevised => 'відредаговано';

  @override
  String get addPhotoLabel => 'Додати фото';

  @override
  String editDrafted(String date) {
    return 'Без зв\'язку: чернетку збережено. Підтвердіть до $date.';
  }

  @override
  String editDeadline(String date) {
    return 'Крайній термін: $date';
  }

  @override
  String removePhotoNumber(String number) {
    return 'Прибрати фото $number';
  }
}
