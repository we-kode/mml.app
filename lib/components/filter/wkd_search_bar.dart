import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';

/// Search field of the app, the same on every screen, with a button at its
/// end clearing the entered text and optional further [trailing] widgets. In
/// a dialog it looks like an input field, so it stands out from the dialog.
class WkdSearchBar extends StatefulWidget {
  /// Text shown at the start, kept in sync while the field has no focus.
  final String? text;

  /// Hint shown while the field is empty, "Search" if not set.
  final String? hintText;

  /// Called with the text, when it changes or is cleared.
  final ValueChanged<String>? onChanged;

  /// Widgets after the clear button.
  final List<Widget> trailing;

  /// Whether the field takes the focus, when it is shown.
  final bool autoFocus;

  /// Initializes the bar.
  const WkdSearchBar({
    super.key,
    this.text,
    this.hintText,
    this.onChanged,
    this.trailing = const [],
    this.autoFocus = false,
  });

  @override
  State<WkdSearchBar> createState() => _WkdSearchBarState();
}

class _WkdSearchBarState extends State<WkdSearchBar> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.text,
  );

  @override
  void didUpdateWidget(WkdSearchBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    // a search set from outside, e.g. by a shared link, is shown
    if (widget.text != oldWidget.text && widget.text != _controller.text) {
      _controller.text = widget.text ?? '';
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    widget.onChanged?.call('');
  }

  bool get _inDialog => context.findAncestorWidgetOfExactType<Dialog>() != null;

  @override
  Widget build(BuildContext context) {
    final locales = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: _controller,
      builder: (context, value, _) => SearchBar(
        // Dialogs lie on the surface of the bar, so there it looks like the
        // input fields: the lowest surface with an outline.
        backgroundColor: _inDialog
            ? WidgetStatePropertyAll(colors.surfaceContainerLowest)
            : null,
        side: _inDialog
            ? WidgetStatePropertyAll(BorderSide(color: colors.outline))
            : null,
        controller: _controller,
        autoFocus: widget.autoFocus,
        textInputAction: TextInputAction.search,
        onChanged: widget.onChanged,
        hintText: widget.hintText ?? locales.search,
        leading: const Icon(Symbols.search),
        onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
        trailing: [
          if (value.text.isNotEmpty)
            IconButton(
              onPressed: _clear,
              icon: const Icon(Symbols.close),
              tooltip: locales.clearSearch,
            ),
          ...widget.trailing,
        ],
      ),
    );
  }
}
