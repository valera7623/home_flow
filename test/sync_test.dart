import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/core/models/home_reminder.dart';
import 'package:home_flow/core/models/home_state.dart';
import 'package:home_flow/core/providers/home_flow.dart';
import 'package:home_flow/core/storage/home_store.dart';
import 'package:home_flow/core/storage/seed_data.dart';
import 'package:home_flow/core/sync/cloud_envelope.dart';
import 'package:home_flow/core/sync/cloud_sync_client.dart';
import 'package:home_flow/core/sync/home_sync.dart';

void main() {
  test('снимок для облака переживает упаковку и битый документ молчит', () {
    final seeded = seedHomeState(DateTime(2026, 12, 14, 9));
    final state = seeded.copyWith(
      settings: seeded.settings.copyWith(
        reminders: [
          ...seeded.settings.reminders,
          const HomeReminder(
            id: 'walk',
            alarmId: 810,
            isSystem: false,
            enabled: true,
            hour: 11,
            minute: 30,
            weekdays: weekendsOnly,
            title: 'Прогулка',
            body: 'Вокруг дома',
          ),
        ],
      ),
    );

    final envelope = CloudEnvelope(
      snapshot: state.toJson(),
      updatedAtMillis: 42,
    );
    final restored = CloudEnvelope.fromDocument(envelope.toDocument());
    final home = HomeState.fromJson(restored!.snapshot);

    expect(restored.updatedAtMillis, 42);
    expect(home.routineDay, state.routineDay);
    expect(
      home.zones.map((zone) => zone.id),
      state.zones.map((zone) => zone.id),
    );
    expect(home.settings.reminders, hasLength(4));
    expect(home.settings.reminders.last.title, 'Прогулка');
    expect(home.settings.reminders.last.weekdays, weekendsOnly);
    expect(home.settings.morningHour, 8);
    expect(home.settings.morningReminder, isFalse);
    expect(CloudEnvelope.fromDocument(null), isNull);
    expect(
      CloudEnvelope.fromDocument({'updatedAt': 1, 'snapshot': '{'}),
      isNull,
    );
    expect(CloudEnvelope.fromDocument({'snapshot': '{}'}), isNull);
  });

  test('метки времени: локальное новее, облачное новее, одно и то же', () {
    expect(
      newerRevision(localMillis: 10, cloudMillis: 5),
      RevisionWinner.local,
    );
    expect(
      newerRevision(localMillis: 5, cloudMillis: 10),
      RevisionWinner.cloud,
    );
    expect(newerRevision(localMillis: 5, cloudMillis: 5), RevisionWinner.same);
    expect(
      newerRevision(localMillis: 0, cloudMillis: null),
      RevisionWinner.local,
    );
    expect(
      newerRevision(localMillis: 0, cloudMillis: 10),
      RevisionWinner.cloud,
    );

    const now = 100;
    expect(
      uploadStamp(
        localMillis: 0,
        cloudMillis: null,
        nowMillis: now,
        overtakeCloud: false,
      ),
      now,
    );
    expect(
      uploadStamp(
        localMillis: 200,
        cloudMillis: 50,
        nowMillis: now,
        overtakeCloud: true,
      ),
      200,
    );
    expect(
      uploadStamp(
        localMillis: 0,
        cloudMillis: 500,
        nowMillis: now,
        overtakeCloud: true,
      ),
      501,
    );
  });

  test('вход без облака отправляет дом, выход его не стирает', () async {
    final rig = _Rig();
    final outcome = await rig.machine.signInAnonymously();

    expect(outcome.offer, isNull);
    expect(outcome.problem, isNull);
    expect(rig.cloud.pushes, 1);
    expect(rig.cloud.remote!.updatedAtMillis, rig.revision);
    expect(
      rig.cloud.remote!.snapshot['routineDay'],
      rig.snapshot['routineDay'],
    );

    final before = rig.snapshot['routineDay'];
    final problem = await rig.machine.signOut();
    expect(problem, isNull);
    expect(rig.machine.signedIn, isFalse);
    expect(rig.cloud.remote, isNotNull);
    expect(rig.snapshot['routineDay'], before);
    expect(rig.applied, 0);
  });

  test('при входе облако новее спрашивает, а не затирает само', () async {
    final rig = _Rig();
    rig.cloud.remote = CloudEnvelope(
      snapshot: {'routineDay': 'cloud-home'},
      updatedAtMillis: rig.revision + 1000,
    );

    final outcome = await rig.machine.signInAnonymously();
    expect(outcome.offer?.snapshot['routineDay'], 'cloud-home');
    expect(rig.machine.needsChoice, isTrue);
    expect(rig.applied, 0);
    expect(rig.cloud.pushes, 0);
    expect(rig.snapshot['routineDay'], isNot('cloud-home'));

    rig.machine.noteLocalSave();
    expect(rig.machine.hasPendingPush, isFalse);

    await rig.machine.keepLocal(outcome.offer!);
    expect(rig.machine.needsChoice, isFalse);
    expect(rig.applied, 0);
    expect(rig.cloud.pushes, 1);
    expect(
      rig.cloud.remote!.snapshot['routineDay'],
      rig.snapshot['routineDay'],
    );
    expect(
      rig.cloud.remote!.updatedAtMillis,
      greaterThan(outcome.offer!.updatedAtMillis),
    );
  });

  test('взять облако заменяет дом и не отправляет его обратно', () async {
    final rig = _Rig();
    rig.cloud.remote = const CloudEnvelope(
      snapshot: {'routineDay': 'cloud-home'},
      updatedAtMillis: 80,
    );
    final outcome = await rig.machine.signInAnonymously();

    await rig.machine.takeCloud(outcome.offer!);
    expect(rig.applied, 1);
    expect(rig.cloud.pushes, 0);
    expect(rig.snapshot['routineDay'], 'cloud-home');
    expect(rig.revision, 80);
    expect(rig.machine.needsChoice, isFalse);

    await rig.machine.signOut();
    expect(rig.snapshot['routineDay'], 'cloud-home');
    expect(rig.cloud.remote!.snapshot['routineDay'], 'cloud-home');
  });

  test('тихое сличение берёт более новую сторону', () async {
    final rig = _Rig();
    await rig.machine.signInAnonymously();
    final uploaded = rig.cloud.pushes;

    rig.cloud.remote = CloudEnvelope(
      snapshot: {'routineDay': 'from-cloud'},
      updatedAtMillis: rig.revision + 5,
    );
    await rig.machine.reconcile();
    expect(rig.snapshot['routineDay'], 'from-cloud');
    expect(rig.revision, rig.cloud.remote!.updatedAtMillis);
    expect(rig.cloud.pushes, uploaded);

    rig.snapshot = {'routineDay': 'from-device'};
    rig.revision += 10;
    await rig.machine.reconcile();
    expect(rig.cloud.pushes, uploaded + 1);
    expect(rig.cloud.remote!.snapshot['routineDay'], 'from-device');
    expect(rig.applied, 1);

    final pushes = rig.cloud.pushes;
    await rig.machine.reconcile();
    expect(rig.cloud.pushes, pushes);
    expect(rig.applied, 1);
  });

  test('без сети локальный дом остаётся, повтор потом уходит', () async {
    final rig = _Rig();
    await rig.machine.signInAnonymously();
    rig.cloud.failPush = true;
    rig.snapshot = {'routineDay': 'offline-edit'};
    rig.revision += 20;

    final problem = await rig.machine.reconcile();
    expect(problem, SyncProblem.offline);
    expect(rig.cloud.remote!.snapshot['routineDay'], isNot('offline-edit'));
    expect(rig.snapshot['routineDay'], 'offline-edit');

    rig.cloud.failPush = false;
    await rig.machine.reconcile();
    expect(rig.cloud.remote!.snapshot['routineDay'], 'offline-edit');
  });

  test('без входа правка не планируется, после входа уходит пакетом', () async {
    final rig = _Rig();
    rig.machine.noteLocalSave();
    expect(rig.machine.hasPendingPush, isFalse);
    await rig.machine.flush();
    expect(rig.cloud.pushes, 0);

    await rig.machine.signInAnonymously();
    final pushes = rig.cloud.pushes;
    rig.snapshot = {'routineDay': 'later'};
    rig.revision += 30;
    rig.machine.noteLocalSave();
    expect(rig.machine.hasPendingPush, isTrue);
    await rig.machine.flush();
    expect(rig.cloud.pushes, pushes + 1);
    expect(rig.cloud.remote!.snapshot['routineDay'], 'later');
  });

  test('сборка без Firebase не пускает вход', () async {
    const client = UnavailableCloudSync();
    expect(client.isConfigured, isFalse);
    await expectLater(
      client.signInAnonymously(),
      throwsA(
        isA<SyncException>().having(
          (error) => error.problem,
          'problem',
          SyncProblem.notConfigured,
        ),
      ),
    );
  });

  test('замена из облака пишет чужую метку и возвращает прежний дом', () async {
    final now = DateTime.now();
    final store = MemoryHomeStore(seedHomeState(now));
    final container = ProviderContainer(
      overrides: [homeStoreProvider.overrideWithValue(store)],
    );
    addTearDown(container.dispose);
    final flow = container.read(homeFlowProvider.notifier);

    flow.addZone('Балкон');
    await Future<void>.delayed(Duration.zero);
    expect(container.read(homeFlowProvider).zones, hasLength(6));

    flow.replaceFromCloud(seedHomeState(now), revisionMillis: 50);
    await flow.writesSettled;
    expect(store.revision, 50);
    expect(container.read(homeFlowProvider).zones, hasLength(5));
  });
}

class _Rig {
  _Rig() {
    snapshot = seedHomeState(clock).toJson();
    revision = clock.millisecondsSinceEpoch;
    machine = HomeSyncMachine(
      client: cloud,
      localRevision: () => revision,
      readSnapshot: () => snapshot,
      applyCloud: (envelope) async {
        applied += 1;
        snapshot = Map<String, dynamic>.from(envelope.snapshot);
        revision = envelope.updatedAtMillis;
      },
      stampLocal: (millis) async {
        revision = millis;
      },
      now: () => clock,
    );
  }

  final clock = DateTime.utc(2026, 12, 14, 12);
  final cloud = _MemoryCloud();
  late Map<String, dynamic> snapshot;
  late int revision;
  late HomeSyncMachine machine;
  int applied = 0;
}

class _MemoryCloud implements CloudSyncClient {
  CloudEnvelope? remote;
  CloudAccount? account;
  bool failPush = false;
  int pushes = 0;

  @override
  bool get isConfigured => true;

  @override
  Future<void> prepare() async {}

  @override
  Future<CloudAccount?> currentAccount() async => account;

  @override
  Future<CloudAccount> signInAnonymously() async {
    account = const CloudAccount(uid: 'anon', anonymous: true);
    return account!;
  }

  @override
  Future<CloudAccount> signInWithGoogle() async {
    account = const CloudAccount(
      uid: 'google',
      anonymous: false,
      label: 'a@b.c',
    );
    return account!;
  }

  @override
  Future<GoogleLink> linkGoogle() async {
    final previous = account?.uid;
    account = const CloudAccount(
      uid: 'google',
      anonymous: false,
      label: 'a@b.c',
    );
    return GoogleLink(
      account: account!,
      switched: previous != null && previous != account!.uid,
    );
  }

  @override
  Future<void> signOut() async {
    account = null;
  }

  @override
  Future<CloudEnvelope?> pull() async => remote;

  @override
  Future<void> push(CloudEnvelope envelope) async {
    if (failPush) {
      throw const SyncException(SyncProblem.offline);
    }
    pushes += 1;
    remote = CloudEnvelope.fromDocument(envelope.toDocument());
  }
}
