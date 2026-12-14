import 'cloud_envelope.dart';

/// Кто вошёл. [label] — почта или имя, если провайдер их отдал.
class CloudAccount {
  const CloudAccount({
    required this.uid,
    required this.anonymous,
    this.label = '',
  });

  final String uid;
  final bool anonymous;
  final String label;
}

/// Привязка Google к текущему входу. [switched] — это уже другой аккаунт,
/// у него может быть свой дом в облаке.
class GoogleLink {
  const GoogleLink({required this.account, required this.switched});

  final CloudAccount account;
  final bool switched;
}

/// Облако. В тестах — память. В приложении — Firestore, и только если проект настроен.
abstract class CloudSyncClient {
  bool get isConfigured;

  Future<void> prepare();

  Future<CloudAccount?> currentAccount();

  Future<CloudAccount> signInAnonymously();

  Future<CloudAccount> signInWithGoogle();

  Future<GoogleLink> linkGoogle();

  Future<void> signOut();

  Future<CloudEnvelope?> pull();

  Future<void> push(CloudEnvelope envelope);
}

/// Сборка без Firebase. Методы входа объясняют, что облако не подключено.
class UnavailableCloudSync implements CloudSyncClient {
  const UnavailableCloudSync();

  @override
  bool get isConfigured => false;

  @override
  Future<void> prepare() async {}

  @override
  Future<CloudAccount?> currentAccount() async => null;

  @override
  Future<CloudAccount> signInAnonymously() => _closed();

  @override
  Future<CloudAccount> signInWithGoogle() => _closed();

  @override
  Future<GoogleLink> linkGoogle() => _closed();

  @override
  Future<void> signOut() async {}

  @override
  Future<CloudEnvelope?> pull() async => null;

  @override
  Future<void> push(CloudEnvelope envelope) => _closed();

  Future<T> _closed<T>() async {
    throw const SyncException(SyncProblem.notConfigured);
  }
}
