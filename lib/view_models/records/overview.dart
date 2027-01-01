import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:mml_app/models/share/share_check.dart';
import 'package:mml_app/models/share/share_options.dart';
import 'package:mml_app/view_models/common/init_once.dart';
import 'package:mml_app/view_models/player/playing_record.dart';
import 'package:mml_app/models/records/id3_tag_filter.dart';
import 'package:mml_app/models/common/model_base.dart';
import 'package:mml_app/models/common/model_list.dart';
import 'package:mml_app/models/records/record.dart';
import 'package:mml_app/models/records/record_view_settings.dart';
import 'package:mml_app/models/share/share_action.dart';
import 'package:mml_app/models/share/share_link.dart';
import 'package:mml_app/models/common/filter.dart';
import 'package:mml_app/services/share/share.dart';
import 'package:mml_app/services/share/share_link.dart';
import 'package:mml_app/services/db/record_view_settings_db.dart';
import 'package:mml_app/services/player/player.dart';
import 'package:mml_app/services/records/record.dart';
import 'package:mml_app/services/common/secure_storage.dart';
import 'package:mml_app/types/records/record_grouping.dart';
import 'package:mml_app/view_models/records/share_selection.dart';
import 'package:mml_app/types/common/storage_key.dart';

/// View model of the records screen.
class RecordsViewModel extends ChangeNotifier with InitOnce, PlayingRecord {
  /// Route of the records screen.
  static String route = '/records';

  /// [RecordService] used to load data for the records upload dialog.
  final RecordService _service = RecordService.getInstance();

  /// DB service to update settings in db.
  final RecordViewSettingsDBService _dbService =
      RecordViewSettingsDBService.getInstance();

  /// Indicates if the folder view is active or not.
  bool isFolderView = false;

  late ID3TagFilter tagFilter;

  /// Grouping of the list, which the user chooses in the settings.
  RecordGrouping grouping = RecordGrouping.dateAndAlbum;

  /// Whether the headers of the date and album groups show the album first.
  bool groupAlbumFirst = false;

  /// settings for the records view.
  late RecordViewSettings recordViewSettings;

  /// Text filter of the screen.
  Filter? _textFilter;

  /// Checks and shares the selected records.
  final RecordShareSelection _shareSelection = RecordShareSelection();

  /// Initializes the view model. A search link the app was opened with is
  /// applied to the [textFilter] and the tag filter. Repeated calls return the
  /// first result.
  Future<bool> init(BuildContext context, {Filter? textFilter}) =>
      initOnce(context, () => _initialize(context, textFilter));

  Future<bool> _initialize(BuildContext context, Filter? textFilter) {
    return Future.microtask(() async {
      if (!context.mounted) {
        return false;
      }
      _textFilter = textFilter;
      ShareService.getInstance().supported.addListener(_updateSearchShareable);
      ShareLinkService.getInstance().currentSearch = () =>
          ShareLink(filter: _textFilter?.textFilter, tagFilter: tagFilter);
      isFolderView = await SecureStorageService.getInstance().getFlag(
        StorageKey.folderView,
      );
      tagFilter = await _dbService.loadID3Filter();
      grouping = RecordGrouping.parse(
        await SecureStorageService.getInstance().get(StorageKey.recordGrouping),
      );
      groupAlbumFirst = await SecureStorageService.getInstance().getFlag(
        StorageKey.groupAlbumFirst,
      );
      // the list, next and previous follow the order of the grouping
      tagFilter.sort = grouping.sort;
      if (isFolderView) {
        var startDate = tagFilter.startDate;
        var endDate = tagFilter.endDate;
        tagFilter[ID3TagFilters.folderView] = isFolderView;
        if (startDate != null && endDate != null) {
          tagFilter[ID3TagFilters.date] = DateTimeRange(
            start: startDate,
            end: endDate,
          );
        }
      }

      recordViewSettings = await _dbService.loadRecordViewSettings();
      _applySearchLink(ShareLinkService.getInstance().takePendingSearch());
      tagFilter.addListener(_updateSearchShareable);
      _textFilter?.addListener(_updateSearchShareable);
      _updateSearchShareable();
      return true;
    });
  }

  void _updateSearchShareable() {
    ShareLinkService.getInstance().searchShareable.value =
        ShareService.getInstance().supported.value &&
        ShareLink(
          filter: _textFilter?.textFilter,
          tagFilter: tagFilter,
        ).hasSearch;
  }

  @override
  void dispose() {
    _shareSelection.dispose();
    _textFilter?.removeListener(_updateSearchShareable);
    ShareService.getInstance().supported.removeListener(_updateSearchShareable);
    ShareLinkService.getInstance().searchShareable.value = false;
    ShareLinkService.getInstance().currentSearch = null;
    super.dispose();
  }

  void _applySearchLink(ShareLink? link) {
    if (link == null) {
      return;
    }

    tagFilter.replaceWith(link.tagFilter);
    _textFilter?.textFilter = link.filter;
  }

  /// Stores the replaced tag filter, if filters are persisted.
  Future<void> saveTagFilter() async {
    await _dbService.clearID3Filter();
    if (await isFilterPersistActive()) {
      await saveFolderPath(tagFilter);
      await _dbService.saveID3Filter(
        ID3TagFilters.albums,
        jsonEncode(tagFilter.albums),
      );
    }
  }

  /// Checks which of the [selected] items the user may share and shows the
  /// share action of the [action] accordingly.
  void selectionChanged(List<ModelBase> selected, ShareAction? action) {
    _shareSelection.selectionChanged(selected, action);
  }

  /// Shares a download link of the [selected] items, see
  /// [RecordShareSelection.share]. Returns whether the selection should be
  /// reset.
  Future<bool> share(
    List<ModelBase?> selected,
    BuildContext context, {
    required Future<bool> Function(ShareCheck check) confirmPartial,
    required Future<(ShareOptions, bool)?> Function(ShareOptions options)
    chooseOptions,
  }) => _shareSelection.share(
    selected,
    context,
    confirmPartial: confirmPartial,
    chooseOptions: chooseOptions,
  );

  /// Loads the records with the passing [filter] starting at [offset] and loading
  /// [take] data.
  Future<ModelList> load({
    String? filter,
    int? offset,
    int? take,
    dynamic subfilter,
  }) async {
    if (subfilter is ID3TagFilter &&
        subfilter.isGrouped &&
        (subfilter.startDate == null ||
            subfilter.startDate != subfilter.endDate)) {
      return _service.getRecordsFolder(filter, offset, take, subfilter);
    }

    return _service.getRecords(
      filter,
      offset,
      take,
      subfilter,
      recordViewSettings,
    );
  }

  /// Plays one record.
  Future<void> playRecord(
    ModelBase record,
    String? filter,
    ID3TagFilter? subfilter,
  ) async {
    await PlayerService.getInstance().play(record as Record, filter, subfilter);
  }

  /// Loads the next folder which is before actual date range filtered by [subFilter].
  void moveFolderUp(ID3TagFilter subFilter) {
    if (subFilter.startDate == null) {
      return;
    }
    if (subFilter.startDate == subFilter.endDate) {
      subFilter[ID3TagFilters.date] = DateTimeRange(
        start: DateTime(
          subFilter.startDate!.year,
          subFilter.startDate!.month,
          1,
        ),
        end: DateTime(
          subFilter.endDate!.year,
          subFilter.endDate!.month,
          DateUtils.getDaysInMonth(
            subFilter.endDate!.year,
            subFilter.endDate!.month,
          ),
        ),
      );
      saveFolderPath(subFilter);
    } else if (subFilter.startDate!.month == subFilter.endDate!.month) {
      subFilter[ID3TagFilters.date] = DateTimeRange(
        start: DateTime(subFilter.startDate!.year, 1, 1),
        end: DateTime(subFilter.endDate!.year, 12, 31),
      );
      saveFolderPath(subFilter);
    } else {
      subFilter.clear(ID3TagFilters.date);
      _dbService.clearID3Filter(ID3TagFilters.date);
    }
  }

  /// Performs item open action.
  Future saveFolderPath(ID3TagFilter subfilter) async {
    if ((await isFilterPersistActive())) {
      _dbService.saveID3Filter(
        ID3TagFilters.date,
        jsonEncode(
          List<String>.from([
            subfilter.startDate.toString(),
            subfilter.endDate.toString(),
          ]),
        ),
      );
    }
  }

  Future<bool> isFilterPersistActive() async {
    return SecureStorageService.getInstance().getFlag(StorageKey.saveFilters);
  }
}
