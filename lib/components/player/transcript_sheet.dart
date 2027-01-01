import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/player/transcript_view.dart';
import 'package:mml_app/models/records/record.dart';
import 'package:mml_app/models/records/transcript.dart';
import 'package:mml_app/services/records/transcript.dart';
import 'package:mml_app/services/share/share.dart';

/// Bottom sheet showing the text of a record to read along, see
/// [TranscriptView].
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

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 1,
      builder: (context, controller) => TranscriptView(
        record: record,
        loader: loader,
        shareable: shareable,
        controller: controller,
      ),
    );
  }
}
