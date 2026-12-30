import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';

/// Shown instead of a list, if no data were loaded or an error occurred
/// while loading, with a button loading it again.
class EmptyList extends StatelessWidget {
  /// Loads the list again.
  final VoidCallback onReload;

  /// Initializes the display.
  const EmptyList({super.key, required this.onReload});

  @override
  Widget build(BuildContext context) {
    final locales = AppLocalizations.of(context)!;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(locales.noData, softWrap: true),
          TextButton.icon(
            onPressed: onReload,
            icon: const Icon(Symbols.refresh),
            label: Text(locales.reload),
          ),
        ],
      ),
    );
  }
}
