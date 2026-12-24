import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_uk.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('uk'),
  ];

  /// No description provided for @damagePhotoLabel.
  ///
  /// In uk, this message translates to:
  /// **'Фото пошкодження'**
  String get damagePhotoLabel;

  /// No description provided for @ok.
  ///
  /// In uk, this message translates to:
  /// **'Гаразд'**
  String get ok;

  /// No description provided for @noConnection.
  ///
  /// In uk, this message translates to:
  /// **'Немає зв\'язку з сервером. Перевірте інтернет і спробуйте ще раз.'**
  String get noConnection;

  /// No description provided for @requestFailed.
  ///
  /// In uk, this message translates to:
  /// **'Не вдалося виконати запит. Спробуйте ще раз.'**
  String get requestFailed;

  /// No description provided for @notSavedOnPhone.
  ///
  /// In uk, this message translates to:
  /// **'Дію не записано: на телефоні бракує місця. Звільніть його й спробуйте ще раз.'**
  String get notSavedOnPhone;

  /// No description provided for @startupFailed.
  ///
  /// In uk, this message translates to:
  /// **'Не вдалося відкрити дані на телефоні'**
  String get startupFailed;

  /// No description provided for @startupFailedHint.
  ///
  /// In uk, this message translates to:
  /// **'Невідправлені дії й фото лишаються на телефоні. Спробуйте ще раз або перезапустіть телефон.'**
  String get startupFailedHint;

  /// No description provided for @startOver.
  ///
  /// In uk, this message translates to:
  /// **'Почати заново'**
  String get startOver;

  /// No description provided for @startOverText.
  ///
  /// In uk, this message translates to:
  /// **'Доведеться ввійти знову, а дії, які ще не відправлено, буде втрачено. Робіть це, лише якщо перезапуск телефона не допоміг.'**
  String get startOverText;

  /// No description provided for @retry.
  ///
  /// In uk, this message translates to:
  /// **'Повторити'**
  String get retry;

  /// No description provided for @loading.
  ///
  /// In uk, this message translates to:
  /// **'Завантаження…'**
  String get loading;

  /// No description provided for @cancel.
  ///
  /// In uk, this message translates to:
  /// **'Скасувати'**
  String get cancel;

  /// No description provided for @loginTitle.
  ///
  /// In uk, this message translates to:
  /// **'Вхід'**
  String get loginTitle;

  /// No description provided for @email.
  ///
  /// In uk, this message translates to:
  /// **'Електронна пошта'**
  String get email;

  /// No description provided for @password.
  ///
  /// In uk, this message translates to:
  /// **'Пароль'**
  String get password;

  /// No description provided for @showPassword.
  ///
  /// In uk, this message translates to:
  /// **'Показати пароль'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In uk, this message translates to:
  /// **'Сховати пароль'**
  String get hidePassword;

  /// No description provided for @signIn.
  ///
  /// In uk, this message translates to:
  /// **'Увійти'**
  String get signIn;

  /// No description provided for @signInWithBiometrics.
  ///
  /// In uk, this message translates to:
  /// **'Увійти за біометрією'**
  String get signInWithBiometrics;

  /// No description provided for @forgotPin.
  ///
  /// In uk, this message translates to:
  /// **'Забули PIN? Увійти паролем'**
  String get forgotPin;

  /// No description provided for @emailRequired.
  ///
  /// In uk, this message translates to:
  /// **'Вкажіть електронну пошту'**
  String get emailRequired;

  /// No description provided for @loginField.
  ///
  /// In uk, this message translates to:
  /// **'Пошта, телефон або логін'**
  String get loginField;

  /// No description provided for @loginRequired.
  ///
  /// In uk, this message translates to:
  /// **'Вкажіть пошту, телефон або логін'**
  String get loginRequired;

  /// No description provided for @passwordRequired.
  ///
  /// In uk, this message translates to:
  /// **'Вкажіть пароль'**
  String get passwordRequired;

  /// No description provided for @loginWrongCredentials.
  ///
  /// In uk, this message translates to:
  /// **'Невірний логін або пароль.'**
  String get loginWrongCredentials;

  /// No description provided for @loginFailed.
  ///
  /// In uk, this message translates to:
  /// **'Не вдалося увійти. Спробуйте ще раз.'**
  String get loginFailed;

  /// No description provided for @welcomeBack.
  ///
  /// In uk, this message translates to:
  /// **'З поверненням, {name}!'**
  String welcomeBack(String name);

  /// No description provided for @registerCompany.
  ///
  /// In uk, this message translates to:
  /// **'Зареєструвати компанію'**
  String get registerCompany;

  /// No description provided for @registerTitle.
  ///
  /// In uk, this message translates to:
  /// **'Реєстрація власника компанії'**
  String get registerTitle;

  /// No description provided for @registerHint.
  ///
  /// In uk, this message translates to:
  /// **'Буде створено окрему компанію. Працівникам реєструватися не треба: логін і пароль їм видає власник компанії.'**
  String get registerHint;

  /// No description provided for @registerAction.
  ///
  /// In uk, this message translates to:
  /// **'Зареєструватися'**
  String get registerAction;

  /// No description provided for @registerEmailTaken.
  ///
  /// In uk, this message translates to:
  /// **'Така пошта вже зареєстрована.'**
  String get registerEmailTaken;

  /// No description provided for @registerFailed.
  ///
  /// In uk, this message translates to:
  /// **'Не вдалося зареєструватися. Перевірте дані та спробуйте ще раз.'**
  String get registerFailed;

  /// No description provided for @fullName.
  ///
  /// In uk, this message translates to:
  /// **'Ім\'я та прізвище'**
  String get fullName;

  /// No description provided for @companyName.
  ///
  /// In uk, this message translates to:
  /// **'Назва компанії (необов\'язково)'**
  String get companyName;

  /// No description provided for @repeatPassword.
  ///
  /// In uk, this message translates to:
  /// **'Повторіть пароль'**
  String get repeatPassword;

  /// No description provided for @temporaryPasswordTitle.
  ///
  /// In uk, this message translates to:
  /// **'Новий пароль'**
  String get temporaryPasswordTitle;

  /// No description provided for @temporaryPasswordHint.
  ///
  /// In uk, this message translates to:
  /// **'Ви увійшли з тимчасовим паролем. Задайте власний, щоб продовжити.'**
  String get temporaryPasswordHint;

  /// No description provided for @temporaryPassword.
  ///
  /// In uk, this message translates to:
  /// **'Тимчасовий пароль'**
  String get temporaryPassword;

  /// No description provided for @passwordSameAsTemporary.
  ///
  /// In uk, this message translates to:
  /// **'Придумайте інший пароль'**
  String get passwordSameAsTemporary;

  /// No description provided for @savePassword.
  ///
  /// In uk, this message translates to:
  /// **'Зберегти пароль'**
  String get savePassword;

  /// No description provided for @quickLogin.
  ///
  /// In uk, this message translates to:
  /// **'Швидкий вхід'**
  String get quickLogin;

  /// No description provided for @pinEnter.
  ///
  /// In uk, this message translates to:
  /// **'Введіть PIN-код'**
  String get pinEnter;

  /// No description provided for @pinCurrent.
  ///
  /// In uk, this message translates to:
  /// **'Введіть поточний PIN-код'**
  String get pinCurrent;

  /// No description provided for @pinCreate.
  ///
  /// In uk, this message translates to:
  /// **'Створіть PIN-код'**
  String get pinCreate;

  /// No description provided for @pinRepeat.
  ///
  /// In uk, this message translates to:
  /// **'Повторіть PIN-код'**
  String get pinRepeat;

  /// No description provided for @pinHint.
  ///
  /// In uk, this message translates to:
  /// **'Чотири цифри. Ними ви відкриватимете застосунок замість пароля.'**
  String get pinHint;

  /// No description provided for @pinMismatch.
  ///
  /// In uk, this message translates to:
  /// **'Коди не збігаються. Спробуйте ще раз.'**
  String get pinMismatch;

  /// No description provided for @pinCreated.
  ///
  /// In uk, this message translates to:
  /// **'PIN-код створено.'**
  String get pinCreated;

  /// No description provided for @pinChanged.
  ///
  /// In uk, this message translates to:
  /// **'PIN-код змінено.'**
  String get pinChanged;

  /// No description provided for @pinBackspace.
  ///
  /// In uk, this message translates to:
  /// **'Стерти цифру'**
  String get pinBackspace;

  /// No description provided for @pinEntered.
  ///
  /// In uk, this message translates to:
  /// **'Введено цифр: {entered} з {total}'**
  String pinEntered(String entered, String total);

  /// No description provided for @pinWrong.
  ///
  /// In uk, this message translates to:
  /// **'Неправильний PIN. Залишилось спроб: {attemptsLeft}'**
  String pinWrong(String attemptsLeft);

  /// No description provided for @pinChangeAction.
  ///
  /// In uk, this message translates to:
  /// **'Змінити PIN-код'**
  String get pinChangeAction;

  /// No description provided for @biometricReason.
  ///
  /// In uk, this message translates to:
  /// **'Підтвердьте особу для входу в ToolSnap'**
  String get biometricReason;

  /// No description provided for @biometricOfferTitle.
  ///
  /// In uk, this message translates to:
  /// **'Використовувати відбиток / Face ID для входу?'**
  String get biometricOfferTitle;

  /// No description provided for @biometricOfferText.
  ///
  /// In uk, this message translates to:
  /// **'Замість PIN-коду можна буде входити за відбитком пальця або Face ID.'**
  String get biometricOfferText;

  /// No description provided for @menuHome.
  ///
  /// In uk, this message translates to:
  /// **'Головна'**
  String get menuHome;

  /// No description provided for @menuProfile.
  ///
  /// In uk, this message translates to:
  /// **'Профіль'**
  String get menuProfile;

  /// No description provided for @takeTool.
  ///
  /// In uk, this message translates to:
  /// **'Взяти інструмент'**
  String get takeTool;

  /// No description provided for @returnTool.
  ///
  /// In uk, this message translates to:
  /// **'Повернути інструмент'**
  String get returnTool;

  /// No description provided for @profileTitle.
  ///
  /// In uk, this message translates to:
  /// **'Профіль'**
  String get profileTitle;

  /// No description provided for @role.
  ///
  /// In uk, this message translates to:
  /// **'Роль'**
  String get role;

  /// No description provided for @emailConfirmed.
  ///
  /// In uk, this message translates to:
  /// **'Пошту підтверджено'**
  String get emailConfirmed;

  /// No description provided for @accountStatus.
  ///
  /// In uk, this message translates to:
  /// **'Обліковий запис'**
  String get accountStatus;

  /// No description provided for @yes.
  ///
  /// In uk, this message translates to:
  /// **'Так'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In uk, this message translates to:
  /// **'Ні'**
  String get no;

  /// No description provided for @active.
  ///
  /// In uk, this message translates to:
  /// **'Активний'**
  String get active;

  /// No description provided for @inactive.
  ///
  /// In uk, this message translates to:
  /// **'Неактивний'**
  String get inactive;

  /// No description provided for @theme.
  ///
  /// In uk, this message translates to:
  /// **'Тема'**
  String get theme;

  /// No description provided for @themeLight.
  ///
  /// In uk, this message translates to:
  /// **'Світла'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In uk, this message translates to:
  /// **'Темна'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In uk, this message translates to:
  /// **'Системна'**
  String get themeSystem;

  /// No description provided for @biometricLogin.
  ///
  /// In uk, this message translates to:
  /// **'Вхід за біометрією'**
  String get biometricLogin;

  /// No description provided for @signOut.
  ///
  /// In uk, this message translates to:
  /// **'Вийти'**
  String get signOut;

  /// No description provided for @changePassword.
  ///
  /// In uk, this message translates to:
  /// **'Змінити пароль'**
  String get changePassword;

  /// No description provided for @currentPassword.
  ///
  /// In uk, this message translates to:
  /// **'Поточний пароль'**
  String get currentPassword;

  /// No description provided for @newPassword.
  ///
  /// In uk, this message translates to:
  /// **'Новий пароль'**
  String get newPassword;

  /// No description provided for @confirmPassword.
  ///
  /// In uk, this message translates to:
  /// **'Повторіть новий пароль'**
  String get confirmPassword;

  /// No description provided for @fieldRequired.
  ///
  /// In uk, this message translates to:
  /// **'Заповніть поле'**
  String get fieldRequired;

  /// No description provided for @passwordTooShort.
  ///
  /// In uk, this message translates to:
  /// **'Щонайменше 8 символів, велика й мала латинські літери та цифра'**
  String get passwordTooShort;

  /// No description provided for @passwordsDiffer.
  ///
  /// In uk, this message translates to:
  /// **'Паролі не збігаються'**
  String get passwordsDiffer;

  /// No description provided for @passwordChanged.
  ///
  /// In uk, this message translates to:
  /// **'Пароль змінено.'**
  String get passwordChanged;

  /// No description provided for @passwordChangeFailed.
  ///
  /// In uk, this message translates to:
  /// **'Не вдалося змінити пароль. Перевірте поточний пароль.'**
  String get passwordChangeFailed;

  /// No description provided for @menuMyTools.
  ///
  /// In uk, this message translates to:
  /// **'Мої інструменти'**
  String get menuMyTools;

  /// No description provided for @unknownTool.
  ///
  /// In uk, this message translates to:
  /// **'Інструмент'**
  String get unknownTool;

  /// No description provided for @noTools.
  ///
  /// In uk, this message translates to:
  /// **'У вас немає взятих інструментів.'**
  String get noTools;

  /// No description provided for @totalLiability.
  ///
  /// In uk, this message translates to:
  /// **'Вартість інструментів на руках'**
  String get totalLiability;

  /// No description provided for @toolCount.
  ///
  /// In uk, this message translates to:
  /// **'Інструментів: {count}'**
  String toolCount(String count);

  /// No description provided for @overdue.
  ///
  /// In uk, this message translates to:
  /// **'ПРОСТРОЧЕНО'**
  String get overdue;

  /// No description provided for @dueSoon.
  ///
  /// In uk, this message translates to:
  /// **'СКОРО ТЕРМІН'**
  String get dueSoon;

  /// No description provided for @dueAt.
  ///
  /// In uk, this message translates to:
  /// **'Повернути до {date}'**
  String dueAt(String date);

  /// No description provided for @toolDetails.
  ///
  /// In uk, this message translates to:
  /// **'Інструмент'**
  String get toolDetails;

  /// No description provided for @serialNumber.
  ///
  /// In uk, this message translates to:
  /// **'Серійний номер'**
  String get serialNumber;

  /// No description provided for @price.
  ///
  /// In uk, this message translates to:
  /// **'Вартість'**
  String get price;

  /// No description provided for @takenAt.
  ///
  /// In uk, this message translates to:
  /// **'Взято'**
  String get takenAt;

  /// No description provided for @deadline.
  ///
  /// In uk, this message translates to:
  /// **'Повернути до'**
  String get deadline;

  /// No description provided for @noDeadline.
  ///
  /// In uk, this message translates to:
  /// **'Без терміну'**
  String get noDeadline;

  /// No description provided for @transferTool.
  ///
  /// In uk, this message translates to:
  /// **'Передати'**
  String get transferTool;

  /// No description provided for @menuTransfers.
  ///
  /// In uk, this message translates to:
  /// **'Передачі'**
  String get menuTransfers;

  /// No description provided for @transferTitle.
  ///
  /// In uk, this message translates to:
  /// **'Передача інструмента'**
  String get transferTitle;

  /// No description provided for @recipient.
  ///
  /// In uk, this message translates to:
  /// **'Отримувач'**
  String get recipient;

  /// No description provided for @chooseRecipient.
  ///
  /// In uk, this message translates to:
  /// **'Оберіть отримувача'**
  String get chooseRecipient;

  /// No description provided for @chooseTool.
  ///
  /// In uk, this message translates to:
  /// **'Оберіть інструмент'**
  String get chooseTool;

  /// No description provided for @nothingFound.
  ///
  /// In uk, this message translates to:
  /// **'Нічого не знайдено'**
  String get nothingFound;

  /// No description provided for @searchIn.
  ///
  /// In uk, this message translates to:
  /// **'Пошук: {p1}'**
  String searchIn(String p1);

  /// No description provided for @noRecipients.
  ///
  /// In uk, this message translates to:
  /// **'Немає інших активних працівників.'**
  String get noRecipients;

  /// No description provided for @sendTransfer.
  ///
  /// In uk, this message translates to:
  /// **'Надіслати запит'**
  String get sendTransfer;

  /// No description provided for @transferSent.
  ///
  /// In uk, this message translates to:
  /// **'Запит на передачу надіслано: {name}.'**
  String transferSent(String name);

  /// No description provided for @transferCreateFailed.
  ///
  /// In uk, this message translates to:
  /// **'Не вдалося створити передачу. Можливо, запит на цей інструмент уже є.'**
  String get transferCreateFailed;

  /// No description provided for @transferActionFailed.
  ///
  /// In uk, this message translates to:
  /// **'Не вдалося виконати дію. Можливо, передачу вже опрацьовано.'**
  String get transferActionFailed;

  /// No description provided for @incoming.
  ///
  /// In uk, this message translates to:
  /// **'Вхідні'**
  String get incoming;

  /// No description provided for @outgoing.
  ///
  /// In uk, this message translates to:
  /// **'Мої запити'**
  String get outgoing;

  /// No description provided for @noIncoming.
  ///
  /// In uk, this message translates to:
  /// **'Немає вхідних запитів.'**
  String get noIncoming;

  /// No description provided for @noOutgoing.
  ///
  /// In uk, this message translates to:
  /// **'Ви ще нічого не передавали.'**
  String get noOutgoing;

  /// No description provided for @fromUser.
  ///
  /// In uk, this message translates to:
  /// **'Від: {name}'**
  String fromUser(String name);

  /// No description provided for @toUser.
  ///
  /// In uk, this message translates to:
  /// **'Кому: {name}'**
  String toUser(String name);

  /// No description provided for @accept.
  ///
  /// In uk, this message translates to:
  /// **'Прийняти'**
  String get accept;

  /// No description provided for @reject.
  ///
  /// In uk, this message translates to:
  /// **'Відхилити'**
  String get reject;

  /// No description provided for @cancelTransfer.
  ///
  /// In uk, this message translates to:
  /// **'Скасувати запит'**
  String get cancelTransfer;

  /// No description provided for @transferAccepted.
  ///
  /// In uk, this message translates to:
  /// **'Передачу прийнято. Інструмент тепер ваш.'**
  String get transferAccepted;

  /// No description provided for @transferRejected.
  ///
  /// In uk, this message translates to:
  /// **'Передачу відхилено.'**
  String get transferRejected;

  /// No description provided for @transferCancelled.
  ///
  /// In uk, this message translates to:
  /// **'Запит скасовано.'**
  String get transferCancelled;

  /// No description provided for @unknownUser.
  ///
  /// In uk, this message translates to:
  /// **'Невідомий користувач'**
  String get unknownUser;

  /// No description provided for @statusPending.
  ///
  /// In uk, this message translates to:
  /// **'Очікує'**
  String get statusPending;

  /// No description provided for @statusAccepted.
  ///
  /// In uk, this message translates to:
  /// **'Прийнято'**
  String get statusAccepted;

  /// No description provided for @statusRejected.
  ///
  /// In uk, this message translates to:
  /// **'Відхилено'**
  String get statusRejected;

  /// No description provided for @statusCancelled.
  ///
  /// In uk, this message translates to:
  /// **'Скасовано'**
  String get statusCancelled;

  /// No description provided for @statusUnknown.
  ///
  /// In uk, this message translates to:
  /// **'Невідомо'**
  String get statusUnknown;

  /// No description provided for @menuHistory.
  ///
  /// In uk, this message translates to:
  /// **'Історія дій'**
  String get menuHistory;

  /// No description provided for @noHistory.
  ///
  /// In uk, this message translates to:
  /// **'Історія порожня.'**
  String get noHistory;

  /// No description provided for @historyShowMore.
  ///
  /// In uk, this message translates to:
  /// **'Показати ще (лишилось {left})'**
  String historyShowMore(String left);

  /// No description provided for @historyTook.
  ///
  /// In uk, this message translates to:
  /// **'Взято інструмент'**
  String get historyTook;

  /// No description provided for @historyReturned.
  ///
  /// In uk, this message translates to:
  /// **'Повернено інструмент'**
  String get historyReturned;

  /// No description provided for @historySent.
  ///
  /// In uk, this message translates to:
  /// **'Надіслано передачу'**
  String get historySent;

  /// No description provided for @historyReceived.
  ///
  /// In uk, this message translates to:
  /// **'Отримано передачу'**
  String get historyReceived;

  /// No description provided for @historyVehicleTook.
  ///
  /// In uk, this message translates to:
  /// **'Взято транспорт'**
  String get historyVehicleTook;

  /// No description provided for @historyVehicleReturned.
  ///
  /// In uk, this message translates to:
  /// **'Повернено транспорт'**
  String get historyVehicleReturned;

  /// No description provided for @historyVehicleSent.
  ///
  /// In uk, this message translates to:
  /// **'Надіслано передачу транспорту'**
  String get historyVehicleSent;

  /// No description provided for @historyVehicleReceived.
  ///
  /// In uk, this message translates to:
  /// **'Отримано передачу транспорту'**
  String get historyVehicleReceived;

  /// No description provided for @takeTitle.
  ///
  /// In uk, this message translates to:
  /// **'Взяти інструмент'**
  String get takeTitle;

  /// No description provided for @returnTitle.
  ///
  /// In uk, this message translates to:
  /// **'Повернути інструмент'**
  String get returnTitle;

  /// No description provided for @captureHint.
  ///
  /// In uk, this message translates to:
  /// **'Сфотографуйте інструмент камерою. Можна зробити кілька фото.'**
  String get captureHint;

  /// No description provided for @camera.
  ///
  /// In uk, this message translates to:
  /// **'Камера'**
  String get camera;

  /// No description provided for @gallery.
  ///
  /// In uk, this message translates to:
  /// **'Галерея'**
  String get gallery;

  /// No description provided for @takePhotoFirst.
  ///
  /// In uk, this message translates to:
  /// **'Спершу зробіть фото інструмента.'**
  String get takePhotoFirst;

  /// No description provided for @photoTooSmall.
  ///
  /// In uk, this message translates to:
  /// **'Знімок замалий. Перезніміть.'**
  String get photoTooSmall;

  /// No description provided for @photoTooDark.
  ///
  /// In uk, this message translates to:
  /// **'Знімок темний. Перезніміть зі світлом.'**
  String get photoTooDark;

  /// No description provided for @photoBlurry.
  ///
  /// In uk, this message translates to:
  /// **'Знімок розмитий. Перезніміть.'**
  String get photoBlurry;

  /// No description provided for @evidenceTitle.
  ///
  /// In uk, this message translates to:
  /// **'Фото для підтвердження'**
  String get evidenceTitle;

  /// No description provided for @evidenceConfirm.
  ///
  /// In uk, this message translates to:
  /// **'Підтвердити'**
  String get evidenceConfirm;

  /// No description provided for @takeAllPhotos.
  ///
  /// In uk, this message translates to:
  /// **'Зробіть усі потрібні фото.'**
  String get takeAllPhotos;

  /// No description provided for @enterUsage.
  ///
  /// In uk, this message translates to:
  /// **'Введіть пробіг або мотогодини числом.'**
  String get enterUsage;

  /// No description provided for @usageLabel.
  ///
  /// In uk, this message translates to:
  /// **'Пробіг (км) або мотогодини'**
  String get usageLabel;

  /// No description provided for @photoOfTool.
  ///
  /// In uk, this message translates to:
  /// **'Фото інструмента'**
  String get photoOfTool;

  /// No description provided for @sideFront.
  ///
  /// In uk, this message translates to:
  /// **'Спереду'**
  String get sideFront;

  /// No description provided for @sideBack.
  ///
  /// In uk, this message translates to:
  /// **'Ззаду'**
  String get sideBack;

  /// No description provided for @sideLeft.
  ///
  /// In uk, this message translates to:
  /// **'Зліва'**
  String get sideLeft;

  /// No description provided for @sideRight.
  ///
  /// In uk, this message translates to:
  /// **'Справа'**
  String get sideRight;

  /// No description provided for @sideDashboard.
  ///
  /// In uk, this message translates to:
  /// **'Панель з пробігом'**
  String get sideDashboard;

  /// No description provided for @recognize.
  ///
  /// In uk, this message translates to:
  /// **'Розпізнати'**
  String get recognize;

  /// No description provided for @removePhoto.
  ///
  /// In uk, this message translates to:
  /// **'Прибрати фото'**
  String get removePhoto;

  /// No description provided for @stageLocation.
  ///
  /// In uk, this message translates to:
  /// **'Визначаємо місце…'**
  String get stageLocation;

  /// No description provided for @stageSession.
  ///
  /// In uk, this message translates to:
  /// **'Готуємо сесію…'**
  String get stageSession;

  /// No description provided for @stageUpload.
  ///
  /// In uk, this message translates to:
  /// **'Завантажуємо фото {done} з {total}…'**
  String stageUpload(String done, String total);

  /// No description provided for @stageDetect.
  ///
  /// In uk, this message translates to:
  /// **'Розпізнаємо інструменти…'**
  String get stageDetect;

  /// No description provided for @locationServiceOff.
  ///
  /// In uk, this message translates to:
  /// **'Геолокацію вимкнено. Увімкніть її, щоб визначити місце.'**
  String get locationServiceOff;

  /// No description provided for @locationDenied.
  ///
  /// In uk, this message translates to:
  /// **'Немає дозволу на геолокацію. Надайте його в налаштуваннях застосунку.'**
  String get locationDenied;

  /// No description provided for @locationUnavailable.
  ///
  /// In uk, this message translates to:
  /// **'Не вдалося визначити місце. Спробуйте ще раз.'**
  String get locationUnavailable;

  /// No description provided for @noLocationNearby.
  ///
  /// In uk, this message translates to:
  /// **'Поруч немає жодної локації компанії (у радіусі 50 м).'**
  String get noLocationNearby;

  /// No description provided for @nearestLocationDistance.
  ///
  /// In uk, this message translates to:
  /// **'Найближча локація — «{name}», за {meters} м від вас.'**
  String nearestLocationDistance(String name, String meters);

  /// No description provided for @gpsAccuracy.
  ///
  /// In uk, this message translates to:
  /// **'Точність геопозиції: ±{meters} м.'**
  String gpsAccuracy(String meters);

  /// No description provided for @gpsAccuracyUnknown.
  ///
  /// In uk, this message translates to:
  /// **'Точність геопозиції невідома.'**
  String get gpsAccuracyUnknown;

  /// No description provided for @noActiveLocations.
  ///
  /// In uk, this message translates to:
  /// **'У компанії немає жодної активної локації.'**
  String get noActiveLocations;

  /// No description provided for @refreshLocation.
  ///
  /// In uk, this message translates to:
  /// **'Оновити геопозицію'**
  String get refreshLocation;

  /// No description provided for @locationFoundNearby.
  ///
  /// In uk, this message translates to:
  /// **'Тепер ви поруч із локацією «{name}». Можна продовжувати.'**
  String locationFoundNearby(String name);

  /// No description provided for @photoUploadFailed.
  ///
  /// In uk, this message translates to:
  /// **'Не вдалося завантажити фото.'**
  String get photoUploadFailed;

  /// No description provided for @detectionFailed.
  ///
  /// In uk, this message translates to:
  /// **'Не вдалося розпізнати фото. Спробуйте ще раз.'**
  String get detectionFailed;

  /// No description provided for @nothingDetected.
  ///
  /// In uk, this message translates to:
  /// **'На фото не розпізнано жодного інструмента. Спробуйте інше фото або оберіть вручну.'**
  String get nothingDetected;

  /// No description provided for @detectionLimitReached.
  ///
  /// In uk, this message translates to:
  /// **'Денний ліміт розпізнавань вичерпано. Оберіть інструмент вручну.'**
  String get detectionLimitReached;

  /// No description provided for @stageDetectWaiting.
  ///
  /// In uk, this message translates to:
  /// **'Розпізнаємо… зазвичай до хвилини. Можна вийти з екрана — результат збережеться й прийде сповіщенням.'**
  String get stageDetectWaiting;

  /// No description provided for @detectionTakesLong.
  ///
  /// In uk, this message translates to:
  /// **'Розпізнавання триває довше звичайного. Результат прийде сповіщенням, або оберіть інструмент вручну.'**
  String get detectionTakesLong;

  /// No description provided for @cancelDetection.
  ///
  /// In uk, this message translates to:
  /// **'Скасувати'**
  String get cancelDetection;

  /// No description provided for @detectionCancelled.
  ///
  /// In uk, this message translates to:
  /// **'Розпізнавання скасовано. Можна зняти ще раз або обрати вручну.'**
  String get detectionCancelled;

  /// No description provided for @detectionDraftMissing.
  ///
  /// In uk, this message translates to:
  /// **'Результат цієї зйомки на телефоні не знайдено. Почніть зйомку ще раз.'**
  String get detectionDraftMissing;

  /// No description provided for @detectionResumeTitle.
  ///
  /// In uk, this message translates to:
  /// **'Результат розпізнавання'**
  String get detectionResumeTitle;

  /// No description provided for @toHome.
  ///
  /// In uk, this message translates to:
  /// **'На головну'**
  String get toHome;

  /// No description provided for @cameraFailed.
  ///
  /// In uk, this message translates to:
  /// **'Не вдалося відкрити камеру або галерею.'**
  String get cameraFailed;

  /// No description provided for @photoUnsupported.
  ///
  /// In uk, this message translates to:
  /// **'Цей файл не підходить: потрібне фото JPEG, PNG або WebP до 10 МБ.'**
  String get photoUnsupported;

  /// No description provided for @photosCut.
  ///
  /// In uk, this message translates to:
  /// **'Забагато фото: решту не додано.'**
  String get photosCut;

  /// No description provided for @invoiceKept.
  ///
  /// In uk, this message translates to:
  /// **'Немає зв\'язку. Фото рахунка збережено: торкніться значка ще раз, коли з\'явиться мережа.'**
  String get invoiceKept;

  /// No description provided for @confirmTitle.
  ///
  /// In uk, this message translates to:
  /// **'Підтвердження'**
  String get confirmTitle;

  /// No description provided for @atLocation.
  ///
  /// In uk, this message translates to:
  /// **'Локація: {name}'**
  String atLocation(String name);

  /// No description provided for @toolType.
  ///
  /// In uk, this message translates to:
  /// **'Тип'**
  String get toolType;

  /// No description provided for @brand.
  ///
  /// In uk, this message translates to:
  /// **'Бренд'**
  String get brand;

  /// No description provided for @model.
  ///
  /// In uk, this message translates to:
  /// **'Модель'**
  String get model;

  /// No description provided for @tool.
  ///
  /// In uk, this message translates to:
  /// **'Інструмент'**
  String get tool;

  /// No description provided for @any.
  ///
  /// In uk, this message translates to:
  /// **'Будь-який'**
  String get any;

  /// No description provided for @noMatchingTools.
  ///
  /// In uk, this message translates to:
  /// **'Немає відповідних інструментів.'**
  String get noMatchingTools;

  /// No description provided for @confidence.
  ///
  /// In uk, this message translates to:
  /// **'Впевненість: {percent}%'**
  String confidence(String percent);

  /// No description provided for @redFlagged.
  ///
  /// In uk, this message translates to:
  /// **'Розпізнавання сумнівне — перевірте вибір.'**
  String get redFlagged;

  /// No description provided for @setDeadline.
  ///
  /// In uk, this message translates to:
  /// **'Встановити термін повернення'**
  String get setDeadline;

  /// No description provided for @removeItem.
  ///
  /// In uk, this message translates to:
  /// **'Прибрати'**
  String get removeItem;

  /// No description provided for @confirm.
  ///
  /// In uk, this message translates to:
  /// **'Підтвердити'**
  String get confirm;

  /// No description provided for @chooseToolForEach.
  ///
  /// In uk, this message translates to:
  /// **'Оберіть інструмент у кожній картці.'**
  String get chooseToolForEach;

  /// No description provided for @duplicateTool.
  ///
  /// In uk, this message translates to:
  /// **'Один інструмент обрано двічі.'**
  String get duplicateTool;

  /// No description provided for @noActiveAssignment.
  ///
  /// In uk, this message translates to:
  /// **'Для обраного інструмента немає активного взяття.'**
  String get noActiveAssignment;

  /// No description provided for @confirmFailed.
  ///
  /// In uk, this message translates to:
  /// **'Не вдалося зберегти. Спробуйте ще раз.'**
  String get confirmFailed;

  /// No description provided for @takeDone.
  ///
  /// In uk, this message translates to:
  /// **'Інструменти взято.'**
  String get takeDone;

  /// No description provided for @returnDone.
  ///
  /// In uk, this message translates to:
  /// **'Інструменти повернено.'**
  String get returnDone;

  /// No description provided for @menuMap.
  ///
  /// In uk, this message translates to:
  /// **'Карта'**
  String get menuMap;

  /// No description provided for @mapSearchHint.
  ///
  /// In uk, this message translates to:
  /// **'Локація або адреса'**
  String get mapSearchHint;

  /// No description provided for @mapSearchAddress.
  ///
  /// In uk, this message translates to:
  /// **'Шукати за адресою'**
  String get mapSearchAddress;

  /// No description provided for @mapNoLocationMatch.
  ///
  /// In uk, this message translates to:
  /// **'Серед локацій немає. Натисніть пошук, щоб знайти за адресою.'**
  String get mapNoLocationMatch;

  /// No description provided for @mapAddressNotFound.
  ///
  /// In uk, this message translates to:
  /// **'Адресу не знайдено. Уточніть місто або вулицю.'**
  String get mapAddressNotFound;

  /// No description provided for @mapAddressFailed.
  ///
  /// In uk, this message translates to:
  /// **'Не вдалося знайти адресу. Спробуйте ще раз.'**
  String get mapAddressFailed;

  /// No description provided for @mapClearSearch.
  ///
  /// In uk, this message translates to:
  /// **'Очистити пошук'**
  String get mapClearSearch;

  /// No description provided for @mapList.
  ///
  /// In uk, this message translates to:
  /// **'Список локацій'**
  String get mapList;

  /// No description provided for @mapMyPosition.
  ///
  /// In uk, this message translates to:
  /// **'Моє місце'**
  String get mapMyPosition;

  /// No description provided for @mapCloseCard.
  ///
  /// In uk, this message translates to:
  /// **'Закрити'**
  String get mapCloseCard;

  /// No description provided for @mapNoLocations.
  ///
  /// In uk, this message translates to:
  /// **'У компанії ще немає локацій.'**
  String get mapNoLocations;

  /// No description provided for @mapNothingFound.
  ///
  /// In uk, this message translates to:
  /// **'Нічого не знайдено.'**
  String get mapNothingFound;

  /// No description provided for @mapDistance.
  ///
  /// In uk, this message translates to:
  /// **'Відстань: {distance}'**
  String mapDistance(String distance);

  /// No description provided for @mapToolsHere.
  ///
  /// In uk, this message translates to:
  /// **'Інструментів на локації: {count}'**
  String mapToolsHere(String count);

  /// No description provided for @mapWithinRange.
  ///
  /// In uk, this message translates to:
  /// **'Ви поруч — тут можна взяти або повернути інструмент.'**
  String get mapWithinRange;

  /// No description provided for @damaged.
  ///
  /// In uk, this message translates to:
  /// **'Інструмент пошкоджено'**
  String get damaged;

  /// No description provided for @damageNote.
  ///
  /// In uk, this message translates to:
  /// **'Що саме пошкоджено'**
  String get damageNote;

  /// No description provided for @damageNoteRequired.
  ///
  /// In uk, this message translates to:
  /// **'Опишіть пошкодження.'**
  String get damageNoteRequired;

  /// No description provided for @damageHint.
  ///
  /// In uk, this message translates to:
  /// **'Адміністратор побачить опис і вирішить щодо компенсації.'**
  String get damageHint;

  /// No description provided for @damagePhotoAdd.
  ///
  /// In uk, this message translates to:
  /// **'Сфотографувати пошкодження'**
  String get damagePhotoAdd;

  /// No description provided for @damagePhotoRetake.
  ///
  /// In uk, this message translates to:
  /// **'Перезняти'**
  String get damagePhotoRetake;

  /// No description provided for @damagePhotoRemove.
  ///
  /// In uk, this message translates to:
  /// **'Прибрати фото'**
  String get damagePhotoRemove;

  /// No description provided for @damagePhotoFailed.
  ///
  /// In uk, this message translates to:
  /// **'Інструмент повернено, але фото пошкодження не надіслалось.'**
  String get damagePhotoFailed;

  /// No description provided for @historyReturnedDamaged.
  ///
  /// In uk, this message translates to:
  /// **'Повернено з пошкодженням'**
  String get historyReturnedDamaged;

  /// No description provided for @historyCancelled.
  ///
  /// In uk, this message translates to:
  /// **'Скасовано'**
  String get historyCancelled;

  /// No description provided for @cancelReasonLine.
  ///
  /// In uk, this message translates to:
  /// **'Причина: {reason}'**
  String cancelReasonLine(String reason);

  /// No description provided for @damageLine.
  ///
  /// In uk, this message translates to:
  /// **'Пошкодження: {note}'**
  String damageLine(String note);

  /// No description provided for @menuLiability.
  ///
  /// In uk, this message translates to:
  /// **'Матеріальна відповідальність'**
  String get menuLiability;

  /// No description provided for @noLiabilities.
  ///
  /// In uk, this message translates to:
  /// **'Заборгованостей немає.'**
  String get noLiabilities;

  /// No description provided for @debtTotal.
  ///
  /// In uk, this message translates to:
  /// **'До відшкодування: {amount}'**
  String debtTotal(String amount);

  /// No description provided for @liabilityDamaged.
  ///
  /// In uk, this message translates to:
  /// **'Борг за пошкодження'**
  String get liabilityDamaged;

  /// No description provided for @liabilityLost.
  ///
  /// In uk, this message translates to:
  /// **'Борг за втрату'**
  String get liabilityLost;

  /// No description provided for @liabilityPending.
  ///
  /// In uk, this message translates to:
  /// **'Квитанція на розгляді'**
  String get liabilityPending;

  /// No description provided for @liabilityRejected.
  ///
  /// In uk, this message translates to:
  /// **'Квитанцію відхилено'**
  String get liabilityRejected;

  /// No description provided for @liabilityPaid.
  ///
  /// In uk, this message translates to:
  /// **'Відшкодовано'**
  String get liabilityPaid;

  /// No description provided for @liabilityWrittenOff.
  ///
  /// In uk, this message translates to:
  /// **'Списано'**
  String get liabilityWrittenOff;

  /// No description provided for @adminNote.
  ///
  /// In uk, this message translates to:
  /// **'Адміністратор: {note}'**
  String adminNote(String note);

  /// No description provided for @receiptChooseFile.
  ///
  /// In uk, this message translates to:
  /// **'Вибрати файл'**
  String get receiptChooseFile;

  /// No description provided for @receiptAttached.
  ///
  /// In uk, this message translates to:
  /// **'Файл: {name}'**
  String receiptAttached(String name);

  /// No description provided for @receiptDescription.
  ///
  /// In uk, this message translates to:
  /// **'Опис'**
  String get receiptDescription;

  /// No description provided for @receiptSend.
  ///
  /// In uk, this message translates to:
  /// **'Відправити'**
  String get receiptSend;

  /// No description provided for @receiptSent.
  ///
  /// In uk, this message translates to:
  /// **'Квитанцію надіслано.'**
  String get receiptSent;

  /// No description provided for @receiptSentAt.
  ///
  /// In uk, this message translates to:
  /// **'Надіслано {date}'**
  String receiptSentAt(String date);

  /// No description provided for @receiptIncomplete.
  ///
  /// In uk, this message translates to:
  /// **'Додайте файл квитанції та опис.'**
  String get receiptIncomplete;

  /// No description provided for @receiptWrongType.
  ///
  /// In uk, this message translates to:
  /// **'Підходять лише фото та PDF.'**
  String get receiptWrongType;

  /// No description provided for @receiptTooLarge.
  ///
  /// In uk, this message translates to:
  /// **'Файл більший за 10 МБ.'**
  String get receiptTooLarge;

  /// No description provided for @receiptSendFailed.
  ///
  /// In uk, this message translates to:
  /// **'Не вдалося надіслати квитанцію.'**
  String get receiptSendFailed;

  /// No description provided for @notifications.
  ///
  /// In uk, this message translates to:
  /// **'Сповіщення'**
  String get notifications;

  /// No description provided for @notificationsWithCount.
  ///
  /// In uk, this message translates to:
  /// **'Сповіщення: нових немає'**
  String get notificationsWithCount;

  /// No description provided for @notificationsWithCount2.
  ///
  /// In uk, this message translates to:
  /// **'нове'**
  String get notificationsWithCount2;

  /// No description provided for @notificationsWithCount3.
  ///
  /// In uk, this message translates to:
  /// **'нові'**
  String get notificationsWithCount3;

  /// No description provided for @notificationsWithCount4.
  ///
  /// In uk, this message translates to:
  /// **'нових'**
  String get notificationsWithCount4;

  /// No description provided for @notificationsWithCount5.
  ///
  /// In uk, this message translates to:
  /// **'Сповіщення: {count} {word}'**
  String notificationsWithCount5(String count, String word);

  /// No description provided for @noNotifications.
  ///
  /// In uk, this message translates to:
  /// **'Сповіщень немає.'**
  String get noNotifications;

  /// No description provided for @noticeDebt.
  ///
  /// In uk, this message translates to:
  /// **'Нараховано борг: {amount}'**
  String noticeDebt(String amount);

  /// No description provided for @noticeDebtHint.
  ///
  /// In uk, this message translates to:
  /// **'Відкрийте, щоб надіслати квитанцію.'**
  String get noticeDebtHint;

  /// No description provided for @noticeReceiptAccepted.
  ///
  /// In uk, this message translates to:
  /// **'Квитанцію прийнято'**
  String get noticeReceiptAccepted;

  /// No description provided for @noticeReceiptRejected.
  ///
  /// In uk, this message translates to:
  /// **'Квитанцію відхилено'**
  String get noticeReceiptRejected;

  /// No description provided for @noticeToolTransfer.
  ///
  /// In uk, this message translates to:
  /// **'Вам передають інструмент'**
  String get noticeToolTransfer;

  /// No description provided for @noticeVehicleTransfer.
  ///
  /// In uk, this message translates to:
  /// **'Вам передають транспорт'**
  String get noticeVehicleTransfer;

  /// No description provided for @noticeRespond.
  ///
  /// In uk, this message translates to:
  /// **'Прийміть або відхиліть передачу.'**
  String get noticeRespond;

  /// No description provided for @menuVehicles.
  ///
  /// In uk, this message translates to:
  /// **'Техніка'**
  String get menuVehicles;

  /// No description provided for @vehiclesMine.
  ///
  /// In uk, this message translates to:
  /// **'Мій транспорт'**
  String get vehiclesMine;

  /// No description provided for @unknownVehicle.
  ///
  /// In uk, this message translates to:
  /// **'Транспорт'**
  String get unknownVehicle;

  /// No description provided for @noPlate.
  ///
  /// In uk, this message translates to:
  /// **'Без номера'**
  String get noPlate;

  /// No description provided for @noVehicles.
  ///
  /// In uk, this message translates to:
  /// **'У вас немає взятого транспорту.'**
  String get noVehicles;

  /// No description provided for @vehicleTake.
  ///
  /// In uk, this message translates to:
  /// **'Взяти транспорт'**
  String get vehicleTake;

  /// No description provided for @vehicleTakeConfirm.
  ///
  /// In uk, this message translates to:
  /// **'Взяти'**
  String get vehicleTakeConfirm;

  /// No description provided for @vehicleTakeWhere.
  ///
  /// In uk, this message translates to:
  /// **'Де берете'**
  String get vehicleTakeWhere;

  /// No description provided for @vehicleTaken.
  ///
  /// In uk, this message translates to:
  /// **'Транспорт узято.'**
  String get vehicleTaken;

  /// No description provided for @vehicleTakeFailed.
  ///
  /// In uk, this message translates to:
  /// **'Не вдалося взяти транспорт. Можливо, він уже зайнятий.'**
  String get vehicleTakeFailed;

  /// No description provided for @vehicleReturn.
  ///
  /// In uk, this message translates to:
  /// **'Повернути'**
  String get vehicleReturn;

  /// No description provided for @vehicleReturnWhere.
  ///
  /// In uk, this message translates to:
  /// **'Куди повертаєте?'**
  String get vehicleReturnWhere;

  /// No description provided for @vehicleReturned.
  ///
  /// In uk, this message translates to:
  /// **'Транспорт повернено.'**
  String get vehicleReturned;

  /// No description provided for @vehicleReturnFailed.
  ///
  /// In uk, this message translates to:
  /// **'Не вдалося повернути транспорт.'**
  String get vehicleReturnFailed;

  /// No description provided for @vehicleTransferAccepted.
  ///
  /// In uk, this message translates to:
  /// **'Передачу прийнято. Транспорт тепер ваш.'**
  String get vehicleTransferAccepted;

  /// No description provided for @nearestMark.
  ///
  /// In uk, this message translates to:
  /// **'(найближча)'**
  String get nearestMark;

  /// No description provided for @plateSearch.
  ///
  /// In uk, this message translates to:
  /// **'Номерний знак'**
  String get plateSearch;

  /// No description provided for @plateSearchHint.
  ///
  /// In uk, this message translates to:
  /// **'Наприклад: 1247'**
  String get plateSearchHint;

  /// No description provided for @plateSearchStart.
  ///
  /// In uk, this message translates to:
  /// **'Введіть щонайменше два символи номера або VIN.'**
  String get plateSearchStart;

  /// No description provided for @plateSearchEmpty.
  ///
  /// In uk, this message translates to:
  /// **'Транспорт із таким номером не знайдено.'**
  String get plateSearchEmpty;

  /// No description provided for @fuelLogs.
  ///
  /// In uk, this message translates to:
  /// **'Заправки'**
  String get fuelLogs;

  /// No description provided for @noFuelLogs.
  ///
  /// In uk, this message translates to:
  /// **'Ви ще не додавали заправок.'**
  String get noFuelLogs;

  /// No description provided for @fuelAdd.
  ///
  /// In uk, this message translates to:
  /// **'Заправка'**
  String get fuelAdd;

  /// No description provided for @fuelKindLabel.
  ///
  /// In uk, this message translates to:
  /// **'Вид пального'**
  String get fuelKindLabel;

  /// No description provided for @fuelLiters.
  ///
  /// In uk, this message translates to:
  /// **'Літри'**
  String get fuelLiters;

  /// No description provided for @fuelAmount.
  ///
  /// In uk, this message translates to:
  /// **'Сума, ₴'**
  String get fuelAmount;

  /// No description provided for @fuelUsage.
  ///
  /// In uk, this message translates to:
  /// **'Пробіг або мотогодини (необов\'язково)'**
  String get fuelUsage;

  /// No description provided for @fuelUsageInvalid.
  ///
  /// In uk, this message translates to:
  /// **'Введіть ціле число'**
  String get fuelUsageInvalid;

  /// No description provided for @fuelNumberRequired.
  ///
  /// In uk, this message translates to:
  /// **'Введіть число більше нуля'**
  String get fuelNumberRequired;

  /// No description provided for @note.
  ///
  /// In uk, this message translates to:
  /// **'Примітка'**
  String get note;

  /// No description provided for @fuelReceipt.
  ///
  /// In uk, this message translates to:
  /// **'Фото чека (обов\'язково)'**
  String get fuelReceipt;

  /// No description provided for @fuelReceiptRequired.
  ///
  /// In uk, this message translates to:
  /// **'Додайте фото чека.'**
  String get fuelReceiptRequired;

  /// No description provided for @fuelSubmit.
  ///
  /// In uk, this message translates to:
  /// **'Зберегти заправку'**
  String get fuelSubmit;

  /// No description provided for @fuelSaved.
  ///
  /// In uk, this message translates to:
  /// **'Заправку збережено. Вона чекає підтвердження.'**
  String get fuelSaved;

  /// No description provided for @fuelLogFailed.
  ///
  /// In uk, this message translates to:
  /// **'Не вдалося зберегти заправку.'**
  String get fuelLogFailed;

  /// No description provided for @fuelApprovalNote.
  ///
  /// In uk, this message translates to:
  /// **'Заправку враховують у витратах після підтвердження адміністратором.'**
  String get fuelApprovalNote;

  /// No description provided for @fuelPending.
  ///
  /// In uk, this message translates to:
  /// **'Очікує'**
  String get fuelPending;

  /// No description provided for @fuelApproved.
  ///
  /// In uk, this message translates to:
  /// **'Підтверджено'**
  String get fuelApproved;

  /// No description provided for @fuelRejected.
  ///
  /// In uk, this message translates to:
  /// **'Відхилено'**
  String get fuelRejected;

  /// No description provided for @fuelKind.
  ///
  /// In uk, this message translates to:
  /// **'Дизель'**
  String get fuelKind;

  /// No description provided for @fuelKind2.
  ///
  /// In uk, this message translates to:
  /// **'Бензин'**
  String get fuelKind2;

  /// No description provided for @fuelKind3.
  ///
  /// In uk, this message translates to:
  /// **'Газ'**
  String get fuelKind3;

  /// No description provided for @fuelKind4.
  ///
  /// In uk, this message translates to:
  /// **'Електрика'**
  String get fuelKind4;

  /// No description provided for @reminderTitle.
  ///
  /// In uk, this message translates to:
  /// **'Час повертати інструмент'**
  String get reminderTitle;

  /// No description provided for @reminderBody.
  ///
  /// In uk, this message translates to:
  /// **'{tool}: повернути до {due}.'**
  String reminderBody(String tool, String due);

  /// No description provided for @menuQueue.
  ///
  /// In uk, this message translates to:
  /// **'Черга дій'**
  String get menuQueue;

  /// No description provided for @queueEmpty.
  ///
  /// In uk, this message translates to:
  /// **'Усі дії відправлено.'**
  String get queueEmpty;

  /// No description provided for @queuePending.
  ///
  /// In uk, this message translates to:
  /// **'Чекають на відправлення'**
  String get queuePending;

  /// No description provided for @queueFailed.
  ///
  /// In uk, this message translates to:
  /// **'Не пройшли'**
  String get queueFailed;

  /// No description provided for @queueSync.
  ///
  /// In uk, this message translates to:
  /// **'Синхронізувати'**
  String get queueSync;

  /// No description provided for @queueDismiss.
  ///
  /// In uk, this message translates to:
  /// **'Прибрати'**
  String get queueDismiss;

  /// No description provided for @queueResend.
  ///
  /// In uk, this message translates to:
  /// **'Надіслати ще раз'**
  String get queueResend;

  /// No description provided for @queueDismissTitle.
  ///
  /// In uk, this message translates to:
  /// **'Прибрати дію?'**
  String get queueDismissTitle;

  /// No description provided for @queueDismissText.
  ///
  /// In uk, this message translates to:
  /// **'Її дані й фото буде стерто з телефона. Сервер цю дію не прийняв, тож зробити її доведеться знову.'**
  String get queueDismissText;

  /// No description provided for @queueSyncedAt.
  ///
  /// In uk, this message translates to:
  /// **'Оновлено {date}'**
  String queueSyncedAt(String date);

  /// No description provided for @bannerPending.
  ///
  /// In uk, this message translates to:
  /// **'Не відправлено дій: {count}'**
  String bannerPending(String count);

  /// No description provided for @bannerFailed.
  ///
  /// In uk, this message translates to:
  /// **'Не пройшли дії: {count}'**
  String bannerFailed(String count);

  /// No description provided for @bannerOffline.
  ///
  /// In uk, this message translates to:
  /// **'Немає зв\'язку. Показано збережені дані.'**
  String get bannerOffline;

  /// No description provided for @bannerSession.
  ///
  /// In uk, this message translates to:
  /// **'Сесія діє до {date}. Підтвердьте особу й підключіться до інтернету.'**
  String bannerSession(String date);

  /// No description provided for @bannerConfirmIdentity.
  ///
  /// In uk, this message translates to:
  /// **'Підтвердити'**
  String get bannerConfirmIdentity;

  /// No description provided for @sessionReminderTitle.
  ///
  /// In uk, this message translates to:
  /// **'Підтвердьте вхід у ToolSnap'**
  String get sessionReminderTitle;

  /// No description provided for @sessionReminderBody.
  ///
  /// In uk, this message translates to:
  /// **'Сесія закінчиться {date}. Відкрийте застосунок з інтернетом.'**
  String sessionReminderBody(String date);

  /// No description provided for @logoutPendingTitle.
  ///
  /// In uk, this message translates to:
  /// **'Є невідправлені дії'**
  String get logoutPendingTitle;

  /// No description provided for @logoutPendingText.
  ///
  /// In uk, this message translates to:
  /// **'Дій у черзі: {count}. Вони залишаться на телефоні й відправляться після вашого наступного входу.'**
  String logoutPendingText(String count);

  /// No description provided for @actionTake.
  ///
  /// In uk, this message translates to:
  /// **'Взяти'**
  String get actionTake;

  /// No description provided for @actionReturn.
  ///
  /// In uk, this message translates to:
  /// **'Повернути'**
  String get actionReturn;

  /// No description provided for @actionTransfer.
  ///
  /// In uk, this message translates to:
  /// **'Передати'**
  String get actionTransfer;

  /// No description provided for @actionReceipt.
  ///
  /// In uk, this message translates to:
  /// **'Квитанція про відшкодування'**
  String get actionReceipt;

  /// No description provided for @chooseManually.
  ///
  /// In uk, this message translates to:
  /// **'Обрати вручну'**
  String get chooseManually;

  /// No description provided for @manualItem.
  ///
  /// In uk, this message translates to:
  /// **'Інструмент'**
  String get manualItem;

  /// No description provided for @manualHint.
  ///
  /// In uk, this message translates to:
  /// **'Без розпізнавання: оберіть тип і конкретний інструмент.'**
  String get manualHint;

  /// No description provided for @addAnotherTool.
  ///
  /// In uk, this message translates to:
  /// **'Додати ще інструмент'**
  String get addAnotherTool;

  /// No description provided for @menuWorkTime.
  ///
  /// In uk, this message translates to:
  /// **'Робочий час'**
  String get menuWorkTime;

  /// No description provided for @shiftStart.
  ///
  /// In uk, this message translates to:
  /// **'Почати зміну'**
  String get shiftStart;

  /// No description provided for @shiftEnd.
  ///
  /// In uk, this message translates to:
  /// **'Закінчити зміну'**
  String get shiftEnd;

  /// No description provided for @breakStart.
  ///
  /// In uk, this message translates to:
  /// **'Почати перерву'**
  String get breakStart;

  /// No description provided for @breakEnd.
  ///
  /// In uk, this message translates to:
  /// **'Закінчити перерву'**
  String get breakEnd;

  /// No description provided for @shiftNotStarted.
  ///
  /// In uk, this message translates to:
  /// **'Зміну не розпочато'**
  String get shiftNotStarted;

  /// No description provided for @shiftOnBreak.
  ///
  /// In uk, this message translates to:
  /// **'Перерва'**
  String get shiftOnBreak;

  /// No description provided for @shiftSince.
  ///
  /// In uk, this message translates to:
  /// **'На зміні з {time} · {place}'**
  String shiftSince(String time, String place);

  /// No description provided for @shiftChooseLocation.
  ///
  /// In uk, this message translates to:
  /// **'Об\'єкт'**
  String get shiftChooseLocation;

  /// No description provided for @shiftNoLocations.
  ///
  /// In uk, this message translates to:
  /// **'У компанії ще немає об\'єктів.'**
  String get shiftNoLocations;

  /// No description provided for @shiftEndConfirm.
  ///
  /// In uk, this message translates to:
  /// **'Закінчити зміну? Час кінця запишеться зараз; пізніше її можна виправити в табелі.'**
  String get shiftEndConfirm;

  /// No description provided for @shiftWorked.
  ///
  /// In uk, this message translates to:
  /// **'Відпрацьовано'**
  String get shiftWorked;

  /// No description provided for @shiftMonthTotal.
  ///
  /// In uk, this message translates to:
  /// **'За цей місяць'**
  String get shiftMonthTotal;

  /// No description provided for @shiftsEmpty.
  ///
  /// In uk, this message translates to:
  /// **'Змін ще не було.'**
  String get shiftsEmpty;

  /// No description provided for @shiftPending.
  ///
  /// In uk, this message translates to:
  /// **'чекає відправлення'**
  String get shiftPending;

  /// No description provided for @shiftForgotten.
  ///
  /// In uk, this message translates to:
  /// **'забута — адміністратор закриє'**
  String get shiftForgotten;

  /// No description provided for @shiftOpen.
  ///
  /// In uk, this message translates to:
  /// **'триває'**
  String get shiftOpen;

  /// No description provided for @myTimesheet.
  ///
  /// In uk, this message translates to:
  /// **'Мій табель'**
  String get myTimesheet;

  /// No description provided for @shiftLocationHint.
  ///
  /// In uk, this message translates to:
  /// **'Координати записуються лише в мить позначки, якщо дозволено геолокацію.'**
  String get shiftLocationHint;

  /// No description provided for @shiftBreaks.
  ///
  /// In uk, this message translates to:
  /// **'перерв: {count}'**
  String shiftBreaks(String count);

  /// No description provided for @menuWorkReports.
  ///
  /// In uk, this message translates to:
  /// **'Фотозвіти'**
  String get menuWorkReports;

  /// No description provided for @reportNew.
  ///
  /// In uk, this message translates to:
  /// **'Новий звіт'**
  String get reportNew;

  /// No description provided for @reportNote.
  ///
  /// In uk, this message translates to:
  /// **'Що зроблено'**
  String get reportNote;

  /// No description provided for @reportNoteHint.
  ///
  /// In uk, this message translates to:
  /// **'Напр.: змонтовано 12 м кабелю'**
  String get reportNoteHint;

  /// No description provided for @reportPhotos.
  ///
  /// In uk, this message translates to:
  /// **'Фото (від 1 до 10)'**
  String get reportPhotos;

  /// No description provided for @reportAddCamera.
  ///
  /// In uk, this message translates to:
  /// **'Камера'**
  String get reportAddCamera;

  /// No description provided for @reportAddGallery.
  ///
  /// In uk, this message translates to:
  /// **'Галерея'**
  String get reportAddGallery;

  /// No description provided for @reportTools.
  ///
  /// In uk, this message translates to:
  /// **'Інструмент, яким працювали'**
  String get reportTools;

  /// No description provided for @reportSend.
  ///
  /// In uk, this message translates to:
  /// **'Надіслати звіт'**
  String get reportSend;

  /// No description provided for @reportSent.
  ///
  /// In uk, this message translates to:
  /// **'Звіт збережено: він піде на сервер, щойно буде зв\'язок.'**
  String get reportSent;

  /// No description provided for @reportNeedPhoto.
  ///
  /// In uk, this message translates to:
  /// **'Додайте хоча б одне фото.'**
  String get reportNeedPhoto;

  /// No description provided for @reportNeedNote.
  ///
  /// In uk, this message translates to:
  /// **'Опишіть виконану роботу.'**
  String get reportNeedNote;

  /// No description provided for @reportsEmpty.
  ///
  /// In uk, this message translates to:
  /// **'Звітів ще немає.'**
  String get reportsEmpty;

  /// No description provided for @reportSubmitted.
  ///
  /// In uk, this message translates to:
  /// **'Надіслано'**
  String get reportSubmitted;

  /// No description provided for @reportAccepted.
  ///
  /// In uk, this message translates to:
  /// **'Прийнято'**
  String get reportAccepted;

  /// No description provided for @reportNeedsInfo.
  ///
  /// In uk, this message translates to:
  /// **'Потрібні уточнення'**
  String get reportNeedsInfo;

  /// No description provided for @reportPending.
  ///
  /// In uk, this message translates to:
  /// **'Чекає відправлення'**
  String get reportPending;

  /// No description provided for @reportAnswer.
  ///
  /// In uk, this message translates to:
  /// **'Відповісти'**
  String get reportAnswer;

  /// No description provided for @reportAnswerHint.
  ///
  /// In uk, this message translates to:
  /// **'Ваша відповідь адміністратору'**
  String get reportAnswerHint;

  /// No description provided for @reportPhotoCount.
  ///
  /// In uk, this message translates to:
  /// **'фото: {count}'**
  String reportPhotoCount(String count);

  /// No description provided for @reportLabel.
  ///
  /// In uk, this message translates to:
  /// **'Фотозвіт'**
  String get reportLabel;

  /// No description provided for @reportCommentLabel.
  ///
  /// In uk, this message translates to:
  /// **'Коментар до звіту'**
  String get reportCommentLabel;

  /// No description provided for @menuPhotoChecks.
  ///
  /// In uk, this message translates to:
  /// **'Перевірки фото'**
  String get menuPhotoChecks;

  /// No description provided for @photoChecksHint.
  ///
  /// In uk, this message translates to:
  /// **'ШІ звіряє фото взяття й повернення. Рішення не змінює ні статусу інструмента, ні боргу.'**
  String get photoChecksHint;

  /// No description provided for @photoChecksEmpty.
  ///
  /// In uk, this message translates to:
  /// **'Рішення нічого не чекає.'**
  String get photoChecksEmpty;

  /// No description provided for @photoCheckMismatch.
  ///
  /// In uk, this message translates to:
  /// **'Інший інструмент'**
  String get photoCheckMismatch;

  /// No description provided for @photoCheckDamaged.
  ///
  /// In uk, this message translates to:
  /// **'Можливе пошкодження'**
  String get photoCheckDamaged;

  /// No description provided for @photoCheckSeen.
  ///
  /// In uk, this message translates to:
  /// **'На фото: {seen}'**
  String photoCheckSeen(String seen);

  /// No description provided for @photoCheckTake.
  ///
  /// In uk, this message translates to:
  /// **'Узято'**
  String get photoCheckTake;

  /// No description provided for @photoCheckReturn.
  ///
  /// In uk, this message translates to:
  /// **'Повернуто'**
  String get photoCheckReturn;

  /// No description provided for @photoCheckAccept.
  ///
  /// In uk, this message translates to:
  /// **'Прийнято'**
  String get photoCheckAccept;

  /// No description provided for @photoCheckBefore.
  ///
  /// In uk, this message translates to:
  /// **'Попереднє фото'**
  String get photoCheckBefore;

  /// No description provided for @photoCheckAfter.
  ///
  /// In uk, this message translates to:
  /// **'Фото цієї дії'**
  String get photoCheckAfter;

  /// No description provided for @photoCheckNoPrevious.
  ///
  /// In uk, this message translates to:
  /// **'Попереднього фото немає.'**
  String get photoCheckNoPrevious;

  /// No description provided for @photoCheckNoPhoto.
  ///
  /// In uk, this message translates to:
  /// **'Фото недоступне'**
  String get photoCheckNoPhoto;

  /// No description provided for @photoCheckNote.
  ///
  /// In uk, this message translates to:
  /// **'Примітка (необов\'язково)'**
  String get photoCheckNote;

  /// No description provided for @menuRentals.
  ///
  /// In uk, this message translates to:
  /// **'Оренда'**
  String get menuRentals;

  /// No description provided for @rentalsEmpty.
  ///
  /// In uk, this message translates to:
  /// **'Відкритих оренд немає.'**
  String get rentalsEmpty;

  /// No description provided for @rentalHandover.
  ///
  /// In uk, this message translates to:
  /// **'Видати клієнту'**
  String get rentalHandover;

  /// No description provided for @rentalReturn.
  ///
  /// In uk, this message translates to:
  /// **'Прийняти'**
  String get rentalReturn;

  /// No description provided for @rentalHanded.
  ///
  /// In uk, this message translates to:
  /// **'видано'**
  String get rentalHanded;

  /// No description provided for @rentalReturned.
  ///
  /// In uk, this message translates to:
  /// **'повернуто'**
  String get rentalReturned;

  /// No description provided for @rentalWaiting.
  ///
  /// In uk, this message translates to:
  /// **'чекає видачі'**
  String get rentalWaiting;

  /// No description provided for @rentalOverdue.
  ///
  /// In uk, this message translates to:
  /// **'прострочено'**
  String get rentalOverdue;

  /// No description provided for @rentalDue.
  ///
  /// In uk, this message translates to:
  /// **'повернути до {date}'**
  String rentalDue(String date);

  /// No description provided for @rentalDamaged.
  ///
  /// In uk, this message translates to:
  /// **'Пошкоджено'**
  String get rentalDamaged;

  /// No description provided for @rentalDamageNote.
  ///
  /// In uk, this message translates to:
  /// **'Що пошкоджено'**
  String get rentalDamageNote;

  /// No description provided for @rentalPhotoHint.
  ///
  /// In uk, this message translates to:
  /// **'Сфотографуйте стан інструмента.'**
  String get rentalPhotoHint;

  /// No description provided for @rentalTakePhoto.
  ///
  /// In uk, this message translates to:
  /// **'Зробити фото'**
  String get rentalTakePhoto;

  /// No description provided for @rentalRetakePhoto.
  ///
  /// In uk, this message translates to:
  /// **'Перезняти'**
  String get rentalRetakePhoto;

  /// No description provided for @rentalNeedNote.
  ///
  /// In uk, this message translates to:
  /// **'Опишіть пошкодження.'**
  String get rentalNeedNote;

  /// No description provided for @menuSubscription.
  ///
  /// In uk, this message translates to:
  /// **'Підписка'**
  String get menuSubscription;

  /// No description provided for @menuTour.
  ///
  /// In uk, this message translates to:
  /// **'Інструктаж'**
  String get menuTour;

  /// No description provided for @demoBanner.
  ///
  /// In uk, this message translates to:
  /// **'Демо-режим: приклади даних, усе лише на цьому телефоні.'**
  String get demoBanner;

  /// No description provided for @demoPay.
  ///
  /// In uk, this message translates to:
  /// **'Оплатити'**
  String get demoPay;

  /// No description provided for @demoPayHint.
  ///
  /// In uk, this message translates to:
  /// **'Після оплати з\'являться ваші справжні дані.'**
  String get demoPayHint;

  /// No description provided for @subscriptionTitle.
  ///
  /// In uk, this message translates to:
  /// **'Підписка'**
  String get subscriptionTitle;

  /// No description provided for @subscriptionDemo.
  ///
  /// In uk, this message translates to:
  /// **'Ви користуєтесь демо: приклади даних лише на телефоні. Оплатіть підписку, щоб вести справжній облік, додавати працівників і відкрити панель адміністратора.'**
  String get subscriptionDemo;

  /// No description provided for @subscriptionActive.
  ///
  /// In uk, this message translates to:
  /// **'Оплачено до {date}.'**
  String subscriptionActive(String date);

  /// No description provided for @subscriptionGrace.
  ///
  /// In uk, this message translates to:
  /// **'Період закінчився. Ще до {date} усе працює повністю, потім доступ буде обмежено.'**
  String subscriptionGrace(String date);

  /// No description provided for @subscriptionRestricted.
  ///
  /// In uk, this message translates to:
  /// **'Доступ обмежено: можна переглядати дані й повертати інструмент. Нові видачі, передачі та зміни в панелі — після оплати. Ваші дані збережено.'**
  String get subscriptionRestricted;

  /// No description provided for @subscriptionWorkerHint.
  ///
  /// In uk, this message translates to:
  /// **'Підписку оплачує власник компанії. Зверніться до нього.'**
  String get subscriptionWorkerHint;

  /// No description provided for @planName.
  ///
  /// In uk, this message translates to:
  /// **'Місяць'**
  String get planName;

  /// No description provided for @planName2.
  ///
  /// In uk, this message translates to:
  /// **'Квартал'**
  String get planName2;

  /// No description provided for @planName3.
  ///
  /// In uk, this message translates to:
  /// **'Рік'**
  String get planName3;

  /// No description provided for @pay.
  ///
  /// In uk, this message translates to:
  /// **'Оплатити'**
  String get pay;

  /// No description provided for @paymentFailed.
  ///
  /// In uk, this message translates to:
  /// **'Оплата не пройшла або недоступна. Гроші не списано.'**
  String get paymentFailed;

  /// No description provided for @paymentDone.
  ///
  /// In uk, this message translates to:
  /// **'Оплачено'**
  String get paymentDone;

  /// No description provided for @paymentDoneTitle.
  ///
  /// In uk, this message translates to:
  /// **'Дякуємо, підписку оплачено'**
  String get paymentDoneTitle;

  /// No description provided for @adminPanel.
  ///
  /// In uk, this message translates to:
  /// **'Панель адміністратора'**
  String get adminPanel;

  /// No description provided for @menuAdminLogin.
  ///
  /// In uk, this message translates to:
  /// **'Вхід у панель'**
  String get menuAdminLogin;

  /// No description provided for @adminLoginIntro.
  ///
  /// In uk, this message translates to:
  /// **'Панель показує код. Введіть його тут, перевірте, звідки запит, і підтвердіть: панель відкриється сама.'**
  String get adminLoginIntro;

  /// No description provided for @adminLoginCode.
  ///
  /// In uk, this message translates to:
  /// **'Код із панелі'**
  String get adminLoginCode;

  /// No description provided for @adminLoginCodeHint.
  ///
  /// In uk, this message translates to:
  /// **'Код складається з шести цифр.'**
  String get adminLoginCodeHint;

  /// No description provided for @adminLoginFind.
  ///
  /// In uk, this message translates to:
  /// **'Знайти запит'**
  String get adminLoginFind;

  /// No description provided for @adminLoginRequest.
  ///
  /// In uk, this message translates to:
  /// **'Хтось просить вхід у панель'**
  String get adminLoginRequest;

  /// No description provided for @adminLoginBrowser.
  ///
  /// In uk, this message translates to:
  /// **'Браузер: {browser}'**
  String adminLoginBrowser(String browser);

  /// No description provided for @adminLoginWhen.
  ///
  /// In uk, this message translates to:
  /// **'Запит надіслано: {date}'**
  String adminLoginWhen(String date);

  /// No description provided for @adminLoginWarning.
  ///
  /// In uk, this message translates to:
  /// **'Підтверджуйте, лише якщо це ви щойно відкрили панель.'**
  String get adminLoginWarning;

  /// No description provided for @adminLoginApprove.
  ///
  /// In uk, this message translates to:
  /// **'Підтвердити вхід'**
  String get adminLoginApprove;

  /// No description provided for @adminLoginDeny.
  ///
  /// In uk, this message translates to:
  /// **'Відхилити'**
  String get adminLoginDeny;

  /// No description provided for @adminLoginApproved.
  ///
  /// In uk, this message translates to:
  /// **'Вхід підтверджено. Панель відкриється сама.'**
  String get adminLoginApproved;

  /// No description provided for @adminLoginDenied.
  ///
  /// In uk, this message translates to:
  /// **'Вхід відхилено.'**
  String get adminLoginDenied;

  /// No description provided for @adminLoginNotFound.
  ///
  /// In uk, this message translates to:
  /// **'Такого коду немає або він уже прострочений (код діє дві хвилини).'**
  String get adminLoginNotFound;

  /// No description provided for @adminLoginPayFirst.
  ///
  /// In uk, this message translates to:
  /// **'Панель відкривається після оплати підписки.'**
  String get adminLoginPayFirst;

  /// No description provided for @adminLoginForbidden.
  ///
  /// In uk, this message translates to:
  /// **'Підтверджувати вхід може лише власник компанії чи адміністратор.'**
  String get adminLoginForbidden;

  /// No description provided for @adminLoginTooMany.
  ///
  /// In uk, this message translates to:
  /// **'Забагато спроб. Спробуйте за кілька хвилин.'**
  String get adminLoginTooMany;

  /// No description provided for @adminPanelHow.
  ///
  /// In uk, this message translates to:
  /// **'Відкрийте цю адресу в браузері на комп\'ютері й натисніть «Увійти через застосунок». Тут, у меню «Вхід у панель», введіть код з екрана й підтвердіть. У розділі «Люди» додавайте працівників: вони отримають логін і тимчасовий пароль.'**
  String get adminPanelHow;

  /// No description provided for @adminPanelNoUrl.
  ///
  /// In uk, this message translates to:
  /// **'Адресу панелі повідомить той, хто налаштував сервер.'**
  String get adminPanelNoUrl;

  /// No description provided for @bannerSubscriptionEnds.
  ///
  /// In uk, this message translates to:
  /// **'Підписка закінчується сьогодні. Продовжіть її.'**
  String get bannerSubscriptionEnds;

  /// No description provided for @bannerSubscriptionEnds2.
  ///
  /// In uk, this message translates to:
  /// **'Підписка закінчується через {days} дн. Продовжіть її.'**
  String bannerSubscriptionEnds2(String days);

  /// No description provided for @bannerGrace.
  ///
  /// In uk, this message translates to:
  /// **'Підписка закінчилась. Усе працює до {date}, далі доступ буде обмежено.'**
  String bannerGrace(String date);

  /// No description provided for @bannerRestricted.
  ///
  /// In uk, this message translates to:
  /// **'Доступ обмежено: перегляд і повернення. Оплатіть, щоб продовжити.'**
  String get bannerRestricted;

  /// No description provided for @bannerRestrictedWorker.
  ///
  /// In uk, this message translates to:
  /// **'Доступ обмежено: перегляд і повернення. Підписку оплачує власник компанії.'**
  String get bannerRestrictedWorker;

  /// No description provided for @restrictedHint.
  ///
  /// In uk, this message translates to:
  /// **'Нові видачі й передачі недоступні, доки не оплачено підписку.'**
  String get restrictedHint;

  /// No description provided for @appIconTitle.
  ///
  /// In uk, this message translates to:
  /// **'Піктограма застосунку'**
  String get appIconTitle;

  /// No description provided for @appIconIntro.
  ///
  /// In uk, this message translates to:
  /// **'Оберіть вигляд піктограми на екрані телефона. Вибір зберігається на телефоні, інтернет не потрібен.'**
  String get appIconIntro;

  /// No description provided for @appIconWarning.
  ///
  /// In uk, this message translates to:
  /// **'Лаунчер може оновити піктограму із затримкою, а застосунок на мить закритися. Якщо піктограма не змінилась, зачекайте або перезапустіть головний екран.'**
  String get appIconWarning;

  /// No description provided for @appIconConfirmTitle.
  ///
  /// In uk, this message translates to:
  /// **'Змінити піктограму?'**
  String get appIconConfirmTitle;

  /// No description provided for @appIconApply.
  ///
  /// In uk, this message translates to:
  /// **'Змінити'**
  String get appIconApply;

  /// No description provided for @appIconChanged.
  ///
  /// In uk, this message translates to:
  /// **'Піктограму змінено'**
  String get appIconChanged;

  /// No description provided for @appIconFailed.
  ///
  /// In uk, this message translates to:
  /// **'Не вдалося змінити піктограму'**
  String get appIconFailed;

  /// No description provided for @appIconUnsupported.
  ///
  /// In uk, this message translates to:
  /// **'На цьому пристрої вибір піктограми недоступний.'**
  String get appIconUnsupported;

  /// No description provided for @appIconName.
  ///
  /// In uk, this message translates to:
  /// **'Темна'**
  String get appIconName;

  /// No description provided for @appIconName2.
  ///
  /// In uk, this message translates to:
  /// **'Світла'**
  String get appIconName2;

  /// No description provided for @appIconName3.
  ///
  /// In uk, this message translates to:
  /// **'Одноколірна'**
  String get appIconName3;

  /// No description provided for @appIconName4.
  ///
  /// In uk, this message translates to:
  /// **'Основна'**
  String get appIconName4;

  /// No description provided for @tourTitle.
  ///
  /// In uk, this message translates to:
  /// **'Як користуватись ToolSnap'**
  String get tourTitle;

  /// No description provided for @tourSkip.
  ///
  /// In uk, this message translates to:
  /// **'Пропустити'**
  String get tourSkip;

  /// No description provided for @tourNext.
  ///
  /// In uk, this message translates to:
  /// **'Далі'**
  String get tourNext;

  /// No description provided for @tourDone.
  ///
  /// In uk, this message translates to:
  /// **'Зрозуміло'**
  String get tourDone;

  /// No description provided for @tourSteps.
  ///
  /// In uk, this message translates to:
  /// **'Це демо'**
  String get tourSteps;

  /// No description provided for @tourSteps2.
  ///
  /// In uk, this message translates to:
  /// **'Ви бачите приклади: інструменти, транспорт, борги. Усе, що ви тут робите, лишається на телефоні й нікуди не надсилається.'**
  String get tourSteps2;

  /// No description provided for @tourSteps3.
  ///
  /// In uk, this message translates to:
  /// **'Взяти інструмент'**
  String get tourSteps3;

  /// No description provided for @tourSteps4.
  ///
  /// In uk, this message translates to:
  /// **'Натисніть «Взяти інструмент», сфотографуйте його. Застосунок розпізнає тип і модель, а ви оберете конкретний екземпляр і за потреби термін повернення. У демо розпізнавання — готовий приклад.'**
  String get tourSteps4;

  /// No description provided for @tourSteps5.
  ///
  /// In uk, this message translates to:
  /// **'Повернути інструмент'**
  String get tourSteps5;

  /// No description provided for @tourSteps6.
  ///
  /// In uk, this message translates to:
  /// **'Натисніть «Повернути інструмент» і сфотографуйте. Якщо інструмент пошкоджено, увімкніть позначку й опишіть, що сталося — рішення ухвалить адміністратор.'**
  String get tourSteps6;

  /// No description provided for @tourSteps7.
  ///
  /// In uk, this message translates to:
  /// **'Передати колезі'**
  String get tourSteps7;

  /// No description provided for @tourSteps8.
  ///
  /// In uk, this message translates to:
  /// **'Відкрийте «Мої інструменти», оберіть інструмент і «Передати». Колега побачить запит у «Передачах» і прийме його або відхилить.'**
  String get tourSteps8;

  /// No description provided for @tourSteps9.
  ///
  /// In uk, this message translates to:
  /// **'Транспорт і заправки'**
  String get tourSteps9;

  /// No description provided for @tourSteps10.
  ///
  /// In uk, this message translates to:
  /// **'У розділі «Техніка» беріть техніку за номером, повертайте її та вносьте заправки з фото чека.'**
  String get tourSteps10;

  /// No description provided for @tourSteps11.
  ///
  /// In uk, this message translates to:
  /// **'Без інтернету'**
  String get tourSteps11;

  /// No description provided for @tourSteps12.
  ///
  /// In uk, this message translates to:
  /// **'Усе, що ви робите без зв\'язку, зберігається й відправляється, щойно інтернет з\'явиться. Подивитись або прибрати невдалі дії можна в «Черзі дій».'**
  String get tourSteps12;

  /// No description provided for @tourSteps13.
  ///
  /// In uk, this message translates to:
  /// **'Далі — справжній облік'**
  String get tourSteps13;

  /// No description provided for @tourSteps14.
  ///
  /// In uk, this message translates to:
  /// **'Коли будете готові, оплатіть підписку в розділі «Підписка». Демо зміниться вашими даними, а в профілі з\'явиться адреса панелі адміністратора. Цей інструктаж можна відкрити знову в меню.'**
  String get tourSteps14;

  /// No description provided for @roleTitle.
  ///
  /// In uk, this message translates to:
  /// **'Власник компанії'**
  String get roleTitle;

  /// No description provided for @roleTitle2.
  ///
  /// In uk, this message translates to:
  /// **'Адміністратор'**
  String get roleTitle2;

  /// No description provided for @roleTitle3.
  ///
  /// In uk, this message translates to:
  /// **'Працівник'**
  String get roleTitle3;

  /// No description provided for @roleTitle4.
  ///
  /// In uk, this message translates to:
  /// **'Розробник застосунку'**
  String get roleTitle4;

  /// No description provided for @languageTitle.
  ///
  /// In uk, this message translates to:
  /// **'Мова'**
  String get languageTitle;

  /// No description provided for @durationMinutes.
  ///
  /// In uk, this message translates to:
  /// **'{minutes} хв'**
  String durationMinutes(String minutes);

  /// No description provided for @durationHours.
  ///
  /// In uk, this message translates to:
  /// **'{hours} год'**
  String durationHours(String hours);

  /// No description provided for @durationBoth.
  ///
  /// In uk, this message translates to:
  /// **'{hours} год {minutes} хв'**
  String durationBoth(String hours, String minutes);

  /// No description provided for @meters.
  ///
  /// In uk, this message translates to:
  /// **'{value} м'**
  String meters(String value);

  /// No description provided for @kilometers.
  ///
  /// In uk, this message translates to:
  /// **'{value} км'**
  String kilometers(String value);

  /// No description provided for @litres.
  ///
  /// In uk, this message translates to:
  /// **'{value} л'**
  String litres(String value);

  /// No description provided for @deadlineChannel.
  ///
  /// In uk, this message translates to:
  /// **'Терміни повернення'**
  String get deadlineChannel;

  /// No description provided for @deadlineChannelHint.
  ///
  /// In uk, this message translates to:
  /// **'Нагадування про повернення інструмента'**
  String get deadlineChannelHint;

  /// No description provided for @priceAmount.
  ///
  /// In uk, this message translates to:
  /// **'{value} ₴'**
  String priceAmount(String value);

  /// No description provided for @menuWork.
  ///
  /// In uk, this message translates to:
  /// **'Робота'**
  String get menuWork;

  /// No description provided for @menuHistoryDebts.
  ///
  /// In uk, this message translates to:
  /// **'Історія та борги'**
  String get menuHistoryDebts;

  /// No description provided for @tabTools.
  ///
  /// In uk, this message translates to:
  /// **'Інструменти'**
  String get tabTools;

  /// No description provided for @tabHistory.
  ///
  /// In uk, this message translates to:
  /// **'Історія'**
  String get tabHistory;

  /// No description provided for @tabDebts.
  ///
  /// In uk, this message translates to:
  /// **'Борги'**
  String get tabDebts;

  /// No description provided for @headerColor.
  ///
  /// In uk, this message translates to:
  /// **'Колір шапки'**
  String get headerColor;

  /// No description provided for @headerColorDefault.
  ///
  /// In uk, this message translates to:
  /// **'Стандартний'**
  String get headerColorDefault;

  /// No description provided for @reportDamage.
  ///
  /// In uk, this message translates to:
  /// **'Повідомити про пошкодження'**
  String get reportDamage;

  /// No description provided for @damagePhotoRequired.
  ///
  /// In uk, this message translates to:
  /// **'Зробіть фото пошкодження.'**
  String get damagePhotoRequired;

  /// No description provided for @damageSent.
  ///
  /// In uk, this message translates to:
  /// **'Репорт збережено.'**
  String get damageSent;

  /// No description provided for @damageKnown.
  ///
  /// In uk, this message translates to:
  /// **'Працівник знав про пошкодження'**
  String get damageKnown;

  /// No description provided for @damageType.
  ///
  /// In uk, this message translates to:
  /// **'Тип'**
  String get damageType;

  /// No description provided for @damagePlace.
  ///
  /// In uk, this message translates to:
  /// **'Місце'**
  String get damagePlace;

  /// No description provided for @severityTitle.
  ///
  /// In uk, this message translates to:
  /// **'Критичність'**
  String get severityTitle;

  /// No description provided for @damageSend.
  ///
  /// In uk, this message translates to:
  /// **'Надіслати репорт'**
  String get damageSend;

  /// No description provided for @damagedWarningTitle.
  ///
  /// In uk, this message translates to:
  /// **'Є пошкодження'**
  String get damagedWarningTitle;

  /// No description provided for @conditionAdminsTold.
  ///
  /// In uk, this message translates to:
  /// **'Адміністратор отримає сповіщення, що ви її берете.'**
  String get conditionAdminsTold;

  /// No description provided for @conditionNoReason.
  ///
  /// In uk, this message translates to:
  /// **'Причину не вказано. Уточніть в адміністратора.'**
  String get conditionNoReason;

  /// No description provided for @vehicleWrittenOff.
  ///
  /// In uk, this message translates to:
  /// **'Списана: взяти не можна'**
  String get vehicleWrittenOff;

  /// No description provided for @vehicleInService.
  ///
  /// In uk, this message translates to:
  /// **'Техніка на ТО'**
  String get vehicleInService;

  /// No description provided for @vehicleInRepair.
  ///
  /// In uk, this message translates to:
  /// **'Техніка в ремонті'**
  String get vehicleInRepair;

  /// No description provided for @continueTaking.
  ///
  /// In uk, this message translates to:
  /// **'Продовжити взяття'**
  String get continueTaking;

  /// No description provided for @lastHolders.
  ///
  /// In uk, this message translates to:
  /// **'Останні, хто тримав'**
  String get lastHolders;

  /// No description provided for @severityMinor.
  ///
  /// In uk, this message translates to:
  /// **'Дрібне, працює'**
  String get severityMinor;

  /// No description provided for @severityPartial.
  ///
  /// In uk, this message translates to:
  /// **'Працює частково'**
  String get severityPartial;

  /// No description provided for @severityBroken.
  ///
  /// In uk, this message translates to:
  /// **'Не працює'**
  String get severityBroken;

  /// No description provided for @typeFailure.
  ///
  /// In uk, this message translates to:
  /// **'Несправність'**
  String get typeFailure;

  /// No description provided for @typeAccident.
  ///
  /// In uk, this message translates to:
  /// **'ДТП'**
  String get typeAccident;

  /// No description provided for @typeEngine.
  ///
  /// In uk, this message translates to:
  /// **'Двигун'**
  String get typeEngine;

  /// No description provided for @typeTires.
  ///
  /// In uk, this message translates to:
  /// **'Шини'**
  String get typeTires;

  /// No description provided for @typeOther.
  ///
  /// In uk, this message translates to:
  /// **'Інше'**
  String get typeOther;

  /// No description provided for @vehicleDebt.
  ///
  /// In uk, this message translates to:
  /// **'Борг за техніку'**
  String get vehicleDebt;

  /// No description provided for @addInvoice.
  ///
  /// In uk, this message translates to:
  /// **'Додати рахунок за ремонт'**
  String get addInvoice;

  /// No description provided for @invoiceAdded.
  ///
  /// In uk, this message translates to:
  /// **'Рахунок додано.'**
  String get invoiceAdded;

  /// No description provided for @myReports.
  ///
  /// In uk, this message translates to:
  /// **'Мої репорти'**
  String get myReports;

  /// No description provided for @noticeReportConfirmed.
  ///
  /// In uk, this message translates to:
  /// **'Репорт про пошкодження підтверджено'**
  String get noticeReportConfirmed;

  /// No description provided for @noticeReportRejected.
  ///
  /// In uk, this message translates to:
  /// **'Репорт про пошкодження відхилено'**
  String get noticeReportRejected;

  /// No description provided for @noticeCriticalTool.
  ///
  /// In uk, this message translates to:
  /// **'Інструмент не працює'**
  String get noticeCriticalTool;

  /// No description provided for @noticeCriticalVehicle.
  ///
  /// In uk, this message translates to:
  /// **'Критична несправність техніки'**
  String get noticeCriticalVehicle;

  /// No description provided for @paidMark.
  ///
  /// In uk, this message translates to:
  /// **'Сплачено'**
  String get paidMark;

  /// No description provided for @genericModel.
  ///
  /// In uk, this message translates to:
  /// **'{name}, модель не вказано'**
  String genericModel(String name);

  /// No description provided for @genericBrand.
  ///
  /// In uk, this message translates to:
  /// **'Без бренду'**
  String get genericBrand;

  /// No description provided for @decimalMark.
  ///
  /// In uk, this message translates to:
  /// **','**
  String get decimalMark;

  /// No description provided for @homeHello.
  ///
  /// In uk, this message translates to:
  /// **'Вітаємо!'**
  String get homeHello;

  /// No description provided for @homeHeld.
  ///
  /// In uk, this message translates to:
  /// **'На руках'**
  String get homeHeld;

  /// No description provided for @homeOverdue.
  ///
  /// In uk, this message translates to:
  /// **'Прострочено'**
  String get homeOverdue;

  /// No description provided for @homeTransfers.
  ///
  /// In uk, this message translates to:
  /// **'Запити'**
  String get homeTransfers;

  /// No description provided for @homeRecent.
  ///
  /// In uk, this message translates to:
  /// **'Останні події'**
  String get homeRecent;

  /// No description provided for @whereTitle.
  ///
  /// In uk, this message translates to:
  /// **'Де інструмент'**
  String get whereTitle;

  /// No description provided for @whereHint.
  ///
  /// In uk, this message translates to:
  /// **'Хто тримає й коли звільниться'**
  String get whereHint;

  /// No description provided for @whereSearch.
  ///
  /// In uk, this message translates to:
  /// **'Інструмент, номер, людина або об\'єкт'**
  String get whereSearch;

  /// No description provided for @whereNothing.
  ///
  /// In uk, this message translates to:
  /// **'Нічого не знайдено'**
  String get whereNothing;

  /// No description provided for @whereUnknown.
  ///
  /// In uk, this message translates to:
  /// **'Такого інструмента у вашій компанії немає'**
  String get whereUnknown;

  /// No description provided for @whereFree.
  ///
  /// In uk, this message translates to:
  /// **'Вільний'**
  String get whereFree;

  /// No description provided for @whereService.
  ///
  /// In uk, this message translates to:
  /// **'На обслуговуванні'**
  String get whereService;

  /// No description provided for @whereLost.
  ///
  /// In uk, this message translates to:
  /// **'Втрачений'**
  String get whereLost;

  /// No description provided for @whereWrittenOff.
  ///
  /// In uk, this message translates to:
  /// **'Списаний'**
  String get whereWrittenOff;

  /// No description provided for @whereNoTerm.
  ///
  /// In uk, this message translates to:
  /// **'Термін повернення не вказано'**
  String get whereNoTerm;

  /// No description provided for @whereFreeAt.
  ///
  /// In uk, this message translates to:
  /// **'Вільний · {place}'**
  String whereFreeAt(String place);

  /// No description provided for @whereRentedOut.
  ///
  /// In uk, this message translates to:
  /// **'В оренді'**
  String get whereRentedOut;

  /// No description provided for @whereRented.
  ///
  /// In uk, this message translates to:
  /// **'В оренді: {name}'**
  String whereRented(String name);

  /// No description provided for @whereFreeOn.
  ///
  /// In uk, this message translates to:
  /// **'Звільниться {date}'**
  String whereFreeOn(String date);

  /// No description provided for @whereLate.
  ///
  /// In uk, this message translates to:
  /// **'Мали повернути {date}'**
  String whereLate(String date);

  /// No description provided for @qrScan.
  ///
  /// In uk, this message translates to:
  /// **'Сканувати QR'**
  String get qrScan;

  /// No description provided for @qrScanHint.
  ///
  /// In uk, this message translates to:
  /// **'Наліпка на інструменті: взяти або повернути'**
  String get qrScanHint;

  /// No description provided for @qrTorch.
  ///
  /// In uk, this message translates to:
  /// **'Ліхтарик'**
  String get qrTorch;

  /// No description provided for @qrHint.
  ///
  /// In uk, this message translates to:
  /// **'Наведіть камеру на QR-наліпку інструмента'**
  String get qrHint;

  /// No description provided for @qrDenied.
  ///
  /// In uk, this message translates to:
  /// **'Немає доступу до камери. Дозвольте його в налаштуваннях телефона.'**
  String get qrDenied;

  /// No description provided for @qrForeign.
  ///
  /// In uk, this message translates to:
  /// **'Це не наліпка ToolSnap'**
  String get qrForeign;

  /// No description provided for @qrForget.
  ///
  /// In uk, this message translates to:
  /// **'Інший інструмент'**
  String get qrForget;

  /// No description provided for @qrNext.
  ///
  /// In uk, this message translates to:
  /// **'Далі'**
  String get qrNext;

  /// No description provided for @qrFound.
  ///
  /// In uk, this message translates to:
  /// **'Знайдено за наліпкою'**
  String get qrFound;

  /// No description provided for @knownToolHint.
  ///
  /// In uk, this message translates to:
  /// **'Інструмент уже відомий. Лишилося одне фото, розпізнавання не потрібне.'**
  String get knownToolHint;

  /// No description provided for @chosenFromCard.
  ///
  /// In uk, this message translates to:
  /// **'Вибрано з картки інструмента'**
  String get chosenFromCard;

  /// No description provided for @showcaseTitle.
  ///
  /// In uk, this message translates to:
  /// **'Режим презентації'**
  String get showcaseTitle;

  /// No description provided for @showcasePreparing.
  ///
  /// In uk, this message translates to:
  /// **'Готуємо приклади…'**
  String get showcasePreparing;

  /// No description provided for @showcaseBanner.
  ///
  /// In uk, this message translates to:
  /// **'Презентація: дані вигадані'**
  String get showcaseBanner;

  /// No description provided for @showcaseManage.
  ///
  /// In uk, this message translates to:
  /// **'Керувати'**
  String get showcaseManage;

  /// No description provided for @showcaseAbout.
  ///
  /// In uk, this message translates to:
  /// **'Застосунок покаже вигадану компанію: інструменти й техніку з фото, видачі, борги, оренду. Можна брати, повертати й передавати по-справжньому.'**
  String get showcaseAbout;

  /// No description provided for @showcaseSafe.
  ///
  /// In uk, this message translates to:
  /// **'Ваші дані й невідправлені дії не змінюються. Потрібен зв\'язок. Перезапуск застосунку вимикає режим.'**
  String get showcaseSafe;

  /// No description provided for @showcaseAs.
  ///
  /// In uk, this message translates to:
  /// **'Показувати від імені'**
  String get showcaseAs;

  /// No description provided for @showcaseReset.
  ///
  /// In uk, this message translates to:
  /// **'Скинути приклади'**
  String get showcaseReset;

  /// No description provided for @showcaseResetTitle.
  ///
  /// In uk, this message translates to:
  /// **'Скинути приклади?'**
  String get showcaseResetTitle;

  /// No description provided for @showcaseResetText.
  ///
  /// In uk, this message translates to:
  /// **'Усе, що змінили під час показу, зникне. Справжніх даних це не стосується.'**
  String get showcaseResetText;

  /// No description provided for @manualNeedsPhoto.
  ///
  /// In uk, this message translates to:
  /// **'Обрати вручну можна після фото: без нього дію не приймаємо.'**
  String get manualNeedsPhoto;

  /// No description provided for @notificationNew.
  ///
  /// In uk, this message translates to:
  /// **'Нове'**
  String get notificationNew;

  /// No description provided for @homeAll.
  ///
  /// In uk, this message translates to:
  /// **'Уся історія'**
  String get homeAll;

  /// No description provided for @homeShiftOff.
  ///
  /// In uk, this message translates to:
  /// **'Зміну не розпочато'**
  String get homeShiftOff;

  /// No description provided for @homeShiftOn.
  ///
  /// In uk, this message translates to:
  /// **'Зміна триває'**
  String get homeShiftOn;

  /// No description provided for @confirmOther.
  ///
  /// In uk, this message translates to:
  /// **'Це інший інструмент'**
  String get confirmOther;

  /// No description provided for @takeShot.
  ///
  /// In uk, this message translates to:
  /// **'Зробити знімок'**
  String get takeShot;

  /// No description provided for @shotFailed.
  ///
  /// In uk, this message translates to:
  /// **'Знімок не вдався. Спробуйте ще раз.'**
  String get shotFailed;

  /// No description provided for @torchOn.
  ///
  /// In uk, this message translates to:
  /// **'Увімкнути ліхтарик'**
  String get torchOn;

  /// No description provided for @torchOff.
  ///
  /// In uk, this message translates to:
  /// **'Вимкнути ліхтарик'**
  String get torchOff;

  /// No description provided for @torchFailed.
  ///
  /// In uk, this message translates to:
  /// **'Ліхтарик недоступний.'**
  String get torchFailed;

  /// No description provided for @retakeShot.
  ///
  /// In uk, this message translates to:
  /// **'Перезняти'**
  String get retakeShot;

  /// No description provided for @keepShot.
  ///
  /// In uk, this message translates to:
  /// **'Залишити'**
  String get keepShot;

  /// No description provided for @rotatePhoneHint.
  ///
  /// In uk, this message translates to:
  /// **'Поверніть телефон горизонтально: контур стане більшим.'**
  String get rotatePhoneHint;

  /// No description provided for @editSent.
  ///
  /// In uk, this message translates to:
  /// **'Зміни надіслано.'**
  String get editSent;

  /// No description provided for @editShift.
  ///
  /// In uk, this message translates to:
  /// **'Виправити зміну'**
  String get editShift;

  /// No description provided for @addShift.
  ///
  /// In uk, this message translates to:
  /// **'Додати зміну'**
  String get addShift;

  /// No description provided for @editReport.
  ///
  /// In uk, this message translates to:
  /// **'Редагувати звіт'**
  String get editReport;

  /// No description provided for @confirmEdits.
  ///
  /// In uk, this message translates to:
  /// **'Підтвердіть ваші редагування'**
  String get confirmEdits;

  /// No description provided for @confirmEditsHint.
  ///
  /// In uk, this message translates to:
  /// **'Без підтвердження нічого не надсилається.'**
  String get confirmEditsHint;

  /// No description provided for @editReason.
  ///
  /// In uk, this message translates to:
  /// **'Причина'**
  String get editReason;

  /// No description provided for @editReasonRequired.
  ///
  /// In uk, this message translates to:
  /// **'Вкажіть причину.'**
  String get editReasonRequired;

  /// No description provided for @breakIncomplete.
  ///
  /// In uk, this message translates to:
  /// **'Вкажіть і початок, і кінець перерви.'**
  String get breakIncomplete;

  /// No description provided for @editDiscardTitle.
  ///
  /// In uk, this message translates to:
  /// **'Прибрати правку?'**
  String get editDiscardTitle;

  /// No description provided for @editDiscardText.
  ///
  /// In uk, this message translates to:
  /// **'Її текст і нові фото буде стерто з телефона.'**
  String get editDiscardText;

  /// No description provided for @shiftFrom.
  ///
  /// In uk, this message translates to:
  /// **'Початок'**
  String get shiftFrom;

  /// No description provided for @shiftTo.
  ///
  /// In uk, this message translates to:
  /// **'Кінець'**
  String get shiftTo;

  /// No description provided for @breakFrom.
  ///
  /// In uk, this message translates to:
  /// **'Початок перерви'**
  String get breakFrom;

  /// No description provided for @breakTo.
  ///
  /// In uk, this message translates to:
  /// **'Кінець перерви'**
  String get breakTo;

  /// No description provided for @savePlain.
  ///
  /// In uk, this message translates to:
  /// **'Зберегти'**
  String get savePlain;

  /// No description provided for @markManual.
  ///
  /// In uk, this message translates to:
  /// **'додано вручну'**
  String get markManual;

  /// No description provided for @markEdited.
  ///
  /// In uk, this message translates to:
  /// **'змінено'**
  String get markEdited;

  /// No description provided for @markRevised.
  ///
  /// In uk, this message translates to:
  /// **'відредаговано'**
  String get markRevised;

  /// No description provided for @addPhotoLabel.
  ///
  /// In uk, this message translates to:
  /// **'Додати фото'**
  String get addPhotoLabel;

  /// No description provided for @editDrafted.
  ///
  /// In uk, this message translates to:
  /// **'Без зв\'язку: чернетку збережено. Підтвердіть до {date}.'**
  String editDrafted(String date);

  /// No description provided for @editDeadline.
  ///
  /// In uk, this message translates to:
  /// **'Крайній термін: {date}'**
  String editDeadline(String date);

  /// No description provided for @removePhotoNumber.
  ///
  /// In uk, this message translates to:
  /// **'Прибрати фото {number}'**
  String removePhotoNumber(String number);

  /// No description provided for @err_access_code_invalid.
  ///
  /// In uk, this message translates to:
  /// **'Код неправильний або вже недійсний.'**
  String get err_access_code_invalid;

  /// No description provided for @err_access_denied.
  ///
  /// In uk, this message translates to:
  /// **'Доступ заборонено'**
  String get err_access_denied;

  /// No description provided for @err_action_not_accepted.
  ///
  /// In uk, this message translates to:
  /// **'Сервер не прийняв дію.'**
  String get err_action_not_accepted;

  /// No description provided for @err_action_type_already_exists.
  ///
  /// In uk, this message translates to:
  /// **'Такий запис уже є.'**
  String get err_action_type_already_exists;

  /// No description provided for @err_action_type_not_found.
  ///
  /// In uk, this message translates to:
  /// **'Тип дії не знайдено.'**
  String get err_action_type_not_found;

  /// No description provided for @err_action_type_not_found_for_photo_session.
  ///
  /// In uk, this message translates to:
  /// **'Тип дії не знайдено.'**
  String get err_action_type_not_found_for_photo_session;

  /// No description provided for @err_action_type_required.
  ///
  /// In uk, this message translates to:
  /// **'ActionTypeId є обов\'язковим.'**
  String get err_action_type_required;

  /// No description provided for @err_action_value_invalid.
  ///
  /// In uk, this message translates to:
  /// **'Завеликий текст або число: виправте й надішліть ще раз.'**
  String get err_action_value_invalid;

  /// No description provided for @err_active_assignment_not_found.
  ///
  /// In uk, this message translates to:
  /// **'Активної видачі цього інструмента за цим користувачем немає.'**
  String get err_active_assignment_not_found;

  /// No description provided for @err_admin_login_denied.
  ///
  /// In uk, this message translates to:
  /// **'Вхід відхилено в застосунку.'**
  String get err_admin_login_denied;

  /// No description provided for @err_admin_login_expired.
  ///
  /// In uk, this message translates to:
  /// **'Код прострочено. Запросіть новий.'**
  String get err_admin_login_expired;

  /// No description provided for @err_admin_login_forbidden.
  ///
  /// In uk, this message translates to:
  /// **'Підтверджувати вхід може лише власник компанії чи адміністратор.'**
  String get err_admin_login_forbidden;

  /// No description provided for @err_admin_login_not_found.
  ///
  /// In uk, this message translates to:
  /// **'Такого коду немає або він уже не діє.'**
  String get err_admin_login_not_found;

  /// No description provided for @err_admin_login_pending.
  ///
  /// In uk, this message translates to:
  /// **'Очікуємо підтвердження в застосунку.'**
  String get err_admin_login_pending;

  /// No description provided for @err_admin_login_subscription.
  ///
  /// In uk, this message translates to:
  /// **'Панель відкривається після оплати підписки.'**
  String get err_admin_login_subscription;

  /// No description provided for @err_admin_panel_forbidden.
  ///
  /// In uk, this message translates to:
  /// **'Немає доступу до панелі.'**
  String get err_admin_panel_forbidden;

  /// No description provided for @err_admin_panel_role_forbidden.
  ///
  /// In uk, this message translates to:
  /// **'Панель лише для власника компанії, адміністратора й розробника застосунку.'**
  String get err_admin_panel_role_forbidden;

  /// No description provided for @err_admin_password_login_disabled.
  ///
  /// In uk, this message translates to:
  /// **'У панель входять за кодом із мобільного застосунку.'**
  String get err_admin_password_login_disabled;

  /// No description provided for @err_amount_not_positive.
  ///
  /// In uk, this message translates to:
  /// **'Сума має бути більшою за нуль.'**
  String get err_amount_not_positive;

  /// No description provided for @err_brand_already_exists.
  ///
  /// In uk, this message translates to:
  /// **'Такий запис уже є.'**
  String get err_brand_already_exists;

  /// No description provided for @err_brand_id_empty.
  ///
  /// In uk, this message translates to:
  /// **'Якщо BrandId заданий, він не може бути Guid.Empty.'**
  String get err_brand_id_empty;

  /// No description provided for @err_brand_not_found.
  ///
  /// In uk, this message translates to:
  /// **'Бренд не знайдено.'**
  String get err_brand_not_found;

  /// No description provided for @err_brand_not_found_for_detected_tool.
  ///
  /// In uk, this message translates to:
  /// **'Бренд не знайдено.'**
  String get err_brand_not_found_for_detected_tool;

  /// No description provided for @err_brand_not_found_for_model.
  ///
  /// In uk, this message translates to:
  /// **'Бренд не знайдено.'**
  String get err_brand_not_found_for_model;

  /// No description provided for @err_brand_not_found_for_tool.
  ///
  /// In uk, this message translates to:
  /// **'Бренд не знайдено.'**
  String get err_brand_not_found_for_tool;

  /// No description provided for @err_break_already_running.
  ///
  /// In uk, this message translates to:
  /// **'Перерва вже триває.'**
  String get err_break_already_running;

  /// No description provided for @err_break_before_shift.
  ///
  /// In uk, this message translates to:
  /// **'Перерва раніша за початок зміни.'**
  String get err_break_before_shift;

  /// No description provided for @err_break_not_running.
  ///
  /// In uk, this message translates to:
  /// **'Перерви, яку можна закінчити, немає.'**
  String get err_break_not_running;

  /// No description provided for @err_breaks_outside_shift.
  ///
  /// In uk, this message translates to:
  /// **'Перерви мають бути в межах зміни й не перетинатися.'**
  String get err_breaks_outside_shift;

  /// No description provided for @err_cancel_reason_required.
  ///
  /// In uk, this message translates to:
  /// **'Вкажіть причину скасування.'**
  String get err_cancel_reason_required;

  /// No description provided for @err_claim_description_required.
  ///
  /// In uk, this message translates to:
  /// **'Додайте опис квитанції.'**
  String get err_claim_description_required;

  /// No description provided for @err_claim_file_type.
  ///
  /// In uk, this message translates to:
  /// **'Підходять лише фото та PDF.'**
  String get err_claim_file_type;

  /// No description provided for @err_claim_file_types.
  ///
  /// In uk, this message translates to:
  /// **'Приймаються лише фото (JPEG, PNG, WebP, HEIC) та PDF.'**
  String get err_claim_file_types;

  /// No description provided for @err_color_invalid.
  ///
  /// In uk, this message translates to:
  /// **'Колір задається як #RRGGBB.'**
  String get err_color_invalid;

  /// No description provided for @err_comment_empty.
  ///
  /// In uk, this message translates to:
  /// **'Коментар порожній.'**
  String get err_comment_empty;

  /// No description provided for @err_comment_too_long.
  ///
  /// In uk, this message translates to:
  /// **'Коментар задовгий.'**
  String get err_comment_too_long;

  /// No description provided for @err_company_name_taken.
  ///
  /// In uk, this message translates to:
  /// **'Компанія з такою назвою вже зареєстрована. Уточніть назву.'**
  String get err_company_name_taken;

  /// No description provided for @err_contour_fields_required.
  ///
  /// In uk, this message translates to:
  /// **'Вкажіть вид, назву й сторону контуру.'**
  String get err_contour_fields_required;

  /// No description provided for @err_contour_not_found.
  ///
  /// In uk, this message translates to:
  /// **'Такого контуру немає.'**
  String get err_contour_not_found;

  /// No description provided for @err_contour_path_invalid.
  ///
  /// In uk, this message translates to:
  /// **'Контур — лише команди M, L, C, Z з абсолютними координатами.'**
  String get err_contour_path_invalid;

  /// No description provided for @err_contour_side_unknown.
  ///
  /// In uk, this message translates to:
  /// **'Невідома сторона.'**
  String get err_contour_side_unknown;

  /// No description provided for @err_contour_sides_required.
  ///
  /// In uk, this message translates to:
  /// **'Виберіть обов\'язкові сторони.'**
  String get err_contour_sides_required;

  /// No description provided for @err_correction_reason_required.
  ///
  /// In uk, this message translates to:
  /// **'Вкажіть причину виправлення.'**
  String get err_correction_reason_required;

  /// No description provided for @err_damage_description_required.
  ///
  /// In uk, this message translates to:
  /// **'Опишіть пошкодження інструмента.'**
  String get err_damage_description_required;

  /// No description provided for @err_damage_photo_required.
  ///
  /// In uk, this message translates to:
  /// **'Додайте фото пошкодження з камери.'**
  String get err_damage_photo_required;

  /// No description provided for @err_debt_not_found.
  ///
  /// In uk, this message translates to:
  /// **'Борг не знайдено.'**
  String get err_debt_not_found;

  /// No description provided for @err_default_role_not_found.
  ///
  /// In uk, this message translates to:
  /// **'Типову роль не знайдено.'**
  String get err_default_role_not_found;

  /// No description provided for @err_dependency_failed.
  ///
  /// In uk, this message translates to:
  /// **'Не пройшла попередня дія, від якої залежить ця.'**
  String get err_dependency_failed;

  /// No description provided for @err_detected_tool_not_found.
  ///
  /// In uk, this message translates to:
  /// **'Розпізнаний інструмент не знайдено.'**
  String get err_detected_tool_not_found;

  /// No description provided for @err_detected_tool_not_found_for_tool_assignment.
  ///
  /// In uk, this message translates to:
  /// **'Розпізнаний інструмент не знайдено.'**
  String get err_detected_tool_not_found_for_tool_assignment;

  /// No description provided for @err_detection_cancelled.
  ///
  /// In uk, this message translates to:
  /// **'Розпізнавання скасовано.'**
  String get err_detection_cancelled;

  /// No description provided for @err_detection_daily_limit.
  ///
  /// In uk, this message translates to:
  /// **'Денний ліміт розпізнавань вичерпано. Оберіть інструмент вручну.'**
  String get err_detection_daily_limit;

  /// No description provided for @err_detection_failed.
  ///
  /// In uk, this message translates to:
  /// **'Розпізнавання не вдалося.'**
  String get err_detection_failed;

  /// No description provided for @err_detection_limit_range.
  ///
  /// In uk, this message translates to:
  /// **'Ліміт має бути від 0 до {max}.'**
  String err_detection_limit_range(String max);

  /// No description provided for @err_detection_no_photos.
  ///
  /// In uk, this message translates to:
  /// **'У сесії немає фото.'**
  String get err_detection_no_photos;

  /// No description provided for @err_detection_not_configured.
  ///
  /// In uk, this message translates to:
  /// **'Розпізнавання не налаштовано.'**
  String get err_detection_not_configured;

  /// No description provided for @err_developer_no_company_data.
  ///
  /// In uk, this message translates to:
  /// **'Розробнику застосунку дані компаній недоступні.'**
  String get err_developer_no_company_data;

  /// No description provided for @err_device_disabled_before_send.
  ///
  /// In uk, this message translates to:
  /// **'Пристрій вимкнено до відправлення.'**
  String get err_device_disabled_before_send;

  /// No description provided for @err_dictionary_duplicate.
  ///
  /// In uk, this message translates to:
  /// **'Запис із такою назвою вже є.'**
  String get err_dictionary_duplicate;

  /// No description provided for @err_dictionary_protected.
  ///
  /// In uk, this message translates to:
  /// **'Цей запис використовується системою — змінити чи видалити його не можна.'**
  String get err_dictionary_protected;

  /// No description provided for @err_dictionary_system_entry.
  ///
  /// In uk, this message translates to:
  /// **'Системний запис може змінити лише розробник застосунку.'**
  String get err_dictionary_system_entry;

  /// No description provided for @err_document_type_not_found.
  ///
  /// In uk, this message translates to:
  /// **'Тип документа не знайдено.'**
  String get err_document_type_not_found;

  /// No description provided for @err_edit_deadline_passed.
  ///
  /// In uk, this message translates to:
  /// **'Строк редагування минув: зверніться до адміністратора.'**
  String get err_edit_deadline_passed;

  /// No description provided for @err_edit_policy_range.
  ///
  /// In uk, this message translates to:
  /// **'Днів — 0–366, робочий день — 1–15, година — 0–23.'**
  String get err_edit_policy_range;

  /// No description provided for @err_email_already_exists.
  ///
  /// In uk, this message translates to:
  /// **'Такий email уже зайнятий.'**
  String get err_email_already_exists;

  /// No description provided for @err_email_taken.
  ///
  /// In uk, this message translates to:
  /// **'Такий email уже зайнятий.'**
  String get err_email_taken;

  /// No description provided for @err_email_same.
  ///
  /// In uk, this message translates to:
  /// **'Це вже ваша пошта.'**
  String get err_email_same;

  /// No description provided for @err_email_invalid.
  ///
  /// In uk, this message translates to:
  /// **'Вкажіть коректну пошту.'**
  String get err_email_invalid;

  /// No description provided for @err_current_password_wrong.
  ///
  /// In uk, this message translates to:
  /// **'Неправильний чинний пароль.'**
  String get err_current_password_wrong;

  /// No description provided for @err_email_change_limit.
  ///
  /// In uk, this message translates to:
  /// **'Забагато запитів на зміну пошти. Спробуйте за годину.'**
  String get err_email_change_limit;

  /// No description provided for @err_email_change_missing.
  ///
  /// In uk, this message translates to:
  /// **'Немає запиту на зміну пошти.'**
  String get err_email_change_missing;

  /// No description provided for @err_own_email_needs_confirmation.
  ///
  /// In uk, this message translates to:
  /// **'Власну пошту змінюють у профілі: з паролем і листом підтвердження.'**
  String get err_own_email_needs_confirmation;

  /// No description provided for @err_email_not_sent.
  ///
  /// In uk, this message translates to:
  /// **'Не вдалося надіслати лист. Спробуйте пізніше.'**
  String get err_email_not_sent;

  /// No description provided for @err_file_empty.
  ///
  /// In uk, this message translates to:
  /// **'Файл порожній.'**
  String get err_file_empty;

  /// No description provided for @err_file_empty_or_too_large.
  ///
  /// In uk, this message translates to:
  /// **'Файл порожній або більший за 10 МБ.'**
  String get err_file_empty_or_too_large;

  /// No description provided for @err_file_images_only.
  ///
  /// In uk, this message translates to:
  /// **'Приймаються лише зображення.'**
  String get err_file_images_only;

  /// No description provided for @err_file_images_only_accepted.
  ///
  /// In uk, this message translates to:
  /// **'Приймаються лише зображення.'**
  String get err_file_images_only_accepted;

  /// No description provided for @err_file_name_required.
  ///
  /// In uk, this message translates to:
  /// **'OriginalName є обов\'язковим.'**
  String get err_file_name_required;

  /// No description provided for @err_file_name_too_long.
  ///
  /// In uk, this message translates to:
  /// **'OriginalName не може бути довшим за 255 символів.'**
  String get err_file_name_too_long;

  /// No description provided for @err_file_not_image.
  ///
  /// In uk, this message translates to:
  /// **'Приймаються лише фото JPEG, PNG або WebP.'**
  String get err_file_not_image;

  /// No description provided for @err_file_over_10mb.
  ///
  /// In uk, this message translates to:
  /// **'Файл більший за 10 МБ.'**
  String get err_file_over_10mb;

  /// No description provided for @err_file_required.
  ///
  /// In uk, this message translates to:
  /// **'Додайте файл.'**
  String get err_file_required;

  /// No description provided for @err_file_stream_required.
  ///
  /// In uk, this message translates to:
  /// **'FileStream є обов\'язковим.'**
  String get err_file_stream_required;

  /// No description provided for @err_file_stream_unreadable.
  ///
  /// In uk, this message translates to:
  /// **'FileStream має бути доступним для читання.'**
  String get err_file_stream_unreadable;

  /// No description provided for @err_file_too_large.
  ///
  /// In uk, this message translates to:
  /// **'Файл більший за {max} МБ.'**
  String err_file_too_large(String max);

  /// No description provided for @err_fuel_kind_unknown.
  ///
  /// In uk, this message translates to:
  /// **'Невідомий вид пального.'**
  String get err_fuel_kind_unknown;

  /// No description provided for @err_fuel_log_already_reviewed.
  ///
  /// In uk, this message translates to:
  /// **'Заправку вже розглянуто.'**
  String get err_fuel_log_already_reviewed;

  /// No description provided for @err_fuel_log_not_found.
  ///
  /// In uk, this message translates to:
  /// **'Заправку не знайдено.'**
  String get err_fuel_log_not_found;

  /// No description provided for @err_fuel_receipt_add.
  ///
  /// In uk, this message translates to:
  /// **'Додайте фото чека.'**
  String get err_fuel_receipt_add;

  /// No description provided for @err_fuel_receipt_required.
  ///
  /// In uk, this message translates to:
  /// **'Потрібне фото чека.'**
  String get err_fuel_receipt_required;

  /// No description provided for @err_gemini_rate_limited.
  ///
  /// In uk, this message translates to:
  /// **'Gemini обмежив частоту запитів (429).'**
  String get err_gemini_rate_limited;

  /// No description provided for @err_grant_duration_range.
  ///
  /// In uk, this message translates to:
  /// **'Строк — від години до 90 днів.'**
  String get err_grant_duration_range;

  /// No description provided for @err_import_brand_required_tool.
  ///
  /// In uk, this message translates to:
  /// **'Для моделі потрібно вказати й бренд.'**
  String get err_import_brand_required_tool;

  /// No description provided for @err_import_brand_required_vehicle.
  ///
  /// In uk, this message translates to:
  /// **'Для моделі потрібно вказати й марку.'**
  String get err_import_brand_required_vehicle;

  /// No description provided for @err_import_control_chars.
  ///
  /// In uk, this message translates to:
  /// **'Значення містить керівні символи.'**
  String get err_import_control_chars;

  /// No description provided for @err_import_cost_negative.
  ///
  /// In uk, this message translates to:
  /// **'«Вартість» не може бути від\'ємною.'**
  String get err_import_cost_negative;

  /// No description provided for @err_import_formula.
  ///
  /// In uk, this message translates to:
  /// **'Значення не може починатися з «=», «+», «-» чи «@»: так записують формули Excel.'**
  String get err_import_formula;

  /// No description provided for @err_import_hash_required.
  ///
  /// In uk, this message translates to:
  /// **'Потрібен хеш файлу (SHA-256).'**
  String get err_import_hash_required;

  /// No description provided for @err_import_latitude_range.
  ///
  /// In uk, this message translates to:
  /// **'«Широта» має бути від -90 до 90.'**
  String get err_import_latitude_range;

  /// No description provided for @err_import_location_type_missing.
  ///
  /// In uk, this message translates to:
  /// **'Типу локації «{value}» немає в довіднику.'**
  String err_import_location_type_missing(String value);

  /// No description provided for @err_import_longitude_range.
  ///
  /// In uk, this message translates to:
  /// **'«Довгота» має бути від -180 до 180.'**
  String get err_import_longitude_range;

  /// No description provided for @err_import_mode_invalid.
  ///
  /// In uk, this message translates to:
  /// **'Режим має бути «skip» або «update».'**
  String get err_import_mode_invalid;

  /// No description provided for @err_import_no_coordinates.
  ///
  /// In uk, this message translates to:
  /// **'Координати не визначено: вкажіть широту й довготу або уточніть адресу.'**
  String get err_import_no_coordinates;

  /// No description provided for @err_import_no_coordinates_required.
  ///
  /// In uk, this message translates to:
  /// **'Вкажіть широту й довготу або адресу, за якою їх можна визначити.'**
  String get err_import_no_coordinates_required;

  /// No description provided for @err_import_no_rows.
  ///
  /// In uk, this message translates to:
  /// **'У файлі немає рядків з даними.'**
  String get err_import_no_rows;

  /// No description provided for @err_import_not_number.
  ///
  /// In uk, this message translates to:
  /// **'«{column}»: «{value}» не є числом.'**
  String err_import_not_number(String column, String value);

  /// No description provided for @err_import_plate_or_vin.
  ///
  /// In uk, this message translates to:
  /// **'Вкажіть держномер або VIN.'**
  String get err_import_plate_or_vin;

  /// No description provided for @err_import_price_negative.
  ///
  /// In uk, this message translates to:
  /// **'«Ціна придбання» не може бути від\'ємною.'**
  String get err_import_price_negative;

  /// No description provided for @err_import_record_exists.
  ///
  /// In uk, this message translates to:
  /// **'Такий запис уже існує.'**
  String get err_import_record_exists;

  /// No description provided for @err_import_required.
  ///
  /// In uk, this message translates to:
  /// **'Не заповнено «{column}».'**
  String err_import_required(String column);

  /// No description provided for @err_import_role_invalid.
  ///
  /// In uk, this message translates to:
  /// **'«Роль»: допустимо «{worker}» або «{admin}», а не «{value}».'**
  String err_import_role_invalid(String admin, String value, String worker);

  /// No description provided for @err_import_role_missing.
  ///
  /// In uk, this message translates to:
  /// **'«Роль» не знайдено.'**
  String get err_import_role_missing;

  /// No description provided for @err_import_row_failed.
  ///
  /// In uk, this message translates to:
  /// **'Не вдалося обробити рядок.'**
  String get err_import_row_failed;

  /// No description provided for @err_import_row_invalid.
  ///
  /// In uk, this message translates to:
  /// **'Кожен рядок має мати номер і клітинки.'**
  String get err_import_row_invalid;

  /// No description provided for @err_import_rows_duplicated.
  ///
  /// In uk, this message translates to:
  /// **'Номери рядків повторюються.'**
  String get err_import_rows_duplicated;

  /// No description provided for @err_import_status_missing.
  ///
  /// In uk, this message translates to:
  /// **'Статусу «{value}» немає в довіднику.'**
  String err_import_status_missing(String value);

  /// No description provided for @err_import_too_many_rows.
  ///
  /// In uk, this message translates to:
  /// **'У файлі більше {max} рядків. Розділіть його на кілька.'**
  String err_import_too_many_rows(String max);

  /// No description provided for @err_import_type_unknown.
  ///
  /// In uk, this message translates to:
  /// **'Такого типу імпорту немає.'**
  String get err_import_type_unknown;

  /// No description provided for @err_import_unit_invalid.
  ///
  /// In uk, this message translates to:
  /// **'«Облік напрацювання»: «{value}» не підходить.'**
  String err_import_unit_invalid(String value);

  /// No description provided for @err_import_value_too_long.
  ///
  /// In uk, this message translates to:
  /// **'Значення довше за {max} символів.'**
  String err_import_value_too_long(String max);

  /// No description provided for @err_import_year_invalid.
  ///
  /// In uk, this message translates to:
  /// **'«Рік випуску» має бути роком, наприклад 2019.'**
  String get err_import_year_invalid;

  /// No description provided for @err_import_yes_no.
  ///
  /// In uk, this message translates to:
  /// **'«{column}»: допустимо «так» або «ні».'**
  String err_import_yes_no(String column);

  /// No description provided for @err_inactive_user.
  ///
  /// In uk, this message translates to:
  /// **'Користувача вимкнено.'**
  String get err_inactive_user;

  /// No description provided for @err_invalid_credentials.
  ///
  /// In uk, this message translates to:
  /// **'Неправильний логін або пароль.'**
  String get err_invalid_credentials;

  /// No description provided for @err_invalid_data.
  ///
  /// In uk, this message translates to:
  /// **'Некоректні дані.'**
  String get err_invalid_data;

  /// No description provided for @err_invalid_password.
  ///
  /// In uk, this message translates to:
  /// **'Неправильний пароль.'**
  String get err_invalid_password;

  /// No description provided for @err_invalid_refresh_token.
  ///
  /// In uk, this message translates to:
  /// **'Сесію завершено. Увійдіть знову.'**
  String get err_invalid_refresh_token;

  /// No description provided for @err_invalid_user_password.
  ///
  /// In uk, this message translates to:
  /// **'Неправильний пароль.'**
  String get err_invalid_user_password;

  /// No description provided for @err_items_required.
  ///
  /// In uk, this message translates to:
  /// **'Список не може бути порожнім.'**
  String get err_items_required;

  /// No description provided for @err_language_unknown.
  ///
  /// In uk, this message translates to:
  /// **'Такої мови немає.'**
  String get err_language_unknown;

  /// No description provided for @err_location_already_exists.
  ///
  /// In uk, this message translates to:
  /// **'Такий запис уже є.'**
  String get err_location_already_exists;

  /// No description provided for @err_location_not_found.
  ///
  /// In uk, this message translates to:
  /// **'Локацію не знайдено.'**
  String get err_location_not_found;

  /// No description provided for @err_location_not_found_for_assignment.
  ///
  /// In uk, this message translates to:
  /// **'Локацію не знайдено.'**
  String get err_location_not_found_for_assignment;

  /// No description provided for @err_location_not_found_for_tool_assignment.
  ///
  /// In uk, this message translates to:
  /// **'Локацію не знайдено.'**
  String get err_location_not_found_for_tool_assignment;

  /// No description provided for @err_location_required.
  ///
  /// In uk, this message translates to:
  /// **'LocationId є обов\'язковим.'**
  String get err_location_required;

  /// No description provided for @err_location_type_already_exists.
  ///
  /// In uk, this message translates to:
  /// **'Такий запис уже є.'**
  String get err_location_type_already_exists;

  /// No description provided for @err_location_type_not_found.
  ///
  /// In uk, this message translates to:
  /// **'Тип локації не знайдено.'**
  String get err_location_type_not_found;

  /// No description provided for @err_location_type_not_found_for_location.
  ///
  /// In uk, this message translates to:
  /// **'Тип локації не знайдено.'**
  String get err_location_type_not_found_for_location;

  /// No description provided for @err_login_code_create_failed.
  ///
  /// In uk, this message translates to:
  /// **'Не вдалося створити код входу.'**
  String get err_login_code_create_failed;

  /// No description provided for @err_login_required.
  ///
  /// In uk, this message translates to:
  /// **'Вкажіть email, телефон або ім\'я користувача.'**
  String get err_login_required;

  /// No description provided for @err_maintenance_not_found.
  ///
  /// In uk, this message translates to:
  /// **'Запис обслуговування не знайдено.'**
  String get err_maintenance_not_found;

  /// No description provided for @err_model_already_exists.
  ///
  /// In uk, this message translates to:
  /// **'Такий запис уже є.'**
  String get err_model_already_exists;

  /// No description provided for @err_model_brand_mismatch_for_tool.
  ///
  /// In uk, this message translates to:
  /// **'Модель належить іншому бренду.'**
  String get err_model_brand_mismatch_for_tool;

  /// No description provided for @err_model_id_empty.
  ///
  /// In uk, this message translates to:
  /// **'Якщо ModelId заданий, він не може бути Guid.Empty.'**
  String get err_model_id_empty;

  /// No description provided for @err_model_mismatch_for_detected_tool.
  ///
  /// In uk, this message translates to:
  /// **'Модель не відповідає типу або бренду.'**
  String get err_model_mismatch_for_detected_tool;

  /// No description provided for @err_model_not_found.
  ///
  /// In uk, this message translates to:
  /// **'Модель не знайдено.'**
  String get err_model_not_found;

  /// No description provided for @err_model_not_found_for_detected_tool.
  ///
  /// In uk, this message translates to:
  /// **'Модель не знайдено.'**
  String get err_model_not_found_for_detected_tool;

  /// No description provided for @err_model_not_found_for_tool.
  ///
  /// In uk, this message translates to:
  /// **'Модель не знайдено.'**
  String get err_model_not_found_for_tool;

  /// No description provided for @err_model_type_mismatch_for_tool.
  ///
  /// In uk, this message translates to:
  /// **'Модель належить іншому типу інструмента.'**
  String get err_model_type_mismatch_for_tool;

  /// No description provided for @err_module_disabled.
  ///
  /// In uk, this message translates to:
  /// **'Модуль не ввімкнено.'**
  String get err_module_disabled;

  /// No description provided for @err_module_unknown.
  ///
  /// In uk, this message translates to:
  /// **'Невідомий модуль.'**
  String get err_module_unknown;

  /// No description provided for @err_nickname_taken.
  ///
  /// In uk, this message translates to:
  /// **'Інструмент із такою кличкою вже є.'**
  String get err_nickname_taken;

  /// No description provided for @err_nickname_too_long.
  ///
  /// In uk, this message translates to:
  /// **'Кличка — до {max} символів, пояснення — до {noteMax}.'**
  String err_nickname_too_long(String max, String noteMax);

  /// No description provided for @err_not_assigned_to_you.
  ///
  /// In uk, this message translates to:
  /// **'Це вже не числиться за вами.'**
  String get err_not_assigned_to_you;

  /// No description provided for @err_object_not_found.
  ///
  /// In uk, this message translates to:
  /// **'Об\'єкт не знайдено.'**
  String get err_object_not_found;

  /// No description provided for @err_own_account_only.
  ///
  /// In uk, this message translates to:
  /// **'Ця дія дозволена лише для власного облікового запису.'**
  String get err_own_account_only;

  /// No description provided for @err_own_role_change_forbidden.
  ///
  /// In uk, this message translates to:
  /// **'Власну роль змінити не можна.'**
  String get err_own_role_change_forbidden;

  /// No description provided for @err_password_reset_forbidden.
  ///
  /// In uk, this message translates to:
  /// **'Ви не можете скинути пароль цього користувача.'**
  String get err_password_reset_forbidden;

  /// No description provided for @err_payment_failed.
  ///
  /// In uk, this message translates to:
  /// **'Оплата не пройшла. Гроші не списано.'**
  String get err_payment_failed;

  /// No description provided for @err_payment_kind_unknown.
  ///
  /// In uk, this message translates to:
  /// **'Невідомий вид платежу.'**
  String get err_payment_kind_unknown;

  /// No description provided for @err_payment_unavailable.
  ///
  /// In uk, this message translates to:
  /// **'Оплата поки недоступна. Спробуйте пізніше.'**
  String get err_payment_unavailable;

  /// No description provided for @err_period_invalid.
  ///
  /// In uk, this message translates to:
  /// **'Некоректний період.'**
  String get err_period_invalid;

  /// No description provided for @err_permission_required.
  ///
  /// In uk, this message translates to:
  /// **'Виберіть хоча б один пункт.'**
  String get err_permission_required;

  /// No description provided for @err_permission_unknown.
  ///
  /// In uk, this message translates to:
  /// **'Такого дозволу немає.'**
  String get err_permission_unknown;

  /// No description provided for @err_phone_format.
  ///
  /// In uk, this message translates to:
  /// **'Телефон: наприклад +380671234567 або 0671234567.'**
  String get err_phone_format;

  /// No description provided for @err_phone_taken.
  ///
  /// In uk, this message translates to:
  /// **'Такий телефон уже зайнятий.'**
  String get err_phone_taken;

  /// No description provided for @err_photo_add_required.
  ///
  /// In uk, this message translates to:
  /// **'Додайте фото.'**
  String get err_photo_add_required;

  /// No description provided for @err_photo_check_decided.
  ///
  /// In uk, this message translates to:
  /// **'Рішення щодо цього фото вже є.'**
  String get err_photo_check_decided;

  /// No description provided for @err_photo_check_not_open.
  ///
  /// In uk, this message translates to:
  /// **'Ця перевірка не потребує рішення.'**
  String get err_photo_check_not_open;

  /// No description provided for @err_photo_for_detection_not_found.
  ///
  /// In uk, this message translates to:
  /// **'Фото для розпізнавання не знайдено.'**
  String get err_photo_for_detection_not_found;

  /// No description provided for @err_photo_foreign.
  ///
  /// In uk, this message translates to:
  /// **'Ці фото зробив інший користувач.'**
  String get err_photo_foreign;

  /// No description provided for @err_photo_missing_sides.
  ///
  /// In uk, this message translates to:
  /// **'Бракує фото: {list}.'**
  String err_photo_missing_sides(String list);

  /// No description provided for @err_photo_required.
  ///
  /// In uk, this message translates to:
  /// **'Додайте фото: без нього дію не приймаємо.'**
  String get err_photo_required;

  /// No description provided for @err_photo_session_not_found.
  ///
  /// In uk, this message translates to:
  /// **'Фотосесію не знайдено.'**
  String get err_photo_session_not_found;

  /// No description provided for @err_photo_session_not_found_for_detected_tool.
  ///
  /// In uk, this message translates to:
  /// **'Фотосесію не знайдено.'**
  String get err_photo_session_not_found_for_detected_tool;

  /// No description provided for @err_photo_session_not_found_for_photo.
  ///
  /// In uk, this message translates to:
  /// **'Фотосесію не знайдено.'**
  String get err_photo_session_not_found_for_photo;

  /// No description provided for @err_photo_type_already_exists.
  ///
  /// In uk, this message translates to:
  /// **'Такий запис уже є.'**
  String get err_photo_type_already_exists;

  /// No description provided for @err_photo_type_not_found.
  ///
  /// In uk, this message translates to:
  /// **'Тип фото не знайдено.'**
  String get err_photo_type_not_found;

  /// No description provided for @err_photo_type_not_found_for_tool_photo.
  ///
  /// In uk, this message translates to:
  /// **'Тип фото не знайдено.'**
  String get err_photo_type_not_found_for_tool_photo;

  /// No description provided for @err_photo_type_not_found_for_vehicle_photo.
  ///
  /// In uk, this message translates to:
  /// **'Тип фото не знайдено.'**
  String get err_photo_type_not_found_for_vehicle_photo;

  /// No description provided for @err_photo_type_required.
  ///
  /// In uk, this message translates to:
  /// **'PhotoTypeId є обов\'язковим.'**
  String get err_photo_type_required;

  /// No description provided for @err_photo_used.
  ///
  /// In uk, this message translates to:
  /// **'Ці фото вже використані для іншої дії.'**
  String get err_photo_used;

  /// No description provided for @err_reason_required.
  ///
  /// In uk, this message translates to:
  /// **'Вкажіть причину.'**
  String get err_reason_required;

  /// No description provided for @err_receipt_photo_required.
  ///
  /// In uk, this message translates to:
  /// **'Додайте фото рахунку.'**
  String get err_receipt_photo_required;

  /// No description provided for @err_receipt_required.
  ///
  /// In uk, this message translates to:
  /// **'Потрібне фото чека.'**
  String get err_receipt_required;

  /// No description provided for @err_record_gone.
  ///
  /// In uk, this message translates to:
  /// **'Запис уже не існує.'**
  String get err_record_gone;

  /// No description provided for @err_record_in_use.
  ///
  /// In uk, this message translates to:
  /// **'Запис використовується в інших даних, тому видалити його не можна.'**
  String get err_record_in_use;

  /// No description provided for @err_record_not_found.
  ///
  /// In uk, this message translates to:
  /// **'Запис не знайдено.'**
  String get err_record_not_found;

  /// No description provided for @err_refresh_token_expired.
  ///
  /// In uk, this message translates to:
  /// **'Сесію завершено. Увійдіть знову.'**
  String get err_refresh_token_expired;

  /// No description provided for @err_rental_closed.
  ///
  /// In uk, this message translates to:
  /// **'Оренду вже закрито.'**
  String get err_rental_closed;

  /// No description provided for @err_rental_deposit_exceeded.
  ///
  /// In uk, this message translates to:
  /// **'Повернути можна не більше за внесену заставу.'**
  String get err_rental_deposit_exceeded;

  /// No description provided for @err_rental_due_before_start.
  ///
  /// In uk, this message translates to:
  /// **'Повернення має бути пізніше за початок оренди.'**
  String get err_rental_due_before_start;

  /// No description provided for @err_rental_handed_over.
  ///
  /// In uk, this message translates to:
  /// **'Інструмент уже в клієнта: прийміть його й закрийте оренду з розрахунком.'**
  String get err_rental_handed_over;

  /// No description provided for @err_rental_item_closed.
  ///
  /// In uk, this message translates to:
  /// **'Ця позиція оренди вже закрита.'**
  String get err_rental_item_closed;

  /// No description provided for @err_rental_item_duplicated.
  ///
  /// In uk, this message translates to:
  /// **'Інструмент повторюється.'**
  String get err_rental_item_duplicated;

  /// No description provided for @err_rental_item_handed_over.
  ///
  /// In uk, this message translates to:
  /// **'Інструмент уже видано клієнтові.'**
  String get err_rental_item_handed_over;

  /// No description provided for @err_rental_item_returned.
  ///
  /// In uk, this message translates to:
  /// **'Цей інструмент уже повернуто.'**
  String get err_rental_item_returned;

  /// No description provided for @err_rental_items_required.
  ///
  /// In uk, this message translates to:
  /// **'Додайте хоча б один інструмент.'**
  String get err_rental_items_required;

  /// No description provided for @err_rental_not_found.
  ///
  /// In uk, this message translates to:
  /// **'Оренду не знайдено.'**
  String get err_rental_not_found;

  /// No description provided for @err_rental_not_returned.
  ///
  /// In uk, this message translates to:
  /// **'Спершу прийміть увесь інструмент.'**
  String get err_rental_not_returned;

  /// No description provided for @err_rental_partially_returned.
  ///
  /// In uk, this message translates to:
  /// **'Частину інструменту вже повернуто — закрийте оренду з розрахунком.'**
  String get err_rental_partially_returned;

  /// No description provided for @err_rental_price_negative.
  ///
  /// In uk, this message translates to:
  /// **'Ціна за добу не може бути від\'ємною.'**
  String get err_rental_price_negative;

  /// No description provided for @err_rental_return_before_start.
  ///
  /// In uk, this message translates to:
  /// **'Повернення раніше за початок оренди.'**
  String get err_rental_return_before_start;

  /// No description provided for @err_rental_tool_in_rental.
  ///
  /// In uk, this message translates to:
  /// **'Інструмент {serial} уже в іншій оренді.'**
  String err_rental_tool_in_rental(String serial);

  /// No description provided for @err_rental_tool_on_hands.
  ///
  /// In uk, this message translates to:
  /// **'Інструмент {serial} зараз на руках у працівника.'**
  String err_rental_tool_on_hands(String serial);

  /// No description provided for @err_rental_tool_unavailable.
  ///
  /// In uk, this message translates to:
  /// **'Інструмент {serial} втрачено, списано або він на обслуговуванні.'**
  String err_rental_tool_unavailable(String serial);

  /// No description provided for @err_renter_name_required.
  ///
  /// In uk, this message translates to:
  /// **'Вкажіть ім\'я клієнта.'**
  String get err_renter_name_required;

  /// No description provided for @err_renter_not_found.
  ///
  /// In uk, this message translates to:
  /// **'Клієнта не знайдено.'**
  String get err_renter_not_found;

  /// No description provided for @err_renter_required.
  ///
  /// In uk, this message translates to:
  /// **'Оберіть клієнта.'**
  String get err_renter_required;

  /// No description provided for @err_repair_cost_negative.
  ///
  /// In uk, this message translates to:
  /// **'Вартість ремонту не може бути від\'ємною.'**
  String get err_repair_cost_negative;

  /// No description provided for @err_report_amount_required.
  ///
  /// In uk, this message translates to:
  /// **'Впишіть суму, яку має сплатити працівник.'**
  String get err_report_amount_required;

  /// No description provided for @err_report_clarify_required.
  ///
  /// In uk, this message translates to:
  /// **'Напишіть, що саме уточнити.'**
  String get err_report_clarify_required;

  /// No description provided for @err_report_decision_made.
  ///
  /// In uk, this message translates to:
  /// **'Рішення про оплату вже ухвалене; борг змінюється в матеріальній відповідальності.'**
  String get err_report_decision_made;

  /// No description provided for @err_report_last_photo.
  ///
  /// In uk, this message translates to:
  /// **'У звіті має лишитися хоча б одне фото.'**
  String get err_report_last_photo;

  /// No description provided for @err_report_no_responsible.
  ///
  /// In uk, this message translates to:
  /// **'Немає працівника, на якого записати борг.'**
  String get err_report_no_responsible;

  /// No description provided for @err_report_not_found.
  ///
  /// In uk, this message translates to:
  /// **'Репорт не знайдено.'**
  String get err_report_not_found;

  /// No description provided for @err_report_not_yours.
  ///
  /// In uk, this message translates to:
  /// **'Це не числиться за вами.'**
  String get err_report_not_yours;

  /// No description provided for @err_report_object_required.
  ///
  /// In uk, this message translates to:
  /// **'Оберіть об\'єкт.'**
  String get err_report_object_required;

  /// No description provided for @err_report_payer_unknown.
  ///
  /// In uk, this message translates to:
  /// **'Невідомий платник.'**
  String get err_report_payer_unknown;

  /// No description provided for @err_report_photos_range.
  ///
  /// In uk, this message translates to:
  /// **'Додайте від 1 до {max} фото.'**
  String err_report_photos_range(String max);

  /// No description provided for @err_report_photos_too_large.
  ///
  /// In uk, this message translates to:
  /// **'Фото звіту разом більші за 15 МБ.'**
  String get err_report_photos_too_large;

  /// No description provided for @err_report_severity_required.
  ///
  /// In uk, this message translates to:
  /// **'Вкажіть критичність.'**
  String get err_report_severity_required;

  /// No description provided for @err_report_stage_unknown.
  ///
  /// In uk, this message translates to:
  /// **'Невідомий етап репорту.'**
  String get err_report_stage_unknown;

  /// No description provided for @err_report_status_invalid.
  ///
  /// In uk, this message translates to:
  /// **'Статус: accepted або needs_info.'**
  String get err_report_status_invalid;

  /// No description provided for @err_report_status_unknown.
  ///
  /// In uk, this message translates to:
  /// **'Невідомий статус.'**
  String get err_report_status_unknown;

  /// No description provided for @err_report_subject_required.
  ///
  /// In uk, this message translates to:
  /// **'Вкажіть інструмент або техніку.'**
  String get err_report_subject_required;

  /// No description provided for @err_report_too_many_photos.
  ///
  /// In uk, this message translates to:
  /// **'Не більше {max} фото.'**
  String err_report_too_many_photos(String max);

  /// No description provided for @err_report_too_many_tools.
  ///
  /// In uk, this message translates to:
  /// **'Забагато інструментів.'**
  String get err_report_too_many_tools;

  /// No description provided for @err_report_tool_not_found.
  ///
  /// In uk, this message translates to:
  /// **'Інструмент зі звіту не знайдено.'**
  String get err_report_tool_not_found;

  /// No description provided for @err_report_type_unknown.
  ///
  /// In uk, this message translates to:
  /// **'Невідомий тип репорту.'**
  String get err_report_type_unknown;

  /// No description provided for @err_request_file_not_image.
  ///
  /// In uk, this message translates to:
  /// **'Додати можна лише фото чи скріншот.'**
  String get err_request_file_not_image;

  /// No description provided for @err_request_text_required.
  ///
  /// In uk, this message translates to:
  /// **'Опишіть запит.'**
  String get err_request_text_required;

  /// No description provided for @err_request_type_unknown.
  ///
  /// In uk, this message translates to:
  /// **'Такого типу запиту немає.'**
  String get err_request_type_unknown;

  /// No description provided for @err_role_already_exists.
  ///
  /// In uk, this message translates to:
  /// **'Такий запис уже є.'**
  String get err_role_already_exists;

  /// No description provided for @err_role_assign_forbidden.
  ///
  /// In uk, this message translates to:
  /// **'Ви не можете призначити цю роль.'**
  String get err_role_assign_forbidden;

  /// No description provided for @err_role_in_use.
  ///
  /// In uk, this message translates to:
  /// **'Роль призначено користувачам, тому видалити її не можна.'**
  String get err_role_in_use;

  /// No description provided for @err_role_not_found.
  ///
  /// In uk, this message translates to:
  /// **'Роль не знайдено.'**
  String get err_role_not_found;

  /// No description provided for @err_role_not_found_for_authentication.
  ///
  /// In uk, this message translates to:
  /// **'Роль не знайдено.'**
  String get err_role_not_found_for_authentication;

  /// No description provided for @err_role_not_found_for_user.
  ///
  /// In uk, this message translates to:
  /// **'Роль не знайдено.'**
  String get err_role_not_found_for_user;

  /// No description provided for @err_self_coupling.
  ///
  /// In uk, this message translates to:
  /// **'Техніку не можна зчепити саму з собою.'**
  String get err_self_coupling;

  /// No description provided for @err_serial_too_long.
  ///
  /// In uk, this message translates to:
  /// **'SerialNumber не може бути довшим за 100 символів.'**
  String get err_serial_too_long;

  /// No description provided for @err_session_disabled.
  ///
  /// In uk, this message translates to:
  /// **'Цей пристрій вимкнено.'**
  String get err_session_disabled;

  /// No description provided for @err_session_ended.
  ///
  /// In uk, this message translates to:
  /// **'Сесію завершено.'**
  String get err_session_ended;

  /// No description provided for @err_session_required.
  ///
  /// In uk, this message translates to:
  /// **'Потрібна фотосесія.'**
  String get err_session_required;

  /// No description provided for @err_shift_already_open.
  ///
  /// In uk, this message translates to:
  /// **'Зміна вже відкрита.'**
  String get err_shift_already_open;

  /// No description provided for @err_shift_end_before_start.
  ///
  /// In uk, this message translates to:
  /// **'Кінець зміни має бути пізнішим за початок.'**
  String get err_shift_end_before_start;

  /// No description provided for @err_shift_end_earlier.
  ///
  /// In uk, this message translates to:
  /// **'Кінець зміни раніший за її початок.'**
  String get err_shift_end_earlier;

  /// No description provided for @err_shift_end_in_future.
  ///
  /// In uk, this message translates to:
  /// **'Кінець зміни не може бути в майбутньому.'**
  String get err_shift_end_in_future;

  /// No description provided for @err_shift_not_found.
  ///
  /// In uk, this message translates to:
  /// **'Зміну не знайдено.'**
  String get err_shift_not_found;

  /// No description provided for @err_shift_not_open.
  ///
  /// In uk, this message translates to:
  /// **'Відкритої зміни немає.'**
  String get err_shift_not_open;

  /// No description provided for @err_shift_reopen_forbidden.
  ///
  /// In uk, this message translates to:
  /// **'Закриту зміну не можна знову відкрити.'**
  String get err_shift_reopen_forbidden;

  /// No description provided for @err_shifts_overlap.
  ///
  /// In uk, this message translates to:
  /// **'Зміни не можуть перетинатися.'**
  String get err_shifts_overlap;

  /// No description provided for @err_sign_in_required.
  ///
  /// In uk, this message translates to:
  /// **'Потрібно увійти.'**
  String get err_sign_in_required;

  /// No description provided for @err_status_unknown.
  ///
  /// In uk, this message translates to:
  /// **'Такого статусу немає.'**
  String get err_status_unknown;

  /// No description provided for @err_subscription_expired.
  ///
  /// In uk, this message translates to:
  /// **'Підписка закінчилась: нові видачі, передачі й зміни недоступні. Оплатіть, щоб продовжити.'**
  String get err_subscription_expired;

  /// No description provided for @err_subscription_payment_required.
  ///
  /// In uk, this message translates to:
  /// **'Дані компанії доступні після оплати підписки. Поки що працює лише демо.'**
  String get err_subscription_payment_required;

  /// No description provided for @err_subscription_period_invalid.
  ///
  /// In uk, this message translates to:
  /// **'Період: month, quarter або year.'**
  String get err_subscription_period_invalid;

  /// No description provided for @err_showcase_action_unavailable.
  ///
  /// In uk, this message translates to:
  /// **'У режимі презентації ця дія недоступна.'**
  String get err_showcase_action_unavailable;

  /// No description provided for @err_showcase_ended.
  ///
  /// In uk, this message translates to:
  /// **'Режим презентації завершено. Увімкніть його знову.'**
  String get err_showcase_ended;

  /// No description provided for @err_showcase_missing.
  ///
  /// In uk, this message translates to:
  /// **'Презентації ще немає.'**
  String get err_showcase_missing;

  /// No description provided for @err_comparison_limit_reached.
  ///
  /// In uk, this message translates to:
  /// **'Денний ліміт перевірок ШІ вичерпано.'**
  String get err_comparison_limit_reached;

  /// No description provided for @err_comparison_photos_invalid.
  ///
  /// In uk, this message translates to:
  /// **'Виберіть два різні знімки з цього репорту.'**
  String get err_comparison_photos_invalid;

  /// No description provided for @err_comparison_failed.
  ///
  /// In uk, this message translates to:
  /// **'Порівняти фото не вдалося. Спробуйте пізніше.'**
  String get err_comparison_failed;

  /// No description provided for @err_subscription_required.
  ///
  /// In uk, this message translates to:
  /// **'Панель адміністратора відкривається після оплати підписки.'**
  String get err_subscription_required;

  /// No description provided for @err_sync_action_invalid.
  ///
  /// In uk, this message translates to:
  /// **'Кожна дія повинна мати ідентифікатор і тип.'**
  String get err_sync_action_invalid;

  /// No description provided for @err_sync_action_unknown.
  ///
  /// In uk, this message translates to:
  /// **'Сервер не знає такої дії. Оновіть застосунок.'**
  String get err_sync_action_unknown;

  /// No description provided for @err_sync_file_broken.
  ///
  /// In uk, this message translates to:
  /// **'Файл дії пошкоджено.'**
  String get err_sync_file_broken;

  /// No description provided for @err_sync_key_reused.
  ///
  /// In uk, this message translates to:
  /// **'Дію з таким ключем уже надіслано.'**
  String get err_sync_key_reused;

  /// No description provided for @err_sync_module_disabled.
  ///
  /// In uk, this message translates to:
  /// **'Цей модуль у компанії вимкнено.'**
  String get err_sync_module_disabled;

  /// No description provided for @err_sync_rental_admin_only.
  ///
  /// In uk, this message translates to:
  /// **'Видавати інструмент клієнту й приймати його може лише власник компанії чи адміністратор.'**
  String get err_sync_rental_admin_only;

  /// No description provided for @err_sync_subscription_expired.
  ///
  /// In uk, this message translates to:
  /// **'Підписка закінчилась: нові видачі й передачі недоступні. Оплатіть, щоб продовжити.'**
  String get err_sync_subscription_expired;

  /// No description provided for @err_sync_subscription_required.
  ///
  /// In uk, this message translates to:
  /// **'Дані компанії доступні після оплати підписки.'**
  String get err_sync_subscription_required;

  /// No description provided for @err_sync_too_many_actions.
  ///
  /// In uk, this message translates to:
  /// **'Не більше {max} дій за один запит.'**
  String err_sync_too_many_actions(String max);

  /// No description provided for @err_system_role_protected.
  ///
  /// In uk, this message translates to:
  /// **'Системну роль не можна змінити чи видалити.'**
  String get err_system_role_protected;

  /// No description provided for @err_temporary_password_change_required.
  ///
  /// In uk, this message translates to:
  /// **'Спочатку змініть тимчасовий пароль.'**
  String get err_temporary_password_change_required;

  /// No description provided for @err_theme_unknown.
  ///
  /// In uk, this message translates to:
  /// **'Такої теми немає.'**
  String get err_theme_unknown;

  /// No description provided for @err_time_in_future.
  ///
  /// In uk, this message translates to:
  /// **'Час у майбутньому вказати не можна.'**
  String get err_time_in_future;

  /// No description provided for @err_too_many_attempts.
  ///
  /// In uk, this message translates to:
  /// **'Забагато спроб. Спробуйте трохи пізніше.'**
  String get err_too_many_attempts;

  /// No description provided for @err_too_many_ids.
  ///
  /// In uk, this message translates to:
  /// **'Не більше 200 записів за один запит.'**
  String get err_too_many_ids;

  /// No description provided for @err_too_many_password_attempts.
  ///
  /// In uk, this message translates to:
  /// **'Забагато спроб пароля. Спробуйте пізніше.'**
  String get err_too_many_password_attempts;

  /// No description provided for @err_too_many_session_photos.
  ///
  /// In uk, this message translates to:
  /// **'У сесії забагато фото: не більше 20.'**
  String get err_too_many_session_photos;

  /// No description provided for @err_tool_already_exists.
  ///
  /// In uk, this message translates to:
  /// **'Такий запис уже є.'**
  String get err_tool_already_exists;

  /// No description provided for @err_tool_already_rented.
  ///
  /// In uk, this message translates to:
  /// **'Інструмент уже в іншій оренді.'**
  String get err_tool_already_rented;

  /// No description provided for @err_tool_already_taken.
  ///
  /// In uk, this message translates to:
  /// **'Інструмент уже взято.'**
  String get err_tool_already_taken;

  /// No description provided for @err_tool_assignment_already_exists.
  ///
  /// In uk, this message translates to:
  /// **'Такий запис уже є.'**
  String get err_tool_assignment_already_exists;

  /// No description provided for @err_tool_assignment_already_returned.
  ///
  /// In uk, this message translates to:
  /// **'Інструмент уже повернуто.'**
  String get err_tool_assignment_already_returned;

  /// No description provided for @err_tool_assignment_due_date_in_past.
  ///
  /// In uk, this message translates to:
  /// **'Термін повернення має бути в майбутньому.'**
  String get err_tool_assignment_due_date_in_past;

  /// No description provided for @err_tool_assignment_evidence.
  ///
  /// In uk, this message translates to:
  /// **'Дію без доказів не прийнято.'**
  String get err_tool_assignment_evidence;

  /// No description provided for @err_tool_assignment_not_damaged.
  ///
  /// In uk, this message translates to:
  /// **'Видачу не позначено як пошкоджену, фото пошкодження додати не можна.'**
  String get err_tool_assignment_not_damaged;

  /// No description provided for @err_tool_assignment_not_found.
  ///
  /// In uk, this message translates to:
  /// **'Видачу не знайдено.'**
  String get err_tool_assignment_not_found;

  /// No description provided for @err_tool_assignment_not_found_for_tool_transfer.
  ///
  /// In uk, this message translates to:
  /// **'Видачу не знайдено.'**
  String get err_tool_assignment_not_found_for_tool_transfer;

  /// No description provided for @err_tool_damage_description_required.
  ///
  /// In uk, this message translates to:
  /// **'Опишіть пошкодження інструмента.'**
  String get err_tool_damage_description_required;

  /// No description provided for @err_tool_liability_already_closed.
  ///
  /// In uk, this message translates to:
  /// **'Запис відповідальності вже закрито.'**
  String get err_tool_liability_already_closed;

  /// No description provided for @err_tool_liability_already_open.
  ///
  /// In uk, this message translates to:
  /// **'За цією видачею вже є відкритий запис відповідальності.'**
  String get err_tool_liability_already_open;

  /// No description provided for @err_tool_liability_assignment_not_found.
  ///
  /// In uk, this message translates to:
  /// **'Видачу не знайдено.'**
  String get err_tool_liability_assignment_not_found;

  /// No description provided for @err_tool_liability_claim_already_pending.
  ///
  /// In uk, this message translates to:
  /// **'Квитанція по цьому боргу вже на розгляді.'**
  String get err_tool_liability_claim_already_pending;

  /// No description provided for @err_tool_liability_no_pending_claim.
  ///
  /// In uk, this message translates to:
  /// **'Немає квитанції на розгляді.'**
  String get err_tool_liability_no_pending_claim;

  /// No description provided for @err_tool_liability_not_debt.
  ///
  /// In uk, this message translates to:
  /// **'Цього боргу вже немає.'**
  String get err_tool_liability_not_debt;

  /// No description provided for @err_tool_liability_not_editable.
  ///
  /// In uk, this message translates to:
  /// **'Цей запис не є боргом, тому так змінити його не можна.'**
  String get err_tool_liability_not_editable;

  /// No description provided for @err_tool_liability_not_found.
  ///
  /// In uk, this message translates to:
  /// **'Запис відповідальності не знайдено.'**
  String get err_tool_liability_not_found;

  /// No description provided for @err_tool_liability_not_found_for_assignment.
  ///
  /// In uk, this message translates to:
  /// **'За цією видачею немає відкритого запису відповідальності.'**
  String get err_tool_liability_not_found_for_assignment;

  /// No description provided for @err_tool_liability_not_pending_damage.
  ///
  /// In uk, this message translates to:
  /// **'Немає репорту про пошкодження на розгляді.'**
  String get err_tool_liability_not_pending_damage;

  /// No description provided for @err_tool_not_assigned_to_user.
  ///
  /// In uk, this message translates to:
  /// **'Інструмент не числиться за цим працівником.'**
  String get err_tool_not_assigned_to_user;

  /// No description provided for @err_tool_not_assigned_to_you.
  ///
  /// In uk, this message translates to:
  /// **'Інструмент уже не числиться за вами.'**
  String get err_tool_not_assigned_to_you;

  /// No description provided for @err_tool_not_found.
  ///
  /// In uk, this message translates to:
  /// **'Інструмент не знайдено.'**
  String get err_tool_not_found;

  /// No description provided for @err_tool_not_found_for_tool_assignment.
  ///
  /// In uk, this message translates to:
  /// **'Інструмент не знайдено.'**
  String get err_tool_not_found_for_tool_assignment;

  /// No description provided for @err_tool_not_found_for_tool_photo.
  ///
  /// In uk, this message translates to:
  /// **'Інструмент не знайдено.'**
  String get err_tool_not_found_for_tool_photo;

  /// No description provided for @err_tool_not_found_for_tool_transfer.
  ///
  /// In uk, this message translates to:
  /// **'Інструмент не знайдено.'**
  String get err_tool_not_found_for_tool_transfer;

  /// No description provided for @err_tool_photo_already_exists.
  ///
  /// In uk, this message translates to:
  /// **'Такий запис уже є.'**
  String get err_tool_photo_already_exists;

  /// No description provided for @err_tool_photo_not_found.
  ///
  /// In uk, this message translates to:
  /// **'Фото інструмента не знайдено.'**
  String get err_tool_photo_not_found;

  /// No description provided for @err_tool_rented.
  ///
  /// In uk, this message translates to:
  /// **'Інструмент в оренді в клієнта.'**
  String get err_tool_rented;

  /// No description provided for @err_tool_status_already_exists.
  ///
  /// In uk, this message translates to:
  /// **'Такий запис уже є.'**
  String get err_tool_status_already_exists;

  /// No description provided for @err_tool_status_not_found.
  ///
  /// In uk, this message translates to:
  /// **'Статус інструмента не знайдено.'**
  String get err_tool_status_not_found;

  /// No description provided for @err_tool_status_not_found_for_tool.
  ///
  /// In uk, this message translates to:
  /// **'Статус інструмента не знайдено.'**
  String get err_tool_status_not_found_for_tool;

  /// No description provided for @err_tool_status_required.
  ///
  /// In uk, this message translates to:
  /// **'ToolStatusId є обов\'язковим.'**
  String get err_tool_status_required;

  /// No description provided for @err_tool_transfer_assignment_closed.
  ///
  /// In uk, this message translates to:
  /// **'Це вже повернуто: прийняти передачу не можна.'**
  String get err_tool_transfer_assignment_closed;

  /// No description provided for @err_tool_transfer_evidence.
  ///
  /// In uk, this message translates to:
  /// **'Дію без доказів не прийнято.'**
  String get err_tool_transfer_evidence;

  /// No description provided for @err_tool_transfer_not_found.
  ///
  /// In uk, this message translates to:
  /// **'Передачу не знайдено.'**
  String get err_tool_transfer_not_found;

  /// No description provided for @err_tool_transfer_not_pending.
  ///
  /// In uk, this message translates to:
  /// **'Передачу вже опрацьовано або скасовано.'**
  String get err_tool_transfer_not_pending;

  /// No description provided for @err_tool_transfer_pending_already_exists.
  ///
  /// In uk, this message translates to:
  /// **'На це вже є запит на передачу.'**
  String get err_tool_transfer_pending_already_exists;

  /// No description provided for @err_tool_transfer_self_transfer.
  ///
  /// In uk, this message translates to:
  /// **'Не можна передати інструмент самому собі.'**
  String get err_tool_transfer_self_transfer;

  /// No description provided for @err_tool_transfer_unauthorized.
  ///
  /// In uk, this message translates to:
  /// **'Ви не можете відповісти на цю передачу.'**
  String get err_tool_transfer_unauthorized;

  /// No description provided for @err_tool_type_already_exists.
  ///
  /// In uk, this message translates to:
  /// **'Такий запис уже є.'**
  String get err_tool_type_already_exists;

  /// No description provided for @err_tool_type_not_found.
  ///
  /// In uk, this message translates to:
  /// **'Тип інструмента не знайдено.'**
  String get err_tool_type_not_found;

  /// No description provided for @err_tool_type_not_found_for_detected_tool.
  ///
  /// In uk, this message translates to:
  /// **'Тип інструмента не знайдено.'**
  String get err_tool_type_not_found_for_detected_tool;

  /// No description provided for @err_tool_type_not_found_for_model.
  ///
  /// In uk, this message translates to:
  /// **'Тип інструмента не знайдено.'**
  String get err_tool_type_not_found_for_model;

  /// No description provided for @err_tool_type_not_found_for_tool.
  ///
  /// In uk, this message translates to:
  /// **'Тип інструмента не знайдено.'**
  String get err_tool_type_not_found_for_tool;

  /// No description provided for @err_tool_type_required.
  ///
  /// In uk, this message translates to:
  /// **'ToolTypeId є обов\'язковим.'**
  String get err_tool_type_required;

  /// No description provided for @err_tool_unavailable.
  ///
  /// In uk, this message translates to:
  /// **'Інструмент втрачено, списано або він на обслуговуванні.'**
  String get err_tool_unavailable;

  /// No description provided for @err_tool_unavailable_for_transfer.
  ///
  /// In uk, this message translates to:
  /// **'Інструмент втрачено, списано або він на обслуговуванні.'**
  String get err_tool_unavailable_for_transfer;

  /// No description provided for @err_transfer_not_for_you.
  ///
  /// In uk, this message translates to:
  /// **'Ця передача адресована не вам.'**
  String get err_transfer_not_for_you;

  /// No description provided for @err_transfer_not_found.
  ///
  /// In uk, this message translates to:
  /// **'Передачу не знайдено.'**
  String get err_transfer_not_found;

  /// No description provided for @err_transfer_to_self.
  ///
  /// In uk, this message translates to:
  /// **'Не можна передати техніку самому собі.'**
  String get err_transfer_to_self;

  /// No description provided for @err_translation_fields_required.
  ///
  /// In uk, this message translates to:
  /// **'Вкажіть ключ і значення.'**
  String get err_translation_fields_required;

  /// No description provided for @err_unexpected.
  ///
  /// In uk, this message translates to:
  /// **'Неочікувана помилка. Спробуйте ще раз.'**
  String get err_unexpected;

  /// No description provided for @err_usage_negative.
  ///
  /// In uk, this message translates to:
  /// **'Пробіг і мотогодини не можуть бути від\'ємними.'**
  String get err_usage_negative;

  /// No description provided for @err_usage_required.
  ///
  /// In uk, this message translates to:
  /// **'Введіть пробіг або мотогодини.'**
  String get err_usage_required;

  /// No description provided for @err_user_action_forbidden.
  ///
  /// In uk, this message translates to:
  /// **'Ви не можете виконати цю дію з користувачем.'**
  String get err_user_action_forbidden;

  /// No description provided for @err_user_already_exists.
  ///
  /// In uk, this message translates to:
  /// **'Такий запис уже є.'**
  String get err_user_already_exists;

  /// No description provided for @err_user_change_forbidden.
  ///
  /// In uk, this message translates to:
  /// **'Ви не можете змінювати цього користувача.'**
  String get err_user_change_forbidden;

  /// No description provided for @err_user_delete_forbidden.
  ///
  /// In uk, this message translates to:
  /// **'Ви не можете видалити цього користувача.'**
  String get err_user_delete_forbidden;

  /// No description provided for @err_user_id_required.
  ///
  /// In uk, this message translates to:
  /// **'UserId є обов\'язковим.'**
  String get err_user_id_required;

  /// No description provided for @err_user_in_use.
  ///
  /// In uk, this message translates to:
  /// **'Користувач використовується в історії (видачі, передачі, заправки тощо), тому видалити його не можна. Деактивуйте його.'**
  String get err_user_in_use;

  /// No description provided for @err_user_not_active.
  ///
  /// In uk, this message translates to:
  /// **'Користувача вимкнено.'**
  String get err_user_not_active;

  /// No description provided for @err_user_not_found.
  ///
  /// In uk, this message translates to:
  /// **'Користувача не знайдено.'**
  String get err_user_not_found;

  /// No description provided for @err_user_not_found_for_assignment.
  ///
  /// In uk, this message translates to:
  /// **'Користувача не знайдено.'**
  String get err_user_not_found_for_assignment;

  /// No description provided for @err_user_not_found_for_fuel_log.
  ///
  /// In uk, this message translates to:
  /// **'Користувача не знайдено.'**
  String get err_user_not_found_for_fuel_log;

  /// No description provided for @err_user_not_found_for_photo_session.
  ///
  /// In uk, this message translates to:
  /// **'Користувача не знайдено.'**
  String get err_user_not_found_for_photo_session;

  /// No description provided for @err_user_not_found_for_tool_assignment.
  ///
  /// In uk, this message translates to:
  /// **'Користувача не знайдено.'**
  String get err_user_not_found_for_tool_assignment;

  /// No description provided for @err_user_not_found_for_tool_transfer.
  ///
  /// In uk, this message translates to:
  /// **'Користувача не знайдено.'**
  String get err_user_not_found_for_tool_transfer;

  /// No description provided for @err_user_not_found_for_transfer.
  ///
  /// In uk, this message translates to:
  /// **'Користувача не знайдено.'**
  String get err_user_not_found_for_transfer;

  /// No description provided for @err_user_session_not_found.
  ///
  /// In uk, this message translates to:
  /// **'Такої сесії немає.'**
  String get err_user_session_not_found;

  /// No description provided for @err_username_format.
  ///
  /// In uk, this message translates to:
  /// **'Ім\'я користувача: 3–32 латинські літери, цифри, крапка, дефіс чи підкреслення; перша — літера.'**
  String get err_username_format;

  /// No description provided for @err_username_taken.
  ///
  /// In uk, this message translates to:
  /// **'Таке ім\'я користувача вже зайняте.'**
  String get err_username_taken;

  /// No description provided for @err_validation_failed.
  ///
  /// In uk, this message translates to:
  /// **'Перевірте введені дані.'**
  String get err_validation_failed;

  /// No description provided for @err_value_too_long.
  ///
  /// In uk, this message translates to:
  /// **'Занадто довге значення.'**
  String get err_value_too_long;

  /// No description provided for @err_vehicle_already_assigned.
  ///
  /// In uk, this message translates to:
  /// **'Техніку вже взято.'**
  String get err_vehicle_already_assigned;

  /// No description provided for @err_vehicle_already_coupled.
  ///
  /// In uk, this message translates to:
  /// **'Техніку вже зчеплено.'**
  String get err_vehicle_already_coupled;

  /// No description provided for @err_vehicle_already_exists.
  ///
  /// In uk, this message translates to:
  /// **'Такий запис уже є.'**
  String get err_vehicle_already_exists;

  /// No description provided for @err_vehicle_assignment_already_returned.
  ///
  /// In uk, this message translates to:
  /// **'Техніку вже повернуто.'**
  String get err_vehicle_assignment_already_returned;

  /// No description provided for @err_vehicle_assignment_evidence.
  ///
  /// In uk, this message translates to:
  /// **'Дію без доказів не прийнято.'**
  String get err_vehicle_assignment_evidence;

  /// No description provided for @err_vehicle_assignment_not_found.
  ///
  /// In uk, this message translates to:
  /// **'Закріплення техніки не знайдено.'**
  String get err_vehicle_assignment_not_found;

  /// No description provided for @err_vehicle_brand_already_exists.
  ///
  /// In uk, this message translates to:
  /// **'Такий запис уже є.'**
  String get err_vehicle_brand_already_exists;

  /// No description provided for @err_vehicle_brand_in_use.
  ///
  /// In uk, this message translates to:
  /// **'Бренд техніки використовується, тому видалити його не можна.'**
  String get err_vehicle_brand_in_use;

  /// No description provided for @err_vehicle_brand_not_found.
  ///
  /// In uk, this message translates to:
  /// **'Марку техніки не знайдено.'**
  String get err_vehicle_brand_not_found;

  /// No description provided for @err_vehicle_brand_not_found_for_model.
  ///
  /// In uk, this message translates to:
  /// **'Марку техніки не знайдено.'**
  String get err_vehicle_brand_not_found_for_model;

  /// No description provided for @err_vehicle_category_already_exists.
  ///
  /// In uk, this message translates to:
  /// **'Такий запис уже є.'**
  String get err_vehicle_category_already_exists;

  /// No description provided for @err_vehicle_category_in_use.
  ///
  /// In uk, this message translates to:
  /// **'Категорія техніки використовується, тому видалити її не можна.'**
  String get err_vehicle_category_in_use;

  /// No description provided for @err_vehicle_category_not_found.
  ///
  /// In uk, this message translates to:
  /// **'Категорію техніки не знайдено.'**
  String get err_vehicle_category_not_found;

  /// No description provided for @err_vehicle_category_not_found_for_model.
  ///
  /// In uk, this message translates to:
  /// **'Категорію техніки не знайдено.'**
  String get err_vehicle_category_not_found_for_model;

  /// No description provided for @err_vehicle_coupling_already_closed.
  ///
  /// In uk, this message translates to:
  /// **'Зчіпку вже закрито.'**
  String get err_vehicle_coupling_already_closed;

  /// No description provided for @err_vehicle_coupling_holder_only.
  ///
  /// In uk, this message translates to:
  /// **'Зчіпку змінює лише той, за ким тягач, або адміністратор.'**
  String get err_vehicle_coupling_holder_only;

  /// No description provided for @err_vehicle_coupling_not_found.
  ///
  /// In uk, this message translates to:
  /// **'Зчіпку не знайдено.'**
  String get err_vehicle_coupling_not_found;

  /// No description provided for @err_vehicle_document_not_found.
  ///
  /// In uk, this message translates to:
  /// **'Документ техніки не знайдено.'**
  String get err_vehicle_document_not_found;

  /// No description provided for @err_vehicle_document_type_already_exists.
  ///
  /// In uk, this message translates to:
  /// **'Такий запис уже є.'**
  String get err_vehicle_document_type_already_exists;

  /// No description provided for @err_vehicle_document_type_in_use.
  ///
  /// In uk, this message translates to:
  /// **'Тип документа використовується, тому видалити його не можна.'**
  String get err_vehicle_document_type_in_use;

  /// No description provided for @err_vehicle_document_type_not_found.
  ///
  /// In uk, this message translates to:
  /// **'Тип документа не знайдено.'**
  String get err_vehicle_document_type_not_found;

  /// No description provided for @err_vehicle_in_use.
  ///
  /// In uk, this message translates to:
  /// **'Техніка має повʼязані записи, тому видалити її не можна.'**
  String get err_vehicle_in_use;

  /// No description provided for @err_vehicle_maintenance_not_found.
  ///
  /// In uk, this message translates to:
  /// **'Запис ТО не знайдено.'**
  String get err_vehicle_maintenance_not_found;

  /// No description provided for @err_vehicle_model_already_exists.
  ///
  /// In uk, this message translates to:
  /// **'Такий запис уже є.'**
  String get err_vehicle_model_already_exists;

  /// No description provided for @err_vehicle_model_in_use.
  ///
  /// In uk, this message translates to:
  /// **'Модель використовується технікою, тому видалити її не можна.'**
  String get err_vehicle_model_in_use;

  /// No description provided for @err_vehicle_model_mismatch.
  ///
  /// In uk, this message translates to:
  /// **'Модель належить іншій категорії або марці.'**
  String get err_vehicle_model_mismatch;

  /// No description provided for @err_vehicle_model_not_found.
  ///
  /// In uk, this message translates to:
  /// **'Модель техніки не знайдено.'**
  String get err_vehicle_model_not_found;

  /// No description provided for @err_vehicle_model_not_found_for_vehicle.
  ///
  /// In uk, this message translates to:
  /// **'Модель техніки не знайдено.'**
  String get err_vehicle_model_not_found_for_vehicle;

  /// No description provided for @err_vehicle_not_assigned_to_user.
  ///
  /// In uk, this message translates to:
  /// **'Техніка не числиться за цим працівником.'**
  String get err_vehicle_not_assigned_to_user;

  /// No description provided for @err_vehicle_not_assigned_to_you.
  ///
  /// In uk, this message translates to:
  /// **'Техніка вже не числиться за вами.'**
  String get err_vehicle_not_assigned_to_you;

  /// No description provided for @err_vehicle_not_found.
  ///
  /// In uk, this message translates to:
  /// **'Техніку не знайдено.'**
  String get err_vehicle_not_found;

  /// No description provided for @err_vehicle_not_found_for_assignment.
  ///
  /// In uk, this message translates to:
  /// **'Техніку не знайдено.'**
  String get err_vehicle_not_found_for_assignment;

  /// No description provided for @err_vehicle_not_found_for_coupling.
  ///
  /// In uk, this message translates to:
  /// **'Техніку не знайдено.'**
  String get err_vehicle_not_found_for_coupling;

  /// No description provided for @err_vehicle_not_found_for_document.
  ///
  /// In uk, this message translates to:
  /// **'Техніку не знайдено.'**
  String get err_vehicle_not_found_for_document;

  /// No description provided for @err_vehicle_not_found_for_fuel_log.
  ///
  /// In uk, this message translates to:
  /// **'Техніку не знайдено.'**
  String get err_vehicle_not_found_for_fuel_log;

  /// No description provided for @err_vehicle_not_found_for_maintenance.
  ///
  /// In uk, this message translates to:
  /// **'Техніку не знайдено.'**
  String get err_vehicle_not_found_for_maintenance;

  /// No description provided for @err_vehicle_not_found_for_photo.
  ///
  /// In uk, this message translates to:
  /// **'Техніку не знайдено.'**
  String get err_vehicle_not_found_for_photo;

  /// No description provided for @err_vehicle_photo_not_found.
  ///
  /// In uk, this message translates to:
  /// **'Фото техніки не знайдено.'**
  String get err_vehicle_photo_not_found;

  /// No description provided for @err_vehicle_status_already_exists.
  ///
  /// In uk, this message translates to:
  /// **'Такий запис уже є.'**
  String get err_vehicle_status_already_exists;

  /// No description provided for @err_vehicle_status_in_use.
  ///
  /// In uk, this message translates to:
  /// **'Статус використовується, тому видалити його не можна.'**
  String get err_vehicle_status_in_use;

  /// No description provided for @err_vehicle_status_not_found.
  ///
  /// In uk, this message translates to:
  /// **'Статус техніки не знайдено.'**
  String get err_vehicle_status_not_found;

  /// No description provided for @err_vehicle_transfer_already_pending.
  ///
  /// In uk, this message translates to:
  /// **'На цю техніку вже є запит на передачу.'**
  String get err_vehicle_transfer_already_pending;

  /// No description provided for @err_vehicle_transfer_assignment_closed.
  ///
  /// In uk, this message translates to:
  /// **'Техніку вже повернуто: прийняти передачу не можна.'**
  String get err_vehicle_transfer_assignment_closed;

  /// No description provided for @err_vehicle_transfer_evidence.
  ///
  /// In uk, this message translates to:
  /// **'Дію без доказів не прийнято.'**
  String get err_vehicle_transfer_evidence;

  /// No description provided for @err_vehicle_transfer_not_found.
  ///
  /// In uk, this message translates to:
  /// **'Передачу техніки не знайдено.'**
  String get err_vehicle_transfer_not_found;

  /// No description provided for @err_vehicle_transfer_not_pending.
  ///
  /// In uk, this message translates to:
  /// **'Передачу вже опрацьовано або скасовано.'**
  String get err_vehicle_transfer_not_pending;

  /// No description provided for @err_vehicle_transfer_unauthorized.
  ///
  /// In uk, this message translates to:
  /// **'Ви не можете відповісти на цю передачу.'**
  String get err_vehicle_transfer_unauthorized;

  /// No description provided for @err_vehicle_written_off.
  ///
  /// In uk, this message translates to:
  /// **'Техніку списано: взяти чи передати її не можна.'**
  String get err_vehicle_written_off;

  /// No description provided for @err_work_note_required.
  ///
  /// In uk, this message translates to:
  /// **'Опишіть виконану роботу.'**
  String get err_work_note_required;

  /// No description provided for @err_work_report_not_found.
  ///
  /// In uk, this message translates to:
  /// **'Звіт не знайдено.'**
  String get err_work_report_not_found;

  /// No description provided for @errSide_front.
  ///
  /// In uk, this message translates to:
  /// **'спереду'**
  String get errSide_front;

  /// No description provided for @errSide_back.
  ///
  /// In uk, this message translates to:
  /// **'ззаду'**
  String get errSide_back;

  /// No description provided for @errSide_left.
  ///
  /// In uk, this message translates to:
  /// **'зліва'**
  String get errSide_left;

  /// No description provided for @errSide_right.
  ///
  /// In uk, this message translates to:
  /// **'справа'**
  String get errSide_right;

  /// No description provided for @errSide_dashboard.
  ///
  /// In uk, this message translates to:
  /// **'панель з пробігом чи мотогодинами'**
  String get errSide_dashboard;

  /// No description provided for @err_photos_locked.
  ///
  /// In uk, this message translates to:
  /// **'За цими фото вже є дія чи рішення: змінити або додати не можна.'**
  String get err_photos_locked;

  /// No description provided for @errField_fullName.
  ///
  /// In uk, this message translates to:
  /// **'ПІБ'**
  String get errField_fullName;

  /// No description provided for @errField_email.
  ///
  /// In uk, this message translates to:
  /// **'Пошта'**
  String get errField_email;

  /// No description provided for @errField_phone.
  ///
  /// In uk, this message translates to:
  /// **'Телефон'**
  String get errField_phone;

  /// No description provided for @errField_username.
  ///
  /// In uk, this message translates to:
  /// **'Ім\'я користувача'**
  String get errField_username;

  /// No description provided for @errField_password.
  ///
  /// In uk, this message translates to:
  /// **'Пароль'**
  String get errField_password;

  /// No description provided for @errField_newPassword.
  ///
  /// In uk, this message translates to:
  /// **'Новий пароль'**
  String get errField_newPassword;

  /// No description provided for @errField_currentPassword.
  ///
  /// In uk, this message translates to:
  /// **'Чинний пароль'**
  String get errField_currentPassword;

  /// No description provided for @errField_companyName.
  ///
  /// In uk, this message translates to:
  /// **'Назва компанії'**
  String get errField_companyName;

  /// No description provided for @errField_title.
  ///
  /// In uk, this message translates to:
  /// **'Назва'**
  String get errField_title;

  /// No description provided for @errField_name.
  ///
  /// In uk, this message translates to:
  /// **'Назва'**
  String get errField_name;

  /// No description provided for @errField_address.
  ///
  /// In uk, this message translates to:
  /// **'Адреса'**
  String get errField_address;

  /// No description provided for @errField_latitude.
  ///
  /// In uk, this message translates to:
  /// **'Широта'**
  String get errField_latitude;

  /// No description provided for @errField_longitude.
  ///
  /// In uk, this message translates to:
  /// **'Довгота'**
  String get errField_longitude;

  /// No description provided for @errField_note.
  ///
  /// In uk, this message translates to:
  /// **'Примітка'**
  String get errField_note;

  /// No description provided for @errField_comment.
  ///
  /// In uk, this message translates to:
  /// **'Коментар'**
  String get errField_comment;

  /// No description provided for @errField_description.
  ///
  /// In uk, this message translates to:
  /// **'Опис'**
  String get errField_description;

  /// No description provided for @errField_text.
  ///
  /// In uk, this message translates to:
  /// **'Текст'**
  String get errField_text;

  /// No description provided for @errField_reason.
  ///
  /// In uk, this message translates to:
  /// **'Причина'**
  String get errField_reason;

  /// No description provided for @errField_price.
  ///
  /// In uk, this message translates to:
  /// **'Ціна'**
  String get errField_price;

  /// No description provided for @errField_amount.
  ///
  /// In uk, this message translates to:
  /// **'Сума'**
  String get errField_amount;

  /// No description provided for @errField_cost.
  ///
  /// In uk, this message translates to:
  /// **'Вартість'**
  String get errField_cost;

  /// No description provided for @errField_deposit.
  ///
  /// In uk, this message translates to:
  /// **'Застава'**
  String get errField_deposit;

  /// No description provided for @errField_prepayment.
  ///
  /// In uk, this message translates to:
  /// **'Передоплата'**
  String get errField_prepayment;

  /// No description provided for @errField_liters.
  ///
  /// In uk, this message translates to:
  /// **'Літри'**
  String get errField_liters;

  /// No description provided for @errField_usageAtEvent.
  ///
  /// In uk, this message translates to:
  /// **'Пробіг або мотогодини'**
  String get errField_usageAtEvent;

  /// No description provided for @errField_serialNumber.
  ///
  /// In uk, this message translates to:
  /// **'Серійний номер'**
  String get errField_serialNumber;

  /// No description provided for @errField_plateNumber.
  ///
  /// In uk, this message translates to:
  /// **'Державний номер'**
  String get errField_plateNumber;

  /// No description provided for @errField_vin.
  ///
  /// In uk, this message translates to:
  /// **'VIN'**
  String get errField_vin;

  /// No description provided for @errField_yearMade.
  ///
  /// In uk, this message translates to:
  /// **'Рік випуску'**
  String get errField_yearMade;

  /// No description provided for @errField_number.
  ///
  /// In uk, this message translates to:
  /// **'Номер'**
  String get errField_number;

  /// No description provided for @errField_dueAt.
  ///
  /// In uk, this message translates to:
  /// **'Термін'**
  String get errField_dueAt;

  /// No description provided for @errField_endedAt.
  ///
  /// In uk, this message translates to:
  /// **'Кінець'**
  String get errField_endedAt;

  /// No description provided for @errField_file.
  ///
  /// In uk, this message translates to:
  /// **'Файл'**
  String get errField_file;

  /// No description provided for @errField_photos.
  ///
  /// In uk, this message translates to:
  /// **'Фото'**
  String get errField_photos;

  /// No description provided for @errField_photoSessionId.
  ///
  /// In uk, this message translates to:
  /// **'Фото'**
  String get errField_photoSessionId;

  /// No description provided for @errField_toolId.
  ///
  /// In uk, this message translates to:
  /// **'Інструмент'**
  String get errField_toolId;

  /// No description provided for @errField_toolTypeId.
  ///
  /// In uk, this message translates to:
  /// **'Тип інструмента'**
  String get errField_toolTypeId;

  /// No description provided for @errField_toolStatusId.
  ///
  /// In uk, this message translates to:
  /// **'Статус'**
  String get errField_toolStatusId;

  /// No description provided for @errField_brandId.
  ///
  /// In uk, this message translates to:
  /// **'Бренд'**
  String get errField_brandId;

  /// No description provided for @errField_modelId.
  ///
  /// In uk, this message translates to:
  /// **'Модель'**
  String get errField_modelId;

  /// No description provided for @errField_locationId.
  ///
  /// In uk, this message translates to:
  /// **'Об\'єкт'**
  String get errField_locationId;

  /// No description provided for @errField_takenLocationId.
  ///
  /// In uk, this message translates to:
  /// **'Об\'єкт'**
  String get errField_takenLocationId;

  /// No description provided for @errField_returnedLocationId.
  ///
  /// In uk, this message translates to:
  /// **'Об\'єкт'**
  String get errField_returnedLocationId;

  /// No description provided for @errField_locationTypeId.
  ///
  /// In uk, this message translates to:
  /// **'Тип об\'єкта'**
  String get errField_locationTypeId;

  /// No description provided for @errField_userId.
  ///
  /// In uk, this message translates to:
  /// **'Працівник'**
  String get errField_userId;

  /// No description provided for @errField_toUserId.
  ///
  /// In uk, this message translates to:
  /// **'Кому'**
  String get errField_toUserId;

  /// No description provided for @errField_roleId.
  ///
  /// In uk, this message translates to:
  /// **'Роль'**
  String get errField_roleId;

  /// No description provided for @errField_vehicleId.
  ///
  /// In uk, this message translates to:
  /// **'Техніка'**
  String get errField_vehicleId;

  /// No description provided for @errField_vehicleCategoryId.
  ///
  /// In uk, this message translates to:
  /// **'Категорія'**
  String get errField_vehicleCategoryId;

  /// No description provided for @errField_vehicleStatusId.
  ///
  /// In uk, this message translates to:
  /// **'Статус'**
  String get errField_vehicleStatusId;

  /// No description provided for @errField_vehicleBrandId.
  ///
  /// In uk, this message translates to:
  /// **'Бренд'**
  String get errField_vehicleBrandId;

  /// No description provided for @errField_vehicleDocumentTypeId.
  ///
  /// In uk, this message translates to:
  /// **'Тип документа'**
  String get errField_vehicleDocumentTypeId;

  /// No description provided for @errField_renterId.
  ///
  /// In uk, this message translates to:
  /// **'Орендар'**
  String get errField_renterId;

  /// No description provided for @errRuleRequired.
  ///
  /// In uk, this message translates to:
  /// **'«{field}» — заповніть'**
  String errRuleRequired(String field);

  /// No description provided for @errRuleTooLong.
  ///
  /// In uk, this message translates to:
  /// **'«{field}» — не більше {max} символів'**
  String errRuleTooLong(String field, String max);

  /// No description provided for @errRuleTooShort.
  ///
  /// In uk, this message translates to:
  /// **'«{field}» — від {min} символів'**
  String errRuleTooShort(String field, String min);

  /// No description provided for @errRuleRange.
  ///
  /// In uk, this message translates to:
  /// **'«{field}» — від {min} до {max}'**
  String errRuleRange(String field, String min, String max);

  /// No description provided for @errRuleRangeMin.
  ///
  /// In uk, this message translates to:
  /// **'«{field}» — не менше {min}'**
  String errRuleRangeMin(String field, String min);

  /// No description provided for @errRuleRangeMax.
  ///
  /// In uk, this message translates to:
  /// **'«{field}» — не більше {max}'**
  String errRuleRangeMax(String field, String max);

  /// No description provided for @errRuleFormat.
  ///
  /// In uk, this message translates to:
  /// **'«{field}» — неправильний формат'**
  String errRuleFormat(String field);

  /// No description provided for @errRuleInvalid.
  ///
  /// In uk, this message translates to:
  /// **'«{field}» — таке значення не приймається'**
  String errRuleInvalid(String field);

  /// No description provided for @openAppSettings.
  ///
  /// In uk, this message translates to:
  /// **'Відкрити налаштування'**
  String get openAppSettings;

  /// No description provided for @locationApproximate.
  ///
  /// In uk, this message translates to:
  /// **'Застосунок бачить лише приблизне місце. Увімкніть «Точне місце» в налаштуваннях застосунку.'**
  String get locationApproximate;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'uk'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'uk':
      return AppLocalizationsUk();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
