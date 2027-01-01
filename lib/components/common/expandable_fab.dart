import 'package:material_ui/material_ui.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/theme/wkd_space.dart';
import 'package:material_symbols_icons/symbols.dart';

/// Floating action button opening a menu of related actions (M3 FAB menu):
/// the actions appear as labeled pills stacked above the button, which turns
/// into a round button closing the menu. Choosing an action closes it, too.
@immutable
class ExpandableFab extends StatefulWidget {
  /// Initializes the button.
  const ExpandableFab({super.key, this.initialOpen, required this.children});

  /// Whether the menu is open at the start.
  final bool? initialOpen;

  /// Actions of the menu, from the top to the button.
  final List<ActionButton> children;

  @override
  State<ExpandableFab> createState() => _ExpandableFabState();
}

class _ExpandableFabState extends State<ExpandableFab>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  bool _open = false;

  @override
  void initState() {
    super.initState();
    _open = widget.initialOpen ?? false;
    _controller = AnimationController(
      value: _open ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      _open = !_open;
      if (_open) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final locales = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final count = widget.children.length;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < count; i++)
          _item(widget.children[i], count - 1 - i, count),
        // the button morphs from the rounded square to the round close button
        FloatingActionButton(
          heroTag: null,
          tooltip: _open ? locales.close : locales.add,
          onPressed: _toggle,
          shape: _open ? const CircleBorder() : null,
          backgroundColor: _open ? colors.primary : null,
          foregroundColor: _open ? colors.onPrimary : null,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            transitionBuilder: (child, animation) =>
                RotationTransition(turns: animation, child: child),
            child: Icon(
              _open ? Symbols.close : Symbols.add,
              key: ValueKey(_open),
            ),
          ),
        ),
      ],
    );
  }

  // the items appear one after the other, the nearest to the button first
  Widget _item(ActionButton action, int fromButton, int count) {
    final start = fromButton / (count + 1);
    final animation = CurvedAnimation(
      parent: _controller,
      curve: Interval(start, 1, curve: Curves.easeOutBack),
      reverseCurve: Interval(0, 1 - start * 0.5, curve: Curves.easeIn),
    );
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) => animation.value <= 0
          ? const SizedBox.shrink()
          : Padding(
              padding: const EdgeInsets.only(bottom: WkdSpace.s2),
              child: Opacity(
                opacity: animation.value.clamp(0.0, 1.0),
                child: Transform.translate(
                  offset: Offset(0, (1 - animation.value) * WkdSpace.s4),
                  child: Transform.scale(
                    scale: 0.8 + 0.2 * animation.value,
                    alignment: Alignment.centerRight,
                    child: child,
                  ),
                ),
              ),
            ),
      child: Listener(
        // the menu closes, when an action is chosen
        onPointerUp: (_) => _open ? _toggle() : null,
        child: action,
      ),
    );
  }
}

/// Action of an [ExpandableFab]: a pill with the [icon] and the [label].
@immutable
class ActionButton extends StatelessWidget {
  /// Initializes the action.
  const ActionButton({
    super.key,
    this.onPressed,
    required this.icon,
    required this.label,
  });

  /// Called when button is pressed.
  final VoidCallback? onPressed;

  /// Icon of this action button.
  final Widget icon;

  /// Name of the action.
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Material(
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      color: colors.primaryContainer,
      elevation: theme.brightness == Brightness.light ? 3 : 0,
      child: InkWell(
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: WkdSpace.s6,
            vertical: WkdSpace.s4,
          ),
          child: IconTheme.merge(
            data: IconThemeData(color: colors.onPrimaryContainer),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: WkdSpace.s2,
              children: [
                icon,
                Text(
                  label,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colors.onPrimaryContainer,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
