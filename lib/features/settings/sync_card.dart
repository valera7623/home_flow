import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_flow/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/sync/cloud_envelope.dart';
import '../../core/sync/home_sync.dart';
import '../../core/sync/sync_controller.dart';
import '../../core/widgets/calm_card.dart';

class SyncCard extends ConsumerWidget {
  const SyncCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final session = ref.watch(syncControllerProvider);
    final scheme = Theme.of(context).colorScheme;
    final connected =
        session.phase == SyncPhase.anonymous ||
        session.phase == SyncPhase.linked;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(l10n.sync),
        CalmCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.syncLead,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  session.busy
                      ? Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: scheme.primary,
                            ),
                          ),
                        )
                      : Icon(
                          connected
                              ? Icons.cloud_done_outlined
                              : Icons.cloud_outlined,
                          color: scheme.primary,
                        ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _status(l10n, session),
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                ],
              ),
              if (session.needsChoice) ...[
                const SizedBox(height: 8),
                Text(
                  l10n.syncPendingChoice,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 8,
                  children: [
                    TextButton(
                      onPressed: session.busy
                          ? null
                          : () => _choose(context, ref, keep: true),
                      child: Text(l10n.syncKeepLocal),
                    ),
                    TextButton(
                      onPressed: session.busy
                          ? null
                          : () => _choose(context, ref, keep: false),
                      child: Text(l10n.syncTakeCloud),
                    ),
                  ],
                ),
              ],
              if (session.phase != SyncPhase.off) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (session.phase == SyncPhase.signedOut)
                      OutlinedButton(
                        onPressed: session.busy
                            ? null
                            : () => _enter(context, ref, google: false),
                        child: Text(l10n.syncSignIn),
                      ),
                    if (session.phase == SyncPhase.signedOut)
                      TextButton(
                        onPressed: session.busy
                            ? null
                            : () => _enter(context, ref, google: true),
                        child: Text(l10n.syncGoogle),
                      ),
                    if (session.phase == SyncPhase.anonymous)
                      TextButton(
                        onPressed: session.busy
                            ? null
                            : () => _link(context, ref),
                        child: Text(l10n.syncLinkGoogle),
                      ),
                    if (connected)
                      TextButton(
                        onPressed: session.busy
                            ? null
                            : () => _leave(context, ref),
                        child: Text(l10n.syncSignOut),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

String _status(AppLocalizations l10n, SyncSession session) {
  return switch (session.phase) {
    SyncPhase.off => l10n.syncOff,
    SyncPhase.signedOut => l10n.syncSignedOut,
    SyncPhase.anonymous => l10n.syncAnonymous,
    SyncPhase.linked =>
      session.label.isEmpty
          ? l10n.syncLinkedGoogle
          : l10n.syncLinked(session.label),
  };
}

Future<void> _enter(
  BuildContext context,
  WidgetRef ref, {
  required bool google,
}) async {
  final notifier = ref.read(syncControllerProvider.notifier);
  final outcome = google
      ? await notifier.signInWithGoogle()
      : await notifier.signInAnonymously();
  if (!context.mounted) {
    return;
  }
  await _resolve(context, ref, outcome);
}

Future<void> _choose(
  BuildContext context,
  WidgetRef ref, {
  required bool keep,
}) async {
  final notifier = ref.read(syncControllerProvider.notifier);
  final problem = keep
      ? await notifier.keepLocal()
      : await notifier.takeCloud();
  if (!context.mounted || problem == null || problem == SyncProblem.cancelled) {
    return;
  }
  _snack(context, _problemText(AppLocalizations.of(context), problem));
}

Future<void> _link(BuildContext context, WidgetRef ref) async {
  final outcome = await ref.read(syncControllerProvider.notifier).linkGoogle();
  if (!context.mounted) {
    return;
  }
  await _resolve(context, ref, outcome);
}

Future<void> _resolve(
  BuildContext context,
  WidgetRef ref,
  SignInOutcome outcome,
) async {
  final problem = outcome.problem;
  if (problem == SyncProblem.cancelled) {
    return;
  }
  if (problem != null) {
    _snack(context, _problemText(AppLocalizations.of(context), problem));
    return;
  }
  if (outcome.offer == null) {
    return;
  }
  final choice = await showDialog<bool>(
    context: context,
    builder: (context) {
      final l10n = AppLocalizations.of(context);
      return AlertDialog(
        title: Text(l10n.syncChooseTitle),
        content: Text(l10n.syncChooseBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.syncKeepLocal),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.syncTakeCloud),
          ),
        ],
      );
    },
  );
  if (!context.mounted || choice == null) {
    return;
  }
  await _choose(context, ref, keep: !choice);
}

Future<void> _leave(BuildContext context, WidgetRef ref) async {
  final problem = await ref.read(syncControllerProvider.notifier).signOut();
  if (!context.mounted || problem == null) {
    return;
  }
  _snack(context, _problemText(AppLocalizations.of(context), problem));
}

String _problemText(AppLocalizations l10n, SyncProblem problem) {
  return switch (problem) {
    SyncProblem.notConfigured => l10n.syncNotReady,
    SyncProblem.offline => l10n.syncOffline,
    SyncProblem.cancelled => '',
    SyncProblem.failed => l10n.syncFailed,
  };
}

void _snack(BuildContext context, String text) {
  if (text.isEmpty) {
    return;
  }
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
}
