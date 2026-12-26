import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:mml_app/theme/wkd_shape.dart';
import 'package:mml_app/theme/wkd_space.dart';

/// Page of a setup step, e.g. of the registration: the [title] and the
/// [hint] on top, the content of the step below them, which scrolls with
/// them. The [builder] gets the size an animation takes at most: 40 % of the
/// height, not wider than the content. With a [backdrop], e.g. the camera,
/// it fills the page and the title and the hint float above it.
class SetupStep extends StatelessWidget {
  /// Maximum width of the content (22rem).
  static const double contentWidth = WkdSpace.s4 * 22;

  /// Share of the height an animation or the camera takes at most.
  static const double mediaShare = 0.4;

  /// Title of the step.
  final String title;

  /// What the user does in the step or how it went.
  final String hint;

  /// Builds the content of the step with the size of its media.
  final Widget Function(BuildContext context, double media) builder;

  /// Content behind the whole page instead of the content of the [builder].
  final Widget? backdrop;

  /// Initializes the step.
  const SetupStep({
    super.key,
    required this.title,
    required this.hint,
    required this.builder,
    this.backdrop,
  });

  @override
  Widget build(BuildContext context) {
    final backdrop = this.backdrop;
    if (backdrop != null) {
      return Stack(
        fit: StackFit.expand,
        children: [
          backdrop,
          SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.all(WkdSpace.s4),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: contentWidth),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHigh
                          .withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(WkdShape.extraLarge),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(WkdSpace.s4),
                      child: _texts(context),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }

    return SafeArea(child: _content(context));
  }

  Widget _texts(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall,
        ),
        const SizedBox(height: WkdSpace.s2),
        Text(
          hint,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _content(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.all(WkdSpace.s6),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: contentWidth),
            child: Column(
              children: [
                _texts(context),
                const SizedBox(height: WkdSpace.s8),
                builder(
                  context,
                  min(contentWidth, constraints.maxHeight * mediaShare),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
