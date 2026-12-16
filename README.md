# Home Flow

Спокойный прототип для дома: зоны, утренняя и вечерняя рутины, таймер на 5/10/15 минут и мягкий прогресс дня. Всё хранится на устройстве и работает без сети. Облако в настройках необязательно.

Подробный отчёт о поведении и устройстве: [ОТЧЁТ.md](ОТЧЁТ.md).

## Запуск

Нужен Flutter 3.50 (стабильный канал) или новее.

```bash
flutter pub get
flutter run
```

## Сборка Android в Android Studio (Windows)

Так же, как «Поиск животных»: открывать корень проекта, не папку `android`. Рабочая копия лежит рядом: `C:\Users\valer\AndroidStudioProjects\home_flow`. Flutter для неё — `C:\flutter-3.50.0` (Dart 3.14). Общий `C:\flutter` не использовать. Android SDK: `C:\Users\valer\AppData\Local\Android\sdk`.

`android/local.properties` указывает на эти пути и в git не входит. Пакет: `com.homeflow.home_flow`.

Ключ подписи создаётся один раз. Файлы `*.jks` и `key.properties` в репозиторий не класть.

```bat
cd C:\Users\valer\AndroidStudioProjects\home_flow\android
& "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias homeflow
```

Скопируйте `android\key.properties.example` в `android\key.properties` и впишите пароли. Пока файла нет, release подписывается debug-ключом.

```bat
cd C:\Users\valer\AndroidStudioProjects\home_flow
C:\flutter-3.50.0\bin\flutter.bat pub get
C:\flutter-3.50.0\bin\flutter.bat build appbundle --release
```

Готовый файл: `build\app\outputs\bundle\release\app-release.aab`.

Если код менялся в WSL, перед сборкой снова скопируйте проект в `AndroidStudioProjects\home_flow`. Файл `android\local.properties` на Windows не затирайте: в нём пути `C:\flutter-3.50.0` и Android SDK.

## RuStore

Тексты карточки, обоснования разрешений и чеклист модерации: [docs/rustore/CHECKLIST.md](docs/rustore/CHECKLIST.md) и [docs/rustore/STORE_LISTING.md](docs/rustore/STORE_LISTING.md).

Политика конфиденциальности: [docs/index.html](docs/index.html) (GitHub Pages: `https://valera7623.github.io/home_flow/`). В приложении — Настройки → Политика данных.

При первом запуске уже есть демо-дом: пять зон, базовые рутины и задачи. Язык по умолчанию — русский, в настройках можно переключить на английский.

Облако выключено, пока в `lib/core/sync/firebase_options.dart` не подставлен свой проект Firebase и флаг `firebaseSyncConfigured` не стал `true`. Инструкция лежит в начале этого файла, правила Firestore — в `firebase/firestore.rules`. Без этого дом остаётся только на устройстве, и проект собирается как раньше.

## Стек

- Flutter, Material 3 (`material_ui`)
- Riverpod
- go_router
- Hive
- локализации `ru` / `en`

## Структура

```text
lib/
  features/
    home/        сегодня
    zones/       зоны и чек-лист задач
    routines/    утро и вечер
    timer/       круговой таймер
    settings/    зона, тема, язык, напоминания, синхронизация, файл дома, виджет, сброс
  core/
    theme/       беж, шалфей, тёплый серый
    models/      снимок дома и настройки
    logic/       день, неделя, прогресс
    providers/   общее состояние
    storage/     Hive, миграции, локальные копии, файл дома
    sync/        необязательное облако Firebase
    reminders/   локальные уведомления
    desk/        виджет рабочего стола Android
    onboarding/  первое вступление
    widgets/     карточки, чек-лист, кольцо, движение
    router/      навигация
```
