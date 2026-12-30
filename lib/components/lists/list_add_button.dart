import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/common/expandable_fab.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';

/// Floating button of a list, which adds an item or, with [subactions],
/// expands to several actions.
class ListAddButton extends StatelessWidget {
  /// Adds an item.
  final VoidCallback? onAdd;

  /// Actions the button expands to instead of calling [onAdd].
  final List<ActionButton> subactions;

  /// Initializes the button.
  const ListAddButton({super.key, this.onAdd, this.subactions = const []});

  @override
  Widget build(BuildContext context) => subactions.isNotEmpty
      ? ExpandableFab(children: subactions)
      : FloatingActionButton(
          onPressed: onAdd,
          tooltip: AppLocalizations.of(context)!.add,
          child: const Icon(Symbols.add),
        );
}
