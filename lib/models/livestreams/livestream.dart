import 'package:material_ui/material_ui.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/record.dart';
import 'package:mml_app/models/wkd_status_colors.dart';
import 'package:mml_app/types/livestream_state.dart';

part 'livestream.g.dart';

/// Livestream model that holds all information of a livestream.
@JsonSerializable(includeIfNull: false, createToJson: false)
class Livestream extends Record {
  /// Current state of the livestream. Updated live while the livestream hub is
  /// connected.
  @JsonKey(fromJson: LivestreamState.fromValue)
  LivestreamState state;

  /// Whether the livestream sends audio only (0) or video with audio (1).
  int? kind;

  /// Whether the livestream sends video with its audio.
  bool get hasVideo => kind == 1;

  /// Initializes the model.
  Livestream({
    required super.recordId,
    super.title,
    this.state = LivestreamState.online,
    this.kind,
  }) : super(checksum: '');

  /// Converts a json object/map to the model.
  factory Livestream.fromJson(Map<String, dynamic> json) =>
      _$LivestreamFromJson(json);

  @override
  String? getSubtitle(BuildContext context) {
    return null;
  }

  @override
  Widget? getTitleSuffix(BuildContext context) {
    final locales = AppLocalizations.of(context)!;
    final label = state.isLive
        ? locales.livestreamLive
        : locales.livestreamOffline;
    return Tooltip(
      message: label,
      child: Icon(
        Symbols.sensors,
        semanticLabel: label,
        color: state.isLive
            ? Theme.of(context).extension<WkdStatusColors>()!.success
            : Theme.of(context).colorScheme.error,
      ),
    );
  }

  @override
  String? getSubMetadata(BuildContext context) {
    return null;
  }

  @override
  String? getGroup(BuildContext context) {
    return null;
  }

  @override
  Widget? getAvatar(BuildContext? context) {
    return null;
  }
}
