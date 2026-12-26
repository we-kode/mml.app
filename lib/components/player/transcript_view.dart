import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/lists/async_content.dart';
import 'package:share_plus/share_plus.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/record.dart';
import 'package:mml_app/models/share_action.dart';
import 'package:mml_app/models/transcript.dart';
import 'package:mml_app/theme/wkd_space.dart';
import 'package:mml_app/services/share.dart';
import 'package:mml_app/services/transcript.dart';

/// Scrollable text of a record to read along. Section labels in square
/// brackets, quotes starting with "> " and key points starting with "- " are
/// formatted. The text can only be shared and copied, if the user may share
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
        final text = data.$1?.text.trim() ?? '';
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
              for (final line in text.split('\n')) ..._lines(context, line),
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
        text: '${widget.record.title ?? ''}\n\n$text',
        subject: widget.record.title,
        sharePositionOrigin: box == null
            ? null
            : box.localToGlobal(Offset.zero) & box.size,
      ),
    );
  }

  // a section label in square brackets at the start of a line and the text after it
  static final RegExp _label = RegExp(r'^\[([^\[\]]{1,60})\]:?(.*)$');

  // a label at the start of a line, e.g. "[Summary] Text", is shown as heading followed by the text
  List<Widget> _lines(BuildContext context, String line) {
    final match = _label.firstMatch(line.trim());
    if (match == null) {
      return [_line(context, line)];
    }

    final rest = match.group(2)!.trim();
    return [
      Padding(
        padding: const EdgeInsets.only(top: WkdSpace.s2, bottom: WkdSpace.s1),
        child: Text(
          match.group(1)!.trim(),
          style: Theme.of(context).textTheme.titleSmall,
        ),
      ),
      if (rest.isNotEmpty) _line(context, rest),
    ];
  }

  Widget _line(BuildContext context, String line) {
    final theme = Theme.of(context);
    final trimmed = line.trim();
    if (trimmed.isEmpty) {
      return const SizedBox(height: WkdSpace.s3);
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
        child: Text(
          trimmed.substring(1).trim(),
          style: theme.textTheme.bodyLarge?.copyWith(
            fontStyle: FontStyle.italic,
          ),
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
              child: Text(
                trimmed.substring(2),
                style: theme.textTheme.bodyLarge,
              ),
            ),
          ],
        ),
      );
    }

    return Text(trimmed, style: theme.textTheme.bodyLarge);
  }
}
