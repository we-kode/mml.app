import 'package:material_ui/material_ui.dart';
import 'package:mml_app/models/records/record_language.dart';

/// String? extensions, that allows to convert a language to a flag emoji.
extension Flag on String? {
  /// Returns the flag of each language of the text.
  List<String> asFlag() => [
    for (var language in RecordLanguage.parse(this)) language.flag,
  ];

  /// Returns the flags of the languages of the text separated by spaces.
  /// Codes shown instead of a flag are as small as the flags.
  TextSpan asFlagSpan(BuildContext context) => TextSpan(
    children: [
      for (var (index, language) in RecordLanguage.parse(this).indexed) ...[
        if (index > 0) const TextSpan(text: ' '),
        language.flagSpan(context),
      ],
    ],
  );
}

/// Shows the flag of a [RecordLanguage] in a text.
extension FlagSpan on RecordLanguage {
  /// Returns the flag or, for a language without one, its small code, which
  /// looks like the letters Windows shows instead of flags.
  TextSpan flagSpan(BuildContext context) {
    final small = Theme.of(context).textTheme.labelSmall!;
    return TextSpan(
      text: flag,
      style: flag == code.toUpperCase()
          ? TextStyle(
              fontSize: small.fontSize! * _codeScale,
              fontWeight: small.fontWeight,
              letterSpacing: small.letterSpacing,
            )
          : null,
    );
  }
}

/// Size of a code compared to the small label, so it is as high as the
/// letters Windows shows instead of flags.
const double _codeScale = 0.9;
