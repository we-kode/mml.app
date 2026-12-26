import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:mml_app/components/lists/render_sliver_offset_list.dart';

/// A sliver list, whose children have the heights given by precomputed
/// layout offsets.
///
/// Unlike [SliverVariedExtentList], scrolling does not depend on the number of
/// children.
class SliverOffsetList extends SliverVariedExtentList {
  /// Start of every child followed by the end of the last child.
  final List<double> offsets;

  /// Creates the list with the children of the [delegate] at the [offsets].
  SliverOffsetList({super.key, required super.delegate, required this.offsets})
    : super(
        itemExtentBuilder: (index, _) => index + 1 < offsets.length
            ? offsets[index + 1] - offsets[index]
            : null,
      );

  @override
  RenderSliverOffsetList createRenderObject(BuildContext context) {
    return RenderSliverOffsetList(
      childManager: context as SliverMultiBoxAdaptorElement,
      itemExtentBuilder: itemExtentBuilder,
      offsets: offsets,
    );
  }

  @override
  void updateRenderObject(
    BuildContext context,
    RenderSliverVariedExtentList renderObject,
  ) {
    super.updateRenderObject(context, renderObject);
    (renderObject as RenderSliverOffsetList).offsets = offsets;
  }
}
