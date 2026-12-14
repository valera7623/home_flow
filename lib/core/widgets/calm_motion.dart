import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Короткие движения. Дольше этого уже ощущается как ожидание.
const Duration calmEnter = Duration(milliseconds: 280);
const Duration calmExit = Duration(milliseconds: 220);
const Duration calmSettle = Duration(milliseconds: 420);

/// Лёгкий отклик. Ошибку канала глушим: в тестах и без мотора его нет.
void calmHaptic({bool medium = false}) {
  final pulse = medium
      ? HapticFeedback.mediumImpact()
      : HapticFeedback.lightImpact();
  pulse.then<void>((_) {}, onError: (_) {});
}

/// Карточка появляется один раз: чуть снизу и из прозрачности.
class CalmAppear extends StatefulWidget {
  const CalmAppear({required this.child, this.index = 0, super.key});

  final Widget child;
  final int index;

  @override
  State<CalmAppear> createState() => _CalmAppearState();
}

class _CalmAppearState extends State<CalmAppear>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    final delay = 36 * widget.index;
    final total = calmSettle.inMilliseconds + delay;
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: total),
    );
    final curve = CurvedAnimation(
      parent: _controller,
      curve: Interval(delay / total, 1, curve: Curves.easeOutCubic),
    );
    _opacity = curve;
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(curve);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}

/// Сжатие или лёгкий рост под пальцем. Hover только чуть меняет тон.
class CalmPress extends StatefulWidget {
  const CalmPress({required this.child, this.scale = 0.985, super.key});

  final Widget child;

  /// Меньше 1 — карточка оседает. Больше 1 — кнопка чуть вырастает.
  final double scale;

  @override
  State<CalmPress> createState() => _CalmPressState();
}

class _CalmPressState extends State<CalmPress> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => setState(() => _pressed = true),
      onPointerUp: (_) => setState(() => _pressed = false),
      onPointerCancel: (_) => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? widget.scale : 1,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}

/// Вкладка не пересоздаётся: только короткое проявление.
class CalmFadeOnChange extends StatefulWidget {
  const CalmFadeOnChange({required this.token, required this.child, super.key});

  final Object token;
  final Widget child;

  @override
  State<CalmFadeOnChange> createState() => _CalmFadeOnChangeState();
}

class _CalmFadeOnChangeState extends State<CalmFadeOnChange>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: calmExit,
      value: 1,
    );
  }

  @override
  void didUpdateWidget(covariant CalmFadeOnChange oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.token != widget.token) {
      _controller.forward(from: 0.45);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(opacity: _controller, child: widget.child);
  }
}
