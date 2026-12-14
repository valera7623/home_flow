import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Отметка «онбординг уже видели». Это не снимок дома и не его модель.
abstract class OnboardingStore {
  Future<bool> hasSeen();

  Future<void> markSeen();
}

final onboardingStoreProvider = Provider<OnboardingStore>((ref) {
  return MemoryOnboardingStore();
});

class MemoryOnboardingStore implements OnboardingStore {
  MemoryOnboardingStore({this.seen = false});

  bool seen;

  @override
  Future<bool> hasSeen() async => seen;

  @override
  Future<void> markSeen() async {
    seen = true;
  }
}

/// Отдельный ключ в том же ящике Hive. Поле снимка дома не добавляем.
class HiveOnboardingStore implements OnboardingStore {
  HiveOnboardingStore(this._box);

  static const key = 'onboarding_seen';

  final Box<dynamic> _box;

  @override
  Future<bool> hasSeen() async => _box.get(key) == true;

  @override
  Future<void> markSeen() => _box.put(key, true);
}
