import 'package:mml_app/models/common/model_list.dart';
import 'package:mml_app/models/records/artist.dart';
import 'package:mml_app/services/common/api.dart';

/// Service that handles the artist data of the server.
class ArtistService {
  /// Instance of the Artist service.
  static final ArtistService _instance = ArtistService._();

  /// Instance of the [ApiService] to access the server with.
  final ApiService _apiService = ApiService.getInstance();

  /// Private constructor of the service.
  ArtistService._();

  /// Returns the singleton instance of the [ArtistService].
  static ArtistService getInstance() {
    return _instance;
  }

  /// Returns a list of artists with the amount of [take] starting from the [offset].
  Future<ModelList> getArtists(String? filter, int? offset, int? take) =>
      _apiService.page(
        '/media/artist/artists',
        Artist.fromJson,
        filter: filter,
        offset: offset,
        take: take,
      );

  /// Returns a list of newest artists.
  Future<ModelList> getNewestArtists() =>
      _apiService.page('/media/artist/newestArtists', Artist.fromJson);

  /// Returns a list of common artists.
  Future<ModelList> getCommonArtists() =>
      _apiService.page('/media/artist/commonArtists', Artist.fromJson);
}
