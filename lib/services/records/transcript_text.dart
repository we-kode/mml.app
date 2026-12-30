/// Reads the simple formatting of transcripts: section labels in square
/// brackets, quotes, key points and rests of Markdown, which AI models add.
abstract class TranscriptText {
  // "## Chorus", "**Chorus**" or "**Chorus:**" alone on a line
  static final RegExp _heading = RegExp(
    r'^(?:#{1,6}\s+|(?=(?:\*\*|__)[^*_]+(?:\*\*|__):?$))(.{1,60})$',
  );
  static final RegExp _marks = RegExp(r'^[\[\]*_:\s]+|[\[\]*_:\s]+$');
  static final RegExp _boldLabel = RegExp(
    r'(?:\*\*|__)(\[[^\[\]]{1,60}\]):?(?:\*\*|__)',
  );
  static final RegExp _labels = RegExp(r'\[[^\[\]]{1,60}\]:?');
  static final RegExp _label = RegExp(r'^\[([^\[\]]{1,60})\]$');
  static final RegExp _bold = RegExp(r'\*\*(.+?)\*\*');

  /// Returns the [text] with every section label in square brackets alone on
  /// its own line. Headings and bold lines in Markdown become labels, and a
  /// line starting with a label is split at its further labels.
  static String normalize(String text) => text
      .trim()
      .replaceAll('\r\n', '\n')
      .split('\n')
      .expand(_normalizeLine)
      .join('\n');

  static Iterable<String> _normalizeLine(String line) {
    final trimmed = line.trim();
    final heading = _heading.firstMatch(trimmed);
    if (heading != null) {
      final label = heading.group(1)!.replaceAll(_marks, '');
      return [if (label.isNotEmpty) '[$label]'];
    }

    final plain = trimmed.replaceAllMapped(_boldLabel, (m) => m.group(1)!);
    if (_labels.matchAsPrefix(plain) == null) {
      return [trimmed];
    }

    return plain
        .splitMapJoin(
          _labels,
          onMatch: (m) => '\n${m.group(0)!.replaceAll(']:', ']')}\n',
          onNonMatch: (rest) => rest.trim(),
        )
        .split('\n')
        .where((part) => part.isNotEmpty);
  }

  /// Returns the text of the label, if the normalized [line] is one.
  static String? labelOf(String line) =>
      _label.firstMatch(line.trim())?.group(1)?.trim();

  /// Returns the parts of the [line] and whether each is bold.
  static List<(String, bool)> spans(String line) {
    final parts = <(String, bool)>[];
    line.splitMapJoin(
      _bold,
      onMatch: (m) {
        parts.add((m.group(1)!, true));
        return '';
      },
      onNonMatch: (text) {
        if (text.isNotEmpty) {
          parts.add((text, false));
        }
        return '';
      },
    );
    return parts;
  }

  /// Returns the normalized [text] without brackets and marks of bold words,
  /// e.g. to share it.
  static String plain(String text) => text
      .split('\n')
      .map((line) => labelOf(line) ?? spans(line).map((s) => s.$1).join())
      .join('\n');
}
