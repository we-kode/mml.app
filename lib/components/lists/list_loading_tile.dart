import 'package:material_ui/material_ui.dart';
import 'package:mml_app/theme/wkd_shape.dart';
import 'package:mml_app/theme/wkd_space.dart';
import 'package:shimmer/shimmer.dart';

/// Shimmering placeholder of a list row, which is not loaded yet.
class ListLoadingTile extends StatelessWidget {
  /// Initializes the placeholder.
  const ListLoadingTile({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Shimmer.fromColors(
      baseColor: scheme.surfaceContainerHighest,
      highlightColor: scheme.surface,
      child: ListTile(
        title: Align(
          alignment: Alignment.centerLeft,
          child: Container(
            width: WkdSpace.s4 * 12.5,
            height: WkdSpace.s4,
            decoration: BoxDecoration(
              color: scheme.onSurface,
              borderRadius: BorderRadius.circular(WkdShape.extraSmall),
            ),
          ),
        ),
      ),
    );
  }
}
