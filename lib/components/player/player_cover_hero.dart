import 'dart:ui' show lerpDouble;

import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/models/records/record.dart';

/// Cover of the played [record] with corners of the [radius], which flies
/// between the mini player and the full player. While it flies, its size and
/// corners change smoothly from one player to the other.
class PlayerCoverHero extends StatelessWidget {
  /// Tag shared by the covers of both players.
  static const Object tag = 'playerCover';

  /// The played record.
  final Record? record;

  /// Radius of the corners.
  final double radius;

  /// Initializes the cover.
  const PlayerCoverHero({
    super.key,
    required this.record,
    required this.radius,
  });

  @override
  Widget build(BuildContext context) => Hero(
    tag: tag,
    flightShuttleBuilder: _shuttle,
    child: _cover(context, radius),
  );

  Widget _cover(BuildContext context, double radius) {
    final colors = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: ColoredBox(
        color: colors.surfaceContainerHighest,
        child: FittedBox(
          fit: BoxFit.cover,
          clipBehavior: Clip.hardEdge,
          child:
              record?.getCover() ??
              Icon(Symbols.music_note_rounded, color: colors.onSurfaceVariant),
        ),
      ),
    );
  }

  static Widget _shuttle(
    BuildContext context,
    Animation<double> animation,
    HeroFlightDirection direction,
    BuildContext fromContext,
    BuildContext toContext,
  ) {
    final from = fromContext.findAncestorWidgetOfExactType<PlayerCoverHero>()!;
    final to = toContext.findAncestorWidgetOfExactType<PlayerCoverHero>()!;
    // the animation runs from the mini player to the full player, also back
    final (mini, full) = direction == HeroFlightDirection.push
        ? (from, to)
        : (to, from);
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) => full._cover(
        fromContext,
        lerpDouble(mini.radius, full.radius, animation.value)!,
      ),
    );
  }
}
