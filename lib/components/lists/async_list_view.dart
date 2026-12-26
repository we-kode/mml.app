import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:mml_app/components/common/expandable_fab.dart';
import 'package:mml_app/components/common/horizontal_spacer.dart';
import 'package:mml_app/components/lists/lazy_list_loader.dart';
import 'package:mml_app/components/lists/list_group_header.dart';
import 'package:mml_app/components/lists/list_entrance.dart';
import 'package:mml_app/components/lists/list_item_tile.dart';
import 'package:mml_app/components/lists/list_loading_tile.dart';
import 'package:mml_app/components/lists/list_subfilter_view.dart';
import 'package:mml_app/components/dialogs/announcement_banner.dart';
import 'package:mml_app/components/common/measure_size.dart';
import 'package:mml_app/components/lists/sliver_offset_list.dart';
import 'package:mml_app/theme/wkd_space.dart';
import 'package:mml_app/theme/wkd_shape.dart';
import 'package:mml_app/models/action_export.dart';
import 'package:mml_app/models/filter.dart';
import 'package:mml_app/models/model_base.dart';
import 'package:mml_app/models/model_list.dart';
import 'package:mml_app/models/navigation_state.dart';
import 'package:mml_app/models/selected_items_action.dart';
import 'package:mml_app/models/share_action.dart';
import 'package:mml_app/models/subfilter.dart';

/// Function to load data with the passed [filter], starting from [offset] and
/// loading an amount of [take] data. Also a [subfilter] can be added to filter
/// the list more specific.
typedef LoadDataFunction = Future<ModelList> Function({
  String? filter,
  int? offset,
  int? take,
  Subfilter? subfilter,
});

/// Function to open one [item] in the list view, that corresponds to the given
/// [filter] and [subFilter].
typedef OpenItemFunction = Function(
  ModelBase item,
  String? filter,
  Subfilter? subFilter,
);

/// Function to be called when the back button is pressed. And the list should navigate up in folder structure.
typedef MoveUpFunction = Function(Subfilter? subFilter);

/// Function to edit the group of one [item].
typedef EditGroupFunction = Function(ModelBase item);

/// Function called when the corresponds function of the selected items is performed in the action bar.
typedef MultiSelectActionFunction = Future<bool> Function(
  String actionId,
  List<dynamic> selectedItems,
);

/// Function that creates an new item.
///
/// This function should return a [Future], that either resolves with true
/// after successful creation or false on cancel.
/// The list will reload the data starting from beginning, if true will be
/// returned.
typedef AddFunction = Future<bool> Function();

/// List that supports async loading of data, when necessary in chunks.
class AsyncListView extends StatefulWidget {
  /// Function to load data with the passed [filter], starting from [offset] and
  /// loading an amount of [take] data.
  final LoadDataFunction loadData;

  /// Function that creates an new item.
  ///
  /// This function should return a [Future], that either resolves with true
  /// after successful creation or false on cancel.
  /// The list will reload the data starting from beginning, if true will be
  /// returned.
  final AddFunction? addItem;

  /// Function called when the corresponds function of the selected items is performed in the action bar.
  ///
  /// This action must be set, if one [SelectedItemsAction] is given.
  final MultiSelectActionFunction? onMultiSelect;

  /// A subfilter widget which can be used to add subfilters like chips for more
  /// filter possibilities.
  final ListSubfilterView? subfilter;

  /// The title shown above the list.
  final String title;

  /// [Filter] to filter the items by display description, e.g. the one of
  /// the search field of the app bar. The list loads again, when it changes.
  final Filter? filter;

  /// Widget between the search field and the items, e.g. the head of a
  /// playlist.
  final Widget? header;

  /// Returns the group of an item, [ModelBase.getGroup] if not set. Groups
  /// of this function filter the list on a tap only with [groupFilterOf].
  final String? Function(ModelBase item)? groupOf;

  /// Returns the filter of the group of an item.
  final Subfilter? Function(ModelBase item)? groupFilterOf;

  /// Returns the lines of the header of a [group], the group alone if not
  /// set.
  final (String, String?) Function(ModelBase item, String group)? groupLinesOf;

  /// Function to open one [item] in the list view, that corresponds to the given
  /// [filter] and [subFilter].
  final OpenItemFunction? openItemFunction;

  /// Function to edit the group of one [item].
  final EditGroupFunction? editGroupFunction;

  /// [SelectedItemsAction] of the action bar the list belongs to.
  final SelectedItemsAction? selectedItemsAction;

  /// [ExportAction] of the action bar the list belongs to.
  final ExportAction? exportAction;

  /// [ShareAction] of the action bar the list belongs to.
  final ShareAction? shareAction;

  /// Function called after the [subfilter] was replaced by the filter of a
  /// group.
  final VoidCallback? onGroupSelected;

  /// Function called with the selected items, whenever the selection changes.
  final void Function(List<ModelBase> selected)? onSelectionChanged;

  /// Navigation state if a hierarchical view is used.
  final NavigationState? navState;

  /// Function to be called when the back button is pressed. And the list should navigate up in folder structure.
  final MoveUpFunction? moveUp;

  /// The actual active item in list.
  final Stream<ModelBase?>? onActiveItemChanged;

  /// Active item, when list is just in create mode.
  final ModelBase? activeItem;

  /// Indicates, whether the add button should be shown or not.
  final bool showAddButton;

  /// Subaction buttons which can be used to add multiple sub actions to the main add button
  final List<ActionButton>? subactions;

  /// Reloads the list whenever it notifies its listeners.
  final Listenable? reloadTrigger;

  /// Initializes the list view.
  const AsyncListView({
    super.key,
    required this.title,
    required this.loadData,
    this.subfilter,
    this.filter,
    this.header,
    this.groupOf,
    this.groupFilterOf,
    this.groupLinesOf,
    this.openItemFunction,
    this.editGroupFunction,
    this.addItem,
    this.selectedItemsAction,
    this.exportAction,
    this.shareAction,
    this.onGroupSelected,
    this.onSelectionChanged,
    this.onMultiSelect,
    this.navState,
    this.moveUp,
    this.onActiveItemChanged,
    this.activeItem,
    this.showAddButton = false,
    this.subactions,
    this.reloadTrigger,
  });

  @override
  State<AsyncListView> createState() => _AsyncListViewState();
}

/// State of the list view.
class _AsyncListViewState extends State<AsyncListView> {
  /// Loader of the lazy loaded items.
  late final LazyListLoader _loader = LazyListLoader(
    load: (offset, take) => widget.loadData(
      filter: widget.filter?.textFilter,
      offset: offset,
      take: take,
      subfilter: widget.subfilter?.filter,
    ),
    onChanged: _onItemsChanged,
  );

  /// Controller of the list and its scrollbar.
  final ScrollController _scrollController = ScrollController();

  /// Fixed height of one row and of one group header.
  double? _rowExtent;
  double? _headerExtent;

  /// Indicates, whether loaded rows, that were not measured yet, must be
  /// measured.
  bool _needsMeasure = true;

  /// Indicates, whether the next measurement replaces the row height instead
  /// of growing it.
  bool _remeasure = true;

  /// Items, whose rows were measured.
  Expando<bool> _measured = Expando();

  /// Indices of the items measured in the current frame.
  List<int> _measuring = [];

  /// Cached groups of the items.
  Expando<String> _groups = Expando();

  /// Number of first rows, which glide in after a load.
  static const int _entranceRows = 12;

  /// Time after a load, within which the first rows glide in.
  static const Duration _entranceWindow = Duration(seconds: 1);

  Object _entrance = Object();

  DateTime _entranceEnd = DateTime(0);

  /// Start of every row followed by the end of the last row, recomputed
  /// whenever the items or heights change.
  List<double> _offsets = [];

  /// Indicates, whether the list is currently in multi select mode.
  bool _isInMultiSelectMode = false;

  /// Identifiers of the selected items in the list.
  List<dynamic> _selectedItems = [];

  /// The active item in list.
  dynamic _activeItemId;

  /// The stream subscription for changed active item.
  StreamSubscription<ModelBase?>? _onActiveItemChangedSub;

  @override
  void initState() {
    _reloadData();
    widget.subfilter?.filter.addListener(_reloadData);
    widget.filter?.addListener(_reloadData);
    widget.reloadTrigger?.addListener(_reloadData);
    widget.selectedItemsAction?.addListener(_performSelectedItemsAction);
    widget.exportAction?.addListener(_performSelectedItemsAction);
    widget.shareAction?.addListener(_performSelectedItemsAction);
    widget.navState?.addListener(_backPressed);
    _activeItemId = widget.activeItem?.getIdentifier();
    _onActiveItemChangedSub ??= widget.onActiveItemChanged?.listen((event) {
      _changeActiveItem(event);
    });

    WidgetsBinding.instance.addPostFrameCallback(
      (_) => widget.selectedItemsAction?.clear(),
    );

    super.initState();
  }

  @override
  void dispose() async {
    super.dispose();
    widget.subfilter?.filter.removeListener(_reloadData);
    widget.filter?.removeListener(_reloadData);
    widget.reloadTrigger?.removeListener(_reloadData);
    widget.selectedItemsAction?.removeListener(_performSelectedItemsAction);
    widget.exportAction?.removeListener(_performSelectedItemsAction);
    widget.shareAction?.removeListener(_performSelectedItemsAction);
    widget.navState?.removeListener(_backPressed);
    _onActiveItemChangedSub?.cancel();
    _scrollController.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Measures the rows again, when the text size changes.
    MediaQuery.textScalerOf(context);
    _needsMeasure = true;
    _remeasure = true;
    _measured = Expando();
    _groups = Expando();
  }

  /// Lazy loaded items.
  ModelList? get _items => _loader.items;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // List header with filter and action buttons.
          _createListHeaderWidget(),
          const AnnouncementBanner(),

          // List, loading indicator or no data widget.
          Expanded(
            child: _loader.isLoading
                ? _createLoadingWidget()
                : (_items!.totalCount > 0
                      ? _createListViewWidget()
                      : _createNoDataWidget()),
          ),
        ],
      ),
      floatingActionButton: _createActionButton(),
    );
  }

  /// Called when hierarchical view in list is used and the back button is pressed.
  void _backPressed() {
    if (!widget.navState!.returnClicked) {
      return;
    }

    if (widget.navState!.returnClicked) {
      widget.navState!.returnReleased();
      widget.moveUp != null ? widget.moveUp!(widget.subfilter?.filter) : null;
    }
  }

  /// Calls the [SelectedItemsAction] if one is provided, when the action is called in the app bar.
  void _performSelectedItemsAction() {
    if (!widget.selectedItemsAction!.enabled) {
      _disableMultiSelectMode();
      return;
    }

    String? actionId;

    if (widget.selectedItemsAction!.actionPerformed) {
      actionId = SelectedItemsAction.actionId;
    } else if (widget.exportAction?.actionPerformed ?? false) {
      actionId = ExportAction.actionId;
    } else if (widget.shareAction?.actionPerformed ?? false) {
      actionId = ShareAction.actionId;
    }

    if (actionId != null) {
      var selected = _items?.where(
        (element) => _selectedItems.any(
          (item) => item.getIdentifier() == element?.getIdentifier(),
        ),
      );
      widget.onMultiSelect!(actionId, selected?.toList() ?? []).then((value) {
        widget.selectedItemsAction?.actionPerformedFinished();
        widget.exportAction?.actionPerformedFinished();
        widget.shareAction?.actionPerformedFinished();
        if (value) {
          widget.selectedItemsAction?.clear();
          widget.exportAction?.clear();
          widget.shareAction?.clear();
          _disableMultiSelectMode();
          if (widget.selectedItemsAction?.reload ?? false) {
            _reloadData();
          }
        }
      });
      return;
    }
  }

  /// Disables multiselect mode and removes selected items.
  void _disableMultiSelectMode() {
    setState(() {
      _isInMultiSelectMode = false;
      _selectedItems = [];
    });
    widget.onSelectionChanged?.call([]);
  }

  /// Reloads the data starting from the beginning.
  void _reloadData() {
    if (!mounted) {
      return;
    }

    _loader.reload();
  }

  /// Changes the active item in list.
  void _changeActiveItem(ModelBase? item) {
    setState(() {
      _activeItemId = item?.getIdentifier();
    });
  }

  /// Applies a change of the loaded items and keeps the visible items in
  /// place.
  void _onItemsChanged(VoidCallback apply) {
    if (!mounted) {
      return;
    }

    final anchor = _scrollAnchor();
    setState(() {
      apply();
      _needsMeasure = true;
      if (_loader.isLoading) {
        _entrance = Object();
        _entranceEnd = DateTime.now().add(_entranceWindow);
        _rowExtent = null;
        _remeasure = true;
        _measured = Expando();
      }
      _computeOffsets();
    });
    _restoreScrollAnchor(anchor);
  }

  /// Show a floating action button or an expanding fab.
  ///
  /// When no sub action buttons given, only the add action button is shown, when [widget.showAddButton] is true.
  /// When a list of sub action buttons is provided, an expandable action button will be shown.
  Widget _createActionButton() {
    return Visibility(
      visible:
          (widget.showAddButton &&
              widget.subactions != null &&
              widget.subactions!.isNotEmpty) ||
          widget.addItem != null,
      child: widget.subactions != null && widget.subactions!.isNotEmpty
          ? ExpandableFab(children: widget.subactions!)
          : FloatingActionButton(
              onPressed: () {
                if (widget.addItem == null) {
                  return;
                }

                widget.addItem!().then((value) {
                  if (value) {
                    _reloadData();
                  }
                });
              },
              tooltip: AppLocalizations.of(context)!.add,
              child: const Icon(Symbols.add),
            ),
    );
  }

  /// Creates the list header with the header and the subfilter.
  Widget _createListHeaderWidget() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        WkdSpace.s4,
        WkdSpace.s2,
        WkdSpace.s4,
        WkdSpace.s2,
      ),
      child: Column(
        spacing: WkdSpace.s2,
        children: [?widget.header, ?widget.subfilter],
      ),
    );
  }

  /// Creates the list view widget.
  Widget _createListViewWidget() {
    return Stack(
      children: [
        _rowExtent == null
            ? _createLoadingWidget()
            : RefreshIndicator(
                onRefresh: () async {
                  _reloadData();
                },
                triggerMode: RefreshIndicatorTriggerMode.onEdge,
                child: Scrollbar(
                  controller: _scrollController,
                  interactive: true,
                  child: ScrollConfiguration(
                    behavior: ScrollConfiguration.of(context)
                        .copyWith(scrollbars: false),
                    child: CustomScrollView(
                      controller: _scrollController,
                      slivers: [
                        SliverOffsetList(
                          offsets: _offsets,
                          delegate: SliverChildBuilderDelegate(
                            (context, index) => _createRow(index),
                            childCount: _items!.length,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
        if (_needsMeasure) _createMeasureWidget(),
      ],
    );
  }

  /// Creates the offstage widget measuring the loaded rows, that were not
  /// measured yet, a loading row and a group header.
  Widget _createMeasureWidget() {
    final items = _items!;
    _measuring = [];
    for (var i = 0; i < items.length && _measuring.length < 150; i++) {
      if (items[i] != null && _measured[items[i]!] == null) {
        _measuring.add(i);
      }
    }

    return Offstage(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_measuring.isNotEmpty)
            MeasureSize(
              onHeight: (height) => _headerExtent = height,
              child: _groupHeader(items[_measuring.first]!, '-', measure: true),
            ),
          MeasureSize(
            onHeight: _onRowsMeasured,
            child: Stack(
              children: [
                const ListLoadingTile(),
                for (final i in _measuring)
                  if (_items![i]!.getIdentifier() != null)
                    _listTile(_items![i]!, i),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Takes over the measured [height] of the rows. The row height only grows,
  /// unless all rows are measured again.
  void _onRowsMeasured(double height) {
    if (!mounted || !_needsMeasure) {
      return;
    }

    final anchor = _scrollAnchor();
    setState(() {
      for (final i in _measuring) {
        final item = _items![i];
        if (item != null) {
          _measured[item] = true;
        }
      }
      _needsMeasure = _measuring.length == 150;
      _rowExtent = _remeasure || _rowExtent == null
          ? height
          : max(_rowExtent!, height);
      _remeasure = false;
      _computeOffsets();
    });
    _restoreScrollAnchor(anchor);
  }

  /// Returns the group of the [item].
  String _groupOf(ModelBase item) => _groups[item] ??=
      (widget.groupOf == null
          ? item.getGroup(context)
          : widget.groupOf!(item)) ??
      '';

  /// Indicates whether a group header is shown above the item at [index].
  bool _hasHeader(int index) {
    final item = _items![index];
    if (item == null || (widget.subfilter?.filter.isGrouped ?? false)) {
      return false;
    }

    final group = _groupOf(item);
    final previous = index == 0 ? null : _items![index - 1];
    return group.isNotEmpty &&
        (index == 0 || (previous != null && _groupOf(previous) != group));
  }

  /// Indicates whether the item at [index] is shown as tile.
  bool _hasTile(int index) =>
      !_hasHeader(index) || _items![index]!.getIdentifier() != null;

  /// Indicates whether the item at [index] belongs to a shown group, whose
  /// rows form one block.
  bool _inGroup(int index) {
    final item = _items![index];
    return item != null &&
        !(widget.subfilter?.filter.isGrouped ?? false) &&
        _groupOf(item).isNotEmpty;
  }

  /// Indicates whether the item at [index] is the last one of its group.
  bool _lastInGroup(int index) =>
      index + 1 >= _items!.length || _hasHeader(index + 1);

  /// Computes the layout offsets of all rows.
  void _computeOffsets() {
    final items = _items;
    if (items == null || _rowExtent == null) {
      _offsets = [];
      return;
    }

    _offsets = List.filled(items.length + 1, 0);
    for (var index = 0; index < items.length; index++) {
      _offsets[index + 1] = _offsets[index] + _extent(index);
    }
  }

  /// Returns the height of the row at [index].
  double _extent(int index) =>
      (_hasHeader(index) ? _headerExtent ?? 0 : 0) +
      (_hasTile(index) ? _rowExtent! + _gap(index) : 0);

  /// Returns the space below the row at [index], which separates the rows of
  /// a group block.
  double _gap(int index) => !_inGroup(index)
      ? 0
      : _lastInGroup(index)
      ? WkdSpace.s1
      : _segmentGap;

  /// Space between the rows of a group block.
  static const double _segmentGap = WkdSpace.s1 / 2;

  /// Returns the index of the first visible row and the scrolled distance
  /// into it.
  (int, double)? _scrollAnchor() {
    if (!_scrollController.hasClients) {
      return null;
    }

    final pixels = _scrollController.position.pixels;
    for (var index = 0; index + 1 < _offsets.length; index++) {
      if (pixels < _offsets[index + 1]) {
        return (index, pixels - _offsets[index]);
      }
    }

    return null;
  }

  /// Corrects the scroll position, so that the row of the [anchor] stays in
  /// place.
  void _restoreScrollAnchor((int, double)? anchor) {
    if (anchor == null || _loader.isLoading || !_scrollController.hasClients) {
      return;
    }

    final (index, within) = anchor;
    if (_offsets.isEmpty) {
      return;
    }

    final pixels = _offsets[min(index, _offsets.length - 1)] + within;

    final position = _scrollController.position;
    if (pixels != position.pixels) {
      position.correctPixels(pixels);
    }
  }

  /// Creates the row at [index] with an optional group header and a divider.
  Widget _createRow(int index) {
    final isPreviousLoaded = index == 0 || _items![index - 1] != null;
    if (!isPreviousLoaded) {
      _loader.request(index - 1);
    }
    _loader.request(index);

    final item = _items![index];
    return Column(
      children: [
        if (_hasHeader(index))
          SizedBox(
            height: _headerExtent,
            child: _groupHeader(item!, _groupOf(item)),
          ),
        if (_hasTile(index))
          Expanded(
            child: _segment(
              index,
              OverflowBox(
                minHeight: 0,
                maxHeight: double.infinity,
                child: item == null || !isPreviousLoaded
                    ? const ListLoadingTile()
                    : ListEntrance(
                        key: ValueKey((_entrance, index)),
                        index: index,
                        play:
                            index < _entranceRows &&
                            DateTime.now().isBefore(_entranceEnd),
                        child: _listTile(item, index),
                      ),
              ),
            ),
          ),
        if (!_inGroup(index))
          const Divider(height: 0, indent: WkdSpace.s4, endIndent: WkdSpace.s4),
      ],
    );
  }

  /// Puts the [tile] at [index] into the block of its group: rounded at the
  /// start and end of the group, tight between its rows.
  Widget _segment(int index, Widget tile) {
    if (!_inGroup(index)) {
      return ClipRect(child: tile);
    }

    Radius corner(bool outer) =>
        Radius.circular(outer ? WkdShape.medium : WkdShape.extraSmall);
    return Padding(
      padding: EdgeInsets.fromLTRB(WkdSpace.s3, 0, WkdSpace.s3, _gap(index)),
      child: ClipRRect(
        borderRadius: BorderRadius.vertical(
          top: corner(_hasHeader(index)),
          bottom: corner(_lastInGroup(index)),
        ),
        child: Material(
          color: Theme.of(context).colorScheme.surfaceContainer,
          child: tile,
        ),
      ),
    );
  }

  /// Creates a loading indicator widget.
  Widget _createLoadingWidget() {
    return const Center(child: CircularProgressIndicator());
  }

  /// Creates a widget that will be shown, if no data were loaded or an error
  /// occurred during loading of data.
  Widget _createNoDataWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(AppLocalizations.of(context)!.noData, softWrap: true),
          horizontalSpacer,
          TextButton.icon(
            onPressed: _reloadData,
            icon: const Icon(Symbols.refresh),
            label: Text(AppLocalizations.of(context)!.reload),
          ),
        ],
      ),
    );
  }

  /// Creates the group header showing the [group] of the [item], which
  /// filters the list by the group on a tap.
  Widget _groupHeader(ModelBase item, String group, {bool measure = false}) {
    final filter = widget.subfilter == null || _isInMultiSelectMode
        ? null
        : widget.groupFilterOf?.call(item) ??
              (widget.groupOf == null ? item.getGroupFilter() : null);
    final (label, detail) = widget.groupLinesOf == null
        ? (group, null)
        : measure
        ? (group, group)
        : widget.groupLinesOf!(item, group);
    return ListGroupHeader(
      label: label,
      detail: detail,
      onTap: filter == null ? null : () => _selectGroup(filter),
    );
  }

  void _selectGroup(Subfilter filter) {
    // Only the replaced subfilter reloads the list.
    widget.filter?.removeListener(_reloadData);
    widget.filter?.textFilter = '';
    widget.filter?.addListener(_reloadData);
    widget.subfilter!.filter.replaceWith(filter);
    widget.onGroupSelected?.call();
  }

  /// Creates a tile widget for one list [item] at the given [index].
  Widget _listTile(ModelBase item, int index) {
    return ListItemTile(
      item: item,
      active: item.getIdentifier() == _activeItemId,
      selecting: _isInMultiSelectMode,
      checked: _selectedItems.any(
        (elem) => elem.getIdentifier() == item.getIdentifier(),
      ),
      onChecked: () => _onItemChecked(index),
      onTap: () {
        if (_isInMultiSelectMode) {
          _onItemChecked(index);
          return;
        }

        widget.openItemFunction?.call(
          item,
          widget.filter?.textFilter,
          widget.subfilter?.filter,
        );
      },
      onLongPress:
          widget.selectedItemsAction == null || !(item.isSelectable ?? true)
          ? null
          : () {
              if (!_isInMultiSelectMode) {
                setState(() {
                  _isInMultiSelectMode = true;
                });
                widget.selectedItemsAction?.enabled = true;
              }

              _onItemChecked(index);
            },
    );
  }

  /// Stores the identifier of the item at the [index] or removes it, when
  /// the identifier was in the list of selected items.
  void _onItemChecked(int index) {
    if (_selectedItems.any(
      (item) => item.getIdentifier() == _items![index]?.getIdentifier(),
    )) {
      _selectedItems.remove(_items![index]);
    } else if (_items![index] != null) {
      _selectedItems.add(_items![index]!);
    }

    setState(() {
      _selectedItems = _selectedItems;
    });
    widget.selectedItemsAction?.count = _selectedItems.length;
    widget.onSelectionChanged?.call(
      _selectedItems.whereType<ModelBase>().toList(),
    );
  }
}
