// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Ukrainian (`uk`).
class AppLocalizationsUk extends AppLocalizations {
  AppLocalizationsUk([String locale = 'uk']) : super(locale);

  @override
  String get damagePhotoLabel => 'Фото пошкодження';

  @override
  String get ok => 'Гаразд';

  @override
  String get noConnection =>
      'Немає зв\'язку з сервером. Перевірте інтернет і спробуйте ще раз.';

  @override
  String get requestFailed => 'Не вдалося виконати запит. Спробуйте ще раз.';

  @override
  String get notSavedOnPhone =>
      'Дію не записано: на телефоні бракує місця. Звільніть його й спробуйте ще раз.';

  @override
  String get startupFailed => 'Не вдалося відкрити дані на телефоні';

  @override
  String get startupFailedHint =>
      'Невідправлені дії й фото лишаються на телефоні. Спробуйте ще раз або перезапустіть телефон.';

  @override
  String get startOver => 'Почати заново';

  @override
  String get startOverText =>
      'Доведеться ввійти знову, а дії, які ще не відправлено, буде втрачено. Робіть це, лише якщо перезапуск телефона не допоміг.';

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
  String get registerTitle => 'Реєстрація власника компанії';

  @override
  String get registerHint =>
      'Буде створено окрему компанію. Працівникам реєструватися не треба: логін і пароль їм видає власник компанії.';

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
  String get passwordTooShort =>
      'Щонайменше 8 символів, велика й мала латинські літери та цифра';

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
  String get transferTitle => 'Передача інструмента';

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
      'Сфотографуйте інструмент камерою. Можна зробити кілька фото.';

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
      'На фото не розпізнано жодного інструмента. Спробуйте інше фото або оберіть вручну.';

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
  String get photoUnsupported =>
      'Цей файл не підходить: потрібне фото JPEG, PNG або WebP до 10 МБ.';

  @override
  String get photosCut => 'Забагато фото: решту не додано.';

  @override
  String get invoiceKept =>
      'Немає зв\'язку. Фото рахунка збережено: торкніться значка ще раз, коли з\'явиться мережа.';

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
  String get damageNoteRequired => 'Опишіть пошкодження.';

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
  String get menuVehicles => 'Техніка';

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
  String get fuelAmount => 'Сума, ₴';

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
  String get queueResend => 'Надіслати ще раз';

  @override
  String get queueDismissTitle => 'Прибрати дію?';

  @override
  String get queueDismissText =>
      'Її дані й фото буде стерто з телефона. Сервер цю дію не прийняв, тож зробити її доведеться знову.';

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
      'Закінчити зміну? Час кінця запишеться зараз; пізніше її можна виправити в табелі.';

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
  String get menuPhotoChecks => 'Перевірки фото';

  @override
  String get photoChecksHint =>
      'ШІ звіряє фото взяття й повернення. Рішення не змінює ні статусу інструмента, ні боргу.';

  @override
  String get photoChecksEmpty => 'Рішення нічого не чекає.';

  @override
  String get photoCheckMismatch => 'Інший інструмент';

  @override
  String get photoCheckDamaged => 'Можливе пошкодження';

  @override
  String photoCheckSeen(String seen) {
    return 'На фото: $seen';
  }

  @override
  String get photoCheckTake => 'Узято';

  @override
  String get photoCheckReturn => 'Повернуто';

  @override
  String get photoCheckAccept => 'Прийнято';

  @override
  String get photoCheckBefore => 'Попереднє фото';

  @override
  String get photoCheckAfter => 'Фото цієї дії';

  @override
  String get photoCheckNoPrevious => 'Попереднього фото немає.';

  @override
  String get photoCheckNoPhoto => 'Фото недоступне';

  @override
  String get photoCheckNote => 'Примітка (необов\'язково)';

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
  String get rentalPhotoHint => 'Сфотографуйте стан інструмента.';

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
      'Підписку оплачує власник компанії. Зверніться до нього.';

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
      'Підтверджувати вхід може лише власник компанії чи адміністратор.';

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
      'Доступ обмежено: перегляд і повернення. Підписку оплачує власник компанії.';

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
      'У розділі «Техніка» беріть техніку за номером, повертайте її та вносьте заправки з фото чека.';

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
  String get roleTitle => 'Власник компанії';

  @override
  String get roleTitle2 => 'Адміністратор';

  @override
  String get roleTitle3 => 'Працівник';

  @override
  String get roleTitle4 => 'Розробник застосунку';

  @override
  String get languageTitle => 'Мова';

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
  String get deadlineChannelHint => 'Нагадування про повернення інструмента';

  @override
  String priceAmount(String value) {
    return '$value ₴';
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
  String get conditionAdminsTold =>
      'Адміністратор отримає сповіщення, що ви її берете.';

  @override
  String get conditionNoReason =>
      'Причину не вказано. Уточніть в адміністратора.';

  @override
  String get vehicleWrittenOff => 'Списана: взяти не можна';

  @override
  String get vehicleInService => 'Техніка на ТО';

  @override
  String get vehicleInRepair => 'Техніка в ремонті';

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
  String get noticeCriticalTool => 'Інструмент не працює';

  @override
  String get noticeCriticalVehicle => 'Критична несправність техніки';

  @override
  String get paidMark => 'Сплачено';

  @override
  String genericModel(String name) {
    return '$name, модель не вказано';
  }

  @override
  String get genericBrand => 'Без бренду';

  @override
  String get decimalMark => ',';

  @override
  String get homeHello => 'Вітаємо!';

  @override
  String get homeHeld => 'На руках';

  @override
  String get homeOverdue => 'Прострочено';

  @override
  String get homeTransfers => 'Запити';

  @override
  String get homeRecent => 'Останні події';

  @override
  String get whereTitle => 'Де інструмент';

  @override
  String get whereHint => 'Хто тримає й коли звільниться';

  @override
  String get whereSearch => 'Інструмент, номер, людина або об\'єкт';

  @override
  String get whereNothing => 'Нічого не знайдено';

  @override
  String get whereUnknown => 'Такого інструмента у вашій компанії немає';

  @override
  String get whereFree => 'Вільний';

  @override
  String get whereService => 'На обслуговуванні';

  @override
  String get whereLost => 'Втрачений';

  @override
  String get whereWrittenOff => 'Списаний';

  @override
  String get whereNoTerm => 'Термін повернення не вказано';

  @override
  String whereFreeAt(String place) {
    return 'Вільний · $place';
  }

  @override
  String get whereRentedOut => 'В оренді';

  @override
  String whereRented(String name) {
    return 'В оренді: $name';
  }

  @override
  String whereFreeOn(String date) {
    return 'Звільниться $date';
  }

  @override
  String whereLate(String date) {
    return 'Мали повернути $date';
  }

  @override
  String get qrScan => 'Сканувати QR';

  @override
  String get qrScanHint => 'Наліпка на інструменті: взяти або повернути';

  @override
  String get qrTorch => 'Ліхтарик';

  @override
  String get qrHint => 'Наведіть камеру на QR-наліпку інструмента';

  @override
  String get qrDenied =>
      'Немає доступу до камери. Дозвольте його в налаштуваннях телефона.';

  @override
  String get qrForeign => 'Це не наліпка ToolSnap';

  @override
  String get qrForget => 'Інший інструмент';

  @override
  String get qrNext => 'Далі';

  @override
  String get qrFound => 'Знайдено за наліпкою';

  @override
  String get knownToolHint =>
      'Інструмент уже відомий. Лишилося одне фото, розпізнавання не потрібне.';

  @override
  String get chosenFromCard => 'Вибрано з картки інструмента';

  @override
  String get showcaseTitle => 'Режим презентації';

  @override
  String get showcasePreparing => 'Готуємо приклади…';

  @override
  String get showcaseBanner => 'Презентація: дані вигадані';

  @override
  String get showcaseManage => 'Керувати';

  @override
  String get showcaseAbout =>
      'Застосунок покаже вигадану компанію: інструменти й техніку з фото, видачі, борги, оренду. Можна брати, повертати й передавати по-справжньому.';

  @override
  String get showcaseSafe =>
      'Ваші дані й невідправлені дії не змінюються. Потрібен зв\'язок. Перезапуск застосунку вимикає режим.';

  @override
  String get showcaseAs => 'Показувати від імені';

  @override
  String get showcaseReset => 'Скинути приклади';

  @override
  String get showcaseResetTitle => 'Скинути приклади?';

  @override
  String get showcaseResetText =>
      'Усе, що змінили під час показу, зникне. Справжніх даних це не стосується.';

  @override
  String get manualNeedsPhoto =>
      'Обрати вручну можна після фото: без нього дію не приймаємо.';

  @override
  String get notificationNew => 'Нове';

  @override
  String get homeAll => 'Уся історія';

  @override
  String get homeShiftOff => 'Зміну не розпочато';

  @override
  String get homeShiftOn => 'Зміна триває';

  @override
  String get confirmOther => 'Це інший інструмент';

  @override
  String get takeShot => 'Зробити знімок';

  @override
  String get shotFailed => 'Знімок не вдався. Спробуйте ще раз.';

  @override
  String get torchOn => 'Увімкнути ліхтарик';

  @override
  String get torchOff => 'Вимкнути ліхтарик';

  @override
  String get torchFailed => 'Ліхтарик недоступний.';

  @override
  String get retakeShot => 'Перезняти';

  @override
  String get keepShot => 'Залишити';

  @override
  String get rotatePhoneHint =>
      'Поверніть телефон горизонтально: контур стане більшим.';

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
  String get breakIncomplete => 'Вкажіть і початок, і кінець перерви.';

  @override
  String get editDiscardTitle => 'Прибрати правку?';

  @override
  String get editDiscardText => 'Її текст і нові фото буде стерто з телефона.';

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

  @override
  String get err_access_code_invalid => 'Код неправильний або вже недійсний.';

  @override
  String get err_access_denied => 'Доступ заборонено';

  @override
  String get err_action_not_accepted => 'Сервер не прийняв дію.';

  @override
  String get err_action_type_already_exists => 'Такий запис уже є.';

  @override
  String get err_action_type_not_found => 'Тип дії не знайдено.';

  @override
  String get err_action_type_not_found_for_photo_session =>
      'Тип дії не знайдено.';

  @override
  String get err_action_type_required => 'ActionTypeId є обов\'язковим.';

  @override
  String get err_action_value_invalid =>
      'Завеликий текст або число: виправте й надішліть ще раз.';

  @override
  String get err_active_assignment_not_found =>
      'Активної видачі цього інструмента за цим користувачем немає.';

  @override
  String get err_admin_login_denied => 'Вхід відхилено в застосунку.';

  @override
  String get err_admin_login_expired => 'Код прострочено. Запросіть новий.';

  @override
  String get err_admin_login_forbidden =>
      'Підтверджувати вхід може лише власник компанії чи адміністратор.';

  @override
  String get err_admin_login_not_found =>
      'Такого коду немає або він уже не діє.';

  @override
  String get err_admin_login_pending => 'Очікуємо підтвердження в застосунку.';

  @override
  String get err_admin_login_subscription =>
      'Панель відкривається після оплати підписки.';

  @override
  String get err_admin_panel_forbidden => 'Немає доступу до панелі.';

  @override
  String get err_admin_panel_role_forbidden =>
      'Панель лише для власника компанії, адміністратора й розробника застосунку.';

  @override
  String get err_admin_password_login_disabled =>
      'У панель входять за кодом із мобільного застосунку.';

  @override
  String get err_amount_not_positive => 'Сума має бути більшою за нуль.';

  @override
  String get err_brand_already_exists => 'Такий запис уже є.';

  @override
  String get err_brand_id_empty =>
      'Якщо BrandId заданий, він не може бути Guid.Empty.';

  @override
  String get err_brand_not_found => 'Бренд не знайдено.';

  @override
  String get err_brand_not_found_for_detected_tool => 'Бренд не знайдено.';

  @override
  String get err_brand_not_found_for_model => 'Бренд не знайдено.';

  @override
  String get err_brand_not_found_for_tool => 'Бренд не знайдено.';

  @override
  String get err_break_already_running => 'Перерва вже триває.';

  @override
  String get err_break_before_shift => 'Перерва раніша за початок зміни.';

  @override
  String get err_break_not_running => 'Перерви, яку можна закінчити, немає.';

  @override
  String get err_breaks_outside_shift =>
      'Перерви мають бути в межах зміни й не перетинатися.';

  @override
  String get err_cancel_reason_required => 'Вкажіть причину скасування.';

  @override
  String get err_claim_description_required => 'Додайте опис квитанції.';

  @override
  String get err_claim_file_type => 'Підходять лише фото та PDF.';

  @override
  String get err_claim_file_types =>
      'Приймаються лише фото (JPEG, PNG, WebP, HEIC) та PDF.';

  @override
  String get err_color_invalid => 'Колір задається як #RRGGBB.';

  @override
  String get err_comment_empty => 'Коментар порожній.';

  @override
  String get err_comment_too_long => 'Коментар задовгий.';

  @override
  String get err_company_name_taken =>
      'Компанія з такою назвою вже зареєстрована. Уточніть назву.';

  @override
  String get err_contour_fields_required =>
      'Вкажіть вид, назву й сторону контуру.';

  @override
  String get err_contour_not_found => 'Такого контуру немає.';

  @override
  String get err_contour_path_invalid =>
      'Контур — лише команди M, L, C, Z з абсолютними координатами.';

  @override
  String get err_contour_side_unknown => 'Невідома сторона.';

  @override
  String get err_contour_sides_required => 'Виберіть обов\'язкові сторони.';

  @override
  String get err_correction_reason_required => 'Вкажіть причину виправлення.';

  @override
  String get err_damage_description_required =>
      'Опишіть пошкодження інструмента.';

  @override
  String get err_damage_photo_required => 'Додайте фото пошкодження з камери.';

  @override
  String get err_debt_not_found => 'Борг не знайдено.';

  @override
  String get err_default_role_not_found => 'Типову роль не знайдено.';

  @override
  String get err_dependency_failed =>
      'Не пройшла попередня дія, від якої залежить ця.';

  @override
  String get err_detected_tool_not_found =>
      'Розпізнаний інструмент не знайдено.';

  @override
  String get err_detected_tool_not_found_for_tool_assignment =>
      'Розпізнаний інструмент не знайдено.';

  @override
  String get err_detection_cancelled => 'Розпізнавання скасовано.';

  @override
  String get err_detection_daily_limit =>
      'Денний ліміт розпізнавань вичерпано. Оберіть інструмент вручну.';

  @override
  String get err_detection_failed => 'Розпізнавання не вдалося.';

  @override
  String err_detection_limit_range(String max) {
    return 'Ліміт має бути від 0 до $max.';
  }

  @override
  String get err_detection_no_photos => 'У сесії немає фото.';

  @override
  String get err_detection_not_configured => 'Розпізнавання не налаштовано.';

  @override
  String get err_developer_no_company_data =>
      'Розробнику застосунку дані компаній недоступні.';

  @override
  String get err_device_disabled_before_send =>
      'Пристрій вимкнено до відправлення.';

  @override
  String get err_dictionary_duplicate => 'Запис із такою назвою вже є.';

  @override
  String get err_dictionary_protected =>
      'Цей запис використовується системою — змінити чи видалити його не можна.';

  @override
  String get err_dictionary_system_entry =>
      'Системний запис може змінити лише розробник застосунку.';

  @override
  String get err_document_type_not_found => 'Тип документа не знайдено.';

  @override
  String get err_edit_deadline_passed =>
      'Строк редагування минув: зверніться до адміністратора.';

  @override
  String get err_edit_policy_range =>
      'Днів — 0–366, робочий день — 1–15, година — 0–23.';

  @override
  String get err_email_already_exists => 'Такий email уже зайнятий.';

  @override
  String get err_email_taken => 'Такий email уже зайнятий.';

  @override
  String get err_email_same => 'Це вже ваша пошта.';

  @override
  String get err_email_invalid => 'Вкажіть коректну пошту.';

  @override
  String get err_current_password_wrong => 'Неправильний чинний пароль.';

  @override
  String get err_email_change_limit =>
      'Забагато запитів на зміну пошти. Спробуйте за годину.';

  @override
  String get err_email_change_missing => 'Немає запиту на зміну пошти.';

  @override
  String get err_own_email_needs_confirmation =>
      'Власну пошту змінюють у профілі: з паролем і листом підтвердження.';

  @override
  String get err_email_not_sent =>
      'Не вдалося надіслати лист. Спробуйте пізніше.';

  @override
  String get err_file_empty => 'Файл порожній.';

  @override
  String get err_file_empty_or_too_large =>
      'Файл порожній або більший за 10 МБ.';

  @override
  String get err_file_images_only => 'Приймаються лише зображення.';

  @override
  String get err_file_images_only_accepted => 'Приймаються лише зображення.';

  @override
  String get err_file_name_required => 'OriginalName є обов\'язковим.';

  @override
  String get err_file_name_too_long =>
      'OriginalName не може бути довшим за 255 символів.';

  @override
  String get err_file_not_image => 'Приймаються лише фото JPEG, PNG або WebP.';

  @override
  String get err_file_over_10mb => 'Файл більший за 10 МБ.';

  @override
  String get err_file_required => 'Додайте файл.';

  @override
  String get err_file_stream_required => 'FileStream є обов\'язковим.';

  @override
  String get err_file_stream_unreadable =>
      'FileStream має бути доступним для читання.';

  @override
  String err_file_too_large(String max) {
    return 'Файл більший за $max МБ.';
  }

  @override
  String get err_fuel_kind_unknown => 'Невідомий вид пального.';

  @override
  String get err_fuel_log_already_reviewed => 'Заправку вже розглянуто.';

  @override
  String get err_fuel_log_not_found => 'Заправку не знайдено.';

  @override
  String get err_fuel_receipt_add => 'Додайте фото чека.';

  @override
  String get err_fuel_receipt_required => 'Потрібне фото чека.';

  @override
  String get err_gemini_rate_limited => 'Gemini обмежив частоту запитів (429).';

  @override
  String get err_grant_duration_range => 'Строк — від години до 90 днів.';

  @override
  String get err_import_brand_required_tool =>
      'Для моделі потрібно вказати й бренд.';

  @override
  String get err_import_brand_required_vehicle =>
      'Для моделі потрібно вказати й марку.';

  @override
  String get err_import_control_chars => 'Значення містить керівні символи.';

  @override
  String get err_import_cost_negative => '«Вартість» не може бути від\'ємною.';

  @override
  String get err_import_formula =>
      'Значення не може починатися з «=», «+», «-» чи «@»: так записують формули Excel.';

  @override
  String get err_import_hash_required => 'Потрібен хеш файлу (SHA-256).';

  @override
  String get err_import_latitude_range => '«Широта» має бути від -90 до 90.';

  @override
  String err_import_location_type_missing(String value) {
    return 'Типу локації «$value» немає в довіднику.';
  }

  @override
  String get err_import_longitude_range =>
      '«Довгота» має бути від -180 до 180.';

  @override
  String get err_import_mode_invalid => 'Режим має бути «skip» або «update».';

  @override
  String get err_import_no_coordinates =>
      'Координати не визначено: вкажіть широту й довготу або уточніть адресу.';

  @override
  String get err_import_no_coordinates_required =>
      'Вкажіть широту й довготу або адресу, за якою їх можна визначити.';

  @override
  String get err_import_no_rows => 'У файлі немає рядків з даними.';

  @override
  String err_import_not_number(String column, String value) {
    return '«$column»: «$value» не є числом.';
  }

  @override
  String get err_import_plate_or_vin => 'Вкажіть держномер або VIN.';

  @override
  String get err_import_price_negative =>
      '«Ціна придбання» не може бути від\'ємною.';

  @override
  String get err_import_record_exists => 'Такий запис уже існує.';

  @override
  String err_import_required(String column) {
    return 'Не заповнено «$column».';
  }

  @override
  String err_import_role_invalid(String admin, String value, String worker) {
    return '«Роль»: допустимо «$worker» або «$admin», а не «$value».';
  }

  @override
  String get err_import_role_missing => '«Роль» не знайдено.';

  @override
  String get err_import_row_failed => 'Не вдалося обробити рядок.';

  @override
  String get err_import_row_invalid => 'Кожен рядок має мати номер і клітинки.';

  @override
  String get err_import_rows_duplicated => 'Номери рядків повторюються.';

  @override
  String err_import_status_missing(String value) {
    return 'Статусу «$value» немає в довіднику.';
  }

  @override
  String err_import_too_many_rows(String max) {
    return 'У файлі більше $max рядків. Розділіть його на кілька.';
  }

  @override
  String get err_import_type_unknown => 'Такого типу імпорту немає.';

  @override
  String err_import_unit_invalid(String value) {
    return '«Облік напрацювання»: «$value» не підходить.';
  }

  @override
  String err_import_value_too_long(String max) {
    return 'Значення довше за $max символів.';
  }

  @override
  String get err_import_year_invalid =>
      '«Рік випуску» має бути роком, наприклад 2019.';

  @override
  String err_import_yes_no(String column) {
    return '«$column»: допустимо «так» або «ні».';
  }

  @override
  String get err_inactive_user => 'Користувача вимкнено.';

  @override
  String get err_invalid_credentials => 'Неправильний логін або пароль.';

  @override
  String get err_invalid_data => 'Некоректні дані.';

  @override
  String get err_invalid_password => 'Неправильний пароль.';

  @override
  String get err_invalid_refresh_token => 'Сесію завершено. Увійдіть знову.';

  @override
  String get err_invalid_user_password => 'Неправильний пароль.';

  @override
  String get err_items_required => 'Список не може бути порожнім.';

  @override
  String get err_language_unknown => 'Такої мови немає.';

  @override
  String get err_location_already_exists => 'Такий запис уже є.';

  @override
  String get err_location_not_found => 'Локацію не знайдено.';

  @override
  String get err_location_not_found_for_assignment => 'Локацію не знайдено.';

  @override
  String get err_location_not_found_for_tool_assignment =>
      'Локацію не знайдено.';

  @override
  String get err_location_required => 'LocationId є обов\'язковим.';

  @override
  String get err_location_type_already_exists => 'Такий запис уже є.';

  @override
  String get err_location_type_not_found => 'Тип локації не знайдено.';

  @override
  String get err_location_type_not_found_for_location =>
      'Тип локації не знайдено.';

  @override
  String get err_login_code_create_failed => 'Не вдалося створити код входу.';

  @override
  String get err_login_required =>
      'Вкажіть email, телефон або ім\'я користувача.';

  @override
  String get err_maintenance_not_found => 'Запис обслуговування не знайдено.';

  @override
  String get err_model_already_exists => 'Такий запис уже є.';

  @override
  String get err_model_brand_mismatch_for_tool =>
      'Модель належить іншому бренду.';

  @override
  String get err_model_id_empty =>
      'Якщо ModelId заданий, він не може бути Guid.Empty.';

  @override
  String get err_model_mismatch_for_detected_tool =>
      'Модель не відповідає типу або бренду.';

  @override
  String get err_model_not_found => 'Модель не знайдено.';

  @override
  String get err_model_not_found_for_detected_tool => 'Модель не знайдено.';

  @override
  String get err_model_not_found_for_tool => 'Модель не знайдено.';

  @override
  String get err_model_type_mismatch_for_tool =>
      'Модель належить іншому типу інструмента.';

  @override
  String get err_module_disabled => 'Модуль не ввімкнено.';

  @override
  String get err_module_unknown => 'Невідомий модуль.';

  @override
  String get err_nickname_taken => 'Інструмент із такою кличкою вже є.';

  @override
  String err_nickname_too_long(String max, String noteMax) {
    return 'Кличка — до $max символів, пояснення — до $noteMax.';
  }

  @override
  String get err_not_assigned_to_you => 'Це вже не числиться за вами.';

  @override
  String get err_object_not_found => 'Об\'єкт не знайдено.';

  @override
  String get err_own_account_only =>
      'Ця дія дозволена лише для власного облікового запису.';

  @override
  String get err_own_role_change_forbidden => 'Власну роль змінити не можна.';

  @override
  String get err_password_reset_forbidden =>
      'Ви не можете скинути пароль цього користувача.';

  @override
  String get err_payment_failed => 'Оплата не пройшла. Гроші не списано.';

  @override
  String get err_payment_kind_unknown => 'Невідомий вид платежу.';

  @override
  String get err_payment_unavailable =>
      'Оплата поки недоступна. Спробуйте пізніше.';

  @override
  String get err_period_invalid => 'Некоректний період.';

  @override
  String get err_permission_required => 'Виберіть хоча б один пункт.';

  @override
  String get err_permission_unknown => 'Такого дозволу немає.';

  @override
  String get err_phone_format =>
      'Телефон: наприклад +380671234567 або 0671234567.';

  @override
  String get err_phone_taken => 'Такий телефон уже зайнятий.';

  @override
  String get err_photo_add_required => 'Додайте фото.';

  @override
  String get err_photo_check_decided => 'Рішення щодо цього фото вже є.';

  @override
  String get err_photo_check_not_open => 'Ця перевірка не потребує рішення.';

  @override
  String get err_photo_for_detection_not_found =>
      'Фото для розпізнавання не знайдено.';

  @override
  String get err_photo_foreign => 'Ці фото зробив інший користувач.';

  @override
  String err_photo_missing_sides(String list) {
    return 'Бракує фото: $list.';
  }

  @override
  String get err_photo_required => 'Додайте фото: без нього дію не приймаємо.';

  @override
  String get err_photo_session_not_found => 'Фотосесію не знайдено.';

  @override
  String get err_photo_session_not_found_for_detected_tool =>
      'Фотосесію не знайдено.';

  @override
  String get err_photo_session_not_found_for_photo => 'Фотосесію не знайдено.';

  @override
  String get err_photo_type_already_exists => 'Такий запис уже є.';

  @override
  String get err_photo_type_not_found => 'Тип фото не знайдено.';

  @override
  String get err_photo_type_not_found_for_tool_photo => 'Тип фото не знайдено.';

  @override
  String get err_photo_type_not_found_for_vehicle_photo =>
      'Тип фото не знайдено.';

  @override
  String get err_photo_type_required => 'PhotoTypeId є обов\'язковим.';

  @override
  String get err_photo_used => 'Ці фото вже використані для іншої дії.';

  @override
  String get err_reason_required => 'Вкажіть причину.';

  @override
  String get err_receipt_photo_required => 'Додайте фото рахунку.';

  @override
  String get err_receipt_required => 'Потрібне фото чека.';

  @override
  String get err_record_gone => 'Запис уже не існує.';

  @override
  String get err_record_in_use =>
      'Запис використовується в інших даних, тому видалити його не можна.';

  @override
  String get err_record_not_found => 'Запис не знайдено.';

  @override
  String get err_refresh_token_expired => 'Сесію завершено. Увійдіть знову.';

  @override
  String get err_rental_closed => 'Оренду вже закрито.';

  @override
  String get err_rental_deposit_exceeded =>
      'Повернути можна не більше за внесену заставу.';

  @override
  String get err_rental_due_before_start =>
      'Повернення має бути пізніше за початок оренди.';

  @override
  String get err_rental_handed_over =>
      'Інструмент уже в клієнта: прийміть його й закрийте оренду з розрахунком.';

  @override
  String get err_rental_item_closed => 'Ця позиція оренди вже закрита.';

  @override
  String get err_rental_item_duplicated => 'Інструмент повторюється.';

  @override
  String get err_rental_item_handed_over => 'Інструмент уже видано клієнтові.';

  @override
  String get err_rental_item_returned => 'Цей інструмент уже повернуто.';

  @override
  String get err_rental_items_required => 'Додайте хоча б один інструмент.';

  @override
  String get err_rental_not_found => 'Оренду не знайдено.';

  @override
  String get err_rental_not_returned => 'Спершу прийміть увесь інструмент.';

  @override
  String get err_rental_partially_returned =>
      'Частину інструменту вже повернуто — закрийте оренду з розрахунком.';

  @override
  String get err_rental_price_negative =>
      'Ціна за добу не може бути від\'ємною.';

  @override
  String get err_rental_return_before_start =>
      'Повернення раніше за початок оренди.';

  @override
  String err_rental_tool_in_rental(String serial) {
    return 'Інструмент $serial уже в іншій оренді.';
  }

  @override
  String err_rental_tool_on_hands(String serial) {
    return 'Інструмент $serial зараз на руках у працівника.';
  }

  @override
  String err_rental_tool_unavailable(String serial) {
    return 'Інструмент $serial втрачено, списано або він на обслуговуванні.';
  }

  @override
  String get err_renter_name_required => 'Вкажіть ім\'я клієнта.';

  @override
  String get err_renter_not_found => 'Клієнта не знайдено.';

  @override
  String get err_renter_required => 'Оберіть клієнта.';

  @override
  String get err_repair_cost_negative =>
      'Вартість ремонту не може бути від\'ємною.';

  @override
  String get err_report_amount_required =>
      'Впишіть суму, яку має сплатити працівник.';

  @override
  String get err_report_clarify_required => 'Напишіть, що саме уточнити.';

  @override
  String get err_report_decision_made =>
      'Рішення про оплату вже ухвалене; борг змінюється в матеріальній відповідальності.';

  @override
  String get err_report_last_photo => 'У звіті має лишитися хоча б одне фото.';

  @override
  String get err_report_no_responsible =>
      'Немає працівника, на якого записати борг.';

  @override
  String get err_report_not_found => 'Репорт не знайдено.';

  @override
  String get err_report_not_yours => 'Це не числиться за вами.';

  @override
  String get err_report_object_required => 'Оберіть об\'єкт.';

  @override
  String get err_report_payer_unknown => 'Невідомий платник.';

  @override
  String err_report_photos_range(String max) {
    return 'Додайте від 1 до $max фото.';
  }

  @override
  String get err_report_photos_too_large => 'Фото звіту разом більші за 15 МБ.';

  @override
  String get err_report_severity_required => 'Вкажіть критичність.';

  @override
  String get err_report_stage_unknown => 'Невідомий етап репорту.';

  @override
  String get err_report_status_invalid => 'Статус: accepted або needs_info.';

  @override
  String get err_report_status_unknown => 'Невідомий статус.';

  @override
  String get err_report_subject_required => 'Вкажіть інструмент або техніку.';

  @override
  String err_report_too_many_photos(String max) {
    return 'Не більше $max фото.';
  }

  @override
  String get err_report_too_many_tools => 'Забагато інструментів.';

  @override
  String get err_report_tool_not_found => 'Інструмент зі звіту не знайдено.';

  @override
  String get err_report_type_unknown => 'Невідомий тип репорту.';

  @override
  String get err_request_file_not_image =>
      'Додати можна лише фото чи скріншот.';

  @override
  String get err_request_text_required => 'Опишіть запит.';

  @override
  String get err_request_type_unknown => 'Такого типу запиту немає.';

  @override
  String get err_role_already_exists => 'Такий запис уже є.';

  @override
  String get err_role_assign_forbidden => 'Ви не можете призначити цю роль.';

  @override
  String get err_role_in_use =>
      'Роль призначено користувачам, тому видалити її не можна.';

  @override
  String get err_role_not_found => 'Роль не знайдено.';

  @override
  String get err_role_not_found_for_authentication => 'Роль не знайдено.';

  @override
  String get err_role_not_found_for_user => 'Роль не знайдено.';

  @override
  String get err_self_coupling => 'Техніку не можна зчепити саму з собою.';

  @override
  String get err_serial_too_long =>
      'SerialNumber не може бути довшим за 100 символів.';

  @override
  String get err_session_disabled => 'Цей пристрій вимкнено.';

  @override
  String get err_session_ended => 'Сесію завершено.';

  @override
  String get err_session_required => 'Потрібна фотосесія.';

  @override
  String get err_shift_already_open => 'Зміна вже відкрита.';

  @override
  String get err_shift_end_before_start =>
      'Кінець зміни має бути пізнішим за початок.';

  @override
  String get err_shift_end_earlier => 'Кінець зміни раніший за її початок.';

  @override
  String get err_shift_end_in_future =>
      'Кінець зміни не може бути в майбутньому.';

  @override
  String get err_shift_not_found => 'Зміну не знайдено.';

  @override
  String get err_shift_not_open => 'Відкритої зміни немає.';

  @override
  String get err_shift_reopen_forbidden =>
      'Закриту зміну не можна знову відкрити.';

  @override
  String get err_shifts_overlap => 'Зміни не можуть перетинатися.';

  @override
  String get err_sign_in_required => 'Потрібно увійти.';

  @override
  String get err_status_unknown => 'Такого статусу немає.';

  @override
  String get err_subscription_expired =>
      'Підписка закінчилась: нові видачі, передачі й зміни недоступні. Оплатіть, щоб продовжити.';

  @override
  String get err_subscription_payment_required =>
      'Дані компанії доступні після оплати підписки. Поки що працює лише демо.';

  @override
  String get err_subscription_period_invalid =>
      'Період: month, quarter або year.';

  @override
  String get err_showcase_action_unavailable =>
      'У режимі презентації ця дія недоступна.';

  @override
  String get err_showcase_ended =>
      'Режим презентації завершено. Увімкніть його знову.';

  @override
  String get err_showcase_missing => 'Презентації ще немає.';

  @override
  String get err_comparison_limit_reached =>
      'Денний ліміт перевірок ШІ вичерпано.';

  @override
  String get err_comparison_photos_invalid =>
      'Виберіть два різні знімки з цього репорту.';

  @override
  String get err_comparison_failed =>
      'Порівняти фото не вдалося. Спробуйте пізніше.';

  @override
  String get err_subscription_required =>
      'Панель адміністратора відкривається після оплати підписки.';

  @override
  String get err_sync_action_invalid =>
      'Кожна дія повинна мати ідентифікатор і тип.';

  @override
  String get err_sync_action_unknown =>
      'Сервер не знає такої дії. Оновіть застосунок.';

  @override
  String get err_sync_file_broken => 'Файл дії пошкоджено.';

  @override
  String get err_sync_key_reused => 'Дію з таким ключем уже надіслано.';

  @override
  String get err_sync_module_disabled => 'Цей модуль у компанії вимкнено.';

  @override
  String get err_sync_rental_admin_only =>
      'Видавати інструмент клієнту й приймати його може лише власник компанії чи адміністратор.';

  @override
  String get err_sync_subscription_expired =>
      'Підписка закінчилась: нові видачі й передачі недоступні. Оплатіть, щоб продовжити.';

  @override
  String get err_sync_subscription_required =>
      'Дані компанії доступні після оплати підписки.';

  @override
  String err_sync_too_many_actions(String max) {
    return 'Не більше $max дій за один запит.';
  }

  @override
  String get err_system_role_protected =>
      'Системну роль не можна змінити чи видалити.';

  @override
  String get err_temporary_password_change_required =>
      'Спочатку змініть тимчасовий пароль.';

  @override
  String get err_theme_unknown => 'Такої теми немає.';

  @override
  String get err_time_in_future => 'Час у майбутньому вказати не можна.';

  @override
  String get err_too_many_attempts =>
      'Забагато спроб. Спробуйте трохи пізніше.';

  @override
  String get err_too_many_ids => 'Не більше 200 записів за один запит.';

  @override
  String get err_too_many_password_attempts =>
      'Забагато спроб пароля. Спробуйте пізніше.';

  @override
  String get err_too_many_session_photos =>
      'У сесії забагато фото: не більше 20.';

  @override
  String get err_tool_already_exists => 'Такий запис уже є.';

  @override
  String get err_tool_already_rented => 'Інструмент уже в іншій оренді.';

  @override
  String get err_tool_already_taken => 'Інструмент уже взято.';

  @override
  String get err_tool_assignment_already_exists => 'Такий запис уже є.';

  @override
  String get err_tool_assignment_already_returned =>
      'Інструмент уже повернуто.';

  @override
  String get err_tool_assignment_due_date_in_past =>
      'Термін повернення має бути в майбутньому.';

  @override
  String get err_tool_assignment_evidence => 'Дію без доказів не прийнято.';

  @override
  String get err_tool_assignment_not_damaged =>
      'Видачу не позначено як пошкоджену, фото пошкодження додати не можна.';

  @override
  String get err_tool_assignment_not_found => 'Видачу не знайдено.';

  @override
  String get err_tool_assignment_not_found_for_tool_transfer =>
      'Видачу не знайдено.';

  @override
  String get err_tool_damage_description_required =>
      'Опишіть пошкодження інструмента.';

  @override
  String get err_tool_liability_already_closed =>
      'Запис відповідальності вже закрито.';

  @override
  String get err_tool_liability_already_open =>
      'За цією видачею вже є відкритий запис відповідальності.';

  @override
  String get err_tool_liability_assignment_not_found => 'Видачу не знайдено.';

  @override
  String get err_tool_liability_claim_already_pending =>
      'Квитанція по цьому боргу вже на розгляді.';

  @override
  String get err_tool_liability_no_pending_claim =>
      'Немає квитанції на розгляді.';

  @override
  String get err_tool_liability_not_debt => 'Цього боргу вже немає.';

  @override
  String get err_tool_liability_not_editable =>
      'Цей запис не є боргом, тому так змінити його не можна.';

  @override
  String get err_tool_liability_not_found =>
      'Запис відповідальності не знайдено.';

  @override
  String get err_tool_liability_not_found_for_assignment =>
      'За цією видачею немає відкритого запису відповідальності.';

  @override
  String get err_tool_liability_not_pending_damage =>
      'Немає репорту про пошкодження на розгляді.';

  @override
  String get err_tool_not_assigned_to_user =>
      'Інструмент не числиться за цим працівником.';

  @override
  String get err_tool_not_assigned_to_you =>
      'Інструмент уже не числиться за вами.';

  @override
  String get err_tool_not_found => 'Інструмент не знайдено.';

  @override
  String get err_tool_not_found_for_tool_assignment =>
      'Інструмент не знайдено.';

  @override
  String get err_tool_not_found_for_tool_photo => 'Інструмент не знайдено.';

  @override
  String get err_tool_not_found_for_tool_transfer => 'Інструмент не знайдено.';

  @override
  String get err_tool_photo_already_exists => 'Такий запис уже є.';

  @override
  String get err_tool_photo_not_found => 'Фото інструмента не знайдено.';

  @override
  String get err_tool_rented => 'Інструмент в оренді в клієнта.';

  @override
  String get err_tool_status_already_exists => 'Такий запис уже є.';

  @override
  String get err_tool_status_not_found => 'Статус інструмента не знайдено.';

  @override
  String get err_tool_status_not_found_for_tool =>
      'Статус інструмента не знайдено.';

  @override
  String get err_tool_status_required => 'ToolStatusId є обов\'язковим.';

  @override
  String get err_tool_transfer_assignment_closed =>
      'Це вже повернуто: прийняти передачу не можна.';

  @override
  String get err_tool_transfer_evidence => 'Дію без доказів не прийнято.';

  @override
  String get err_tool_transfer_not_found => 'Передачу не знайдено.';

  @override
  String get err_tool_transfer_not_pending =>
      'Передачу вже опрацьовано або скасовано.';

  @override
  String get err_tool_transfer_pending_already_exists =>
      'На це вже є запит на передачу.';

  @override
  String get err_tool_transfer_self_transfer =>
      'Не можна передати інструмент самому собі.';

  @override
  String get err_tool_transfer_unauthorized =>
      'Ви не можете відповісти на цю передачу.';

  @override
  String get err_tool_type_already_exists => 'Такий запис уже є.';

  @override
  String get err_tool_type_not_found => 'Тип інструмента не знайдено.';

  @override
  String get err_tool_type_not_found_for_detected_tool =>
      'Тип інструмента не знайдено.';

  @override
  String get err_tool_type_not_found_for_model =>
      'Тип інструмента не знайдено.';

  @override
  String get err_tool_type_not_found_for_tool => 'Тип інструмента не знайдено.';

  @override
  String get err_tool_type_required => 'ToolTypeId є обов\'язковим.';

  @override
  String get err_tool_unavailable =>
      'Інструмент втрачено, списано або він на обслуговуванні.';

  @override
  String get err_tool_unavailable_for_transfer =>
      'Інструмент втрачено, списано або він на обслуговуванні.';

  @override
  String get err_transfer_not_for_you => 'Ця передача адресована не вам.';

  @override
  String get err_transfer_not_found => 'Передачу не знайдено.';

  @override
  String get err_transfer_to_self => 'Не можна передати техніку самому собі.';

  @override
  String get err_translation_fields_required => 'Вкажіть ключ і значення.';

  @override
  String get err_unexpected => 'Неочікувана помилка. Спробуйте ще раз.';

  @override
  String get err_usage_negative =>
      'Пробіг і мотогодини не можуть бути від\'ємними.';

  @override
  String get err_usage_required => 'Введіть пробіг або мотогодини.';

  @override
  String get err_user_action_forbidden =>
      'Ви не можете виконати цю дію з користувачем.';

  @override
  String get err_user_already_exists => 'Такий запис уже є.';

  @override
  String get err_user_change_forbidden =>
      'Ви не можете змінювати цього користувача.';

  @override
  String get err_user_delete_forbidden =>
      'Ви не можете видалити цього користувача.';

  @override
  String get err_user_id_required => 'UserId є обов\'язковим.';

  @override
  String get err_user_in_use =>
      'Користувач використовується в історії (видачі, передачі, заправки тощо), тому видалити його не можна. Деактивуйте його.';

  @override
  String get err_user_not_active => 'Користувача вимкнено.';

  @override
  String get err_user_not_found => 'Користувача не знайдено.';

  @override
  String get err_user_not_found_for_assignment => 'Користувача не знайдено.';

  @override
  String get err_user_not_found_for_fuel_log => 'Користувача не знайдено.';

  @override
  String get err_user_not_found_for_photo_session => 'Користувача не знайдено.';

  @override
  String get err_user_not_found_for_tool_assignment =>
      'Користувача не знайдено.';

  @override
  String get err_user_not_found_for_tool_transfer => 'Користувача не знайдено.';

  @override
  String get err_user_not_found_for_transfer => 'Користувача не знайдено.';

  @override
  String get err_user_session_not_found => 'Такої сесії немає.';

  @override
  String get err_username_format =>
      'Ім\'я користувача: 3–32 латинські літери, цифри, крапка, дефіс чи підкреслення; перша — літера.';

  @override
  String get err_username_taken => 'Таке ім\'я користувача вже зайняте.';

  @override
  String get err_validation_failed => 'Перевірте введені дані.';

  @override
  String get err_value_too_long => 'Занадто довге значення.';

  @override
  String get err_vehicle_already_assigned => 'Техніку вже взято.';

  @override
  String get err_vehicle_already_coupled => 'Техніку вже зчеплено.';

  @override
  String get err_vehicle_already_exists => 'Такий запис уже є.';

  @override
  String get err_vehicle_assignment_already_returned =>
      'Техніку вже повернуто.';

  @override
  String get err_vehicle_assignment_evidence => 'Дію без доказів не прийнято.';

  @override
  String get err_vehicle_assignment_not_found =>
      'Закріплення техніки не знайдено.';

  @override
  String get err_vehicle_brand_already_exists => 'Такий запис уже є.';

  @override
  String get err_vehicle_brand_in_use =>
      'Бренд техніки використовується, тому видалити його не можна.';

  @override
  String get err_vehicle_brand_not_found => 'Марку техніки не знайдено.';

  @override
  String get err_vehicle_brand_not_found_for_model =>
      'Марку техніки не знайдено.';

  @override
  String get err_vehicle_category_already_exists => 'Такий запис уже є.';

  @override
  String get err_vehicle_category_in_use =>
      'Категорія техніки використовується, тому видалити її не можна.';

  @override
  String get err_vehicle_category_not_found => 'Категорію техніки не знайдено.';

  @override
  String get err_vehicle_category_not_found_for_model =>
      'Категорію техніки не знайдено.';

  @override
  String get err_vehicle_coupling_already_closed => 'Зчіпку вже закрито.';

  @override
  String get err_vehicle_coupling_holder_only =>
      'Зчіпку змінює лише той, за ким тягач, або адміністратор.';

  @override
  String get err_vehicle_coupling_not_found => 'Зчіпку не знайдено.';

  @override
  String get err_vehicle_document_not_found => 'Документ техніки не знайдено.';

  @override
  String get err_vehicle_document_type_already_exists => 'Такий запис уже є.';

  @override
  String get err_vehicle_document_type_in_use =>
      'Тип документа використовується, тому видалити його не можна.';

  @override
  String get err_vehicle_document_type_not_found =>
      'Тип документа не знайдено.';

  @override
  String get err_vehicle_in_use =>
      'Техніка має повʼязані записи, тому видалити її не можна.';

  @override
  String get err_vehicle_maintenance_not_found => 'Запис ТО не знайдено.';

  @override
  String get err_vehicle_model_already_exists => 'Такий запис уже є.';

  @override
  String get err_vehicle_model_in_use =>
      'Модель використовується технікою, тому видалити її не можна.';

  @override
  String get err_vehicle_model_mismatch =>
      'Модель належить іншій категорії або марці.';

  @override
  String get err_vehicle_model_not_found => 'Модель техніки не знайдено.';

  @override
  String get err_vehicle_model_not_found_for_vehicle =>
      'Модель техніки не знайдено.';

  @override
  String get err_vehicle_not_assigned_to_user =>
      'Техніка не числиться за цим працівником.';

  @override
  String get err_vehicle_not_assigned_to_you =>
      'Техніка вже не числиться за вами.';

  @override
  String get err_vehicle_not_found => 'Техніку не знайдено.';

  @override
  String get err_vehicle_not_found_for_assignment => 'Техніку не знайдено.';

  @override
  String get err_vehicle_not_found_for_coupling => 'Техніку не знайдено.';

  @override
  String get err_vehicle_not_found_for_document => 'Техніку не знайдено.';

  @override
  String get err_vehicle_not_found_for_fuel_log => 'Техніку не знайдено.';

  @override
  String get err_vehicle_not_found_for_maintenance => 'Техніку не знайдено.';

  @override
  String get err_vehicle_not_found_for_photo => 'Техніку не знайдено.';

  @override
  String get err_vehicle_photo_not_found => 'Фото техніки не знайдено.';

  @override
  String get err_vehicle_status_already_exists => 'Такий запис уже є.';

  @override
  String get err_vehicle_status_in_use =>
      'Статус використовується, тому видалити його не можна.';

  @override
  String get err_vehicle_status_not_found => 'Статус техніки не знайдено.';

  @override
  String get err_vehicle_transfer_already_pending =>
      'На цю техніку вже є запит на передачу.';

  @override
  String get err_vehicle_transfer_assignment_closed =>
      'Техніку вже повернуто: прийняти передачу не можна.';

  @override
  String get err_vehicle_transfer_evidence => 'Дію без доказів не прийнято.';

  @override
  String get err_vehicle_transfer_not_found => 'Передачу техніки не знайдено.';

  @override
  String get err_vehicle_transfer_not_pending =>
      'Передачу вже опрацьовано або скасовано.';

  @override
  String get err_vehicle_transfer_unauthorized =>
      'Ви не можете відповісти на цю передачу.';

  @override
  String get err_vehicle_written_off =>
      'Техніку списано: взяти чи передати її не можна.';

  @override
  String get err_work_note_required => 'Опишіть виконану роботу.';

  @override
  String get err_work_report_not_found => 'Звіт не знайдено.';

  @override
  String get errSide_front => 'спереду';

  @override
  String get errSide_back => 'ззаду';

  @override
  String get errSide_left => 'зліва';

  @override
  String get errSide_right => 'справа';

  @override
  String get errSide_dashboard => 'панель з пробігом чи мотогодинами';

  @override
  String get err_photos_locked =>
      'За цими фото вже є дія чи рішення: змінити або додати не можна.';

  @override
  String get errField_fullName => 'ПІБ';

  @override
  String get errField_email => 'Пошта';

  @override
  String get errField_phone => 'Телефон';

  @override
  String get errField_username => 'Ім\'я користувача';

  @override
  String get errField_password => 'Пароль';

  @override
  String get errField_newPassword => 'Новий пароль';

  @override
  String get errField_currentPassword => 'Чинний пароль';

  @override
  String get errField_companyName => 'Назва компанії';

  @override
  String get errField_title => 'Назва';

  @override
  String get errField_name => 'Назва';

  @override
  String get errField_address => 'Адреса';

  @override
  String get errField_latitude => 'Широта';

  @override
  String get errField_longitude => 'Довгота';

  @override
  String get errField_note => 'Примітка';

  @override
  String get errField_comment => 'Коментар';

  @override
  String get errField_description => 'Опис';

  @override
  String get errField_text => 'Текст';

  @override
  String get errField_reason => 'Причина';

  @override
  String get errField_price => 'Ціна';

  @override
  String get errField_amount => 'Сума';

  @override
  String get errField_cost => 'Вартість';

  @override
  String get errField_deposit => 'Застава';

  @override
  String get errField_prepayment => 'Передоплата';

  @override
  String get errField_liters => 'Літри';

  @override
  String get errField_usageAtEvent => 'Пробіг або мотогодини';

  @override
  String get errField_serialNumber => 'Серійний номер';

  @override
  String get errField_plateNumber => 'Державний номер';

  @override
  String get errField_vin => 'VIN';

  @override
  String get errField_yearMade => 'Рік випуску';

  @override
  String get errField_number => 'Номер';

  @override
  String get errField_dueAt => 'Термін';

  @override
  String get errField_endedAt => 'Кінець';

  @override
  String get errField_file => 'Файл';

  @override
  String get errField_photos => 'Фото';

  @override
  String get errField_photoSessionId => 'Фото';

  @override
  String get errField_toolId => 'Інструмент';

  @override
  String get errField_toolTypeId => 'Тип інструмента';

  @override
  String get errField_toolStatusId => 'Статус';

  @override
  String get errField_brandId => 'Бренд';

  @override
  String get errField_modelId => 'Модель';

  @override
  String get errField_locationId => 'Об\'єкт';

  @override
  String get errField_takenLocationId => 'Об\'єкт';

  @override
  String get errField_returnedLocationId => 'Об\'єкт';

  @override
  String get errField_locationTypeId => 'Тип об\'єкта';

  @override
  String get errField_userId => 'Працівник';

  @override
  String get errField_toUserId => 'Кому';

  @override
  String get errField_roleId => 'Роль';

  @override
  String get errField_vehicleId => 'Техніка';

  @override
  String get errField_vehicleCategoryId => 'Категорія';

  @override
  String get errField_vehicleStatusId => 'Статус';

  @override
  String get errField_vehicleBrandId => 'Бренд';

  @override
  String get errField_vehicleDocumentTypeId => 'Тип документа';

  @override
  String get errField_renterId => 'Орендар';

  @override
  String errRuleRequired(String field) {
    return '«$field» — заповніть';
  }

  @override
  String errRuleTooLong(String field, String max) {
    return '«$field» — не більше $max символів';
  }

  @override
  String errRuleTooShort(String field, String min) {
    return '«$field» — від $min символів';
  }

  @override
  String errRuleRange(String field, String min, String max) {
    return '«$field» — від $min до $max';
  }

  @override
  String errRuleRangeMin(String field, String min) {
    return '«$field» — не менше $min';
  }

  @override
  String errRuleRangeMax(String field, String max) {
    return '«$field» — не більше $max';
  }

  @override
  String errRuleFormat(String field) {
    return '«$field» — неправильний формат';
  }

  @override
  String errRuleInvalid(String field) {
    return '«$field» — таке значення не приймається';
  }

  @override
  String get openAppSettings => 'Відкрити налаштування';

  @override
  String get locationApproximate =>
      'Застосунок бачить лише приблизне місце. Увімкніть «Точне місце» в налаштуваннях застосунку.';
}
