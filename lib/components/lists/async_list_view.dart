import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mml_app/models/common/app_bar_action.dart';
import 'package:mml_app/components/lists/empty_list.dart';
import 'package:mml_app/components/common/expandable_fab.dart';
import 'package:mml_app/components/lists/lazy_list_loader.dart';
import 'package:mml_app/components/lists/list_add_button.dart';
import 'package:mml_app/components/lists/list_group_header.dart';
import 'package:mml_app/components/lists/list_grouping.dart';
import 'package:mml_app/components/lists/list_layout.dart';
import 'package:mml_app/components/lists/measured_list.dart';
import 'package:mml_app/components/lists/list_entrance.dart';
import 'package:mml_app/components/lists/list_item_tile.dart';
import 'package:mml_app/components/lists/list_subfilter_view.dart';
import 'package:mml_app/components/dialogs/announcement_banner.dart';
import 'package:mml_app/theme/wkd_space.dart';
import 'package:mml_app/models/common/action_export.dart';
import 'package:mml_app/models/common/filter.dart';
import 'package:mml_app/models/common/model_base.dart';
import 'package:mml_app/models/common/model_list.dart';
import 'package:mml_app/models/common/navigation_state.dart';
import 'package:mml_app/models/common/selected_items_action.dart';
import 'package:mml_app/models/share/share_action.dart';
import 'package:mml_app/models/common/subfilter.dart';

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
    required this.loadData,
    this.subfilter,
    this.filter,
    this.header,
    this.groupOf,
    this.groupFilterOf,
    this.groupLinesOf,
    this.openItemFunction,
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

  /// Groups of the items.
  late final ListGrouping _grouping = ListGrouping(
    items: () => _loader.items,
    isShown: () => !(widget.subfilter?.filter.isGrouped ?? false),
    groupOf: (item) =>
        widget.groupOf == null ? item.getGroup(context) : widget.groupOf!(item),
  );

  /// Heights and positions of the rows.
  late final ListLayout _layout = ListLayout(_grouping, _scrollController);

  /// Number of first rows, which glide in after a load.
  static const int _entranceRows = 12;

  /// Time after a load, within which the first rows glide in.
  static const Duration _entranceWindow = Duration(seconds: 1);

  Object _entrance = Object();

  DateTime _entranceEnd = DateTime(0);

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
    for (final action in _actions) {
      action.addListener(_performSelectedItemsAction);
    }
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
    for (final action in _actions) {
      action.removeListener(_performSelectedItemsAction);
    }
    widget.navState?.removeListener(_backPressed);
    _onActiveItemChangedSub?.cancel();
    _scrollController.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Measures the rows again, when the text size changes.
    MediaQuery.textScalerOf(context);
    _layout.remeasure();
    _grouping.reset();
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
                ? const Center(child: CircularProgressIndicator())
                : (_items!.totalCount > 0
                      ? _createList()
                      : EmptyList(onReload: _reloadData)),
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

  /// Actions of the app bar for the selected items.
  List<AppBarAction> get _actions => [
    ?widget.selectedItemsAction,
    ?widget.exportAction,
    ?widget.shareAction,
  ];

  /// Calls the [SelectedItemsAction] if one is provided, when the action is called in the app bar.
  void _performSelectedItemsAction() {
    if (!widget.selectedItemsAction!.enabled) {
      _disableMultiSelectMode();
      return;
    }

    final performed = _actions.where((action) => action.actionPerformed);
    if (performed.isEmpty) {
      return;
    }

    var selected = _items?.where(
      (element) => _selectedItems.any(
        (item) => item.getIdentifier() == element?.getIdentifier(),
      ),
    );
    widget.onMultiSelect!(performed.first.id, selected?.toList() ?? []).then((
      value,
    ) {
      for (final action in _actions) {
        action.actionPerformedFinished();
      }
      if (value) {
        for (final action in _actions) {
          action.clear();
        }
        _disableMultiSelectMode();
        if (widget.selectedItemsAction?.reload ?? false) {
          _reloadData();
        }
      }
    });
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

  /// Applies a change of the loaded items.
  void _onItemsChanged(VoidCallback apply) => _changeLayout(() {
    apply();
    if (_loader.isLoading) {
      _entrance = Object();
      _entranceEnd = DateTime.now().add(_entranceWindow);
    }
    _layout.onItemsChanged(loading: _loader.isLoading);
  });

  /// Applies a change of the rows and keeps the visible ones in place.
  void _changeLayout(VoidCallback change) {
    if (!mounted) {
      return;
    }

    final anchor = _layout.anchor();
    setState(change);
    if (!_loader.isLoading) {
      _layout.restore(anchor);
    }
  }

  /// Shows the button to add items or the one with the sub actions.
  Widget _createActionButton() {
    final subactions = widget.subactions ?? [];
    return Visibility(
      visible:
          (widget.showAddButton && subactions.isNotEmpty) ||
          widget.addItem != null,
      child: ListAddButton(onAdd: _addItem, subactions: subactions),
    );
  }

  Future<void> _addItem() async {
    if (await widget.addItem?.call() ?? false) {
      _reloadData();
    }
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

  /// Creates the rows of the items.
  Widget _createList() => MeasuredList(
    items: _items!,
    grouping: _grouping,
    layout: _layout,
    controller: _scrollController,
    onRefresh: _reloadData,
    onRequest: _loader.request,
    onLayoutChanged: _changeLayout,
    tileBuilder: _listTile,
    headerBuilder: _groupHeader,
  );

  /// Creates the group header showing the [group] of the [item], which
  /// filters the list by the group on a tap.
  Widget _groupHeader(ModelBase item, String group, {bool isMeasured = false}) {
    final filter = widget.subfilter == null || _isInMultiSelectMode
        ? null
        : widget.groupFilterOf?.call(item) ??
              (widget.groupOf == null ? item.getGroupFilter() : null);
    final (label, detail) = widget.groupLinesOf == null
        ? (group, null)
        : isMeasured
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
  /// The first rows glide in after a load, unless they are only measured.
  Widget _listTile(ModelBase item, int index, {bool isMeasured = false}) {
    final tile = ListItemTile(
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
    return isMeasured
        ? tile
        : ListEntrance(
            key: ValueKey((_entrance, index)),
            index: index,
            play:
                index < _entranceRows && DateTime.now().isBefore(_entranceEnd),
            child: tile,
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
