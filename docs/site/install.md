# Встановлення й збірка

Застосунку потрібен [сервер](https://davydshmyhelskyi.github.io/ToolSnap.Server/install/). Адреса сервера вшивається в
застосунок **під час збірки**: змінити її на телефоні не можна.

## Працівникові

Файл APK дає той, хто веде систему у вашій компанії. Відкрийте його на телефоні й дозвольте встановлення.

!!! danger "Оновлюйте поверх, не видаляйте"
    Разом із застосунком зникнуть невідправлені дії. Нову версію ставлять поверх старої.

APK зі [сторінки релізів](https://github.com/DavydShmyhelskyi/ToolSnap.Flutter/releases) — лише для перевірки на
емуляторі: він підписаний одноразовим ключем і поверх вашого не стане.

## Розробникові

Потрібні Flutter 3.50, Android SDK 37 і JDK 21 або новіша.

```bash
git clone https://github.com/DavydShmyhelskyi/ToolSnap.Flutter.git
cd ToolSnap.Flutter
flutter pub get
```

=== "Емулятор"

    ```bash
    flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5029
    ```

    `10.0.2.2` — це ваш комп'ютер, як його бачить емулятор.

=== "Телефон через USB"

    Увімкніть на телефоні «Налагодження USB», далі:

    ```bash
    adb reverse tcp:5029 tcp:5029
    flutter run --dart-define=API_BASE_URL=http://127.0.0.1:5029
    ```

    Перепідключили кабель? Повторіть першу команду.

=== "Windows, лаунчер"

    [Лаунчер сервера](https://davydshmyhelskyi.github.io/ToolSnap.Server/install/#лаунчер-для-windows) сам збирає,
    встановлює й запускає застосунок на емуляторі або телефоні.

## Зібрати APK

```bash
flutter build apk --release --dart-define=API_BASE_URL=https://api.ваш-домен
```

Готовий файл: `build/app/outputs/flutter-apk/app-release.apk`. Встановити поверх наявного: `adb install -r <файл>`.

- **Для справжнього сервера лише `https`.** З `http` паролі йтимуть незашифрованими. `http` годиться тільки для
  `127.0.0.1` і `10.0.2.2`.
- **Підпис.** Поки що APK підписано ключем налагодження того комп'ютера, де його зібрано. Файл з іншого комп'ютера поверх
  не стане.
- **Окремі файли для процесорів** (`--split-per-abi`) менші, але мають більший номер версії: після них звичайна збірка
  поверх не стане без `-P force-version-code-ignoring-abi=true`.

## Налаштування збірки

| Що | Навіщо | Без цього |
|---|---|---|
| `API_BASE_URL` | адреса сервера без скісної риски в кінці | `http://10.0.2.2:5029`, лише для емулятора |
| `android/app/google-services.json` | push через Firebase | застосунок працює, але push немає; про терміни нагадує сам телефон |

Файл Firebase у репозиторій не кладуть. Як його отримати:
[інструкція](https://github.com/DavydShmyhelskyi/ToolSnap.Server/blob/master/docs/firebase.md).

## Оновлення

Спершу сервер, потім панель, потім застосунок. Збільште номер версії в `pubspec.yaml`: Android не ставить старішу версію
поверх новішої.

## Тести

```bash
flutter analyze
flutter test
flutter test test_a11y
```

Сервер їм не потрібен. Як влаштовано код:
[README](https://github.com/DavydShmyhelskyi/ToolSnap.Flutter#структура).
