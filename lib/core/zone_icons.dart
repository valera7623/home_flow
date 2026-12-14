import 'package:material_ui/material_ui.dart';

IconData zoneIcon(String id) {
  return switch (id) {
    'entry' => Icons.door_front_door_outlined,
    'kitchen' => Icons.countertops_outlined,
    'bathroom' => Icons.water_drop_outlined,
    'bedroom' => Icons.bed_outlined,
    'living' => Icons.weekend_outlined,
    _ => Icons.spa_outlined,
  };
}
