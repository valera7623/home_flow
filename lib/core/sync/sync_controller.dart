import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/home_flow.dart';
import '../storage/snapshot_codec.dart';
import 'cloud_envelope.dart';
import 'firebase_cloud_sync.dart';
import 'firebase_options.dart';
import 'home_sync.dart';

enum SyncPhase { off, signedOut, anonymous, linked }

class SyncSession {
  const SyncSession({
    required this.phase,
    this.label = '',
    this.busy = false,
    this.needsChoice = false,
  });

  final SyncPhase phase;
  final String label;
  final bool busy;
  final bool needsChoice;

  SyncSession copyWith({
    SyncPhase? phase,
    String? label,
    bool? busy,
    bool? needsChoice,
  }) {
    return SyncSession(
      phase: phase ?? this.phase,
      label: label ?? this.label,
      busy: busy ?? this.busy,
      needsChoice: needsChoice ?? this.needsChoice,
    );
  }
}

/// Слушает дом и гоняет снимок, когда человек уже вошёл.
/// Пока входа нет, HomeFlow пишет только в Hive.
final syncControllerProvider = NotifierProvider<SyncController, SyncSession>(
  SyncController.new,
);

class SyncController extends Notifier<SyncSession> {
  HomeSyncMachine? _machine;
  Future<void>? _starting;
  StreamSubscription<List<ConnectivityResult>>? _network;
  CloudEnvelope? _offer;

  @override
  SyncSession build() {
    ref.onDispose(() {
      _network?.cancel();
      _machine?.dispose();
    });
    ref.listen(homeFlowProvider, (previous, next) {
      if (previous == null) {
        return;
      }
      _machine?.noteLocalSave();
    });
    if (!firebaseSyncReady) {
      return const SyncSession(phase: SyncPhase.off);
    }
    return const SyncSession(phase: SyncPhase.signedOut, busy: true);
  }

  Future<void> start() {
    return _starting ??= _start();
  }

  Future<void> onResume() async {
    await start();
    await _machine?.reconcile();
  }

  Future<SignInOutcome> signInAnonymously() {
    return _sign(() => _machine!.signInAnonymously());
  }

  Future<SignInOutcome> signInWithGoogle() {
    return _sign(() => _machine!.signInWithGoogle());
  }

  Future<SignInOutcome> linkGoogle() {
    return _sign(() => _machine!.linkGoogle());
  }

  Future<SyncProblem?> keepLocal() async {
    final machine = _machine;
    final offer = _offer;
    if (machine == null || offer == null) {
      return null;
    }
    state = state.copyWith(busy: true);
    final problem = await machine.keepLocal(offer);
    if (problem == null) {
      _offer = null;
    }
    _publish(machine);
    return problem;
  }

  Future<SyncProblem?> takeCloud() async {
    final machine = _machine;
    final offer = _offer;
    if (machine == null || offer == null) {
      return null;
    }
    state = state.copyWith(busy: true);
    final problem = await machine.takeCloud(offer);
    if (problem == null) {
      _offer = null;
    }
    _publish(machine);
    return problem;
  }

  Future<SyncProblem?> signOut() async {
    final machine = _machine;
    if (machine == null) {
      return null;
    }
    state = state.copyWith(busy: true);
    final problem = await machine.signOut();
    _offer = null;
    if (problem != null) {
      _publish(machine);
      return problem;
    }
    state = const SyncSession(phase: SyncPhase.signedOut);
    return null;
  }

  Future<void> _start() async {
    if (!firebaseSyncReady) {
      return;
    }
    _machine = HomeSyncMachine(
      client: ref.read(cloudSyncClientProvider),
      localRevision: () => ref.read(homeStoreProvider).revision,
      readSnapshot: () => ref.read(homeFlowProvider).toJson(),
      waitForWrites: () => ref.read(homeFlowProvider.notifier).writesSettled,
      applyCloud: (envelope) async {
        final parsed = homeStateFromSnapshotMap(envelope.snapshot);
        if (parsed == null) {
          throw const SyncException(SyncProblem.failed);
        }
        final flow = ref.read(homeFlowProvider.notifier);
        flow.replaceFromCloud(parsed, revisionMillis: envelope.updatedAtMillis);
        await flow.writesSettled;
      },
      stampLocal: (millis) async {
        final flow = ref.read(homeFlowProvider.notifier);
        await flow.writesSettled;
        await ref
            .read(homeStoreProvider)
            .save(
              ref.read(homeFlowProvider),
              revisionMillis: millis,
              rotateBackup: false,
            );
      },
    );
    final client = ref.read(cloudSyncClientProvider);
    try {
      await client.prepare();
      final account = await client.currentAccount();
      if (account != null) {
        _machine!.signedIn = true;
        _machine!.account = account;
        _publish(_machine!);
        await _machine!.reconcile();
      } else {
        state = const SyncSession(phase: SyncPhase.signedOut);
      }
      _watchNetwork();
    } on SyncException {
      // Облако молчит. Дом на устройстве уже открыт, статус просто «не подключено».
      state = const SyncSession(phase: SyncPhase.signedOut);
    }
  }

  void _watchNetwork() {
    try {
      _network = Connectivity().onConnectivityChanged.listen((results) {
        final online = results.any((item) => item != ConnectivityResult.none);
        if (online) {
          unawaited(_machine?.reconcile());
        }
      }, onError: (Object _) {});
    } on Object {
      // Без плагина сети повтор остаётся на возврате приложения на экран.
    }
  }

  Future<SignInOutcome> _sign(Future<SignInOutcome> Function() enter) async {
    await start();
    final machine = _machine;
    if (machine == null) {
      return const SignInOutcome(problem: SyncProblem.notConfigured);
    }
    state = state.copyWith(busy: true);
    final outcome = await enter();
    _offer = outcome.offer;
    _publish(machine);
    return outcome;
  }

  void _publish(HomeSyncMachine machine) {
    final account = machine.account;
    if (!machine.signedIn || account == null) {
      state = SyncSession(
        phase: SyncPhase.signedOut,
        needsChoice: machine.needsChoice,
      );
      return;
    }
    state = SyncSession(
      phase: account.anonymous ? SyncPhase.anonymous : SyncPhase.linked,
      label: account.label,
      needsChoice: machine.needsChoice,
    );
  }
}

/// Запускает синхронизацию после первого кадра и при возврате на экран.
/// Сама ничего не рисует.
class SyncBinder extends ConsumerStatefulWidget {
  const SyncBinder({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<SyncBinder> createState() => _SyncBinderState();
}

class _SyncBinderState extends ConsumerState<SyncBinder>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      unawaited(ref.read(syncControllerProvider.notifier).start());
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(ref.read(syncControllerProvider.notifier).onResume());
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
