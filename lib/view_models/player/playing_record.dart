import 'package:mml_app/models/records/record.dart';
import 'package:mml_app/services/player/player.dart';

/// Tells the lists, which record is played, so they can mark it.
mixin PlayingRecord {
  /// The played record or null.
  Record? get playingRecord =>
      PlayerService.getInstance().playerState?.currentRecord;

  /// Notifies, when another record is played.
  Stream<Record?> get playingRecordChanges =>
      PlayerService.getInstance().onRecordChanged.stream;
}
