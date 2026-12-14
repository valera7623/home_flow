import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_flow/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../widgets/calm_motion.dart';
import 'onboarding_store.dart';

/// Первый запуск: три коротких экрана. Потом приложение, и больше это не показывается.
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
      setState(() => _seen = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Дом монтируется после вступления, чтобы карточки проявились уже на глазах.
    if (!_ready) {
      return const _QuietCover();
    }
    if (!_seen) {
      return _OnboardingPages(onDone: _finish);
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

class _OnboardingPages extends StatefulWidget {
  const _OnboardingPages({required this.onDone});

  final VoidCallback onDone;

  @override
  State<_OnboardingPages> createState() => _OnboardingPagesState();
}

class _OnboardingPagesState extends State<_OnboardingPages> {
  final _pages = PageController();
  var _index = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _next(int last) {
    if (_index >= last) {
      widget.onDone();
      return;
    }
    _pages.nextPage(duration: calmEnter, curve: Curves.easeOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final pages = [
      _Page(
        icon: Icons.center_focus_strong_outlined,
        title: l10n.onboardingZoneTitle,
        body: l10n.onboardingZoneBody,
      ),
      _Page(
        icon: Icons.timer_outlined,
        title: l10n.onboardingTimerTitle,
        body: l10n.onboardingTimerBody,
      ),
      _Page(
        icon: Icons.spa_outlined,
        title: l10n.onboardingCalmTitle,
        body: l10n.onboardingCalmBody,
      ),
    ];
    final last = pages.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(28, 8, 28, 24),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: widget.onDone,
                  child: Text(l10n.onboardingSkip),
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _pages,
                  onPageChanged: (index) => setState(() => _index = index),
                  children: pages,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < pages.length; i++)
                    AnimatedContainer(
                      duration: calmExit,
                      curve: Curves.easeOutCubic,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: i == _index ? 18 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: i == _index
                            ? scheme.primary
                            : scheme.outlineVariant,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => _next(last),
                  child: Text(
                    _index == last ? l10n.onboardingStart : l10n.onboardingNext,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Page extends StatelessWidget {
  const _Page({required this.icon, required this.title, required this.body});

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: scheme.primaryContainer,
            shape: BoxShape.circle,
          ),
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Icon(icon, size: 36, color: scheme.primary),
          ),
        ),
        const SizedBox(height: 28),
        Text(title, textAlign: TextAlign.center, style: text.headlineSmall),
        const SizedBox(height: 12),
        Text(
          body,
          textAlign: TextAlign.center,
          style: text.bodyLarge?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}
