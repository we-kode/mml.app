import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/theme/wkd_breakpoint.dart';
import 'package:mml_app/theme/wkd_space.dart';

/// Frame of the dialogs choosing a filter or the options of an action: on
/// phones, also in landscape, a full screen page with close, [title] and the
/// apply button in its bar; on larger screens a dialog with cancel and apply.
/// Cancel and close return null.
class FilterDialogFrame extends StatelessWidget {
  /// Title, e.g. the name of the filter.
  final String? title;

  /// Content, e.g. the list of values or the calendar.
  final Widget child;

  /// Called by the apply button; it is disabled, if null.
  final VoidCallback? onApply;

  /// Label of the apply button, "Apply" if not set.
  final String? applyLabel;

  /// Whether the dialog on larger screens has a fixed height for long lists;
  /// otherwise it is as high as its scrollable content.
  final bool fixedHeight;

  /// Initializes the frame.
  const FilterDialogFrame({
    super.key,
    required this.child,
    required this.onApply,
    this.title,
    this.applyLabel,
    this.fixedHeight = true,
  });

  @override
  Widget build(BuildContext context) {
    final locales = AppLocalizations.of(context)!;
    final apply = FilledButton(
      onPressed: onApply,
      child: Text(applyLabel ?? locales.save),
    );
    final heading = title == null ? null : Text(title!);
    if (MediaQuery.sizeOf(context).shortestSide < WkdBreakpoint.medium) {
      return Dialog.fullscreen(
        child: Scaffold(
          // the bar stays calm while the list scrolls, like the main bars
          appBar: AppBar(
            backgroundColor: Theme.of(context).colorScheme.surface,
            scrolledUnderElevation: 0,
            title: heading,
            leading: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Symbols.close),
              tooltip: locales.cancel,
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: WkdSpace.s2),
                child: apply,
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: WkdSpace.s4),
            child: child,
          ),
        ),
      );
    }

    final size = MediaQuery.sizeOf(context);
    return AlertDialog(
      title: heading,
      content: SizedBox(
        height: fixedHeight ? size.height * 0.6 : null,
        width: size.width,
        child: child,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(locales.cancel),
        ),
        apply,
      ],
    );
  }
}
