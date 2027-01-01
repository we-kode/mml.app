import 'package:mml_app/models/common/model_list.dart';
import 'package:mml_app/models/records/genre.dart';
import 'package:mml_app/services/common/api.dart';

/// Service that handles the genres data of the server.
class GenreService {
  /// Instance of the genre service.
  static final GenreService _instance = GenreService._();

  /// Instance of the [ApiService] to access the server with.
  final ApiService _apiService = ApiService.getInstance();

  /// Private constructor of the service.
  GenreService._();

  /// Returns the singleton instance of the [GenreService].
  static GenreService getInstance() {
    return _instance;
  }

  /// Returns a list of genres with the amount of [take] starting from the [offset].
  Future<ModelList> getGenres(String? filter, int? offset, int? take) =>
      _apiService.page(
        '/media/genre/genres',
        Genre.fromJson,
        filter: filter,
        offset: offset,
        take: take,
      );

  Future<ModelList> getCommonGenres() =>
      _apiService.page('/media/genre/commonGenres', Genre.fromJson);
}
