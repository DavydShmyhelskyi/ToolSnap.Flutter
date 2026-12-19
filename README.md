# ToolSnap — мобільний клієнт (Flutter)

Клієнт обліку інструменту для Android (код для iOS підготовлено, але збірка на iOS не перевірялась): взяти, повернути (зокрема з пошкодженням і фото)
й передати інструмент, розпізнавання за фото, історія дій, карта, транспорт і заправки, вхід
PIN-кодом чи біометрією, нагадування про терміни.
Працює з ASP.NET Core API з `../ToolSnap` (потрібна версія з гілки `flutter-migration`);
прийшов на зміну клієнту на .NET MAUI (`../ToolSnap.Mobile`, лишається еталоном).

Хід міграції, перелік ендпоінтів, ризики й відкриті питання — у [MIGRATION_PLAN.md](MIGRATION_PLAN.md).

## Скріншоти

Демо-дані з вигаданими людьми. Панель — англійською, застосунок — на емуляторі Android.

| Home | Take a tool | Map |
|---|---|---|
| <img src="docs/screenshots/mobile-01-home.png" width="260" alt="Home"> | <img src="docs/screenshots/mobile-03-take-capture.png" width="260" alt="Take a tool"> | <img src="docs/screenshots/mobile-05-map.png" width="260" alt="Map"> |


## Запуск

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5029
```

`API_BASE_URL` — адреса API без кінцевої скісної риски. Типове значення
(`http://10.0.2.2:5029`) — HTTP-профіль сервера на хост-машині, як його бачить Android-емулятор.

HTTP без TLS дозволено лише в debug-збірці (`android/app/src/debug/res/xml/network_security_config.xml`);
release-збірка приймає тільки HTTPS.

### Реальний телефон через USB

Телефон не бачить `localhost` комп'ютера, тому порт API прокидається через `adb`:

```bash
adb reverse tcp:5029 tcp:5029
```

```bash
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:5029
```

Прокидання діє, доки телефон підключено; після перепідключення кабелю команду `adb reverse`
треба повторити. На телефоні має бути ввімкнено «Налагодження через USB».

Release-збірка приймає лише HTTPS, тому для неї адресу API задають обовʼязково:
`flutter build apk --dart-define=API_BASE_URL=https://api.приклад`.

Ідентифікатор застосунку — `com.grafdavid.toolsnap` (Android `applicationId`, iOS Bundle Identifier).

## Перевірка

```bash
dart analyze
flutter test
flutter test integration_test -d <пристрій>
```

Тести не потребують сервера: `test/fakes.dart` містить підроблений API з форматами відповідей,
знятими зі справжнього.

## Структура

Шари за [офіційним гайдом Flutter](https://docs.flutter.dev/app-architecture):

```
lib/
  config/        адреса API, рядки інтерфейсу
  data/
    models/        DTO з fromJson / toJson
    services/      HTTP-клієнт, сховище токенів, біометрія, геолокація, фото, сповіщення
    repositories/  джерела даних для ViewModel-ів
  routing/       go_router
  ui/<екран>/    View + ViewModel (ChangeNotifier)
  utils/         Result, розбір JSON, форматування
```

## Чого бракує для повної роботи

- **Push (FCM):** потрібна конфігурація Firebase — кроки в розділі 10 плану. Без неї працюють
  локальні нагадування.
- **iOS:** код і ресурси підготовлено, але збірка на iOS не перевірялась (потрібен Mac).

## Переклад, камера, офлайн

- Тексти — `lib/l10n/app_uk.arb`, `app_en.arb`; екрани беруть їх через `S` (`lib/config/strings.dart`).
- Пакет `camera` — лише для знімка з контуром-підказкою (`ui/core/outline_camera.dart`); якщо камера недоступна,
  відкривається системна.
- Репорти про пошкодження йдуть через чергу. Правки змін і фотозвітів без мережі стають чернетками й надсилаються тільки
  після підтвердження.

## Ліцензія

MIT — див. файл [LICENSE](LICENSE).
