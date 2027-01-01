import 'package:material_ui/material_ui.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:mml_app/components/live/live_badge.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/records/record.dart';
import 'package:mml_app/theme/wkd_space.dart';
import 'package:mml_app/types/livestreams/livestream_state.dart';
import 'package:mml_app/theme/wkd_size.dart';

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
    final locales = AppLocalizations.of(context)!;
    return hasVideo ? locales.livestreamVideo : locales.livestreamAudio;
  }

  // a ring like the loudness rings of the player, in the primary color while
  // the livestream sends
  @override
  Widget? getPrefixIcon(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: WkdSize.control,
      height: WkdSize.control,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: state.isLive ? colors.primary : colors.outline,
          width: WkdSpace.s1 * 0.75,
        ),
      ),
      child: Icon(
        hasVideo ? Symbols.videocam : Symbols.sensors,
        size: WkdSize.iconSmall,
        color: state.isLive ? colors.primary : colors.onSurfaceVariant,
      ),
    );
  }

  @override
  Widget? getTitleSuffix(BuildContext context) => LiveBadge(live: state.isLive);

  @override
  String? getMetadata(BuildContext context) {
    return null;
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
