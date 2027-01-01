import 'package:material_ui/material_ui.dart';
import 'package:mml_app/theme/wkd_shape.dart';
import 'package:mml_app/theme/wkd_space.dart';

/// Row in the block of a group: rounded at the start and end of the group,
/// tight between its rows.
class ListGroupSegment extends StatelessWidget {
  /// Whether the row is the first one of the group.
  final bool isFirst;

  /// Whether the row is the last one of the group.
  final bool isLast;

  /// Space below the row.
  final double gap;

  /// Content of the row.
  final Widget child;

  /// Initializes the row.
  const ListGroupSegment({
    super.key,
    required this.isFirst,
    required this.isLast,
    required this.gap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    Radius corner(bool outer) =>
        Radius.circular(outer ? WkdShape.medium : WkdShape.extraSmall);
    return Padding(
      padding: EdgeInsets.fromLTRB(WkdSpace.s3, 0, WkdSpace.s3, gap),
      child: ClipRRect(
        borderRadius: BorderRadius.vertical(
          top: corner(isFirst),
          bottom: corner(isLast),
        ),
        child: Material(
          color: Theme.of(context).colorScheme.surfaceContainer,
          child: child,
        ),
      ),
    );
  }
}
