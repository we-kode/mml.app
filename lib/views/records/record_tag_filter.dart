import 'package:mml_app/components/filter/date_filter_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/dialogs/async_select_list_dialog.dart';
import 'package:intl/intl.dart';
import 'package:mml_app/components/filter/filter_tag_bar.dart';
import 'package:mml_app/components/filter/filter_tag_chip.dart';
import 'package:mml_app/components/lists/list_subfilter_view.dart';
import 'package:mml_app/models/records/id3_tag_filter.dart';
import 'package:mml_app/view_models/records/record_tag_filter.dart';
import 'package:provider/provider.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:material_symbols_icons/symbols.dart';

typedef FilterChangedFunction = Future<bool> Function(ID3TagFilter filter);

// Tag filters for the records view.
class RecordTagFilter extends ListSubfilterView {
  /// Initializes the [RecordTagFilter].
  const RecordTagFilter({super.key, required ID3TagFilter tagFilter})
    : super(filter: tagFilter);

  /// Shows the dialog to select the date range of the filter with the
  /// preselected [value] and returns the selected range.
  @visibleForTesting
  static Future<List<DateTime?>?> showDateRangeDialog(
    BuildContext context,
    List<DateTime?> value, {
    String? title,
  }) => showDialog<List<DateTime?>>(
    barrierDismissible: false,
    context: context,
    builder: (context) => DateFilterDialog(initial: value, title: title),
  );

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<RecordTagFilterViewModel>(
      create: (context) => RecordTagFilterViewModel(filter as ID3TagFilter),
      builder: (context, _) {
        var locales = AppLocalizations.of(context)!;

        return Consumer<RecordTagFilterViewModel>(
          builder: (context, vm, _) => FilterTagBar(
            onClear: vm.tagFilter.isAny() ? vm.clearAll : null,
            tags: [
              _tag(
                context,
                vm,
                ID3TagFilters.folderView,
                locales.folder,
                Symbols.folder,
              ),
              if (!(filter as ID3TagFilter).isGrouped)
                _tag(
                  context,
                  vm,
                  ID3TagFilters.date,
                  locales.date,
                  Symbols.calendar_month,
                ),
              _tag(
                context,
                vm,
                ID3TagFilters.artists,
                locales.artist,
                Symbols.artist,
              ),
              _tag(
                context,
                vm,
                ID3TagFilters.genres,
                locales.genre,
                Symbols.genres,
              ),
              _tag(
                context,
                vm,
                ID3TagFilters.albums,
                locales.album,
                Symbols.library_music,
              ),
              _tag(
                context,
                vm,
                ID3TagFilters.languages,
                locales.language,
                Symbols.translate,
              ),
            ],
          ),
        );
      },
    );
  }

  /// Creates the filter tag of the given [identifier].
  Widget _tag(
    BuildContext context,
    RecordTagFilterViewModel vm,
    String identifier,
    String label,
    IconData icon,
  ) {
    final isActive = vm.tagFilter.isNotEmpty(identifier);
    return FilterTagChip(
      label: label,
      icon: icon,
      active: isActive,
      excluded: vm.tagFilter.isInverted(identifier),
      value: isActive ? _value(context, vm, identifier) : null,
      onPressed: () => identifier == ID3TagFilters.date
          ? _handleDateFilter(context, vm, label)
          : identifier == ID3TagFilters.folderView
          ? _handleFolderFilter(context, vm)
          : _handleFilter(identifier, context, vm, label),
      onCleared: () => vm.clear(identifier),
    );
  }

  /// Returns the chosen value of the active filter [identifier]: the date
  /// range or the number of chosen values.
  String? _value(
    BuildContext context,
    RecordTagFilterViewModel vm,
    String identifier,
  ) {
    final tagFilter = vm.tagFilter;
    if (identifier == ID3TagFilters.date) {
      final format = DateFormat.yMd(AppLocalizations.of(context)!.localeName);
      final start = tagFilter.startDate;
      final end = tagFilter.endDate;
      if (start == null || end == null) {
        return null;
      }

      return start == end
          ? format.format(start)
          : '${format.format(start)} – ${format.format(end)}';
    }

    final values = tagFilter[identifier];
    return values is List && values.isNotEmpty ? '${values.length}' : null;
  }

  /// Updates the folder view tag.
  Future _handleFolderFilter(
    BuildContext context,
    RecordTagFilterViewModel vm,
  ) async {
    var isFolderView = !(filter as ID3TagFilter).isGrouped;
    await vm.updateFilter(ID3TagFilters.folderView, isFolderView);
  }

  /// Creates a [showDateRangePicker] to handle the date filter.
  Future _handleDateFilter(
    BuildContext context,
    RecordTagFilterViewModel vm,
    String title,
  ) async {
    var dateUpdated = await showDateRangeDialog(context, [
      vm.tagFilter.startDate,
      vm.tagFilter.endDate,
    ], title: title);

    if (dateUpdated == null || dateUpdated.isEmpty) {
      return;
    }

    vm.updateFilter(
      ID3TagFilters.date,
      DateTimeRange(start: dateUpdated.first!, end: dateUpdated.last!),
    );
  }

  /// Creates an [AsyncSelectListDialog] to handle list filters.
  Future _handleFilter(
    String identifier,
    BuildContext context,
    RecordTagFilterViewModel vm,
    String title,
  ) async {
    var selectedValues = await showDialog(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext context) {
        return AsyncSelectListDialog(
          title: title,
          loadData: ({filter, offset, take}) =>
              vm.load(identifier, filter: filter, offset: offset, take: take),
          initialSelected: vm.tagFilter[identifier],
          initialExcluded: vm.tagFilter.isInverted(identifier),
        );
      },
    );
    if (selectedValues is! (List<dynamic>, bool)) {
      return;
    }

    final (values, excluded) = selectedValues;
    vm.updateFilter(identifier, values, inverted: excluded);
  }
}
