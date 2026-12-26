import 'package:material_ui/material_ui.dart';

/// One line of text of the played record, e.g. its title, which flies with
/// the [tag] between the mini player and the full player. While it flies, its
/// style changes smoothly from one player to the other.
class PlayerTextHero extends StatelessWidget {
  /// Tag shared by the texts of both players.
  final Object tag;

  /// The text.
  final String text;

  /// Style of the text, completed by the style around it.
  final TextStyle? style;

  /// Initializes the text.
  const PlayerTextHero({
    super.key,
    required this.tag,
    required this.text,
    this.style,
  });

  @override
  Widget build(BuildContext context) => Hero(
    tag: tag,
    flightShuttleBuilder: _shuttle,
    child: _text(_resolved(context)),
  );

  TextStyle _resolved(BuildContext context) =>
      DefaultTextStyle.of(context).style.merge(style);

  Widget _text(TextStyle style) => Material(
    type: MaterialType.transparency,
    child: Text(
      text,
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.ellipsis,
      style: style,
    ),
  );

  static Widget _shuttle(
    BuildContext context,
    Animation<double> animation,
    HeroFlightDirection direction,
    BuildContext fromContext,
    BuildContext toContext,
  ) {
    final from = fromContext.findAncestorWidgetOfExactType<PlayerTextHero>()!;
    final to = toContext.findAncestorWidgetOfExactType<PlayerTextHero>()!;
    // the animation runs from the mini player to the full player, also back
    final (
      mini,
      miniContext,
      full,
      fullContext,
    ) = direction == HeroFlightDirection.push
        ? (from, fromContext, to, toContext)
        : (to, toContext, from, fromContext);
    final small = mini._resolved(miniContext);
    final large = full._resolved(fullContext);
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) =>
          full._text(TextStyle.lerp(small, large, animation.value)!),
    );
  }
}
