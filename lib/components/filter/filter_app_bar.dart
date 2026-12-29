import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:mml_app/models/action_export.dart';
import 'package:mml_app/models/filter.dart';
import 'package:mml_app/components/player/similar_records_sheet.dart';
import 'package:mml_app/components/player/transcript_sheet.dart';
import 'package:mml_app/components/filter/wkd_search_bar.dart';
import 'package:mml_app/models/navigation_state.dart';
import 'package:mml_app/models/record.dart';
import 'package:mml_app/models/selected_items_action.dart';
import 'package:mml_app/models/share_action.dart';
import 'package:mml_app/services/router.dart';
import 'package:mml_app/view_models/records/record_actions.dart';
import 'package:mml_app/theme/wkd_space.dart';

/// App bar of a page: back button, title and the actions of the page. With
/// [enableFilter] a search button opens a search field in place of the
/// title, which fills the [filter]. While items of the list are selected, it
/// shows their number and the actions for them instead.
class FilterAppBar extends StatefulWidget {
  /// Title shown in the app bar.
  final String title;

  /// Returns the title in the current language; it replaces the [title],
  /// so the title follows a change of the language.
  final String Function(AppLocalizations locales)? titleOf;

  /// Flag, that enables the back button on the app bar.
  final bool enableBack;

  /// Whether the search button is shown, which opens the search field.
  final bool enableFilter;

  /// Returns the hint of the search field, "Search" if not set.
  final String Function(AppLocalizations locales)? searchHintOf;

  /// Function called when the user shares a link to the content of the screen
  /// the app bar belongs to. The share button is hidden, if it is not set.
  final void Function(BuildContext context)? onShareLink;

  /// Whether the share button is shown. It is always shown, if not set.
  final ValueListenable<bool>? shareLinkVisible;

  /// Further actions of the page, e.g. to switch its view, set by the page
  /// once it is built.
  final ValueNotifier<List<Widget>> pageActions = ValueNotifier(const []);

  /// Further actions for the selected items, set by the page when the
  /// selection changes.
  final ValueNotifier<List<Widget>> selectionActions = ValueNotifier(const []);

  /// [Filter], which holds the entered text in the app bar.
  final Filter filter = Filter();

  /// [SelectedItemsAction] which controls the app bar if a list with multi
  /// selection is available in the widget, the app bar belongs to.
  final SelectedItemsAction? listAction;

  final ExportAction? exportAction;

  /// [ShareAction] which shares a download link of the selected records.
  final ShareAction? shareAction;

  /// [NavigationState] to show the path of navigation in the appbar.
  final NavigationState navigationState = NavigationState();

  /// The only selected record of the list, for which the app bar shows its
  /// text and similar records, or null.
  final ValueNotifier<Record?> selectedRecord = ValueNotifier(null);

  /// Initializes the app bar.
  FilterAppBar({
    super.key,
    required this.title,
    this.titleOf,
    this.listAction,
    this.exportAction,
    this.shareAction,
    this.enableFilter = false,
    this.searchHintOf,
    this.onShareLink,
    this.shareLinkVisible,
    this.enableBack = false,
  });

  @override
  FilterAppBarState createState() => FilterAppBarState();
}

///  State of the [FilterAppBar].
class FilterAppBarState extends State<FilterAppBar> {
  bool _searching = false;

  @override
  void initState() {
    // a bar shown again, e.g. after going back, keeps its search open
    _searching = widget.filter.textFilter?.isNotEmpty ?? false;
    widget.filter.addListener(_filterChanged);
    widget.pageActions.addListener(_updateState);
    widget.selectionActions.addListener(_updateState);
    widget.listAction?.addListener(_updateState);
    widget.shareAction?.addListener(_updateState);
    widget.navigationState.addListener(_updateState);
    widget.selectedRecord.addListener(_updateState);
    super.initState();
  }

  @override
  void didUpdateWidget(FilterAppBar oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.filter != widget.filter) {
      oldWidget.filter.removeListener(_filterChanged);
      widget.filter.addListener(_filterChanged);
      _filterChanged();
    }

    if (oldWidget.pageActions != widget.pageActions) {
      oldWidget.pageActions.removeListener(_updateState);
      widget.pageActions.addListener(_updateState);
    }

    if (oldWidget.selectionActions != widget.selectionActions) {
      oldWidget.selectionActions.removeListener(_updateState);
      widget.selectionActions.addListener(_updateState);
    }

    if (oldWidget.listAction != widget.listAction) {
      oldWidget.listAction?.removeListener(_updateState);
      widget.listAction?.addListener(_updateState);
    }

    if (oldWidget.navigationState != widget.navigationState) {
      oldWidget.navigationState.removeListener(_updateState);
      widget.navigationState.addListener(_updateState);
    }

    if (oldWidget.selectedRecord != widget.selectedRecord) {
      oldWidget.selectedRecord.removeListener(_updateState);
      widget.selectedRecord.addListener(_updateState);
    }

    if (oldWidget.exportAction != widget.exportAction) {
      oldWidget.exportAction?.removeListener(_updateState);
      widget.exportAction?.addListener(_updateState);
    }

    if (oldWidget.shareAction != widget.shareAction) {
      oldWidget.shareAction?.removeListener(_updateState);
      widget.shareAction?.addListener(_updateState);
    }
  }

  @override
  void dispose() async {
    super.dispose();
    widget.filter.removeListener(_filterChanged);
    widget.pageActions.removeListener(_updateState);
    widget.selectionActions.removeListener(_updateState);
    widget.listAction?.removeListener(_updateState);
    widget.shareAction?.removeListener(_updateState);
    widget.exportAction?.removeListener(_updateState);
    widget.navigationState.removeListener(_updateState);
    widget.selectedRecord.removeListener(_updateState);
  }

  /// Updates the state if the [SelectedItemsAction] state changed.
  void _updateState() {
    setState(() {});
  }

  // a search set from outside, e.g. by a shared link, opens the field
  void _filterChanged() {
    if (!mounted) {
      return;
    }
    final text = widget.filter.textFilter ?? '';
    setState(() => _searching = _searching || text.isNotEmpty);
  }

  void _closeSearch() {
    setState(() => _searching = false);
    widget.filter.textFilter = '';
  }

  @override
  Widget build(BuildContext context) {
    // while items are selected, the bar shows the actions for them only
    final idle = !(widget.listAction?.enabled ?? false);
    final mode = !idle
        ? 'select'
        : _searching
        ? 'search'
        : 'idle';
    // the bar blends into the search and the selection and back
    return AnimatedSwitcher(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 200),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, -0.15),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      ),
      child: KeyedSubtree(
        key: ValueKey(mode),
        child: _searching && idle ? _searchBar(context) : _bar(context, idle),
      ),
    );
  }

  Widget _bar(BuildContext context, bool idle) {
    return AppBar(
      backgroundColor: Theme.of(context).colorScheme.surface,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false,
      leadingWidth: widget.listAction != null && widget.listAction!.enabled
          ? 104
          : null,
      leading: widget.listAction != null && widget.listAction!.enabled
          ? Row(
              children: [
                IconButton(
                  onPressed: () {
                    widget.listAction?.clear();
                  },
                  icon: const Icon(Symbols.close),
                  tooltip: AppLocalizations.of(context)!.cancel,
                ),
                Flexible(
                  child: Text(
                    "${widget.listAction!.count}",
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            )
          : widget.enableBack || widget.navigationState.path != null
          ? IconButton(
              onPressed: () async {
                if (widget.navigationState.path != null) {
                  widget.navigationState.returnPressed();
                } else {
                  await RouterService.getInstance().popNestedRoute();
                }
              },
              icon: const Icon(Symbols.arrow_back),
              tooltip: AppLocalizations.of(context)!.back,
            )
          : null,
      title: Visibility(
        visible: widget.listAction == null || !widget.listAction!.enabled,
        child: Text(
          widget.navigationState.path ?? _getLocalizedString(context),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      actions: [
        if (widget.enableFilter && idle)
          IconButton(
            onPressed: () => setState(() => _searching = true),
            icon: const Icon(Symbols.search),
            tooltip: AppLocalizations.of(context)!.search,
          ),
        if (idle) ...widget.pageActions.value,
        if (!idle) ...widget.selectionActions.value,
        ..._createActions(),
      ],
    );
  }

  // the search bar in place of the title; back closes and clears it
  Widget _searchBar(BuildContext context) {
    final locales = AppLocalizations.of(context)!;
    final text = widget.filter.textFilter ?? '';
    return AppBar(
      backgroundColor: Theme.of(context).colorScheme.surface,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false,
      leading: IconButton(
        onPressed: _closeSearch,
        icon: const Icon(Symbols.arrow_back),
        tooltip: locales.back,
      ),
      titleSpacing: 0,
      title: Padding(
        padding: const EdgeInsetsDirectional.only(end: WkdSpace.s4),
        child: WkdSearchBar(
          text: text,
          hintText: widget.searchHintOf?.call(locales) ?? locales.search,
          autoFocus: text.isEmpty,
          onChanged: (text) => widget.filter.textFilter = text,
          trailing: [if (widget.onShareLink != null) _shareLinkButton(context)],
        ),
      ),
    );
  }

  Widget _shareLinkButton(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: widget.shareLinkVisible ?? ValueNotifier(true),
    builder: (context, visible, _) => visible
        ? IconButton(
            onPressed: () => widget.onShareLink!(context),
            icon: const Icon(Symbols.link),
            tooltip: AppLocalizations.of(context)!.shareSearchLink,
          )
        : const SizedBox.shrink(),
  );

  /// Returns the translated title of the entered [widget.title].
  String _getLocalizedString(BuildContext context) {
    final locales = AppLocalizations.of(context)!;
    if (widget.titleOf != null) {
      return widget.titleOf!(locales);
    }

    switch (widget.title) {
      case "records":
        return locales.records;
      case "playlist":
        return locales.playlist;
      case "settings":
        return locales.settings;
      case "livestreams":
        return locales.livestreams;
      default:
        return widget.title;
    }
  }

  /// Creates the buttons, which show the text and the similar records of the
  /// only selected record, if the server supports them.
  List<Widget> _selectedRecordActions() {
    var record = widget.selectedRecord.value;
    if (record == null || !RecordActionsViewModel().supportsTranscripts) {
      return [];
    }

    var locales = AppLocalizations.of(context)!;
    return [
      if (record.hasTranscript)
        IconButton(
          onPressed: () => TranscriptSheet.show(context, record),
          icon: const Icon(Symbols.lyrics),
          tooltip: locales.showTranscript,
        ),
      IconButton(
        onPressed: () => SimilarRecordsSheet.show(context, record),
        icon: const Icon(Symbols.library_music),
        tooltip: locales.similarRecords,
      ),
    ];
  }

  /// Creates the actions of the app bar.
  List<Widget> _createActions() {
    var selecting = widget.listAction?.enabled ?? false;
    return widget.listAction == null &&
            widget.exportAction == null &&
            widget.onShareLink == null
        ? []
        : [
            if (widget.onShareLink != null && !selecting)
              _shareLinkButton(context),
            if (selecting) ..._selectedRecordActions(),
            if (selecting && (widget.shareAction?.visible ?? false))
              IconButton(
                onPressed: () => setState(() {
                  widget.shareAction!.actionPerformed = true;
                }),
                icon: widget.shareAction!.icon,
                tooltip: AppLocalizations.of(context)!.shareDownloadLink,
              ),
            if (widget.exportAction != null && widget.listAction!.enabled)
              IconButton(
                onPressed: () => setState(() {
                  widget.exportAction!.actionPerformed = true;
                }),
                icon: widget.exportAction!.icon,
                tooltip: AppLocalizations.of(context)!.share,
              ),
            if (widget.listAction != null && widget.listAction!.enabled)
              IconButton(
                onPressed: () => setState(() {
                  widget.listAction!.actionPerformed = true;
                }),
                icon: widget.listAction!.icon,
              ),
          ];
  }
}
