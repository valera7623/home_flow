import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';
import 'package:material_ui/material_ui.dart';

import '../models/home_state.dart';
import '../providers/home_flow.dart';
import '../router/app_router.dart';
import 'desk_widget_payload.dart';

/// Полное имя провайдера в AndroidManifest. iOS пока не подключаем.
const String deskWidgetAndroidName = 'com.homeflow.home_flow.HomeDeskWidget';

/// Пишет снимок в память виджета и просит систему перерисовать его.
Future<void> pushDeskWidget(HomeState state, DateTime now) async {
  final payload = deskWidgetPayload(state, now);
  try {
    await HomeWidget.saveWidgetData<String>('zone_name', payload.zoneName);
    await HomeWidget.saveWidgetData<String>('caption', payload.caption);
    await HomeWidget.saveWidgetData<String>('steps_label', payload.stepsLabel);
    await HomeWidget.saveWidgetData<String>('steps_zero', payload.stepsZero);
    await HomeWidget.saveWidgetData<int>('progress', payload.progress);
    await HomeWidget.saveWidgetData<String>('day_key', payload.dayKey);
    await HomeWidget.saveWidgetData<String>('timer_label', payload.timerLabel);
    await HomeWidget.updateWidget(qualifiedAndroidName: deskWidgetAndroidName);
  } catch (error, stack) {
    developer.log(
      'Виджет рабочего стола не обновился',
      name: 'home_flow.desk',
      error: error,
      stackTrace: stack,
    );
  }
}

/// Следит за домом и за нажатием на виджет. Сам ничего не рисует.
class DeskWidgetBinder extends ConsumerStatefulWidget {
  const DeskWidgetBinder({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<DeskWidgetBinder> createState() => _DeskWidgetBinderState();
}

class _DeskWidgetBinderState extends ConsumerState<DeskWidgetBinder> {
  StreamSubscription<Uri?>? _clicks;
  String? _signature;

  @override
  void initState() {
    super.initState();
    try {
      _clicks = HomeWidget.widgetClicked.listen(_open, onError: (_) {});
    } catch (_) {
      // В тестах канала виджета нет.
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(
        HomeWidget.initiallyLaunchedFromHomeWidget()
            .then(_open)
            .catchError((_) {}),
      );
    });
  }

  @override
  void dispose() {
    unawaited(_clicks?.cancel() ?? Future<void>.value());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(homeFlowProvider);
    final payload = deskWidgetPayload(state, DateTime.now());
    final signature =
        '${payload.dayKey}|${payload.zoneName}|${payload.stepsLabel}|${payload.progress}|${payload.timerLabel}';
    if (_signature != signature) {
      _signature = signature;
      final snapshot = state;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _signature != signature) {
          return;
        }
        unawaited(pushDeskWidget(snapshot, DateTime.now()));
      });
    }
    return widget.child;
  }

  void _open(Uri? uri) {
    final location = deskWidgetLocation(uri);
    if (location == null || !mounted) {
      return;
    }
    ref.read(routerProvider).go(location);
  }
}
