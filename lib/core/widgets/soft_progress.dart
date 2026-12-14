import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'calm_motion.dart';

/// Тонкое кольцо. [value] — доля от 0 до 1.
/// Дуга догоняет значение плавно, в том числе у круга таймера.
class SoftRing extends StatelessWidget {
  const SoftRing({
    required this.value,
    required this.child,
    this.size = 72,
    this.stroke = 8,
    this.duration = calmSettle,
    this.curve = Curves.easeOutCubic,
    super.key,
  });

  final double value;
  final Widget child;
  final double size;
  final double stroke;
  final Duration duration;
  final Curve curve;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final target = value.clamp(0, 1).toDouble();
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: target),
      duration: duration,
      curve: curve,
      builder: (context, animated, child) {
        return SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _RingPainter(
              value: animated,
              color: scheme.primary,
              track: scheme.surfaceContainerHigh,
              stroke: stroke,
            ),
            child: Center(child: child),
          ),
        );
      },
      child: child,
    );
  }
}

class SoftBar extends StatelessWidget {
  const SoftBar({required this.value, super.key});

  final double value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final target = value.clamp(0, 1).toDouble();
    // Ноль — тихая дорожка. Единица — та же шалфейная заливка, без отдельного «успеха».
    final track = target <= 0
        ? scheme.outlineVariant
        : scheme.surfaceContainerHigh;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: target),
      duration: calmSettle,
      curve: Curves.easeOutCubic,
      builder: (context, animated, _) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: animated,
            minHeight: target >= 1 ? 9 : 8,
            backgroundColor: track,
            color: scheme.primary,
          ),
        );
      },
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.value,
    required this.color,
    required this.track,
    required this.stroke,
  });

  final double value;
  final Color color;
  final Color track;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final arc = rect.deflate(stroke / 2);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = track;
    final fill = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawArc(arc, 0, math.pi * 2, false, base);
    if (value > 0) {
      canvas.drawArc(arc, -math.pi / 2, math.pi * 2 * value, false, fill);
    }
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) {
    return oldDelegate.value != value ||
        oldDelegate.color != color ||
        oldDelegate.track != track ||
        oldDelegate.stroke != stroke;
  }
}
