import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/lists/async_content.dart';
import 'package:share_plus/share_plus.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/record.dart';
import 'package:mml_app/models/share_action.dart';
import 'package:mml_app/models/transcript.dart';
import 'package:mml_app/theme/wkd_space.dart';
import 'package:mml_app/services/share.dart';
import 'package:mml_app/services/transcript_text.dart';
import 'package:mml_app/services/transcript.dart';

/// Scrollable text of a record to read along. Section labels in square
/// brackets, quotes starting with "> ", key points starting with "- " and
/// bold words in "**" are formatted. The text can only be shared and copied, if the user may share
/// the record.
class TranscriptView extends StatefulWidget {
  /// The record whose text is shown.
  final Record record;

  /// Loads the text of a record, the [TranscriptService] if not set.
  final Future<Transcript?> Function(String recordId)? loader;

  /// Checks whether the user may share a record, the [ShareService] if not
  /// set.
  final Future<bool> Function(String recordId)? shareable;

  /// Controller of the scrolling, e.g. of a draggable sheet.
  final ScrollController? controller;

  /// Whether the title of the record is shown above the text.
  final bool showTitle;

  /// Space around the text.
  final EdgeInsets padding;

  /// Initializes the view.
  const TranscriptView({
    super.key,
    required this.record,
    this.loader,
    this.shareable,
    this.controller,
    this.showTitle = true,
    this.padding = const EdgeInsets.fromLTRB(
      WkdSpace.s6,
      0,
      WkdSpace.s6,
      WkdSpace.s6,
    ),
  });

  @override
  State<TranscriptView> createState() => _TranscriptViewState();
}

class _TranscriptViewState extends State<TranscriptView> {
  Future<(Transcript?, bool)> _load() {
    final id = widget.record.recordId!;
    return (
      (widget.loader ?? TranscriptService.getInstance().transcript)(id),
      (widget.shareable ?? _mayShare)(id),
    ).wait;
  }

  // the text may only be shared, if the record may be shared; errors deny sharing
  static Future<bool> _mayShare(String recordId) async {
    try {
      final share = ShareService.getInstance();
      if (!await share.canShare()) {
        return false;
      }

      final check = await share.check([recordId], []);
      return check.shareableRecords.contains(recordId);
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final locales = AppLocalizations.of(context)!;
    return AsyncContent<(Transcript?, bool)>(
      key: ValueKey(widget.record.recordId),
      load: _load,
      builder: (context, data) {
        final text = TranscriptText.normalize(data.$1?.text ?? '');
        final mayShare = data.$2;
        final share = text.isNotEmpty && mayShare
            ? Builder(
                builder: (context) => IconButton(
                  onPressed: () => _share(context, text),
                  icon: Icon(ShareAction.iconData),
                  tooltip: locales.shareTranscript,
                ),
              )
            : null;
        final list = ListView(
          controller: widget.controller,
          padding: widget.padding,
          children: [
            if (widget.showTitle || share != null)
              Row(
                children: [
                  Expanded(
                    child: widget.showTitle
                        ? Text(
                            widget.record.title ?? '',
                            style: Theme.of(context).textTheme.titleLarge,
                          )
                        : const SizedBox.shrink(),
                  ),
                  ?share,
                ],
              ),
            if (widget.showTitle) const SizedBox(height: WkdSpace.s4),
            if (text.isEmpty)
              Text(locales.noTranscript)
            else
              for (final line in text.split('\n')) _line(context, line),
          ],
        );
        return mayShare ? SelectionArea(child: list) : list;
      },
    );
  }

  Future<void> _share(BuildContext context, String text) async {
    final box = context.findRenderObject() as RenderBox?;
    await SharePlus.instance.share(
      ShareParams(
        text: '${widget.record.title ?? ''}\n\n${TranscriptText.plain(text)}',
        subject: widget.record.title,
        sharePositionOrigin: box == null
            ? null
            : box.localToGlobal(Offset.zero) & box.size,
      ),
    );
  }

  Widget _line(BuildContext context, String line) {
    final theme = Theme.of(context);
    final trimmed = line.trim();
    if (trimmed.isEmpty) {
      return const SizedBox(height: WkdSpace.s3);
    }

    if (TranscriptText.labelOf(trimmed) case final label?) {
      return Semantics(
        header: true,
        child: Padding(
          padding: const EdgeInsets.only(top: WkdSpace.s4, bottom: WkdSpace.s1),
          child: Text(
            label,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.primary,
            ),
          ),
        ),
      );
    }

    if (trimmed.startsWith('>')) {
      return Container(
        margin: const EdgeInsets.symmetric(vertical: WkdSpace.s1),
        padding: const EdgeInsets.only(left: WkdSpace.s3),
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(
              color: theme.colorScheme.primary,
              width: WkdSpace.s1 * 0.75,
            ),
          ),
        ),
        child: _text(
          trimmed.substring(1).trim(),
          theme.textTheme.bodyLarge?.copyWith(fontStyle: FontStyle.italic),
        ),
      );
    }

    if (trimmed.startsWith('- ')) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: WkdSpace.s1 / 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('•  ', style: theme.textTheme.bodyLarge),
            Expanded(
              child: _text(trimmed.substring(2), theme.textTheme.bodyLarge),
            ),
          ],
        ),
      );
    }

    return _text(trimmed, theme.textTheme.bodyLarge);
  }

  Widget _text(String text, TextStyle? style) => Text.rich(
    TextSpan(
      children: [
        for (final (part, bold) in TranscriptText.spans(text))
          TextSpan(
            text: part,
            style: bold ? const TextStyle(fontWeight: FontWeight.w700) : null,
          ),
      ],
    ),
    style: style,
  );
}
