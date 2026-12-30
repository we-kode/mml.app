import 'package:mml_app/types/records/record_languages.dart';

/// Language of a record with its names in the languages of the app.
class RecordLanguage {
  /// Code of music without words.
  static const String music = 'zxx';

  /// Code of records with an unknown language.
  static const String unknown = 'und';

  /// ISO 639 code or an empty string for unsupported languages.
  final String code;

  /// Code of the country, whose flag is shown, or an empty string.
  final String country;

  /// German name, which all versions of the server and the apps know.
  final String de;

  /// English name.
  final String en;

  /// Russian name.
  final String ru;

  /// Ukrainian name.
  final String uk;

  /// Other spellings of the name.
  final List<String> aliases;

  /// Initializes a supported language.
  const RecordLanguage(
    this.code,
    this.country,
    this.de,
    this.en,
    this.ru,
    this.uk, {
    this.aliases = const [],
  });

  /// Initializes a language, which is not supported, with its stored [name].
  const RecordLanguage.unsupported(String name)
    : this('', '', name, name, name, name);

  /// Whether the language is music or unknown, which are not combined
  /// with other languages.
  bool get isExclusive => code == music || code == unknown;

  /// Flag of the language as emoji or its code, if it has no country.
  String get flag => switch (code) {
    music => '🎻',
    unknown || '' => '🏁',
    _ when country.isEmpty => code.toUpperCase(),
    _ => String.fromCharCodes(
      country.codeUnits.map((unit) => unit + _regionalIndicatorOffset),
    ),
  };

  /// Returns the name in the language of the app with the [languageCode].
  String name(String languageCode) => switch (languageCode) {
    'en' => en,
    'ru' => ru,
    'uk' => uk,
    _ => de,
  };

  /// Whether the [text] is the code or one of the names.
  bool isNamed(String text) {
    var searched = text.trim().toLowerCase();
    return code == searched || _names.any((name) => name == searched);
  }

  /// Whether the [text] is the code or part of one of the names.
  bool matches(String text) {
    var searched = text.trim().toLowerCase();
    return code == searched || _names.any((name) => name.contains(searched));
  }

  Iterable<String> get _names =>
      [de, en, ru, uk, ...aliases].map((name) => name.toLowerCase());

  /// Returns the languages of the stored [text], which contains names or codes
  /// separated by slash, comma or semicolon.
  static List<RecordLanguage> parse(String? text) => [
    for (var part in (text ?? '').split(RegExp('[/,;]')))
      if (part.trim().isNotEmpty) _find(part.trim()),
  ];

  /// Returns the names of the languages of the stored [text] in the language
  /// of the app with the [languageCode].
  static String namesOf(String? text, String languageCode) =>
      parse(text).map((language) => language.name(languageCode)).join('/');

  /// Returns the text to store the [languages] or null without languages.
  static String? format(Iterable<RecordLanguage> languages) => languages.isEmpty
      ? null
      : languages.map((language) => language.de).join('/');

  static RecordLanguage _find(String text) {
    var searched = text.toLowerCase();
    return _byName[searched] ??
        (_musicPrefixes.any(searched.startsWith)
            ? _byName[music]!
            : RecordLanguage.unsupported(text));
  }

  static final Map<String, RecordLanguage> _byName = {
    for (var language in recordLanguages) ...{
      language.code: language,
      for (var name in language._names) name: language,
    },
  };
}

/// Beginnings of the spellings of music and instrumental.
const List<String> _musicPrefixes = ['mus', 'муз', 'instr', 'инстр', 'інстр'];

/// Distance of a lower case letter to its regional indicator symbol, two of
/// which form a flag.
const int _regionalIndicatorOffset = 0x1F1E6 - 0x61;
