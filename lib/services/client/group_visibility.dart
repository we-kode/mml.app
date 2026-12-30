import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/models/client/client_group.dart';
import 'package:mml_app/models/records/id3_tag_filter.dart';
import 'package:mml_app/services/common/api.dart';
import 'package:mml_app/services/common/secure_storage.dart';
import 'package:mml_app/types/common/storage_key.dart';
import 'package:mml_app/extensions/common/dio_exception.dart';

/// Service that loads the groups of the client and stores the groups, whose
/// records and livestreams are hidden in the lists and skipped by the player.
class GroupVisibilityService {
  static final GroupVisibilityService _instance = GroupVisibilityService._();

  final ApiService _api;
  final SecureStorageService _store;

  GroupVisibilityService._([ApiService? api, SecureStorageService? store])
    : _api = api ?? ApiService.getInstance(),
      _store = store ?? SecureStorageService.getInstance();

  /// Creates a service, that accesses the server with the [api] and stores
  /// the hidden groups in the [store].
  @visibleForTesting
  factory GroupVisibilityService.withDependencies(
    ApiService api,
    SecureStorageService store,
  ) {
    return GroupVisibilityService._(api, store);
  }

  /// Returns the singleton instance of the [GroupVisibilityService].
  static GroupVisibilityService getInstance() {
    return _instance;
  }

  /// Loads the groups of the client ordered by name or an empty list, if the
  /// server does not offer them. Hidden groups the client is no longer in are
  /// forgotten.
  Future<List<ClientGroup>> groups() async {
    final Response response;
    try {
      response = await _api.request(
        '/media/group/mine',
        options: Options(
          method: 'GET',
          extra: {ApiService.silentErrorsKey: true},
        ),
      );
    } on DioException catch (e) {
      if (e.isNotFound) {
        return [];
      }
      rethrow;
    }

    final groups = [
      for (final item in response.data as List) ClientGroup.fromJson(item),
    ];
    final hidden = await hiddenGroups();
    final kept = hidden.where((id) => groups.any((g) => g.id == id)).toList();
    if (kept.length != hidden.length) {
      await setHiddenGroups(kept);
    }

    return groups;
  }

  /// Returns the ids of the hidden groups.
  Future<List<String>> hiddenGroups() async {
    final value = await _store.get(StorageKey.hiddenGroups) ?? '';
    return value.split(',').where((id) => id.isNotEmpty).toList();
  }

  /// Returns the body of a request for records matching the [tagFilter]
  /// without the hidden groups.
  Future<Map<String, dynamic>> filterBody(ID3TagFilter? tagFilter) async => {
    ...?tagFilter?.toJson(),
    'excludedGroups': await hiddenGroups(),
  };

  /// Stores the ids of the hidden groups.
  Future<void> setHiddenGroups(List<String> ids) {
    return _store.set(
      StorageKey.hiddenGroups,
      ids.isEmpty ? null : ids.join(','),
    );
  }
}
