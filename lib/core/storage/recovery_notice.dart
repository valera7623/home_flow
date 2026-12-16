import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_flow/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/home_flow.dart';
import 'home_store.dart';

/// Один раз после старта сообщает, если дом подняли из копии или с нуля после сбоя.
class RecoveryNotice extends ConsumerStatefulWidget {
  const RecoveryNotice({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<RecoveryNotice> createState() => _RecoveryNoticeState();
}

class _RecoveryNoticeState extends ConsumerState<RecoveryNotice> {
  var _shown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeShow());
  }

  void _maybeShow() {
    if (!mounted || _shown) {
      return;
    }
    final report = ref.read(homeStoreProvider).lastLoadReport;
    if (!report.needsNotice) {
      return;
    }
    _shown = true;
    final l10n = AppLocalizations.of(context);
    final text = report.source == SnapshotLoadSource.backup
        ? l10n.recoveredFromBackup
        : l10n.recoveredWithSeed;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
