import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/record.dart';
import 'package:mml_app/models/share_action.dart';
import 'package:mml_app/models/transcript.dart';
import 'package:mml_app/services/share.dart';
import 'package:mml_app/services/transcript.dart';

/// Bottom sheet showing the text of a record to read along. Section labels in
/// square brackets, quotes starting with "> " and key points starting with
/// "- " are formatted. The text can only be shared and copied, if the user may
/// share the record.
class TranscriptSheet extends StatelessWidget {
  /// The record whose text is shown.
  final Record record;

  /// Loads the text of a record, the [TranscriptService] if not set.
  final Future<Transcript?> Function(String recordId)? loader;

  /// Checks whether the user may share a record, the [ShareService] if not
  /// set.
  final Future<bool> Function(String recordId)? shareable;

  /// Initializes the sheet.
  const TranscriptSheet({
    super.key,
    required this.record,
    this.loader,
    this.shareable,
  });

  /// Shows the text of the [record] in a bottom sheet, loaded with the
  /// [loader] or the [TranscriptService]. The [shareable] check or the
  /// [ShareService] decides, whether the text can be shared.
  static Future<void> show(
    BuildContext context,
    Record record, {
    Future<Transcript?> Function(String recordId)? loader,
    Future<bool> Function(String recordId)? shareable,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (context) =>
          TranscriptSheet(record: record, loader: loader, shareable: shareable),
    );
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
    var locales = AppLocalizations.of(context)!;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 1,
      builder: (context, controller) => FutureBuilder<(Transcript?, bool)>(
        future: (
          (loader ?? TranscriptService.getInstance().transcript)(
            record.recordId!,
          ),
          (shareable ?? _mayShare)(record.recordId!),
        ).wait,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          var text = snapshot.data?.$1?.text.trim() ?? '';
          var mayShare = snapshot.data?.$2 ?? false;
          var list = ListView(
            controller: controller,
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      record.title ?? '',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  if (text.isNotEmpty && mayShare)
                    Builder(
                      builder: (context) => IconButton(
                        onPressed: () => _share(context, text),
                        icon: Icon(ShareAction.iconData),
                        tooltip: locales.shareTranscript,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              if (text.isEmpty)
                Text(locales.noTranscript)
              else
                for (var line in text.split('\n')) ..._lines(context, line),
            ],
          );
          return mayShare ? SelectionArea(child: list) : list;
        },
      ),
    );
  }

  Future<void> _share(BuildContext context, String text) async {
    final box = context.findRenderObject() as RenderBox?;
    await SharePlus.instance.share(
      ShareParams(
        text: '${record.title ?? ''}\n\n$text',
        subject: record.title,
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
    var match = _label.firstMatch(line.trim());
    if (match == null) {
      return [_line(context, line)];
    }

    var rest = match.group(2)!.trim();
    return [
      Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 4),
        child: Text(
          match.group(1)!.trim(),
          style: Theme.of(context).textTheme.titleSmall,
        ),
      ),
      if (rest.isNotEmpty) _line(context, rest),
    ];
  }

  Widget _line(BuildContext context, String line) {
    var theme = Theme.of(context);
    var trimmed = line.trim();
    if (trimmed.isEmpty) {
      return const SizedBox(height: 12);
    }

    if (trimmed.startsWith('>')) {
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.only(left: 12),
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(color: theme.colorScheme.primary, width: 3),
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
        padding: const EdgeInsets.symmetric(vertical: 2),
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
