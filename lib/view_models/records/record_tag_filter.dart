import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:mml_app/models/id3_tag_filter.dart';
import 'package:mml_app/models/model_list.dart';
import 'package:mml_app/services/album.dart';
import 'package:mml_app/services/artist.dart';
import 'package:mml_app/services/db/record_view_settings_db.dart';
import 'package:mml_app/services/genre.dart';
import 'package:mml_app/services/language.dart';
import 'package:mml_app/services/secure_storage.dart';

/// View model for the records tag filter.
class RecordTagFilterViewModel extends ChangeNotifier {
  /// The active [ID3TagFilter].
  final ID3TagFilter tagFilter;

  /// [SecureStorageService] used to load and save data to secure store.
  final SecureStorageService _storage = SecureStorageService.getInstance();

  /// [RecordViewSettingsDBService] used to persist data.
  final RecordViewSettingsDBService _dbService =
      RecordViewSettingsDBService.getInstance();

  /// Initializes the view model.
  RecordTagFilterViewModel(this.tagFilter) {
    tagFilter.addListener(notifyListeners);
  }

  @override
  void dispose() {
    tagFilter.removeListener(notifyListeners);
    super.dispose();
  }

  /// Clears the filter value of the [identifier].
  void clear(String identifier) async {
    tagFilter.clear(identifier);
    await _dbService.clearID3Filter(
      identifier == ID3TagFilters.folderView ? ID3TagFilters.date : identifier,
    );
    if (ID3TagFilters.invertible.contains(identifier)) {
      await _saveInverted();
    }
    if (identifier == ID3TagFilters.folderView) {
      await _storage.set(
        SecureStorageService.folderViewStorageKey,
        false.toString(),
      );
    }
    notifyListeners();
  }

  /// Clears all filters.
  void clearAll() async {
    tagFilter.clearAll();
    await _dbService.clearID3Filter();
    await _storage.set(
      SecureStorageService.folderViewStorageKey,
      false.toString(),
    );
    notifyListeners();
  }

  /// Updates the tag filter [identifier] with the [selectedValues]. Records
  /// matching none of the values are returned, if [inverted] is set.
  Future updateFilter(
    String identifier,
    dynamic selectedValues, {
    bool inverted = false,
  }) async {
    tagFilter.setInverted(identifier, inverted);
    tagFilter[identifier] = selectedValues;
    if (identifier == ID3TagFilters.folderView) {
      await _storage.set(
        SecureStorageService.folderViewStorageKey,
        (selectedValues as bool).toString(),
      );
    } else if ((await _storage.get(SecureStorageService.saveFiltersStorageKey))
            ?.toLowerCase() ==
        'true') {
      if (identifier == ID3TagFilters.date) {
        await _dbService.saveID3Filter(
          identifier,
          jsonEncode(
            List<String>.from([
              tagFilter.startDate.toString(),
              tagFilter.endDate.toString(),
            ]),
          ),
        );
      } else {
        await _dbService.saveID3Filter(
          identifier,
          jsonEncode(tagFilter[identifier]),
        );
        await _saveInverted();
      }
    }
    notifyListeners();
  }

  Future<void> _saveInverted() async {
    if ((await _storage.get(SecureStorageService.saveFiltersStorageKey))
            ?.toLowerCase() ==
        'true') {
      await _dbService.saveID3Filter(
        ID3TagFilters.inverted,
        jsonEncode(tagFilter.inverted),
      );
    }
  }

  /// Loads data by [identifier] function.
  Future<ModelList> load(
    String identifier, {
    String? filter,
    int? offset,
    int? take,
  }) async {
    switch (identifier) {
      case ID3TagFilters.artists:
        return ArtistService.getInstance().getArtists(filter, offset, take);
      case ID3TagFilters.genres:
        return GenreService.getInstance().getGenres(filter, offset, take);
      case ID3TagFilters.albums:
        return AlbumService.getInstance().getAlbums(filter, offset, take);
      case ID3TagFilters.languages:
        return LanguageService.getInstance().getLanguages(filter, offset, take);
    }

    throw UnimplementedError();
  }
}
