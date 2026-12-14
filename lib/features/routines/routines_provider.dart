import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/routine.dart';
import '../../core/providers/home_flow.dart';

final routineProvider = Provider.family<Routine, RoutineType>((ref, type) {
  final state = ref.watch(homeFlowProvider);
  return type == RoutineType.morning ? state.morning : state.evening;
});
