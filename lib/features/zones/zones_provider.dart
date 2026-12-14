import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/zone.dart';
import '../../core/providers/home_flow.dart';

final zonesProvider = Provider<List<Zone>>((ref) {
  return ref.watch(homeFlowProvider.select((state) => state.zones));
});

final activeZoneProvider = Provider<Zone?>((ref) {
  return ref.watch(homeFlowProvider.select((state) => state.activeZone));
});
