import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/client/confirmation_code.dart';
import 'package:mml_app/components/dialogs/delete_dialog.dart';
import 'package:mml_app/components/intro/setup_step.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/theme/wkd_space.dart';
import 'package:mml_app/view_models/client/approval.dart';
import 'package:mml_app/views/client/approval_observer.dart';
import 'package:provider/provider.dart';

/// Screen, which waits until an admin approves the new registration.
class ApprovalScreen extends StatelessWidget {
  /// Creates the view model of the screen.
  final ApprovalViewModel Function()? createViewModel;

  /// Initializes the instance. [createViewModel] can be replaced in tests.
  const ApprovalScreen({super.key, this.createViewModel});

  @override
  Widget build(BuildContext context) {
    final locales = AppLocalizations.of(context)!;
    return ChangeNotifierProvider<ApprovalViewModel>(
      create: (_) => createViewModel?.call() ?? ApprovalViewModel(),
      child: Consumer<ApprovalViewModel>(
        builder: (context, vm, _) => Scaffold(
          body: SetupStep(
            title: locales.approvalTitle,
            hint: vm.code == null
                ? locales.approvalHint
                : locales.approvalCodeHint,
            builder: (context, media) => _content(context, vm, locales),
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(WkdSpace.s4),
              child: Center(
                heightFactor: 1,
                child: TextButton(
                  onPressed: () => _cancel(context, vm, locales),
                  child: Text(locales.approvalCancel),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(
    BuildContext context,
    ApprovalViewModel vm,
    AppLocalizations locales,
  ) {
    final theme = Theme.of(context);
    final code = vm.code;
    return Column(
      children: [
        ApprovalObserver(onResume: vm.resume, onPause: vm.pause),
        if (code != null) ...[
          ConfirmationCode(code: code, label: locales.approvalCode),
          const SizedBox(height: WkdSpace.s8),
        ],
        if (vm.isOffline)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Symbols.cloud_off,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: WkdSpace.s2),
              Flexible(
                child: Text(
                  locales.approvalOffline,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }

  Future<void> _cancel(
    BuildContext context,
    ApprovalViewModel vm,
    AppLocalizations locales,
  ) async {
    if (await showConfirmDialog(
      context,
      title: locales.approvalCancelTitle,
      message: locales.approvalCancelHint,
      action: locales.approvalCancel,
      cancel: locales.approvalKeepWaiting,
      destructive: true,
    )) {
      await vm.cancel();
    }
  }
}
