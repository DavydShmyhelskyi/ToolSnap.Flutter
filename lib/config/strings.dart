import '../data/models/vehicle_models.dart';
import '../utils/json.dart' show formatNumber;

/// Усі рядки інтерфейсу. Мова застосунку одна — українська.
abstract final class S {
  static const appName = 'ToolSnap';

  // Загальні
  static const ok = 'Гаразд';
  static const noConnection =
      'Немає зв\'язку з сервером. Перевірте інтернет і спробуйте ще раз.';

  static const requestFailed = 'Не вдалося виконати запит. Спробуйте ще раз.';
  static const retry = 'Повторити';
  static const loading = 'Завантаження…';
  static const cancel = 'Скасувати';

  // Вхід
  static const loginTitle = 'Вхід';
  static const email = 'Електронна пошта';
  static const password = 'Пароль';
  static const showPassword = 'Показати пароль';
  static const hidePassword = 'Сховати пароль';
  static const signIn = 'Увійти';
  static const signInWithBiometrics = 'Увійти за біометрією';
  static const forgotPin = 'Забули PIN? Увійти паролем';
  static const emailRequired = 'Вкажіть електронну пошту';
  static const loginField = 'Пошта, телефон або логін';
  static const loginRequired = 'Вкажіть пошту, телефон або логін';
  static const passwordRequired = 'Вкажіть пароль';
  static const loginWrongCredentials = 'Невірний логін або пароль.';
  static const loginFailed = 'Не вдалося увійти. Спробуйте ще раз.';
  static String welcomeBack(String name) => 'З поверненням, $name!';

  // Реєстрація замовника та тимчасовий пароль
  static const registerCompany = 'Зареєструвати компанію';
  static const registerTitle = 'Реєстрація замовника';
  static const registerHint =
      'Буде створено окрему компанію. Працівникам реєструватися не треба: '
      'логін і пароль їм видає замовник.';
  static const registerAction = 'Зареєструватися';
  static const registerEmailTaken = 'Така пошта вже зареєстрована.';
  static const registerFailed =
      'Не вдалося зареєструватися. Перевірте дані та спробуйте ще раз.';
  static const fullName = 'Ім\'я та прізвище';
  static const companyName = 'Назва компанії (необов\'язково)';
  static const repeatPassword = 'Повторіть пароль';
  static const temporaryPasswordTitle = 'Новий пароль';
  static const temporaryPasswordHint =
      'Ви увійшли з тимчасовим паролем. Задайте власний, щоб продовжити.';
  static const temporaryPassword = 'Тимчасовий пароль';
  static const passwordSameAsTemporary = 'Придумайте інший пароль';
  static const savePassword = 'Зберегти пароль';

  // Швидкий вхід (PIN)
  static const quickLogin = 'Швидкий вхід';
  static const pinEnter = 'Введіть PIN-код';
  static const pinCurrent = 'Введіть поточний PIN-код';
  static const pinCreate = 'Створіть PIN-код';
  static const pinRepeat = 'Повторіть PIN-код';
  static const pinHint =
      'Чотири цифри. Ними ви відкриватимете застосунок замість пароля.';
  static const pinMismatch = 'Коди не збігаються. Спробуйте ще раз.';
  static const pinCreated = 'PIN-код створено.';
  static const pinChanged = 'PIN-код змінено.';
  static const pinBackspace = 'Стерти цифру';
  static String pinEntered(int entered, int total) =>
      'Введено цифр: $entered з $total';
  static String pinWrong(int attemptsLeft) =>
      'Неправильний PIN. Залишилось спроб: $attemptsLeft';
  static const pinChangeAction = 'Змінити PIN-код';

  // Біометрія
  static const biometricReason = 'Підтвердьте особу для входу в ToolSnap';
  static const biometricOfferTitle =
      'Використовувати відбиток / Face ID для входу?';
  static const biometricOfferText =
      'Замість PIN-коду можна буде входити за відбитком пальця '
      'або Face ID.';

  // Меню
  static const menuHome = 'Головна';
  static const menuProfile = 'Профіль';

  // Головна
  static const homeSubtitle = 'Оберіть дію';
  static const takeTool = 'Взяти інструмент';
  static const returnTool = 'Повернути інструмент';

  // Профіль
  static const profileTitle = 'Профіль';
  static const role = 'Роль';
  static const emailConfirmed = 'Пошту підтверджено';
  static const accountStatus = 'Обліковий запис';
  static const yes = 'Так';
  static const no = 'Ні';
  static const active = 'Активний';
  static const inactive = 'Неактивний';
  static const theme = 'Тема';
  static const themeLight = 'Світла';
  static const themeDark = 'Темна';
  static const themeSystem = 'Системна';
  static const biometricLogin = 'Вхід за біометрією';
  static const signOut = 'Вийти';

  static const changePassword = 'Змінити пароль';
  static const currentPassword = 'Поточний пароль';
  static const newPassword = 'Новий пароль';
  static const confirmPassword = 'Повторіть новий пароль';
  static const fieldRequired = 'Заповніть поле';
  static const passwordTooShort = 'Щонайменше 6 символів';
  static const passwordsDiffer = 'Паролі не збігаються';
  static const passwordChanged = 'Пароль змінено.';
  static const passwordChangeFailed =
      'Не вдалося змінити пароль. Перевірте поточний пароль.';

  // Мої інструменти
  static const menuMyTools = 'Мої інструменти';
  static const unknownTool = 'Інструмент';
  static const noTools = 'У вас немає взятих інструментів.';
  static const totalLiability = 'Вартість інструментів на руках';
  static String toolCount(int count) => 'Інструментів: $count';
  static String serial(String? number) => 'S/N: ${number ?? '—'}';
  static const overdue = 'ПРОСТРОЧЕНО';
  static const dueSoon = 'СКОРО ТЕРМІН';
  static String dueAt(String date) => 'Повернути до $date';

  // Деталі інструменту
  static const toolDetails = 'Інструмент';
  static const serialNumber = 'Серійний номер';
  static const price = 'Вартість';
  static const takenAt = 'Взято';
  static const deadline = 'Повернути до';
  static const noDeadline = 'Без терміну';
  static const transferTool = 'Передати';

  // Передачі
  static const menuTransfers = 'Передачі';
  static const transferTitle = 'Передача інструменту';
  static const recipient = 'Отримувач';
  static const chooseRecipient = 'Оберіть отримувача';
  static const chooseTool = 'Оберіть інструмент';
  static const nothingFound = 'Нічого не знайдено';
  static String searchIn(String what) => 'Пошук: ${what.toLowerCase()}';
  static const noRecipients = 'Немає інших активних працівників.';
  static const sendTransfer = 'Надіслати запит';
  static String transferSent(String name) =>
      'Запит на передачу надіслано: $name.';
  static const transferCreateFailed =
      'Не вдалося створити передачу. Можливо, запит на цей інструмент уже є.';
  static const transferActionFailed =
      'Не вдалося виконати дію. Можливо, передачу вже опрацьовано.';
  static const incoming = 'Вхідні';
  static const outgoing = 'Мої запити';
  static const noIncoming = 'Немає вхідних запитів.';
  static const noOutgoing = 'Ви ще нічого не передавали.';
  static String fromUser(String name) => 'Від: $name';
  static String toUser(String name) => 'Кому: $name';
  static const accept = 'Прийняти';
  static const reject = 'Відхилити';
  static const cancelTransfer = 'Скасувати запит';
  static const transferAccepted = 'Передачу прийнято. Інструмент тепер ваш.';
  static const transferRejected = 'Передачу відхилено.';
  static const transferCancelled = 'Запит скасовано.';
  static const unknownUser = 'Невідомий користувач';
  static const statusPending = 'Очікує';
  static const statusAccepted = 'Прийнято';
  static const statusRejected = 'Відхилено';
  static const statusCancelled = 'Скасовано';
  static const statusUnknown = 'Невідомо';

  // Історія
  static const menuHistory = 'Історія дій';
  static const noHistory = 'Історія порожня.';
  static String historyShowMore(int left) => 'Показати ще (лишилось $left)';
  static const historyTook = 'Взято інструмент';
  static const historyReturned = 'Повернено інструмент';
  static const historySent = 'Надіслано передачу';
  static const historyReceived = 'Отримано передачу';
  static const historyVehicleTook = 'Взято транспорт';
  static const historyVehicleReturned = 'Повернено транспорт';
  static const historyVehicleSent = 'Надіслано передачу транспорту';
  static const historyVehicleReceived = 'Отримано передачу транспорту';

  // Зйомка
  static const takeTitle = 'Взяти інструмент';
  static const returnTitle = 'Повернути інструмент';
  static const captureHint =
      'Сфотографуйте інструмент або оберіть фото з галереї. '
      'Можна додати кілька фото.';
  static const camera = 'Камера';
  static const gallery = 'Галерея';

  // ---------------------------------------------------------- фото як доказ
  static const takePhotoFirst = 'Спершу зробіть фото інструмента.';
  static const photoTooSmall = 'Знімок замалий. Перезніміть.';
  static const photoTooDark = 'Знімок темний. Перезніміть зі світлом.';
  static const photoBlurry = 'Знімок розмитий. Перезніміть.';
  static const evidenceTitle = 'Фото для підтвердження';
  static const evidenceConfirm = 'Підтвердити';
  static const takeAllPhotos = 'Зробіть усі потрібні фото.';
  static const enterUsage = 'Введіть пробіг або мотогодини числом.';
  static const usageLabel = 'Пробіг (км) або мотогодини';
  static const photoOfTool = 'Фото інструмента';
  static const sideFront = 'Спереду';
  static const sideBack = 'Ззаду';
  static const sideLeft = 'Зліва';
  static const sideRight = 'Справа';
  static const sideDashboard = 'Панель з пробігом';
  static const recognize = 'Розпізнати';
  static const removePhoto = 'Прибрати фото';
  static const stageLocation = 'Визначаємо місце…';
  static const stageSession = 'Готуємо сесію…';
  static String stageUpload(int done, int total) =>
      'Завантажуємо фото $done з $total…';
  static const stageDetect = 'Розпізнаємо інструменти…';
  static const locationServiceOff =
      'Геолокацію вимкнено. Увімкніть її, щоб визначити місце.';
  static const locationDenied =
      'Немає дозволу на геолокацію. Надайте його в налаштуваннях застосунку.';
  static const locationUnavailable =
      'Не вдалося визначити місце. Спробуйте ще раз.';
  static const noLocationNearby =
      'Поруч немає жодної локації компанії (у радіусі 50 м).';
  static String nearestLocationDistance(String name, int meters) =>
      'Найближча локація — «$name», за $meters м від вас.';
  static String gpsAccuracy(int meters) => 'Точність геопозиції: ±$meters м.';
  static const gpsAccuracyUnknown = 'Точність геопозиції невідома.';
  static const noActiveLocations = 'У компанії немає жодної активної локації.';
  static const refreshLocation = 'Оновити геопозицію';
  static String locationFoundNearby(String name) =>
      'Тепер ви поруч із локацією «$name». Можна продовжувати.';
  static const photoUploadFailed = 'Не вдалося завантажити фото.';
  static const detectionFailed =
      'Не вдалося розпізнати фото. Спробуйте ще раз.';
  static const nothingDetected =
      'На фото не розпізнано жодного інструменту. Спробуйте інше фото '
      'або оберіть вручну.';
  static const detectionLimitReached =
      'Денний ліміт розпізнавань вичерпано. Оберіть інструмент вручну.';
  static const stageDetectWaiting =
      'Розпізнаємо… зазвичай до хвилини. Можна вийти з екрана — результат '
      'збережеться й прийде сповіщенням.';
  static const detectionTakesLong =
      'Розпізнавання триває довше звичайного. Результат прийде сповіщенням, '
      'або оберіть інструмент вручну.';
  static const cancelDetection = 'Скасувати';
  static const detectionCancelled =
      'Розпізнавання скасовано. Можна зняти ще раз або обрати вручну.';
  static const detectionDraftMissing =
      'Результат цієї зйомки на телефоні не знайдено. Почніть зйомку ще раз.';
  static const detectionResumeTitle = 'Результат розпізнавання';
  static const toHome = 'На головну';
  static const cameraFailed = 'Не вдалося відкрити камеру або галерею.';

  // Підтвердження
  static const confirmTitle = 'Підтвердження';
  static String atLocation(String name) => 'Локація: $name';
  static const toolType = 'Тип';
  static const brand = 'Бренд';
  static const model = 'Модель';
  static const tool = 'Інструмент';
  static const any = 'Будь-який';
  static const noMatchingTools = 'Немає відповідних інструментів.';
  static String confidence(int percent) => 'Впевненість: $percent%';
  static const redFlagged = 'Розпізнавання сумнівне — перевірте вибір.';
  static const setDeadline = 'Встановити термін повернення';
  static const removeItem = 'Прибрати';
  static const confirm = 'Підтвердити';
  static const chooseToolForEach = 'Оберіть інструмент у кожній картці.';
  static const duplicateTool = 'Один інструмент обрано двічі.';
  static const noActiveAssignment =
      'Для обраного інструмента немає активного взяття.';
  static const confirmFailed = 'Не вдалося зберегти. Спробуйте ще раз.';
  static const takeDone = 'Інструменти взято.';
  static const returnDone = 'Інструменти повернено.';

  // Карта
  static const menuMap = 'Карта';
  static const mapSearchHint = 'Локація або адреса';
  static const mapSearchAddress = 'Шукати за адресою';
  static const mapNoLocationMatch =
      'Серед локацій немає. Натисніть пошук, щоб знайти за адресою.';
  static const mapAddressNotFound =
      'Адресу не знайдено. Уточніть місто або вулицю.';
  static const mapAddressFailed = 'Не вдалося знайти адресу. Спробуйте ще раз.';
  static const mapClearSearch = 'Очистити пошук';
  static const mapList = 'Список локацій';
  static const mapMyPosition = 'Моє місце';
  static const mapCloseCard = 'Закрити';
  static const mapNoLocations = 'У компанії ще немає локацій.';
  static const mapNothingFound = 'Нічого не знайдено.';
  static String mapDistance(String distance) => 'Відстань: $distance';
  static String mapToolsHere(int count) => 'Інструментів на локації: $count';
  static const mapWithinRange =
      'Ви поруч — тут можна взяти або повернути інструмент.';

  // Пошкодження
  static const damaged = 'Інструмент пошкоджено';
  static const damageNote = 'Що саме пошкоджено';
  static const damageNoteRequired = 'Опишіть пошкодження інструмента.';
  static const damageHint =
      'Адміністратор побачить опис і вирішить щодо компенсації.';
  static const damagePhotoAdd = 'Сфотографувати пошкодження';
  static const damagePhotoRetake = 'Перезняти';
  static const damagePhotoRemove = 'Прибрати фото';
  static const damagePhotoFailed =
      'Інструмент повернено, але фото пошкодження не надіслалось.';
  static const historyReturnedDamaged = 'Повернено з пошкодженням';
  static const historyCancelled = 'Скасовано';
  static String cancelReasonLine(String reason) => 'Причина: $reason';
  static String damageLine(String note) => 'Пошкодження: $note';

  // Матеріальна відповідальність
  static const menuLiability = 'Матеріальна відповідальність';
  static const noLiabilities = 'Заборгованостей немає.';
  static String debtTotal(String amount) => 'До відшкодування: $amount';
  static const liabilityDamaged = 'Борг за пошкодження';
  static const liabilityLost = 'Борг за втрату';
  static const liabilityPending = 'Квитанція на розгляді';
  static const liabilityRejected = 'Квитанцію відхилено';
  static const liabilityPaid = 'Відшкодовано';
  static const liabilityWrittenOff = 'Списано';
  static String adminNote(String note) => 'Адміністратор: $note';
  static const receiptChooseFile = 'Вибрати файл';
  static String receiptAttached(String name) => 'Файл: $name';
  static const receiptDescription = 'Опис';
  static const receiptSend = 'Відправити';
  static const receiptSent = 'Квитанцію надіслано.';
  static String receiptSentAt(String date) => 'Надіслано $date';
  static const receiptIncomplete = 'Додайте файл квитанції та опис.';
  static const receiptWrongType = 'Підходять лише фото та PDF.';
  static const receiptTooLarge = 'Файл більший за 10 МБ.';
  static const receiptSendFailed = 'Не вдалося надіслати квитанцію.';

  // Сповіщення під дзвіночком
  static const notifications = 'Сповіщення';

  /// «Сповіщення: 3 нові» — підпис дзвіночка для скрінрідера (docs/ui-ux.md, В10).
  static String notificationsWithCount(int count) {
    if (count <= 0) return 'Сповіщення: нових немає';
    final lastTwo = count % 100;
    final last = count % 10;
    final word = last == 1 && lastTwo != 11
        ? 'нове'
        : last >= 2 && last <= 4 && (lastTwo < 12 || lastTwo > 14)
            ? 'нові'
            : 'нових';
    return 'Сповіщення: $count $word';
  }
  static const noNotifications = 'Сповіщень немає.';
  static String noticeDebt(String amount) => 'Нараховано борг: $amount';
  static const noticeDebtHint = 'Відкрийте, щоб надіслати квитанцію.';
  static const noticeReceiptAccepted = 'Квитанцію прийнято';
  static const noticeReceiptRejected = 'Квитанцію відхилено';
  static const noticeToolTransfer = 'Вам передають інструмент';
  static const noticeVehicleTransfer = 'Вам передають транспорт';
  static const noticeRespond = 'Прийміть або відхиліть передачу.';

  // Транспорт
  static const menuVehicles = 'Транспорт';
  static const vehiclesMine = 'Мій транспорт';
  static const unknownVehicle = 'Транспорт';
  static const noPlate = 'Без номера';
  static const noVehicles = 'У вас немає взятого транспорту.';
  static const vehicleTake = 'Взяти транспорт';
  static const vehicleTakeConfirm = 'Взяти';
  static const vehicleTakeWhere = 'Де берете';
  static const vehicleTaken = 'Транспорт узято.';
  static const vehicleTakeFailed =
      'Не вдалося взяти транспорт. Можливо, він уже зайнятий.';
  static const vehicleReturn = 'Повернути';
  static const vehicleReturnWhere = 'Куди повертаєте?';
  static const vehicleReturned = 'Транспорт повернено.';
  static const vehicleReturnFailed = 'Не вдалося повернути транспорт.';
  static const vehicleTransferAccepted =
      'Передачу прийнято. Транспорт тепер ваш.';
  static const nearestMark = '(найближча)';
  static const plateSearch = 'Номерний знак';
  static const plateSearchHint = 'Наприклад: 1247';
  static const plateSearchStart =
      'Введіть щонайменше два символи номера або VIN.';
  static const plateSearchEmpty = 'Транспорт із таким номером не знайдено.';

  // Заправки
  static const fuelLogs = 'Заправки';
  static const noFuelLogs = 'Ви ще не додавали заправок.';
  static const fuelAdd = 'Заправка';
  static const fuelKindLabel = 'Вид пального';
  static const fuelLiters = 'Літри';
  static const fuelAmount = 'Сума, грн';
  static const fuelUsage = 'Пробіг або мотогодини (необов\'язково)';
  static const fuelUsageInvalid = 'Введіть ціле число';
  static const fuelNumberRequired = 'Введіть число більше нуля';
  static const note = 'Примітка';
  static const fuelReceipt = 'Фото чека (обов\'язково)';
  static const fuelReceiptRequired = 'Додайте фото чека.';
  static const fuelSubmit = 'Зберегти заправку';
  static const fuelSaved = 'Заправку збережено. Вона чекає підтвердження.';
  static const fuelLogFailed = 'Не вдалося зберегти заправку.';
  static const fuelApprovalNote =
      'Заправку враховують у витратах після підтвердження адміністратором.';
  static const fuelPending = 'Очікує';
  static const fuelApproved = 'Підтверджено';
  static const fuelRejected = 'Відхилено';
  static String fuelKind(FuelKind kind) => switch (kind) {
    FuelKind.diesel => 'Дизель',
    FuelKind.petrol => 'Бензин',
    FuelKind.gas => 'Газ',
    FuelKind.electric => 'Електрика',
    FuelKind.adBlue => 'AdBlue',
  };

  // Сповіщення
  static const reminderTitle = 'Час повертати інструмент';
  static String reminderBody(String tool, String due) =>
      '$tool: повернути до $due.';

  // Синхронізація та черга дій
  static const menuQueue = 'Черга дій';
  static const queueEmpty = 'Усі дії відправлено.';
  static const queuePending = 'Чекають на відправлення';
  static const queueFailed = 'Не пройшли';
  static const queueSync = 'Синхронізувати';
  static const queueDismiss = 'Прибрати';
  static String queueSyncedAt(String date) => 'Оновлено $date';
  static String bannerPending(int count) => 'Не відправлено дій: $count';
  static String bannerFailed(int count) => 'Не пройшли дії: $count';
  static const bannerOffline = 'Немає зв\'язку. Показано збережені дані.';
  static String bannerSession(String date) =>
      'Сесія діє до $date. Підтвердьте особу й підключіться до інтернету.';
  static const bannerConfirmIdentity = 'Підтвердити';
  static const sessionReminderTitle = 'Підтвердьте вхід у ToolSnap';
  static String sessionReminderBody(String date) =>
      'Сесія закінчиться $date. Відкрийте застосунок з інтернетом.';
  static const logoutPendingTitle = 'Є невідправлені дії';
  static String logoutPendingText(int count) =>
      'Дій у черзі: $count. Вони залишаться на телефоні й відправляться '
      'після вашого наступного входу.';
  static const actionTake = 'Взяти';
  static const actionReturn = 'Повернути';
  static const actionTransfer = 'Передати';
  static const actionReceipt = 'Квитанція про відшкодування';
  static String actionOn(String action, String item) => '$action: $item';
  static const chooseManually = 'Обрати вручну';
  static const manualItem = 'Інструмент';
  static const manualHint =
      'Без розпізнавання: оберіть тип і конкретний інструмент.';
  static const addAnotherTool = 'Додати ще інструмент';

  // Модуль «Робочий час»
  static const menuWorkTime = 'Робочий час';
  static const shiftStart = 'Почати зміну';
  static const shiftEnd = 'Закінчити зміну';
  static const breakStart = 'Почати перерву';
  static const breakEnd = 'Закінчити перерву';
  static const shiftNotStarted = 'Зміну не розпочато';
  static const shiftOnBreak = 'Перерва';
  static String shiftSince(String time, String place) => 'На зміні з $time · $place';
  static const shiftChooseLocation = 'Об\'єкт';
  static const shiftNoLocations = 'У компанії ще немає об\'єктів.';
  static const shiftEndConfirm =
      'Закінчити зміну? Час кінця запишеться зараз; виправити його зможе лише адміністратор.';
  static const shiftWorked = 'Відпрацьовано';
  static const shiftMonthTotal = 'За цей місяць';
  static const shiftsEmpty = 'Змін ще не було.';
  static const shiftPending = 'чекає відправлення';
  static const shiftForgotten = 'забута — адміністратор закриє';
  static const shiftOpen = 'триває';
  static const myTimesheet = 'Мій табель';
  static const shiftLocationHint =
      'Координати записуються лише в мить позначки, якщо дозволено геолокацію.';
  static String shiftBreaks(int count) => 'перерв: $count';

  // Модуль «Фотозвіт»
  static const menuWorkReports = 'Фотозвіти';
  static const reportNew = 'Новий звіт';
  static const reportNote = 'Що зроблено';
  static const reportNoteHint = 'Напр.: змонтовано 12 м кабелю';
  static const reportPhotos = 'Фото (від 1 до 10)';
  static const reportAddCamera = 'Камера';
  static const reportAddGallery = 'Галерея';
  static const reportTools = 'Інструмент, яким працювали';
  static const reportSend = 'Надіслати звіт';
  static const reportSent = 'Звіт збережено: він піде на сервер, щойно буде зв\'язок.';
  static const reportNeedPhoto = 'Додайте хоча б одне фото.';
  static const reportNeedNote = 'Опишіть виконану роботу.';
  static const reportsEmpty = 'Звітів ще немає.';
  static const reportSubmitted = 'Надіслано';
  static const reportAccepted = 'Прийнято';
  static const reportNeedsInfo = 'Потрібні уточнення';
  static const reportPending = 'Чекає відправлення';
  static const reportAnswer = 'Відповісти';
  static const reportAnswerHint = 'Ваша відповідь адміністратору';
  static String reportPhotoCount(int count) => 'фото: $count';
  static const reportLabel = 'Фотозвіт';
  static const reportCommentLabel = 'Коментар до звіту';

  // Модуль «Оренда»
  static const menuRentals = 'Оренда';
  static const rentalsEmpty = 'Відкритих оренд немає.';
  static const rentalHandover = 'Видати клієнту';
  static const rentalReturn = 'Прийняти';
  static const rentalHanded = 'видано';
  static const rentalReturned = 'повернуто';
  static const rentalWaiting = 'чекає видачі';
  static const rentalOverdue = 'прострочено';
  static String rentalDue(String date) => 'повернути до $date';
  static const rentalDamaged = 'Пошкоджено';
  static const rentalDamageNote = 'Що пошкоджено';
  static const rentalPhotoHint = 'Сфотографуйте стан інструменту.';
  static const rentalTakePhoto = 'Зробити фото';
  static const rentalRetakePhoto = 'Перезняти';
  static const rentalNeedNote = 'Опишіть пошкодження.';

  // Демо, підписка, оплата
  static const menuSubscription = 'Підписка';
  static const menuTour = 'Інструктаж';
  static const demoBanner =
      'Демо-режим: приклади даних, усе лише на цьому телефоні.';
  static const demoPay = 'Оплатити';
  static const demoPayHint = 'Після оплати з\'являться ваші справжні дані.';
  static const subscriptionTitle = 'Підписка';
  static const subscriptionDemo =
      'Ви користуєтесь демо: приклади даних лише на телефоні. Оплатіть '
      'підписку, щоб вести справжній облік, додавати працівників і '
      'відкрити панель адміністратора.';
  static String subscriptionActive(String date) => 'Оплачено до $date.';
  static String subscriptionGrace(String date) =>
      'Період закінчився. Ще до $date усе працює повністю, потім доступ '
      'буде обмежено.';
  static const subscriptionRestricted =
      'Доступ обмежено: можна переглядати дані й повертати інструмент. '
      'Нові видачі, передачі та зміни в панелі — після оплати. Ваші дані '
      'збережено.';
  static const subscriptionWorkerHint =
      'Підписку оплачує замовник. Зверніться до нього.';
  static String planName(String period) => switch (period) {
    'month' => 'Місяць',
    'quarter' => 'Квартал',
    'year' => 'Рік',
    _ => period,
  };
  static String planPrice(num price, String currency) =>
      '${formatNumber(price)} $currency';
  static const pay = 'Оплатити';
  static const paymentFailed =
      'Оплата не пройшла або недоступна. Гроші не списано.';
  static const paymentDone = 'Оплачено';
  static const paymentDoneTitle = 'Дякуємо, підписку оплачено';
  static const adminPanel = 'Панель адміністратора';
  // Вхід у панель
  static const menuAdminLogin = 'Вхід у панель';
  static const adminLoginIntro =
      'Панель показує код. Введіть його тут, перевірте, звідки запит, і '
      'підтвердіть: панель відкриється сама.';
  static const adminLoginCode = 'Код із панелі';
  static const adminLoginCodeHint = 'Код складається з шести цифр.';
  static const adminLoginFind = 'Знайти запит';
  static const adminLoginRequest = 'Хтось просить вхід у панель';
  static String adminLoginBrowser(String browser) => 'Браузер: $browser';
  static String adminLoginWhen(String date) => 'Запит надіслано: $date';
  static const adminLoginWarning =
      'Підтверджуйте, лише якщо це ви щойно відкрили панель.';
  static const adminLoginApprove = 'Підтвердити вхід';
  static const adminLoginDeny = 'Відхилити';
  static const adminLoginApproved =
      'Вхід підтверджено. Панель відкриється сама.';
  static const adminLoginDenied = 'Вхід відхилено.';
  static const adminLoginNotFound =
      'Такого коду немає або він уже прострочений (код діє дві хвилини).';
  static const adminLoginPayFirst =
      'Панель відкривається після оплати підписки.';
  static const adminLoginForbidden =
      'Підтверджувати вхід може лише замовник чи адміністратор.';
  static const adminLoginTooMany =
      'Забагато спроб. Спробуйте за кілька хвилин.';

  static const adminPanelHow =
      'Відкрийте цю адресу в браузері на комп\'ютері й натисніть «Увійти '
      'через застосунок». Тут, у меню «Вхід у панель», введіть код з екрана й '
      'підтвердіть. У розділі «Люди» додавайте працівників: вони отримають '
      'логін і тимчасовий пароль.';
  static const adminPanelNoUrl =
      'Адресу панелі повідомить той, хто налаштував сервер.';
  static String bannerSubscriptionEnds(int days) => days <= 0
      ? 'Підписка закінчується сьогодні. Продовжіть її.'
      : 'Підписка закінчується через $days дн. Продовжіть її.';
  static String bannerGrace(String date) =>
      'Підписка закінчилась. Усе працює до $date, далі доступ буде обмежено.';
  static const bannerRestricted =
      'Доступ обмежено: перегляд і повернення. Оплатіть, щоб продовжити.';
  static const bannerRestrictedWorker =
      'Доступ обмежено: перегляд і повернення. Підписку оплачує замовник.';
  static const restrictedHint =
      'Нові видачі й передачі недоступні, доки не оплачено підписку.';

  // Піктограма застосунку
  static const appIconTitle = 'Піктограма застосунку';
  static const appIconIntro =
      'Оберіть вигляд піктограми на екрані телефона. Вибір зберігається на '
      'телефоні, інтернет не потрібен.';
  static const appIconWarning =
      'Лаунчер може оновити піктограму із затримкою, а застосунок на мить '
      'закритися. Якщо піктограма не змінилась, зачекайте або перезапустіть '
      'головний екран.';
  static const appIconConfirmTitle = 'Змінити піктограму?';
  static const appIconApply = 'Змінити';
  static const appIconChanged = 'Піктограму змінено';
  static const appIconFailed = 'Не вдалося змінити піктограму';
  static const appIconUnsupported =
      'На цьому пристрої вибір піктограми недоступний.';
  static String appIconName(String variant) => switch (variant) {
    'dark' => 'Темна',
    'light' => 'Світла',
    'mono' => 'Одноколірна',
    _ => 'Основна',
  };

  // Інструктаж
  static const tourTitle = 'Як користуватись ToolSnap';
  static const tourSkip = 'Пропустити';
  static const tourNext = 'Далі';
  static const tourDone = 'Зрозуміло';
  static const tourSteps = <(String, String)>[
    (
      'Це демо',
      'Ви бачите приклади: інструменти, транспорт, борги. Усе, що ви тут '
          'робите, лишається на телефоні й нікуди не надсилається.',
    ),
    (
      'Взяти інструмент',
      'Натисніть «Взяти інструмент», сфотографуйте його. Застосунок '
          'розпізнає тип і модель, а ви оберете конкретний екземпляр і за '
          'потреби термін повернення. У демо розпізнавання — готовий приклад.',
    ),
    (
      'Повернути інструмент',
      'Натисніть «Повернути інструмент» і сфотографуйте. Якщо інструмент '
          'пошкоджено, увімкніть позначку й опишіть, що сталося — рішення '
          'ухвалить адміністратор.',
    ),
    (
      'Передати колезі',
      'Відкрийте «Мої інструменти», оберіть інструмент і «Передати». Колега '
          'побачить запит у «Передачах» і прийме його або відхилить.',
    ),
    (
      'Транспорт і заправки',
      'У «Транспорті» беріть техніку за номером, повертайте її та вносьте '
          'заправки з фото чека.',
    ),
    (
      'Без інтернету',
      'Усе, що ви робите без зв\'язку, зберігається й відправляється, щойно '
          'інтернет з\'явиться. Подивитись або прибрати невдалі дії можна в '
          '«Черзі дій».',
    ),
    (
      'Далі — справжній облік',
      'Коли будете готові, оплатіть підписку в розділі «Підписка». Демо '
          'зміниться вашими даними, а в профілі з\'явиться адреса панелі '
          'адміністратора. Цей інструктаж можна відкрити знову в меню.',
    ),
  ];

  static String roleTitle(String role) => switch (role) {
    'owner' => 'Замовник',
    'admin' => 'Адміністратор',
    'worker' => 'Працівник',
    _ => role,
  };
}
