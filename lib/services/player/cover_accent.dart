import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/manager/image_cache_manager.dart';
import 'package:mml_app/theme/wkd_motion.dart';

/// Colors of the covers of the played records, which tint the controls of
/// the players close to the colors of the cover. They are computed once per
/// cover and brightness and kept for the last [cached] covers.
abstract final class CoverAccent {
  /// Number of covers whose colors are kept.
  static const int cached = 20;

  static final Map<(String, Brightness), Future<ColorScheme?>> _loading = {};

  static final Map<(String, Brightness), ColorScheme?> _known = {};

  /// Returns the colors of the [cover], if they are computed already.
  static ColorScheme? known(String? cover, Brightness brightness) =>
      cover == null ? null : _known[(cover, brightness)];

  /// Returns the colors of the [cover], null without a cover or if they can
  /// not be computed. The computation runs on the main thread, so it starts
  /// after the player moved in, not while it moves.
  static Future<ColorScheme?> load(String? cover, Brightness brightness) {
    if (cover == null || cover.isEmpty) {
      return Future.value(null);
    }

    final key = (cover, brightness);
    if (_known.containsKey(key)) {
      return Future.value(_known[key]);
    }

    return _loading[key] ??= _compute(cover, brightness).then((scheme) {
      _loading.remove(key);
      _known[key] = scheme;
      if (_known.length > cached) {
        _known.remove(_known.keys.first);
      }
      return scheme;
    });
  }

  static Future<ColorScheme?> _compute(
    String cover,
    Brightness brightness,
  ) async {
    await Future<void>.delayed(WkdMotion.long);
    try {
      return await ColorScheme.fromImageProvider(
        provider: CachedNetworkImageProvider(
          cover,
          cacheKey: cover,
          cacheManager: ImageCacheManager(),
        ),
        brightness: brightness,
        dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
        // the controls keep 7:1, as the design system demands
        contrastLevel: 1.0,
      );
    } catch (_) {
      return null;
    }
  }

  /// Returns the [theme] with the accents of the cover [scheme]: the primary
  /// and tertiary colors and the tonal containers.
  static ThemeData apply(ThemeData theme, ColorScheme? scheme) => scheme == null
      ? theme
      : theme.copyWith(
          colorScheme: theme.colorScheme.copyWith(
            primary: scheme.primary,
            tertiary: scheme.tertiary,
            secondaryContainer: scheme.primaryContainer,
            onSecondaryContainer: scheme.onPrimaryContainer,
          ),
        );
}
