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

/// Ближайшие полуночи. Виджет сам сбросит прогресс, даже если приложение не открывали.
List<DateTime> deskWidgetMidnights(DateTime now, {int days = 14}) {
  final local = now.toLocal();
  var midnight = DateTime(
    local.year,
    local.month,
    local.day,
  ).add(const Duration(days: 1));
  return [for (var i = 0; i < days; i++) midnight.add(Duration(days: i))];
}

/// Пишет снимок в память виджета и просит систему перерисовать его.
/// Битые или пустые поля заменяются спокойными значениями по умолчанию.
Future<void> pushDeskWidget(HomeState state, DateTime now) async {
  final payload = deskWidgetPayload(state, now);
  try {
    await HomeWidget.saveWidgetData<String>(
      'zone_name',
      _safeText(payload.zoneName, 'Дом'),
    );
    await HomeWidget.saveWidgetData<String>(
      'caption',
      _safeText(payload.caption, 'Зона недели'),
    );
    await HomeWidget.saveWidgetData<String>(
      'steps_label',
      _safeText(payload.stepsLabel, '0 из 5'),
    );
    await HomeWidget.saveWidgetData<String>(
      'steps_zero',
      _safeText(payload.stepsZero, '0 из 5'),
    );
    await HomeWidget.saveWidgetData<int>(
      'progress',
      payload.progress.clamp(0, 100),
    );
    await HomeWidget.saveWidgetData<String>(
      'day_key',
      _safeText(payload.dayKey, ''),
    );
    await HomeWidget.saveWidgetData<String>(
      'timer_label',
      _safeText(payload.timerLabel, '15 минут'),
    );
    await HomeWidget.updateWidget(qualifiedAndroidName: deskWidgetAndroidName);
    // После перезагрузки и в полночь виджет обновится без запуска Flutter.
    await HomeWidget.scheduleWidgetUpdates(
      deskWidgetMidnights(now),
      qualifiedAndroidName: deskWidgetAndroidName,
    );
    developer.log(
      'Виджет обновлён: ${payload.zoneName}, ${payload.stepsLabel}',
      name: 'home_flow.desk',
    );
  } catch (error, stack) {
    developer.log(
      'Виджет рабочего стола не обновился',
      name: 'home_flow.desk',
      error: error,
      stackTrace: stack,
    );
  }
}

String _safeText(String value, String fallback) {
  final trimmed = value.trim();
  return trimmed.isEmpty ? fallback : trimmed;
}

/// Следит за домом и за нажатием на виджет. Сам ничего не рисует.
class DeskWidgetBinder extends ConsumerStatefulWidget {
  const DeskWidgetBinder({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<DeskWidgetBinder> createState() => _DeskWidgetBinderState();
}

class _DeskWidgetBinderState extends ConsumerState<DeskWidgetBinder>
    with WidgetsBindingObserver {
  StreamSubscription<Uri?>? _clicks;
  String? _signature;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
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
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_clicks?.cancel() ?? Future<void>.value());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed || !mounted) {
      return;
    }
    // После простоя или смены даты на устройстве — день и виджет заново.
    ref.read(homeFlowProvider.notifier).syncDay();
    _signature = null;
    final snapshot = ref.read(homeFlowProvider);
    unawaited(pushDeskWidget(snapshot, DateTime.now()));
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
    try {
      final location = deskWidgetLocation(uri);
      if (location == null || !mounted) {
        return;
      }
      ref.read(routerProvider).go(location);
    } on Object catch (error, stack) {
      developer.log(
        'Нажатие виджета не открыло экран',
        name: 'home_flow.desk',
        error: error,
        stackTrace: stack,
      );
    }
  }
}
