# Чеклист публикации в RuStore — «Тихий дом»

## Уже сделано в проекте

- [x] HTML политики: [privacy-policy.html](privacy-policy.html), корень Pages: [../index.html](../index.html)
- [x] Тексты карточки: [STORE_LISTING.md](STORE_LISTING.md)
- [x] Иконка 512: [icon-512.png](icon-512.png) и `store/rustore/icon-512.png`
- [x] Экран «Политика данных» в настройках
- [x] Release signing читает `android/key.properties`
- [x] Шаблон: `android/key.properties.example`
- [x] `allowBackup=false`
- [x] Версия приложения 1.0.0+1

## 1. Ключ подписи (один раз, храните пароли)

В PowerShell или cmd на Windows:

```bat
cd C:\Users\valer\AndroidStudioProjects\home_flow\android
"C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias homeflow
```

Скопируйте `android\key.properties.example` в `android\key.properties` и заполните пароли.  
`storeFile` укажите как `../upload-keystore.jks` (как в примере) или полный путь.

Файлы `*.jks`, `*.keystore`, `key.properties` в git не кладите.

В RuStore Консоли загрузите сертификат ключа загрузки (для AAB) по инструкции магазина.

## 2. Сборка AAB

```bat
cd C:\Users\valer\AndroidStudioProjects\home_flow
C:\flutter-3.50.0\bin\flutter.bat pub get
C:\flutter-3.50.0\bin\flutter.bat build appbundle --release
```

Готовый файл:

`build\app\outputs\bundle\release\app-release.aab`

Перед загрузкой установите release на телефон и проверьте: онбординг, сегодня, зоны, таймер, напоминание (с разрешением), виджет, политику данных, экспорт файла.

## 3. Политика по ссылке

1. В репозитории `valera7623/home_flow` включите GitHub Pages: ветка с `docs/` как корневой папкой сайта.
2. Проверьте: https://valera7623.github.io/home_flow/
3. Тот же URL уже прописан в `AppInfo.privacyPolicyUrl` и в карточке RuStore.
4. Если Pages ещё не открылся — временно вставьте в консоль прямую ссылку на размещённый `privacy-policy.html`.

## 4. Консоль RuStore

1. Аккаунт разработчика, приложение с package `com.homeflow.home_flow`
2. Загрузить AAB и подписи
3. Вставить тексты из STORE_LISTING.md
4. Возраст 0+
5. Скриншоты (см. STORE_LISTING.md)
6. Блок «Безопасность данных пользователя» — по таблице в STORE_LISTING.md
7. Ссылка на политику конфиденциальности
8. Контакт: valera7623@gmail.com
9. Отправить на модерацию (ориентир до ~72 часов)

## 5. Частые причины отказа (избежать)

- release подписан debug-ключом;
- нет публичной политики на русском или нет контакта;
- описание обещает «обязательное облако» или «умную уборку»;
- разрешения без обоснования;
- скриншоты не соответствуют приложению;
- иконка с прозрачным фоном или обрезанным знаком.
