import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/onboarding/onboarding_flow.dart';
import 'onboarding_store.dart';

/// Первый запуск: полноценная настройка дома. После отметки `onboarding_seen`
/// этот слой больше не показывается — даже после сброса прогресса.
class OnboardingGate extends ConsumerStatefulWidget {
  const OnboardingGate({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<OnboardingGate> createState() => _OnboardingGateState();
}

class _OnboardingGateState extends ConsumerState<OnboardingGate> {
  var _ready = false;
  var _seen = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    var seen = true;
    try {
      seen = await ref.read(onboardingStoreProvider).hasSeen();
    } on Object {
      // Не удалось прочитать — не держим человека на вступлении.
      seen = true;
    }
    if (mounted) {
      setState(() {
        _ready = true;
        _seen = seen;
      });
    }
  }

  Future<void> _finish() async {
    try {
      await ref.read(onboardingStoreProvider).markSeen();
    } on Object {
      // Даже если запись не удалась, не держим человека на вступлении.
    }
    if (mounted) {
      // Дом монтируется после вступления, чтобы карточки проявились уже на глазах.
      // ReminderBinder и DeskWidgetBinder снаружи уже следят за снимком —
      // включённые напоминания и виджет подхватятся сами.
      setState(() => _seen = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return const _QuietCover();
    }
    if (!_seen) {
      // Свой Overlay: диалоги и подсказки в шагах настройки дома
      // не зависят от того, смонтирован ли ещё маршрутизатор.
      return Overlay(
        initialEntries: [
          OverlayEntry(
            builder: (context) => OnboardingFlow(onDone: _finish),
          ),
        ],
      );
    }
    return widget.child;
  }
}

class _QuietCover extends StatelessWidget {
  const _QuietCover();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(color: Theme.of(context).scaffoldBackgroundColor);
  }
}
