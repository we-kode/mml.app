import 'package:material_ui/material_ui.dart';
import 'package:mml_app/models/livestreams/livestream.dart';
import 'package:mml_app/models/records/record.dart';
import 'package:mml_app/services/player/cover_accent.dart';
import 'package:mml_app/theme/wkd_motion.dart';

/// Tints the controls in [child] with the colors of the cover of the
/// [record], see [CoverAccent]. Without a cover, e.g. for a livestream, the
/// colors of the app stay. New colors blend in.
class CoverAccentTheme extends StatefulWidget {
  /// The played record.
  final Record? record;

  /// The tinted controls.
  final Widget child;

  /// Initializes the tint.
  const CoverAccentTheme({
    super.key,
    required this.record,
    required this.child,
  });

  @override
  State<CoverAccentTheme> createState() => _CoverAccentThemeState();
}

class _CoverAccentThemeState extends State<CoverAccentTheme> {
  String? _cover;

  Brightness? _brightness;

  ColorScheme? _scheme;

  String? get _coverOf {
    final record = widget.record;
    return record is Livestream ? null : record?.getAvatarString();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _load();
  }

  @override
  void didUpdateWidget(CoverAccentTheme oldWidget) {
    super.didUpdateWidget(oldWidget);
    // a record ending keeps its colors, while the player slides away
    if (widget.record != null) {
      _load();
    }
  }

  void _load() {
    final cover = _coverOf;
    final brightness = Theme.of(context).brightness;
    if (cover == _cover && brightness == _brightness) {
      return;
    }

    _cover = cover;
    _brightness = brightness;
    _scheme = CoverAccent.known(cover, brightness);
    if (_scheme == null) {
      CoverAccent.load(cover, brightness).then((scheme) {
        if (mounted && _cover == cover && _brightness == brightness) {
          setState(() => _scheme = scheme);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedTheme(
    duration: WkdMotion.of(context, WkdMotion.medium),
    data: CoverAccent.apply(Theme.of(context), _scheme),
    child: widget.child,
  );
}
