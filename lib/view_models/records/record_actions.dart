import 'package:flutter/widgets.dart';
import 'package:mml_app/models/records/record.dart';
import 'package:mml_app/models/records/transcript.dart';
import 'package:mml_app/services/playlists/playlist.dart';
import 'package:mml_app/services/records/transcript.dart';
import 'package:mml_app/services/share/share.dart';
import 'package:mml_app/services/share/share_link.dart';

/// View model of the actions, which are offered for a record. It keeps no
/// state of its own, so widgets create it, whenever they are built.
class RecordActionsViewModel {
  final TranscriptService _transcripts = TranscriptService.getInstance();
  final ShareService _share = ShareService.getInstance();

  /// Whether the server offers texts and similar records.
  bool get supportsTranscripts => _transcripts.supported.value;

  /// Whether the server supports share links, notifies about changes.
  ValueNotifier<bool> get supportsSharing => _share.supported;

  /// Loads the records similar to the one with the [recordId].
  Future<List<Record>> similar(String recordId) =>
      _transcripts.similar(recordId);

  /// Loads the text of the record with the [recordId].
  Future<Transcript?> transcript(String recordId) =>
      _transcripts.transcript(recordId);

  /// Whether the text of the record with the [recordId] may be shared, which
  /// needs the right to share the record. Errors deny sharing.
  Future<bool> mayShareTranscript(String recordId) async {
    try {
      if (!await _share.canShare()) {
        return false;
      }

      final check = await _share.check([recordId], []);
      return check.shareableRecords.contains(recordId);
    } catch (_) {
      return false;
    }
  }

  /// Shares a link, which plays the current record.
  Future<void> sharePlayLink(BuildContext context) =>
      ShareLinkService.getInstance().shareRecord(context);

  /// Whether the [record] is in a playlist.
  Future<bool> isFavorite(Record record) =>
      PlaylistService.getInstance().isFavorite(record.recordId);
}
