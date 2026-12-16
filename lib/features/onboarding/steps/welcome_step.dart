import 'package:home_flow/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/calm_motion.dart';

/// Спокойное приветствие без форм — только смысл приложения.
class WelcomeStep extends StatelessWidget {
  const WelcomeStep({required this.onStart, super.key});

  final VoidCallback onStart;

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
                child: Icon(Icons.home_outlined, size: 40, color: scheme.primary),
              ),
            ),
          ),
          const SizedBox(height: 28),
          CalmAppear(
            index: 1,
            child: Text(
              l10n.onboardingWelcomeTitle,
              textAlign: TextAlign.center,
              style: text.headlineMedium,
            ),
          ),
          const SizedBox(height: 14),
          CalmAppear(
            index: 2,
            child: Text(
              l10n.onboardingWelcomeBody,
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
              onPressed: onStart,
              child: Text(l10n.onboardingStart),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
