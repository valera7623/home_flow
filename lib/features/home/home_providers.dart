import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/logic/day_flow.dart';
import '../../core/providers/home_flow.dart';

/// Сколько маленьких шагов уже есть сегодня. Пересчитывается вместе с состоянием.
final dayStepsProvider = Provider<int>((ref) {
  return stepsToday(ref.watch(homeFlowProvider), DateTime.now());
});
