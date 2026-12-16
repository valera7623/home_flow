import 'package:home_flow/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/calm_motion.dart';

/// Короткий финал: дом уже настроен, дальше — экран «Сегодня».
class DoneStep extends StatelessWidget {
  const DoneStep({required this.onFinish, super.key});

  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          const Spacer(flex: 2),
          CalmAppear(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Padding(
                padding: const EdgeInsets.all(26),
                child: Icon(Icons.check_rounded, size: 40, color: scheme.primary),
              ),
            ),
          ),
          const SizedBox(height: 28),
          CalmAppear(
            index: 1,
            child: Text(
              l10n.onboardingDoneTitle,
              textAlign: TextAlign.center,
              style: text.headlineMedium,
            ),
          ),
          const SizedBox(height: 14),
          CalmAppear(
            index: 2,
            child: Text(
              l10n.onboardingDoneBody,
              textAlign: TextAlign.center,
              style: text.bodyLarge?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.5,
              ),
            ),
          ),
          const Spacer(flex: 3),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: onFinish,
              child: Text(l10n.onboardingGoToday),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}