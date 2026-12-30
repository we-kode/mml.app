import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/manager/image_cache_manager.dart';
import 'package:mml_app/models/livestreams/livestream.dart';
import 'package:mml_app/models/records/record.dart';

/// Background of the full player in the colors of the cover: its picture
/// shrunk to a few points and stretched, so they blend softly without a costly
/// blur. From about the waveform down they settle into the surface, so the
/// controls keep their contrast.
class PlayerBackdrop extends StatelessWidget {
  /// The played record.
  final Record? record;

  /// Initializes the background.
  const PlayerBackdrop({super.key, required this.record});

  static const int _points = 8;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final record = this.record;
    final cover = record is Livestream ? null : record?.getAvatarString();
    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: colors.surface),
        // without a cover a glow of the app's colors
        if ((cover == null || cover.isEmpty) && record is! Livestream)
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, -0.45),
                radius: 0.9,
                colors: [
                  colors.primaryContainer.withValues(alpha: 0.55),
                  colors.primaryContainer.withValues(alpha: 0),
                ],
              ),
            ),
          ),
        if (cover != null && cover.isNotEmpty)
          Image(
            image: ResizeImage(
              CachedNetworkImageProvider(
                cover,
                cacheKey: cover,
                cacheManager: ImageCacheManager(),
              ),
              width: _points,
              height: _points,
            ),
            fit: BoxFit.cover,
            filterQuality: FilterQuality.medium,
            opacity: const AlwaysStoppedAnimation(0.8),
            gaplessPlayback: true,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0, 0.45, 0.75],
              colors: [
                colors.surface.withValues(alpha: 0.1),
                colors.surface.withValues(alpha: 0.5),
                colors.surface,
              ],
            ),
          ),
        ),
      ],
    );
  }
}
