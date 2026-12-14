// Заглушка Firebase. Пока firebaseSyncConfigured равен false, приложение
// не вызывает Firebase и работает только с Hive.
//
// Чтобы включить облако:
// 1. Создайте проект в Firebase Console.
// 2. В Authentication включите Anonymous и Google.
// 3. Создайте Cloud Firestore в режиме production и опубликуйте
//    правила из firebase/firestore.rules (один пользователь — один документ
//    homes/{uid}, без общего доступа).
// 4. Подставьте сюда apiKey, appId, messagingSenderId, projectId
//    из настроек Android-приложения. Удобный путь: flutterfire configure,
//    затем перенесите значения в эти константы.
// 5. Для входа через Google добавьте SHA-1 debug-ключа в Firebase
//    (пакет com.homeflow.home_flow) и впишите Web client id в
//    firebaseGoogleWebClientId.
// 6. Поставьте firebaseSyncConfigured в true.
//
// Gradle-плагин com.google.gms.google-services не подключён: сборка не ждёт
// google-services.json. Параметры уходят в Firebase.initializeApp из Dart.
// Пока флаг выключен или здесь остались placeholder-значения, синхронизация
// в настройках просто говорит, что облако в этой сборке не подключено.

const bool firebaseSyncConfigured = false;

const String firebaseApiKey = 'placeholder';
const String firebaseAppId = '1:000000000000:android:0000000000000000000000';
const String firebaseMessagingSenderId = '000000000000';
const String firebaseProjectId = 'home-flow-placeholder';

/// Web client id из Firebase. Пустая строка — Google-вход ещё не настроен.
const String firebaseGoogleWebClientId = '';

/// Настоящий проект, а не заглушка из этого файла.
bool get firebaseSyncReady {
  if (!firebaseSyncConfigured) {
    return false;
  }
  if (firebaseProjectId == 'home-flow-placeholder') {
    return false;
  }
  if (firebaseApiKey.startsWith('placeholder')) {
    return false;
  }
  return true;
}
