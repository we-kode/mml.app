import 'package:mml_app/models/common/model_list.dart';
import 'package:mml_app/models/records/language.dart';
import 'package:mml_app/services/common/api.dart';

/// Service that handles the languages data of the server.
class LanguageService {
  /// Instance of the language service.
  static final LanguageService _instance = LanguageService._();

  /// Instance of the [ApiService] to access the server with.
  final ApiService _apiService = ApiService.getInstance();

  /// Private constructor of the service.
  LanguageService._();

  /// Returns the singleton instance of the [LanguageService].
  static LanguageService getInstance() {
    return _instance;
  }

  /// Returns a list of languages with the amount of [take] starting from the [offset] with the passed [filter],
  Future<ModelList> getLanguages(String? filter, int? offset, int? take) =>
      _apiService.page(
        '/media/language/languages',
        Language.fromJson,
        filter: filter,
        offset: offset,
        take: take,
      );
}
