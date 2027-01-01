import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/common/measure_size.dart';
import 'package:mml_app/components/lists/list_group_segment.dart';
import 'package:mml_app/components/lists/list_grouping.dart';
import 'package:mml_app/components/lists/list_layout.dart';
import 'package:mml_app/components/lists/list_loading_tile.dart';
import 'package:mml_app/components/lists/sliver_offset_list.dart';
import 'package:mml_app/models/common/model_base.dart';
import 'package:mml_app/models/common/model_list.dart';
import 'package:mml_app/theme/wkd_space.dart';

/// Scrollable rows of the [items] with the headers of their groups. The
/// heights of the rows are measured offstage and kept in the [layout].
class MeasuredList extends StatelessWidget {
  /// The items, which are null, until they are loaded.
  final ModelList items;

  /// Groups of the items.
  final ListGrouping grouping;

  /// Heights and positions of the rows.
  final ListLayout layout;

  /// Controller of the list and its scrollbar.
  final ScrollController controller;

  /// Loads the list again, when it is pulled down.
  final VoidCallback onRefresh;

  /// Called, when the item at an index is needed.
  final ValueChanged<int> onRequest;

  /// Called with a change of the [layout], after which the list is built
  /// again.
  final ValueChanged<VoidCallback> onLayoutChanged;

  /// Builds the row of an item, of which only the height is used, if it is
  /// measured.
  final Widget Function(ModelBase item, int index, {bool isMeasured})
  tileBuilder;

  /// Builds the header of a group.
  final Widget Function(ModelBase item, String group, {bool isMeasured})
  headerBuilder;

  /// Initializes the list.
  const MeasuredList({
    super.key,
    required this.items,
    required this.grouping,
    required this.layout,
    required this.controller,
    required this.onRefresh,
    required this.onRequest,
    required this.onLayoutChanged,
    required this.tileBuilder,
    required this.headerBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        !layout.isMeasured
            ? const Center(child: CircularProgressIndicator())
            : _scrollable(context),
        if (layout.needsMeasure) Offstage(child: _measured()),
      ],
    );
  }

  Widget _scrollable(BuildContext context) => RefreshIndicator(
    onRefresh: () async => onRefresh(),
    triggerMode: RefreshIndicatorTriggerMode.onEdge,
    child: Scrollbar(
      controller: controller,
      interactive: true,
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
        child: CustomScrollView(
          controller: controller,
          slivers: [
            SliverOffsetList(
              offsets: layout.offsets,
              delegate: SliverChildBuilderDelegate(
                (context, index) => _row(index),
                childCount: items.length,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  /// Creates the row at the [index] with an optional group header and a
  /// divider.
  Widget _row(int index) {
    final isPreviousLoaded = index == 0 || items[index - 1] != null;
    if (!isPreviousLoaded) {
      onRequest(index - 1);
    }
    onRequest(index);

    final item = items[index];
    final isGrouped = grouping.contains(index);
    final hasHeader = grouping.hasHeader(index);
    final tile = OverflowBox(
      minHeight: 0,
      maxHeight: double.infinity,
      child: item == null || !isPreviousLoaded
          ? const ListLoadingTile()
          : tileBuilder(item, index),
    );
    return Column(
      children: [
        if (hasHeader)
          SizedBox(
            height: layout.headerExtent,
            child: headerBuilder(item!, grouping.of(item)),
          ),
        if (grouping.hasTile(index))
          Expanded(
            child: isGrouped
                ? ListGroupSegment(
                    isFirst: hasHeader,
                    isLast: grouping.isLast(index),
                    gap: grouping.gap(index),
                    child: tile,
                  )
                : ClipRect(child: tile),
          ),
        if (!isGrouped)
          const Divider(height: 0, indent: WkdSpace.s4, endIndent: WkdSpace.s4),
      ],
    );
  }

  /// Creates the loaded rows, that were not measured yet, a loading row and a
  /// group header.
  Widget _measured() {
    final measuring = layout.startMeasuring(items);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (measuring.isNotEmpty)
          MeasureSize(
            onHeight: (height) => layout.headerExtent = height,
            child: headerBuilder(
              items[measuring.first]!,
              '-',
              isMeasured: true,
            ),
          ),
        MeasureSize(
          onHeight: _onRowsMeasured,
          child: Stack(
            children: [
              const ListLoadingTile(),
              for (final i in measuring)
                if (items[i]!.getIdentifier() != null)
                  tileBuilder(items[i]!, i, isMeasured: true),
            ],
          ),
        ),
      ],
    );
  }

  void _onRowsMeasured(double height) {
    if (layout.needsMeasure) {
      onLayoutChanged(() => layout.setRowExtent(height, items));
    }
  }
}
