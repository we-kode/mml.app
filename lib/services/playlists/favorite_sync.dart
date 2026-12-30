import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:mml_app/models/playlists/favorite_change.dart';
import 'package:mml_app/models/playlists/favorite_change_type.dart';
import 'package:mml_app/models/playlists/pending_favorite.dart';
import 'package:mml_app/services/common/api.dart';
import 'package:mml_app/services/db/favorite_db.dart';
import 'package:mml_app/services/client/privacy_consent.dart';
import 'package:mml_app/extensions/common/dio_exception.dart';

/// Service that mirrors the local favorites on the server and receives favorites transferred to this client.
///
/// The device is the source of the favorites. Local changes are sent in blocks, interrupted uploads continue with the last confirmed
/// block.
class FavoriteSyncService {
  /// Instance of the service.
  static final FavoriteSyncService _instance = FavoriteSyncService._();

  /// Largest number of changes sent at once.
  static const int blockSize = 500;

  /// Time the setting must stay unchanged before it is applied on the server.
  static const Duration settingDelay = Duration(seconds: 30);

  /// Time to wait after a local change before sending it.
  static const Duration changeDelay = Duration(seconds: 5);

  /// Times to wait before the next attempts after failures.
  static const List<Duration> retryDelays = [
    Duration(seconds: 5),
    Duration(seconds: 30),
    Duration(minutes: 2),
  ];

  /// Service to access the local database.
  final FavoriteDBService _db;

  /// Service to access the server.
  final ApiService _api;

  /// Returns, whether the user answered the privacy consent.
  final Future<bool> Function() _consentAnswered;

  /// Notifies, when favorites transferred to this client were received from the server.
  final StreamController<void> received = StreamController<void>.broadcast();

  bool _running = false;
  bool _again = false;
  bool _unsupported = false;
  int _failures = 0;
  Timer? _timer;
  StreamSubscription<void>? _changes;

  /// Private constructor of the service.
  FavoriteSyncService._([
    FavoriteDBService? db,
    ApiService? api,
    Future<bool> Function()? consentAnswered,
  ]) : _db = db ?? FavoriteDBService.getInstance(),
       _api = api ?? ApiService.getInstance(),
       _consentAnswered =
           consentAnswered ??
           (() => PrivacyConsentService.getInstance().isAnswered());

  /// Creates a service, that uses the database [db] and accesses the server with [api]. [consentAnswered] returns, whether the user
  /// answered the privacy consent.
  @visibleForTesting
  factory FavoriteSyncService.withDependencies(
    FavoriteDBService db,
    ApiService api,
    Future<bool> Function() consentAnswered,
  ) {
    return FavoriteSyncService._(db, api, consentAnswered);
  }

  /// Returns the singleton instance of the [FavoriteSyncService].
  static FavoriteSyncService getInstance() {
    return _instance;
  }

  /// Starts to send local changes after a short delay.
  void start() {
    _changes ??= _db.favoritesChanged.stream.listen((_) {
      _failures = 0;
      _schedule(changeDelay);
    });
  }

  /// Returns whether the favorites are stored on the server.
  Future<bool> isEnabled() async => (await _db.loadFavoriteSync()).enabled;

  /// Saves whether the favorites are stored on the server. The server is updated, after the setting stayed unchanged for [settingDelay].
  Future setEnabled(bool enabled) async {
    await _db.setFavoriteSyncEnabled(enabled);
    _failures = 0;
    _schedule(settingDelay);
  }

  /// Synchronizes the favorites with the server. Errors are not shown, failed attempts are repeated later.
  Future sync() async {
    if (_unsupported) {
      return;
    }

    if (_running) {
      _again = true;
      return;
    }

    _running = true;
    _timer?.cancel();
    try {
      do {
        _again = false;
        await _sync();
      } while (_again);
      _failures = 0;
    } on DioException catch (e) {
      _handleError(e);
    } catch (_) {
      _retry();
    } finally {
      _running = false;
    }
  }

  Future _sync() async {
    if (!await _consentAnswered()) {
      return;
    }

    var state = await _db.loadFavoriteSync();
    if (state.enabled != state.confirmedEnabled) {
      final wait = state.changedAt.add(settingDelay).difference(DateTime.now());
      if (wait > Duration.zero) {
        _schedule(wait);
        return;
      }

      if (!state.enabled) {
        await _api.request('/media/favorite', options: _options('DELETE'));
      }

      await _db.confirmFavoriteSync(state.enabled);
      state = await _db.loadFavoriteSync();
    }

    if (!state.enabled) {
      return;
    }

    final revision = await _transferRevision();
    if (revision != state.transferRevision) {
      await _receive();
      await _db.setFavoriteTransferRevision(revision);
      received.add(null);
    }

    await _upload();
    await _sendOutbox();
  }

  Future<int> _transferRevision() async {
    final response = await _api.request(
      '/media/favorite/state',
      options: _options('GET'),
    );
    return response.data['transferRevision'] as int;
  }

  Future _receive() async {
    for (var skip = 0; ; skip += blockSize) {
      final lists = (await _api.request(
        '/media/favorite',
        queryParameters: {'skip': '$skip', 'take': '$blockSize'},
        options: _options('GET'),
      )).data;
      for (final list in lists['items']) {
        final uuid = list['id'] as String;
        await _db.mergeFavoriteList(uuid, list['name'] as String);
        await _receiveEntries(uuid);
      }

      if (skip + blockSize >= (lists['totalCount'] as int)) {
        return;
      }
    }
  }

  Future _receiveEntries(String uuid) async {
    for (var skip = 0; ; skip += blockSize) {
      dynamic entries;
      try {
        entries = (await _api.request(
          '/media/favorite/$uuid/entries',
          queryParameters: {'skip': '$skip', 'take': '$blockSize'},
          options: _options('GET'),
        )).data;
      } on DioException catch (e) {
        // the list was deleted on the server meanwhile.
        if (e.isNotFound) {
          return;
        }
        rethrow;
      }
      await _db.addPendingFavorites([
        for (final entry in entries['items'])
          PendingFavorite.fromMap(entry, listId: uuid),
      ]);

      if (skip + blockSize >= (entries['totalCount'] as int)) {
        return;
      }
    }
  }

  Future _upload() async {
    var state = await _db.loadFavoriteSync();
    while (state.uploadPending) {
      final block = await uploadBlock(state.uploadListId, state.uploadRecordId);
      if (block.changes.isNotEmpty) {
        await _send(block.changes);
      }

      await _db.saveFavoriteUpload(block.listId, block.recordId);
      state = await _db.loadFavoriteSync();
    }
  }

  /// Returns the next block of the upload of all favorites, which starts after the list [listId] and its record [recordId], and the
  /// position after the block. The position list is null, if the block is the last one.
  Future<({List<FavoriteChange> changes, String? listId, String? recordId})>
  uploadBlock(String? listId, String? recordId) async {
    final changes = <FavoriteChange>[];
    var list = listId == null ? null : await _db.favoriteList(listId);
    if (list == null) {
      // the list was deleted meanwhile, so the upload continues with the next list.
      list = await _db.nextFavoriteList(listId);
      recordId = null;
    }

    while (list != null && changes.length < blockSize) {
      if (recordId == null) {
        changes.add(
          FavoriteChange(
            type: FavoriteChangeType.upsertList,
            listId: list.uuid,
            name: list.name,
          ),
        );
        recordId = '';
      }

      final take = blockSize - changes.length;
      final entries = await _db.favoriteEntriesAfter(list.uuid, recordId, take);
      changes.addAll(entries);
      if (entries.isNotEmpty) {
        recordId = entries.last.recordId;
      }

      if (entries.length < take) {
        list = await _db.nextFavoriteList(list.uuid);
        recordId = null;
      }
    }

    return (changes: changes, listId: list?.uuid, recordId: recordId);
  }

  Future _sendOutbox() async {
    for (
      var changes = await _db.favoriteOutbox(blockSize);
      changes.isNotEmpty;
      changes = await _db.favoriteOutbox(blockSize)
    ) {
      await _send(changes);
      await _db.removeFavoriteOutbox(changes.last.id!);
    }
  }

  // changes rejected by the server are dropped, so they do not block later changes.
  Future _send(List<FavoriteChange> changes) async {
    try {
      final response = await _api.request(
        '/media/favorite/changes',
        data: {'changes': changes.map((c) => c.toJson()).toList()},
        options: _options('POST'),
      );
      final state = await _db.loadFavoriteSync();
      if (response.data['transferRevision'] != state.transferRevision) {
        _again = true;
      }
    } on DioException catch (e) {
      if (e.response?.statusCode != HttpStatus.badRequest) {
        rethrow;
      }
    }
  }

  Options _options(String method) => Options(
    method: method,
    contentType: Headers.jsonContentType,
    extra: {ApiService.silentErrorsKey: true},
  );

  void _handleError(DioException e) {
    final status = e.response?.statusCode;
    if (status == HttpStatus.notFound) {
      // the server does not support favorites yet.
      _unsupported = true;
      return;
    }

    if (status == HttpStatus.tooManyRequests) {
      final seconds = int.tryParse(
        e.response?.headers.value('retry-after') ?? '',
      );
      _schedule(Duration(seconds: seconds ?? 60));
      return;
    }

    _retry();
  }

  void _retry() {
    if (_failures < retryDelays.length) {
      _schedule(retryDelays[_failures++]);
    }
  }

  void _schedule(Duration delay) {
    _timer?.cancel();
    _timer = Timer(delay, sync);
  }
}
