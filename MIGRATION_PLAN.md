# План міграції ToolSnap.Mobile: .NET MAUI → Flutter

Стан: **етапи 0–5 і продовження А–Ж виконано; Android перевірено на емуляторі з живим API. Розпізнавання Gemini наживо працює (2026-11-15). Відкрито: Firebase, iOS.** Оновлено: 2026-12-08. Розділи 1–7 — аналіз до початку робіт; поточний стан — у розділах 8, 11 і 12.

Джерела аналізу: `ToolSnap.Mobile/ToolSnap.Mobile/` (MAUI, всі сторінки, сервіси, DTO, платформні файли)
і `ToolSnap/src/Api/` (контролери та DTO — для звірки фактичних контрактів).
Середовище: Flutter 3.50.0 / Dart 3.14.0 встановлено; `adb` та `emulator` у PATH **не знайдено**.

---

## 1. Що вміє MAUI-клієнт (фактично)

| Функція | Стан у MAUI |
|---|---|
| Логін e-mail + пароль | працює (`POST auth/login`) |
| Біометричний вхід | працює, але зберігає **пароль** у SecureStorage і повторно логіниться ним |
| Взяти інструмент (фото → Gemini → підтвердження) | працює |
| Повернути інструмент | працює |
| Мої інструменти (список, дедлайни, сума відповідальності) | працює |
| Передача інструменту (створити / прийняти / відхилити / скасувати) | працює |
| Історія дій | працює |
| Карта (Leaflet у WebView) | працює частково: усі інструменти «прибиті» до першої локації |
| Профіль, зміна пароля, тема (світла/темна/системна) | працює |
| Push (FCM) | **не реалізовано**: є лише `PATCH users/{id}/fcm-token`, токен ніде не отримується; Firebase не підключено |
| Локальні сповіщення про дедлайни | **немає** |
| Вихід з акаунта | **немає в UI** (`LogoutAsync` існує, але ніде не викликається) |
| Відновлення сесії після перезапуску | **немає**: завжди показується екран логіну |
| Екран деталей інструменту | **немає** |
| Модуль транспорту (fleet) | **немає** |

Розпізнавання Gemini йде **через API** (`POST photos-for-detection/detect/{sessionId}`), ключа Gemini на клієнті немає — переносити нічого небезпечного не доведеться.

---

## 2. Сторінка MAUI → екран Flutter → ViewModel → Repository

| Сторінка MAUI | Екран Flutter (`lib/ui/...`) | ViewModel | Repository |
|---|---|---|---|
| `MainPage` (логін + біометрія) | `auth/login_screen.dart` | `LoginViewModel` | `AuthRepository` |
| `AppShell` (flyout + бейдж передач) | `core/app_drawer.dart` + `routing/router.dart` | `PendingTransfersNotifier` (спільний лічильник) | `TransferRepository`, `AuthRepository` |
| `HomePage` | `home/home_screen.dart` | — (лише навігація) | — |
| `TakePage` | `capture/capture_screen.dart` (режим `take`) | `CaptureViewModel` | `DetectionRepository` |
| `ReturnPage` | той самий `capture_screen.dart` (режим `return`) | `CaptureViewModel` | `DetectionRepository` |
| `ConfirmOnTakeToolAsignmentPage` | `confirm/confirm_screen.dart` (режим `take`) | `ConfirmViewModel` | `DetectionRepository`, `CatalogRepository`, `ToolRepository`, `AssignmentRepository` |
| `ConfirmOnReturnToolAsignmentPage` | той самий `confirm_screen.dart` (режим `return`) | `ConfirmViewModel` | ті самі |
| `TakenToolsPage` | `tools/my_tools_screen.dart` | `MyToolsViewModel` | `ToolRepository`, `AssignmentRepository`, `CatalogRepository` |
| — (нового в MAUI немає) | `tools/tool_details_screen.dart` *(див. питання 6)* | `ToolDetailsViewModel` | `ToolRepository`, `AssignmentRepository` |
| `TransferPage` | `transfers/transfer_create_screen.dart` | `TransferCreateViewModel` | `TransferRepository`, `UserRepository` |
| `IncomingTransfersPage` | `transfers/transfers_screen.dart` | `TransfersViewModel` | `TransferRepository`, `UserRepository`, `ToolRepository` |
| `ActivityHistoryPage` | `history/history_screen.dart` | `HistoryViewModel` | `AssignmentRepository`, `TransferRepository`, `ToolRepository` |
| `MapPage` | `map/map_screen.dart` *(див. питання 7)* | `MapViewModel` | `ToolRepository`, `LocationRepository`, `UserRepository`, `CatalogRepository` |
| `ProfilePage1` | `profile/profile_screen.dart` | `ProfileViewModel` | `AuthRepository`, `UserRepository`, `SettingsRepository` (тема) |

Дві пари майже однакових сторінок MAUI (Take/Return, ConfirmTake/ConfirmReturn) зводяться до одного екрана з параметром режиму — менше коду, та сама поведінка.

### Сервіси MAUI → шар Data у Flutter

| Сервіс MAUI | Flutter |
|---|---|
| `HttpClient` + `AuthenticatedHttpClientHandler` | `data/services/api_client.dart` (Bearer, один повтор після `auth/refresh`, спільний `Future` замість небезпечного прапорця `_isRefreshing`) |
| `AuthTokenService` | `data/services/token_storage.dart` (`flutter_secure_storage`) |
| `UserSessionService` | `AuthRepository` (поточний користувач, вхід, вихід, відновлення сесії) |
| `BiometricService` | `data/services/biometric_service.dart` (`local_auth`) |
| `FcmTokenService` | `data/services/push_service.dart` + `NotificationRepository` |
| `LocationService` | `data/services/geolocation_service.dart` |
| `ToolTakeService`, `DetectionParsingService`, `DetectedToolsService` | `DetectionRepository` (подвійний розбір JSON більше не потрібен — див. §4) |
| `ToolConfirmationService` | `AssignmentRepository` + `ToolRepository` + `CatalogRepository` |
| `ToolTransferService` | `TransferRepository` |
| `ActivityHistoryService` | `HistoryViewModel` поверх репозиторіїв |
| `FindToolsForMapService` | `MapViewModel` поверх репозиторіїв |
| `TakeFlowStateService`, `TransferFlowStateService` | не переносяться: стан передається через `extra` у `go_router` |
| `AppToast` | `ScaffoldMessenger` / `SnackBar` (вбудовано) |

Структура папок — за `compass_app`:

```
lib/
  config/            # базова адреса API з --dart-define
  data/
    models/          # DTO з fromJson/toJson (ручні, без кодогенерації)
    services/        # api_client, token_storage, biometric, geolocation, push
    repositories/
  routing/           # go_router + redirect за станом авторизації
  ui/
    core/            # тема, спільні віджети, рядки інтерфейсу
    <feature>/       # екран + view_model
  utils/             # Result<T>, Command (як у compass_app)
  main.dart
```

Окремий шар `domain/` не вводжу: DTO API достатньо прості, а зайве відображення «DTO → доменна модель» було б абстракцією на виріст.

---

## 3. NuGet-пакет / API MAUI → пакет Flutter

| MAUI | Flutter | Навіщо |
|---|---|---|
| Shell navigation | `go_router` | навігація + redirect на логін |
| `HttpClient`, `Microsoft.Extensions.Http` | `http` | офіційний пакет; для одного перехоплювача 401 `dio` надлишковий |
| `System.Text.Json` | `dart:convert` | вбудовано, ручні `fromJson`/`toJson` |
| `SecureStorage` | `flutter_secure_storage` | токени |
| `Preferences` | `shared_preferences` | тема, прапорець біометрії, кеш користувача |
| `Plugin.Fingerprint` | `local_auth` | відбиток / Face ID |
| `MediaPicker` | `image_picker` | камера та галерея (кілька фото); власний екран зйомки не потрібен |
| `Geolocation` (Essentials) | `geolocator` | координати для фотосесії; **немає в рекомендованій таблиці, але без нього take/return не працює** |
| DI (`builder.Services`) | `provider` | DI + `ChangeNotifier` |
| `CommunityToolkit.Maui` (Snackbar) | — | вбудований `SnackBar` |
| WebView + Leaflet | `flutter_map` + `latlong2` *(якщо карта в межах — питання 7)* | нативна карта OSM без WebView і без іконок зі стороннього CDN |
| — (не було) | `firebase_core`, `firebase_messaging`, `flutter_local_notifications` | Етап 4 |
| — (рядки були англійською) | `flutter_localizations` + `intl` | українські дати та системні віджети (вибір дати дедлайну) |
| `Microsoft.Extensions.Logging.Debug` | `dart:developer` `log` | вбудовано |

Для розробки: `flutter_lints` (вже в шаблоні), `integration_test` (SDK). Пакет для моків не додаю — фейкові реалізації сервісів пишуться вручну, як у `compass_app`.

---

## 4. Ендпоінти API, які використовує клієнт

Базова адреса зараз зашита: `https://10.0.2.2:7062/`. Усі запити, окрім `auth/login` і `auth/refresh`, ідуть з `Authorization: Bearer`. JSON — camelCase. Жоден з перелічених ендпоінтів не вимагає ролі `admin`.

### Автентифікація та користувач

| Метод і шлях | Запит | Відповідь |
|---|---|---|
| `POST auth/login` | `{email, password}` | `AuthenticationResponseDto {id, fullName, email, role, isActive, emailConfirmed, accessToken, refreshToken, companyId}` |
| `POST auth/refresh` | `{refreshToken}` | `AuthenticationResponseDto` |
| `POST auth/revoke` | `{refreshToken}` | 200 (у MAUI є код, але не викликається) |
| `PATCH users/{id}/change-password` | `{currentPassword, newPassword}` | `UserDto` |
| `PATCH users/{id}/fcm-token` | `{fcmToken}` | — |
| `GET users` | — | `UserDto[] {id, fullName, email, confirmedEmail, roleId, isActive, createdAt, longitude?, latitude?}` |

### Довідники

| Метод і шлях | Відповідь |
|---|---|
| `GET action-types/by-title/{take\|return}` | `{id, title}` |
| `GET tool-types` | `[{id, title}]` |
| `GET brands` | `[{id, title}]` |
| `GET models` | `[{id, title, brandId, toolTypeId, toolSubtypeId?, isGeneric}]` |

### Фото та розпізнавання

| Метод і шлях | Запит | Відповідь |
|---|---|---|
| `POST photo-sessions` | `{latitude, longitude, actionTypeId}` | `PhotoSessionDto {id, latitude, longitude, actionTypeId, createdAt}` |
| `POST photos-for-detection` | multipart: `PhotoSessionId`, `File` (image/jpeg) | 201 `{id}` |
| `POST photos-for-detection/detect/{sessionId}` | — | `{detections: [{toolType, brand?, model?, confidence, redFlagged}], detection: "<застарілий рядок>"}` |
| `POST detected-tools/batch` | `{items: [{photoSessionId, toolTypeId, brandId?, modelId?, serialNumber?, confidence, redFlagged, typeText?, brandText?, modelText?}]}` | `DetectedToolDto[]` |
| `GET tool-photos/file?toolId=&photoTypeTitle=front` | — | `{fileName, content}` (`content` — base64) |

### Інструменти та призначення

| Метод і шлях | Запит | Відповідь |
|---|---|---|
| `GET tools/{id}` | — | `ToolDto {id, toolTypeId?, toolSubtypeId?, brandId?, modelId, serialNumber?, toolStatusId, price, createdAt}` |
| `GET tools/search-available?toolTypeId=&brandId=&modelId=` | — | `ToolDto[]` |
| `GET tools/search-any?toolTypeId=&brandId=` | — | `ToolDto[]` (карта) |
| `GET tools/not-returned/user/{userId}` | — | `ToolDto[]` |
| `GET tools/not-returned/user/{userId}/search?toolTypeId=&brandId=&modelId=` | — | `ToolDto[]` |
| `GET locations/nearest?latitude=&longitude=` | — | `LocationDto`; 404, якщо далі 50 м |
| `GET locations` | — | `LocationDto[]` (карта) |
| `POST tool-assignments/batch` | `{items: [{takenDetectedToolId, toolId, userId, locationId, dueAt?}]}` | `ToolAssignmentDto[]` |
| `GET tool-assignments/user/{userId}/tool/{toolId}/search-active` | — | `ToolAssignmentDto {id, takenDetectedToolId, returnedDetectedToolId?, toolId, userId, takenLocationId, returnedLocationId?, takenAt, returnedAt?, dueAt?, isOverdue}` |
| `POST tool-assignments/batch/return` | `{items: [{toolAssignmentId, locationId, returnedDetectedToolId}]}` | — |
| `GET tool-assignments/user/{userId}` | — | `ToolAssignmentDto[]` (історія) |

### Передачі

| Метод і шлях | Запит | Відповідь |
|---|---|---|
| `POST tool-transfers` | `{fromUserId, toUserId, toolId}` | `ToolTransferDto {id, toolId?, toolAssignmentId, fromUserId, toUserId, status, initiatedAt, respondedAt?}` |
| `PATCH tool-transfers/{id}/accept` | `{responderUserId}` | `ToolTransferDto` |
| `PATCH tool-transfers/{id}/reject` | `{responderUserId}` | `ToolTransferDto` |
| `PATCH tool-transfers/{id}/cancel` | `{initiatorUserId}` | `ToolTransferDto` |
| `GET tool-transfers/pending/to/{userId}` | — | `ToolTransferDto[]` |
| `GET tool-transfers/initiated-by/{userId}` | — | `ToolTransferDto[]` |
| `GET tool-transfers/received-by/{userId}` | — | `ToolTransferDto[]` |

### Розбіжності MAUI-DTO з фактичним API (у Flutter моделюю за сервером)

1. `AuthenticationResponseDto`: сервер шле `role: string` і `companyId`, MAUI чекає `roleId: Guid` → у MAUI завжди `Guid.Empty`.
2. `LoginDto`: MAUI шле ще `longitude`/`latitude`, сервер їх ігнорує. Наслідок: координати користувача не оновлюються, карта завжди центрується на Києві.
3. `ToolDto`: `toolTypeId` став nullable, `modelId` — обов'язковим, додано `toolSubtypeId`.
4. `ModelDto`: додано `brandId`, `toolTypeId`, `isGeneric` — у Flutter список моделей можна фільтрувати за обраним типом і брендом (у MAUI показуються всі моделі підряд).
5. `ToolTransferDto.toolId` — nullable.
6. `DetectedToolDto`: додано `typeText`, `brandText`, `modelText`, `isGenericModel`; `toolTypeId` nullable.
7. `detect`: сервер уже віддає готовий масив `detections`; подвійний розбір рядка `detection` не потрібен.

Доступні, але не використані MAUI ендпоінти, що прибирають N+1 без змін бекенду:
`GET tools?ids=a&ids=b` (до 200) замість `GET tools/{id}` на кожен інструмент;
`GET tool-valuations/worker/{userId}` для суми відповідальності.

---

## 5. Потік автентифікації

**Як зараз у MAUI**

1. Вхід: `POST auth/login {email, password}` → access (JWT HS256, 15 хв dev / 60 хв prod) + refresh (7 днів, зберігається в рядку користувача на сервері).
2. Токени — у `SecureStorage` (`access_token`, `refresh_token`); користувач — JSON у `Preferences` (`current_user`).
3. Кожен запит (окрім `/auth/*`, але включно з `/auth/profile`) отримує `Bearer`. На 401 — `POST auth/refresh`, збереження нової пари, один повтор запиту. Прапорець `_isRefreshing` не потокобезпечний: паралельні 401 дають гонку, а refresh-токен на сервері одноразовий.
4. Після входу: `PATCH users/{id}/fcm-token` (якщо токен є в Preferences — фактично ніколи).
5. Біометрія: після першого входу паролем пропонується ввімкнути; **e-mail і пароль зберігаються у SecureStorage**; при наступному запуску — запит біометрії → повний `auth/login` збереженим паролем. При невдачі біометрія вимикається.
6. Відновлення сесії немає, виходу в UI немає.
7. TLS: перевірка сертифіката **вимкнена повністю** (`ServerCertificateCustomValidationCallback => true`), зокрема і в Release.

**Як пропоную у Flutter** (без змін API)

- Та сама схема токенів; оновлення через один спільний `Future`, щоб паралельні 401 чекали одного refresh.
- Старт застосунку: якщо є refresh-токен — одразу на головний екран (при ввімкненій біометрії — після її підтвердження). Якщо refresh не вдався — на логін.
- Біометрія відкриває збережений **refresh-токен**, пароль на пристрої не зберігається (див. питання 3).
- Кнопка «Вийти» у профілі: `POST auth/revoke` + очищення сховища.
- Перевірка TLS не вимикається. У dev — `http://10.0.2.2:5029` (сервер не робить HTTPS-редирект), cleartext дозволено лише в debug-маніфесті. Адреса задається через `--dart-define=API_BASE_URL`.

---

## 6. Ризики

| № | Ризик | Наслідок / що робити |
|---|---|---|
| R1 | Папка `ToolSnap.Mobile/` **вже зайнята MAUI-проєктом** (це окремий git-репозиторій) | **Закрито:** Flutter-проєкт — у сусідній папці `ToolSnap.Flutter/` (питання 1) |
| R2 | Серверний `NotificationService` — заглушка, що лише пише в лог | Push про дедлайни фізично не надійде, доки бекенд не відправляє FCM. Клієнтську частину зробити можна, наскрізно перевірити — лише тестовим повідомленням з Firebase Console |
| R3 | Немає Firebase-проєкту (`google-services.json`, `GoogleService-Info.plist`), для iOS потрібні APNs-ключ і платний Apple Developer | Блокує Етап 4 |
| R4 | Розробка на Windows: iOS неможливо зібрати й перевірити | Умова «працює на iOS» потребує Mac; на Windows можу підготувати лише `Info.plist` і код |
| R5 | `adb`/`emulator` не в PATH | Перед Етапом 1 треба переконатися, що Android SDK і AVD встановлені (`flutter doctor`) |
| R6 | Міграції 3NF і fleet жодного разу не застосовувалися до БД; PostgreSQL локально не піднятий | **Закрито:** PostgreSQL у Docker, усі міграції застосовано |
| R7 | GPS недоступний → MAUI шле `0,0` → `locations/nearest` повертає 404 вже після завантаження фото й розпізнавання | У Flutter перевіряю геолокацію **до** зйомки і показую зрозуміле повідомлення |
| R8 | `detected-tools/batch`: відповідність «запит ↔ відповідь» тримається лише на порядку елементів | Залишаю як у MAUI + перевірка кількості; надійніший варіант потребує зміни API |
| R9 | Список «Мої інструменти»: фото та активне призначення вантажаться окремим запитом на кожен інструмент; фото приходить base64 у JSON | Вантажу паралельно й ліниво; пакетного ендпоінта для фото немає |
| R10 | Доступ не обмежений власником: працівник міг читати чужі призначення, `GET users` віддавав e-mail усіх | **Закрито 2026-11-15** перевірками на сервері (розділ 11, питання 6) |
| R11 | У `src/Api/appsettings.Development.json` лежав справжній ключ Gemini | **Закрито:** ключ замінено, секрети в User Secrets; старі значення лишились в історії git |
| R12 | Сервер відповідав ~21 с на кожен запит до бази, а Gemini повертав йому 403 | **Закрито:** причина — IPv6-петля `::1` (звертатися через `127.0.0.1`); новий ключ Gemini працює |
| R13 | Refresh-токен на сервері один на користувача | Вхід тим самим користувачем з іншого пристрою (або адмінки) завершує сесію в застосунку — клієнт коректно повертає на логін |
| R14 | Сервіси Google на Android просять увімкнути «Точність геолокації» | Якщо користувач відмовляється, застосунок бере координати напряму з GPS (повільніше в приміщенні) |

---

## 7. Відкриті питання

1. ~~**Папка проєкту.**~~ **Вирішено 2026-11-13:** Flutter-проєкт створюється в сусідній папці `D:\Study\ToolSnap\ToolSnap.Flutter/` (ім'я пакета — `toolsnap_mobile`). Репозиторій MAUI `ToolSnap.Mobile/` не змінюється зовсім. Цей файл плану лежить у `ToolSnap.Flutter/MIGRATION_PLAN.md`.
2. ~~**HTTP-клієнт**~~ **Вирішено:** `http`.
3. ~~**Біометрія**~~ **Вирішено:** пароль на пристрої не зберігається. Біометрія відкриває збережену сесію (refresh-токен); після виходу або 7 днів без входу потрібен пароль.
4. ~~**Додаткові пакети**~~ **Вирішено:** `shared_preferences` додано; `geolocator` буде додано на Етапі 3.
5. ~~**Відновлення сесії та «Вийти»**~~ **Вирішено:** додано на Етапі 1.
6. ~~**Деталі інструменту**~~ **Вирішено:** простий екран з даних списку (Етап 2).
7. ~~**Карта**~~ **Вирішено:** перенесено на `flutter_map` (розділ 11, Д).
8. ~~**Фото на екрані передачі**~~ **Вирішено:** прибрано.
9. ~~**Модуль транспорту**~~ **Вирішено:** перенесено частину для працівника (розділ 11, Е).
10. ~~**Пошкодження при поверненні**~~ **Вирішено:** перенесено (розділ 11, Ж).
11. **Push:** локальні нагадування за годину до `dueAt` зроблено. Відкрито: чи є Firebase-проєкт і Apple Developer.
12. ~~**Локалізація**~~ **Вирішено:** рядки в `lib/config/strings.dart`, без ARB. Українські системні віджети дає `material_ui` (шаблон Flutter 3.50 виніс Material в окремий пакет, і він уже містить `GlobalMaterialLocalizations`), тому `flutter_localizations` напряму не підключено. `intl` додам, коли з'являться дати (Етап 2).
13. ~~**Ідентифікатор застосунку**~~ **Вирішено:** `com.grafdavid.toolsnap`.
14. ~~**Оформлення**~~ **Вирішено:** Material 3, акцент `#E65100`, світла/темна/системна тема, без OpenSans.
15. ~~**Адреса API**~~ **Вирішено:** поки лише локальна; телефон — через `adb reverse`.

---

## 8. Чекліст

### Етап 0 — аналіз
- [x] Прочитано MAUI-проєкт (сторінки, сервіси, DTO, платформні файли)
- [x] Перелік ендпоінтів, звірений із сервером
- [x] Описано потік автентифікації
- [x] Таблиці відповідності, ризики, питання
- [x] План підтверджено замовником (2026-11-13)

### Етап 1 — каркас
- [x] Flutter-проєкт `ToolSnap.Flutter/` (пакет `toolsnap_mobile`, Android + iOS), структура папок, строгий аналізатор
- [x] Тема (світла/темна/системна), українська локаль
- [x] `go_router` + redirect за станом авторизації
- [x] `ApiClient` з Bearer і оновленням токена (одне спільне оновлення для паралельних 401)
- [x] Екран логіну, біометрія, вихід, відновлення сесії; головна та профіль
- [x] `dart analyze` — 0 зауважень; 14 тестів проходять
- [x] Запуск на Android-емуляторі (Pixel 7): екран логіну відкривається, без сервера показує «Немає зв'язку з сервером»
- [x] Вхід проти живого API (демо-працівник із seed-даних): вхід, відновлення сесії після перезапуску, профіль, перемикання теми, вихід
- [ ] Системне вікно біометрії на пристрої (на емуляторі не налаштовано відбиток; покрито лише тестами на підробці)

### Етап 2 — основні сценарії
- [x] Мої інструменти (дедлайни, сума відповідальності)
- [x] Деталі інструменту (простий екран з даних списку)
- [x] Передача: створення, вхідні/вихідні, прийняти/відхилити/скасувати, бейдж (без фото — питання 8)
- [x] Історія дій
- [x] Зміна пароля в профілі
- [x] `dart analyze` — 0 зауважень; 24 тести проходять
- [x] Читання на емуляторі з живим API: мої інструменти (фото, сума, прострочення), деталі, передачі, історія
- [ ] Дії запису на живому API (створити / прийняти / відхилити / скасувати передачу, змінити пароль) — покрито лише тестами, щоб не змінювати демо-дані

### Етап 3 — фото та Gemini
- [x] Зйомка / вибір кількох фото (`image_picker`), перевірка геолокації та локації до завантаження (`geolocator`)
- [x] Фотосесія → завантаження (multipart) → розпізнавання через API
- [x] Підтвердження «взяти» (тип / бренд / модель / інструмент, дедлайн, видалення хибного розпізнавання)
- [x] Підтвердження «повернути»
- [x] `dart analyze` — 0 зауважень; 30 тестів проходять
- [x] Емулятор + живий API: геолокація, найближча локація, фотосесія, завантаження фото
- [x] Розпізнавання на живому API — працює з новим ключем Gemini (2026-11-15)
- [x] Екран підтвердження та запис «взяти / повернути» на живому API (2026-11-15)
- [ ] Зйомка камерою для розпізнавання на пристрої (для розпізнавання перевірено вибір з галереї; камерою знято фото пошкодження на емуляторі)
- Карта — перенесена пізніше (розділ 11, Д)

### Етап 4 — сповіщення
- [x] Локальні нагадування за годину до дедлайну (`flutter_local_notifications`), пересинхронізація при кожному оновленні списку інструментів
- [x] Натискання на сповіщення відкриває «Мої інструменти» (і з закритого застосунку; без сесії — екран входу)
- [x] FCM-код: реєстрація пристрою (`PATCH users/{id}/fcm-token`), відписка при виході, показ push у відкритому застосунку, обробка натискання
- [x] Android: `compileSdk 37`, desugaring, дозволи й приймачі в маніфесті; iOS: делегат сповіщень, `remote-notification`
- [x] `dart analyze` — 0 зауважень; 39 тестів проходять
- [x] Емулятор: збірка з новими пакетами встановлюється й запускається без конфігурації Firebase
- [ ] Реальне спрацювання нагадування на пристрої (у демо-даних немає майбутнього дедлайну; покрито тестами)
- [ ] FCM наскрізно — **потрібні** Firebase-проєкт (`google-services.json`, `GoogleService-Info.plist`), APNs-ключ і відправка з сервера (зараз заглушка)

### Етап 5 — платформи та тести
- [x] Дозволи `AndroidManifest.xml` (інтернет, біометрія, геолокація, сповіщення) та `Info.plist` (камера, фото, геолокація, Face ID)
- [x] Іконка (адаптивна на Android 8+) і splash — тимчасові, «TS» на помаранчевому тлі; перевірено на емуляторі
- [x] Widget-тести ключових екранів: вхід, мої інструменти, передачі, історія, зйомка, підтвердження, сповіщення (39 тестів)
- [x] Integration-тест «вхід → взяти → передати → повернути» — проходить на емуляторі Pixel 7 (поверх підробленого сервера)
- [x] `dart analyze` — 0 помилок і попереджень
- [ ] Перевірка на iOS (потрібен Mac): збірка, іконка, splash, дозволи, сповіщення

### Що лишається відкритим (станом на 2026-12-08)

Потрібні дії поза клієнтом:
- [ ] **iOS** — жодної збірки не було; потрібен Mac.
- [ ] **Push наскрізно** — Firebase-проєкт, APNs-ключ, відправка з сервера (розділ 10).
- [ ] **Реальний телефон** — запуск не перевірявся.

Не перевірено наживо (покрито тестами):
- [ ] Біометрія (на емуляторі немає відбитка) та блокування після 2 хв у фоні.
- [ ] Зйомка камерою для розпізнавання (перевірено вибір з галереї).
- [ ] Прийняти / відхилити передачу інструмента, змінити пароль, передачі транспорту.
- [ ] Реальне спрацювання нагадування про дедлайн.

Рішення, що чекають на замовника, — у розділі 11, «Потрібно від Давида».

---

## 9. Як запускати

```bash
flutter run -d emulator-5554 --dart-define=API_BASE_URL=http://10.0.2.2:5029
```

Особливості цієї машини, виявлені на Етапі 1:

- **Gradle падає з «Unable to establish loopback connection»** (JDK 25 з Android Studio не може створити
  unix-сокет у типовій теці). Обхід — змінна середовища перед збіркою:
  `JAVA_TOOL_OPTIONS=-Djdk.net.unixdomain.tmpdir=C:\tmp`. У проєкт не зашито, бо це властивість машини.
- **«Could not close incremental caches»** у Kotlin: проєкт на диску D:, кеш pub на C:.
  Виправлено в `android/gradle.properties` (`kotlin.incremental=false`).
- Емулятор Pixel 7 зі збереженого знімка зависає в стані `offline`; холодний старт працює:
  `emulator -avd Pixel_7 -no-snapshot-load`.

---

## 10. Як увімкнути FCM

Код уже в застосунку; без конфігурації `PushService.init` тихо завершується, і працюють лише локальні нагадування.

1. Створити Firebase-проєкт і додати Android-застосунок з остаточним `applicationId` (`com.grafdavid.toolsnap`) та iOS-застосунок.
2. Покласти `google-services.json` в `android/app/`, `GoogleService-Info.plist` — в `ios/Runner/` (через Xcode).
3. Підключити Gradle-плагін: у `android/settings.gradle.kts` додати `id("com.google.gms.google-services") version "<актуальна>" apply false`, у `android/app/build.gradle.kts` — `id("com.google.gms.google-services")`.
4. iOS: увімкнути Push Notifications у Capabilities і завантажити APNs-ключ у Firebase.
5. Сервер: `NotificationService` має справді надсилати повідомлення. Увага: `firebase_messaging` 17 реєструє пристрій через `register()` / `onRegistered` і видає **Firebase Installation ID**, а не старий FCM-токен — саме його клієнт шле в `fcm-token`, і саме на нього сервер має адресувати повідомлення. Це не перевірено наживо.
6. Щоб натискання вело на потрібний екран, сервер може передати `data.route` (типово — `/tools`).

---

## 11. Продовження: частини А–Ж (з 2026-11-14)

Рішення замовника: `applicationId` — `com.grafdavid.toolsnap`; карту переносимо з виправленням багів; транспорт переносимо, якщо він є на сервері; повернення з пошкодженням переносимо; API поки локальний (емулятор і телефон через `adb reverse`). На сервері дозволено змінювати лише конфігурацію.

### А. Секрети
- [x] Пошук секретів у всіх теках і перевірка історії git (`git log -S`)
- [x] Рядок підключення, `Jwt:Secret`, `GeminiSettings:ApiKey`, `Seed:AdminPassword`, `Seed:DemoPassword` — у User Secrets; в `appsettings*.json` порожні значення
- [x] Новий JWT-секрет згенеровано; для ключа Gemini — заглушка `REPLACE_WITH_NEW_GEMINI_KEY`
- [x] `.gitignore` (API і Flutter), розділ «Секрети для розробки» в README API
- [x] Пароль БД прибрано з тестів і `AI_CONTEXT.md` (розділ 12, частина 3)

### Б. Швидкість сервера
- [x] Причина: IPv6-петля `::1` на машині не відповідає (тайм-аут 21 с), а `localhost` пробує її першою
- [x] Рядок підключення: `Host=127.0.0.1`, `Gss Encryption Mode=Disable`; `Pooling=false` не було
- [x] Заміри після: вхід 0,45 с, читання 0,03–0,22 с (було ~21 с при кожному новому з'єднанні з базою)
- Звертатися до API теж треба через `127.0.0.1`, а не `localhost` (стосується скриптів і `adb reverse`)

### В. applicationId, адреса API
- [x] Android `applicationId` / `namespace` і iOS Bundle Identifier — `com.grafdavid.toolsnap`; `MainActivity` у новому пакеті
- [x] HTTP лише в debug (network security config); release — тільки HTTPS; iOS — лише локальна мережа
- [x] `API_BASE_URL` через `--dart-define`; у README — запуск на телефоні через `adb reverse`
- [x] Збірка й запуск на емуляторі з новим ідентифікатором
- [ ] iOS не збирався (потрібен Mac); запуск на реальному телефоні не перевірявся

### Г. Швидкий вхід: біометрія + PIN
Файл `ToolSnap_app_lock_task.md` до чату не надійшов — зроблено за припущеннями, їх треба звірити.
- [x] PIN із 4 цифр після входу паролем; зберігається лише PBKDF2-хеш із сіллю, пароль — ніде
- [x] Запит PIN при запуску й після хвилини у фоні; біометрія — надбудова над PIN
- [x] 5 помилок поспіль завершують сесію (лік переживає перезапуск); «Увійти з паролем» на екрані PIN
- [x] Профіль: створити, змінити (з перевіркою поточного), вимкнути PIN; перемикач біометрії
- [x] Unit- і widget-тести; integration-тест `integration_test/pin_login_test.dart` проходить на емуляторі
- [x] Наживо на емуляторі: створення PIN, перезапуск, невірний і правильний код
- [ ] Системне вікно біометрії на пристрої (на емуляторі немає відбитка)

### Д. Карта
- [x] `flutter_map` + OpenStreetMap, без ключа; власний User-Agent і підпис авторства
- [x] Активні локації, власне місце, колеги з відомими серверу координатами
- [x] Пошук, список від найближчої, картка з адресою, відстанню й підказкою «ви поруч» (50 м)
- [x] Порожній стан, помилка з повтором, пояснення при відмові в геолокації, широка розкладка
- [x] Наживо: плитки, шість локацій з відстанями, центрування на власному місці
- Баги MAUI, які не перенесено: усі інструменти в одній точці; центр завжди Київ; фільтр «Недоступні» показував усі інструменти; іконки зі стороннього CDN; ціна в євро; повне перемальовування при зміні фільтра
- [ ] Інструменти на карті — неможливо без змін API (див. питання нижче)

### Е. Модуль транспорту
Сервер: модуль реалізовано (9 контролерів, ~50 ендпоінтів), на живій базі працює. У MAUI його не було.
- [x] Пошук за номером чи VIN із фото; взяти (локація — найближча за замовчуванням, термін)
- [x] «Мій транспорт», повернення з вибором локації
- [x] Передачі: надіслати, прийняти, відхилити, скасувати
- [x] Заправка з обов'язковим фото чека; список власних заправок зі статусами
- [x] Наживо: пошук, взяти, заправка, повернення
- Не переносилось (дії адміністратора, є в адмінці): довідники, документи, ТО, підтвердження заправок, зчеплення причепів

### Ж. Повернення з пошкодженням
У MAUI цього не було; зроблено за API.
- [x] Перемикач «Інструмент пошкоджено» з обов'язковим описом на підтвердженні повернення
- [x] Пошкоджені — одиночним `PATCH tool-assignments/{id}/return` (`damaged`, `damageNote`), цілі — пакетом
- [x] Борг за пошкоджене чи втрачене в «Моїх інструментах» (`tool-valuations/worker/{id}/debt`)
- [x] Наживо перевірено 2026-11-15 (після частини 2 — пакетом і з фото пошкодження, див. розділ 12)

### Перевірка
- [x] `dart analyze` — 0 помилок і попереджень; `flutter test` — 73 тести
- [x] Integration-тести на емуляторі: вхід із PIN; взяти → передати → повернути
- [x] Наживо з реальним API: вхід → PIN → мої інструменти → передача (скасувати й створити) → карта → транспорт (взяти, заправка, повернути)
- [x] Наживо 2026-11-15: розпізнавання фото, «взяти» й «повернути з пошкодженням» для інструментів

### Питання до API — закрито в частині 2 (2026-11-15)
| № | Питання | Що зроблено на сервері | Клієнт |
|---|---------|------------------------|--------|
| 1 | Локація інструмента | `GET tools/placements` → `[{toolId, locationId?, userId?}]` за останнім призначенням кожного інструмента (один запит) | На картці локації — «Інструментів на локації: N» |
| 2 | Фото пошкодження | `POST / GET tool-assignments/{id}/damage-photo` (multipart, лише зображення; власник призначення або адмін). Міграція `AddToolAssignmentDamage` | Кнопка «Сфотографувати пошкодження» на екрані повернення; фото досилається після повернення |
| 3 | Пошкодження в історії | `ToolAssignmentDto` + `isDamaged`, `damageNote`, `damagePhotoFileId` (нові поля в кінці, старі клієнти не ламаються) | В історії — «Повернено з пошкодженням» і опис |
| 4 | Пакетне повернення з пошкодженням | `batch/return` приймає `damaged` / `damageNote` для кожного елемента | Одне пакетне повернення замість «пошкоджені поштучно» |
| 5 | Числа залежать від локалі | `UseInvariantCulture()` у `Program.cs`: форма, рядок запиту й фонові задачі — завжди інваріантна культура | Прибрано повтор запиту з комою |
| 6 | Чужі дані у відповідях | `[RequireSelf]` на всіх маршрутах і тілах з `userId`; списки `vehicle-transfers`, `fuel-logs`, `vehicle-assignments` для працівника — лише власні; одиничні `GET`/`return`/`due` перевіряють власника; у `GET users` пошту колег приховано | Прибрано клієнтську фільтрацію |
| 7 | Один refresh-токен на користувача | **Не змінювалось** — див. «Потрібно від Давида», п. 8 | — |
| 8 | Зміна пароля з невірним поточним | `InvalidUserPasswordException` → 400 (раніше 500 з трасуванням) | Без змін |

Правило доступу: `admin` та `owner` бачать і змінюють дані всієї компанії, решта — лише власні (`src/Api/Security`). Адмінка працює під цими ролями, тому її контракти не змінилися.

Тести API (`tests/ToolSnap.IntegrationTests`, 24): `OwnDataAccessTests`, `InvariantCultureTests`, `DamagedReturnTests`, `VehicleOwnDataQueryTests`.

### Потрібно від Давида
1. ~~Ключ Gemini в User Secrets~~ — **закрито 2026-11-15**: ключ вписано, розпізнавання наживо працює. Лишилось рішення щодо демо-даних: на тестовому фото Gemini бачить «пила · dewalt», а вільної пили DeWalt у базі немає — на екрані підтвердження бренд довелося змінити на «Будь-який», щоб обрати пилу Makita. Це стан seed-даних, не помилка; за бажання — додати в seed пилу DeWalt.
2. **Змінити скомпрометовані секрети** — таблиця у фінальному звіті: пароль БД, паролі seed-користувачів; JWT-секрет уже новий.
3. **Біометрія на емуляторі.** Відбитків на `Pixel_7` не зареєстровано, а для реєстрації треба ввімкнути блокування екрана пристрою — системні налаштування безпеки я не змінював. Щоб перевірити: Settings → Security → Screen lock → PIN, далі Fingerprint → під час реєстрації кілька разів `adb -e emu finger touch 1`; у застосунку вийти й увійти (після PIN з'явиться пропозиція біометрії), згорнути на 2+ хв або перезапустити й прикласти «палець» тією ж командою. Логіку покрито тестами.
4. **Запускати API через `127.0.0.1`.** На машині не відповідає IPv6-петля `::1`; це варто полагодити в системі (я системні налаштування не змінював).
5. **Змінити пароль БД.** З коду тестів і `AI_CONTEXT.md` його прибрано (частина 3), але старий лишився в історії git, тож його треба вважати скомпрометованим. Команди — `ToolSnap/README.md`, розділ «Зміна пароля бази (Docker)»: `ALTER USER` у контейнері, потім `dotnet user-secrets set "ConnectionStrings:DefaultConnection" ...`.
6. **Firebase** (розділ 10) і **Mac для iOS** — як і раніше.
7. **Перевірка на реальному телефоні**: `adb reverse tcp:5029 tcp:5029` і `flutter run --dart-define=API_BASE_URL=http://127.0.0.1:5029`.
8. **Refresh-токен: один на користувача чи окремий на пристрій?** Зараз вхід з другого пристрою чи адмінки завершує сесію в застосунку. Виправлення — окрема таблиця `refresh_tokens` (міграція, зміни в login/refresh/revoke) і воно зачіпає адмінку, тому без рішення не робив.
9. **Роль `owner` на сервері.** Більшість адмінських ендпоінтів має `[Authorize(Roles = "admin")]` — власник до них не допускається. Нові перевірки «свої дані» вважають `owner` привілейованим; чи розширювати старі — вирішити.
10. **Коміти й файли зі згадками Claude** (звіт перед частиною 0): запушені коміти не чіпав — потрібне рішення, чи переписувати історію з force push. Гілка `flutter-migration` в обох репозиторіях лише локальна, без push.
11. **Вразливі пакети** (`SixLabors.ImageSharp 3.1.12`, `Microsoft.OpenApi 2.4.1`) — попередження NuGet були й раніше; оновлення версій я не робив, бо це поза завданням.

## 12. Виправлення сервера та швидкого входу (частини 0–4, 2026-11-14…15)

| Частина | Що зроблено | Коміти (гілка `flutter-migration`, без push) |
|---------|-------------|----------------------------------------------|
| 0 | Гілка, перший коміт усієї попередньої роботи; секретів і збірок у комітах немає | API `acf42c8`, Flutter `4074992` |
| 1 | Швидкий вхід за ТЗ: обов'язковий PIN, біометрія першою, 2 хв у фоні, 5 помилок → вихід | Flutter `9ad58a3` |
| 2 | API: свої дані, інваріантна культура, фото й позначка пошкодження, розташування інструментів; клієнт без обхідних шляхів | API `17c993c`, Flutter `7284d17` |
| 3 | Пароль БД прибрано з тестів і `AI_CONTEXT.md`; тести беруть рядок з User Secrets або `TOOLSNAP_TEST_CONNECTION` | API `228eb46`, Flutter `76ccbe6` |
| 4 | Живий прогін на емуляторі `Pixel_7` + перевірки API | Flutter — цей коміт |

### Що перевірено наживо, а що лише тестами
| Сценарій | Наживо | Тести |
|----------|--------|-------|
| Вхід поштою → обов'язкове створення PIN | ✅ емулятор | ✅ |
| Блокування після холодного старту, вхід PIN-кодом | ✅ | ✅ |
| Лічильник спроб переживає перезапуск; 5 помилок → повний вихід | ✅ | ✅ |
| «Забули PIN? Увійти поштою» → повний вихід | ✅ | ✅ |
| Біометрія | ❌ немає відбитка на емуляторі (п. 3) | ✅ |
| Блокування після 2 хв у фоні | ❌ не чекав; межа — одна константа | ✅ |
| Розпізнавання інструмента за фото (Gemini) | ✅ емулятор, 2026-11-15: «пила · dewalt», впевненість 98 % (і 96 % при поверненні) | ✅ |
| Взяти інструмент через екран підтвердження | ✅ емулятор: бренд змінено на «Будь-який» (вільної пили DeWalt у базі немає), обрано пилу Makita `MKT-3203-0077`; вона з'явилась у «Моїх інструментах» | ✅ + інтеграційний тест |
| Повернення з пошкодженням і фото | ✅ емулятор: перемикач «Інструмент пошкоджено», опис, фото камерою емулятора, «Підтвердити»; в історії — «Повернено з пошкодженням», борг зріс на 11200 грн; під адміном API віддає `isDamaged`, опис і фото (`image/jpeg`). ✅ сервер: не-зображення → 400, фото без позначки → 400 | ✅ |
| Позначка пошкодження в історії | ✅ емулятор | ✅ |
| Заправка з дробовими літрами (45.5 л, 2500.75 грн) | ✅ емулятор, один запит з крапкою | ✅ |
| Кількість інструментів на локації (карта) | ✅ емулятор | ✅ |
| Чужі дані: 403 на чужі маршрути, списки лише власні, пошта колег прихована | ✅ API | ✅ |
| Адмінка: збірка `npm run build`; її ендпоінти під `admin` віддають дані всієї компанії | ✅ | — |

Підсумкові перевірки: `dart analyze` — 0 зауважень; `flutter test` — 84/84; `dotnet build ToolSnap.slnx` — 0 помилок,
попередження в коді лише ті, що були (нові рядки їх не додали; у тестовому проєкті з'явились ті самі NuGet-попередження
про вразливі пакети через посилання на `Api`); `dotnet test` — 24/24.

## 13. Перевірка та покращення UI/UX (з 2026-12-10)

Повний аудит обох клієнтів, знахідки й правила для нових екранів — у серверному
репозиторії: `ToolSnap/docs/ui-ux.md`. Кроки, що стосуються застосунку:

| Крок | Що | Готово, коли | Складність |
|------|----|--------------|------------|
| U3 | Надійна видача й повернення: чернетка результату розпізнавання в локальній базі й повернення на той самий екран після PIN (К1); при «поруч немає локації» — відстань, точність GPS і «Оновити геопозицію» (В1); на зйомці «Скасувати», «можна вийти», помилка вгорі з `Semantics(liveRegion: true)` (В2); у тексті «не розпізнано» — підказка «оберіть вручну». Робиться **разом із кроком 6** з `ToolSnap/docs/services.md` (асинхронне розпізнавання), бо це ті самі файли `lib/ui/capture/*`, `lib/ui/confirm/*`, `lib/data/repositories/detection_repository.dart`. | Віджет-тест: блокування під час підтвердження → PIN → той самий екран і результат; GPS далеко → видно відстань і «Оновити». | M |
| U4 | Вибір інструмента (екран підтвердження) й отримувача передачі з пошуком за назвою та серійним номером замість звичайних списків (В3). | Пошук працює; 500 інструментів без ривків. | M |
| U5 | Спільні стани: плейсхолдери замість кружечка для списків, порожній стан зі значком і дією (`EmptyListMessage`), одна смужка стану замість кількох (`sync_banner.dart`) і час останньої синхронізації в «Черзі» (В9), кількість у підписі дзвіночка (В10), «показати пароль» на вході (В11). | Усі списки на спільних віджетах; скрінрідер чує «Сповіщення: N нових». | M |
| U6 | «Історія» на `ListView.builder` з групами за днями й довантаженням (В4); мініатюри з `cacheWidth` (В5). | Історія на 2000 записів гортається плавно в release-профілі. | S–M |
| U8 | Масштаб тексту 2,0 (клавіші PIN, вхід, зйомка), темна тема, кнопка видалення фото від 48 dp. | Віджет-тести на масштабі 2,0 без переповнень; скріншоти обох тем (goldens лише на Ubuntu в CI). | M |

**Стан на 2026-12-11 (гілка `work/overnight-2026-12-10`, без push):**
- U3 — зроблено разом із кроком 6 сервісів, крім В1 (відстань і «Оновити геопозицію» — чекає
  рішення про вибір локації зі списку). Чернетка лежить у `SharedPreferences`
  (`DetectionDraftStore`), а не в локальній базі: один запис, без зміни схеми. Маршрут
  `/detection/<jobId>` відкривається і з push «результат готовий» (крок 7).
- В10 (кількість у дзвіночку) і В11 (показ пароля) — зроблено.
- Тести: `test/ui/detection_queue_test.dart` (11).

Автоматичні перевірки (крок U0): віджет-тести з `meetsGuideline(androidTapTargetGuideline)`,
`labeledTapTargetGuideline` і `textContrastGuideline` на `test/fakes.dart`; виявлені порушення
поки лише фіксуються, а не ламають CI.
