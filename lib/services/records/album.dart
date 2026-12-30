import 'package:mml_app/models/common/model_list.dart';
import 'package:mml_app/models/records/album.dart';
import 'package:mml_app/services/common/api.dart';

/// Service that handles the album data of the server.
class AlbumService {
  /// Instance of the Album service.
  static final AlbumService _instance = AlbumService._();

  /// Instance of the [ApiService] to access the server with.
  final ApiService _apiService = ApiService.getInstance();

  /// Private constructor of the service.
  AlbumService._();

  /// Returns the singleton instance of the [AlbumService].
  static AlbumService getInstance() {
    return _instance;
  }

  /// Returns a list of albums with the amount of [take] starting from the [offset].
  Future<ModelList> getAlbums(String? filter, int? offset, int? take) =>
      _apiService.page(
        '/media/album/albums',
        Album.fromJson,
        filter: filter,
        offset: offset,
        take: take,
      );
}
