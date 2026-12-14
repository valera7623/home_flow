import 'dart:async';

import 'cloud_envelope.dart';
import 'cloud_sync_client.dart';

/// Результат входа. [offer] не пустой, только если в облаке уже есть дом
/// и человек ещё не выбрал, какой оставить.
class SignInOutcome {
  const SignInOutcome({this.offer, this.problem});

  final CloudEnvelope? offer;
  final SyncProblem? problem;
}

/// Сличение локального дома и облака. Hive сюда не пишет: это делают колбэки.
class HomeSyncMachine {
  HomeSyncMachine({
    required this.client,
    required this.localRevision,
    required this.readSnapshot,
    required this.applyCloud,
    required this.stampLocal,
    this.waitForWrites = _done,
    DateTime Function()? now,
    this.debounce = const Duration(seconds: 2),
  }) : _now = now ?? DateTime.now;

  final CloudSyncClient client;
  final int Function() localRevision;
  final Map<String, dynamic> Function() readSnapshot;
  final Future<void> Function(CloudEnvelope envelope) applyCloud;
  final Future<void> Function(int millis) stampLocal;
  final Future<void> Function() waitForWrites;
  final DateTime Function() _now;
  final Duration debounce;

  bool signedIn = false;
  bool applying = false;
  bool needsChoice = false;
  CloudAccount? account;
  Timer? _debounce;

  bool get hasPendingPush => _debounce?.isActive ?? false;

  DateTime now() => _now();

  void dispose() {
    _debounce?.cancel();
  }

  /// Локальная правка. Пока нет входа или человек выбирает версию, облако не трогаем.
  void noteLocalSave() {
    if (applying || !signedIn || needsChoice) {
      return;
    }
    _debounce?.cancel();
    _debounce = Timer(debounce, () {
      unawaited(reconcile());
    });
  }

  /// Сразу отправляет или забирает, не дожидаясь паузы. Нужно тестам и кнопке.
  Future<SyncProblem?> flush() {
    _debounce?.cancel();
    _debounce = null;
    return reconcile();
  }

  Future<SignInOutcome> signInAnonymously() {
    return _enter(client.signInAnonymously);
  }

  Future<SignInOutcome> signInWithGoogle() {
    return _enter(client.signInWithGoogle);
  }

  Future<SignInOutcome> linkGoogle() async {
    if (!signedIn) {
      return signInWithGoogle();
    }
    try {
      final link = await client.linkGoogle();
      account = link.account;
      if (!link.switched) {
        return const SignInOutcome();
      }
      return await _offerOrUpload();
    } on SyncException catch (error) {
      return SignInOutcome(problem: error.problem);
    }
  }

  /// Тихое сличение при запуске и после сети. Диалог здесь не открывается.
  Future<SyncProblem?> reconcile() async {
    if (!signedIn || needsChoice || applying) {
      return null;
    }
    return _exchange(overtakeCloud: false);
  }

  /// Человек оставил дом на устройстве. Метка становится новее облачной.
  Future<SyncProblem?> keepLocal(CloudEnvelope cloud) async {
    final problem = await _exchange(overtakeCloud: true, knownCloud: cloud);
    if (problem == null) {
      needsChoice = false;
    }
    return problem;
  }

  /// Человек взял облако. Локальный снимок заменяется, обратная отправка не нужна.
  Future<SyncProblem?> takeCloud(CloudEnvelope envelope) async {
    applying = true;
    try {
      await applyCloud(envelope);
      needsChoice = false;
      return null;
    } on SyncException catch (error) {
      return error.problem;
    } finally {
      applying = false;
    }
  }

  /// Выход не стирает ни устройство, ни документ в облаке.
  Future<SyncProblem?> signOut() async {
    try {
      await client.signOut();
    } on SyncException catch (error) {
      return error.problem;
    }
    _debounce?.cancel();
    _debounce = null;
    needsChoice = false;
    signedIn = false;
    account = null;
    return null;
  }

  Future<SignInOutcome> _enter(Future<CloudAccount> Function() signIn) async {
    try {
      account = await signIn();
      signedIn = true;
    } on SyncException catch (error) {
      return SignInOutcome(problem: error.problem);
    }
    return _offerOrUpload();
  }

  Future<SignInOutcome> _offerOrUpload() async {
    try {
      final cloud = await client.pull();
      if (cloud == null) {
        final problem = await _exchange(overtakeCloud: true);
        return SignInOutcome(problem: problem);
      }
      needsChoice = true;
      return SignInOutcome(offer: cloud);
    } on SyncException catch (error) {
      return SignInOutcome(problem: error.problem);
    }
  }

  Future<SyncProblem?> _exchange({
    required bool overtakeCloud,
    CloudEnvelope? knownCloud,
  }) async {
    if (!signedIn || applying) {
      return null;
    }
    await waitForWrites();
    try {
      final cloud = knownCloud ?? await client.pull();
      if (!overtakeCloud) {
        final winner = newerRevision(
          localMillis: localRevision(),
          cloudMillis: cloud?.updatedAtMillis,
        );
        if (winner == RevisionWinner.same) {
          return null;
        }
        if (winner == RevisionWinner.cloud && cloud != null) {
          applying = true;
          try {
            await applyCloud(cloud);
          } finally {
            applying = false;
          }
          return null;
        }
      }
      final stamp = uploadStamp(
        localMillis: localRevision(),
        cloudMillis: overtakeCloud ? cloud?.updatedAtMillis : null,
        nowMillis: now().millisecondsSinceEpoch,
        overtakeCloud: overtakeCloud,
      );
      if (stamp != localRevision()) {
        await stampLocal(stamp);
      }
      await client.push(
        CloudEnvelope(snapshot: readSnapshot(), updatedAtMillis: stamp),
      );
      return null;
    } on SyncException catch (error) {
      return error.problem;
    }
  }
}

Future<void> _done() async {}
