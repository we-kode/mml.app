import 'dart:async';

import 'package:mml_app/models/client/client_group.dart';
import 'package:mml_app/models/records/record_view_settings.dart';
import 'package:mml_app/services/client/group_visibility.dart';
import 'package:mml_app/services/db/record_view_settings_db.dart';
import 'package:mml_app/types/common/storage_key.dart';
import 'package:mml_app/types/records/record_grouping.dart';
import 'package:mml_app/view_models/settings/settings_section.dart';

/// View model of the settings of the records list: its grouping, the shown
/// details, the saved filters and the visible groups.
class RecordSettingsViewModel extends SettingsSectionViewModel {
  final RecordViewSettingsDBService _db =
      RecordViewSettingsDBService.getInstance();

  final GroupVisibilityService _visibility =
      GroupVisibilityService.getInstance();

  /// Details shown for the records.
  late RecordViewSettings details;

  /// Whether the filters are kept.
  late bool saveFilters;

  /// Grouping of the records list.
  RecordGrouping grouping = RecordGrouping.dateAndAlbum;

  /// Whether the headers of the date and album groups show the album first.
  bool groupAlbumFirst = false;

  /// Groups of the client. The user can hide groups, if there are at least
  /// two.
  List<ClientGroup> groups = [];

  /// Ids of the groups, whose records and livestreams are hidden.
  List<String> hiddenGroups = [];

  @override
  Future<void> load() async {
    details = await _db.loadRecordViewSettings();
    saveFilters = await storage.getFlag(StorageKey.saveFilters);
    hiddenGroups = await _visibility.hiddenGroups();
    unawaited(_refreshGroups());
    grouping = RecordGrouping.parse(
      await storage.get(StorageKey.recordGrouping),
    );
    groupAlbumFirst = await storage.getFlag(StorageKey.groupAlbumFirst);
  }

  Future<void> _refreshGroups() async {
    try {
      groups = await _visibility.groups();
      hiddenGroups = await _visibility.hiddenGroups();
    } catch (_) {
      return;
    }

    notifyListeners();
  }

  /// Sets the [value] of the grouping of the records list.
  Future<void> updateGrouping(RecordGrouping value) async {
    grouping = value;
    await storage.set(StorageKey.recordGrouping, value.name);
    changed();
  }

  /// Sets whether the headers of the date and album groups show the album
  /// first.
  Future<void> updateGroupAlbumFirst(bool value) {
    groupAlbumFirst = value;
    return saveFlag(StorageKey.groupAlbumFirst, value);
  }

  /// Changes the [details] with [change].
  Future<void> updateDetails(
    void Function(RecordViewSettings details) change,
  ) async {
    change(details);
    await _db.saveRecordViewSettings(details);
    changed();
  }

  /// Sets whether the filters are kept. Otherwise the kept ones are removed.
  Future<void> updateSaveFilters(bool value) async {
    saveFilters = value;
    if (!value) {
      await _db.clearID3Filter();
    }
    await saveFlag(StorageKey.saveFilters, value);
  }

  /// Hides the records and livestreams of the groups with the [hidden] ids.
  Future<void> setHiddenGroups(List<String> hidden) async {
    hiddenGroups = hidden;
    await _visibility.setHiddenGroups(hidden);
    changed();
  }
}
