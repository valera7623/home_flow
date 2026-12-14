import 'package:material_ui/material_ui.dart';

import 'calm_motion.dart';

/// Карточка без тени: тёплый фон, тонкая линия и тихий отклик нажатия.
class CalmCard extends StatefulWidget {
  const CalmCard({
    required this.child,
    this.onTap,
    this.onLongPress,
    this.padding = const EdgeInsets.all(18),
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final EdgeInsetsGeometry padding;

  @override
  State<CalmCard> createState() => _CalmCardState();
}

class _CalmCardState extends State<CalmCard> {
  var _hover = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final content = Padding(padding: widget.padding, child: widget.child);
    final surface = AnimatedContainer(
      duration: calmExit,
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: _hover
            ? scheme.surfaceContainerLow
            : scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: widget.onTap == null && widget.onLongPress == null
            ? content
            : InkWell(
                onTap: widget.onTap,
                onLongPress: widget.onLongPress,
                borderRadius: BorderRadius.circular(24),
                child: content,
              ),
      ),
    );

    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: widget.onTap == null && widget.onLongPress == null
          ? surface
          : CalmPress(child: surface),
    );
  }
}

/// Пустой список: иконка, короткая фраза, без ощущения ошибки.
class CalmEmpty extends StatelessWidget {
  const CalmEmpty({
    required this.title,
    required this.body,
    this.compact = false,
    super.key,
  });

  final String title;
  final String body;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 12 : 28,
        vertical: compact ? 8 : 28,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Padding(
              padding: EdgeInsets.all(compact ? 10 : 16),
              child: Icon(
                Icons.spa_outlined,
                color: scheme.primary,
                size: compact ? 20 : 28,
              ),
            ),
          ),
          SizedBox(height: compact ? 10 : 16),
          Text(title, textAlign: TextAlign.center, style: text.titleMedium),
          if (body.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              body,
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }
}

class CalmWidth extends StatelessWidget {
  const CalmWidth({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: child,
      ),
    );
  }
}

class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 10, top: 26),
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}
