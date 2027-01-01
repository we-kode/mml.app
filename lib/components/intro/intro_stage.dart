import 'dart:math';
import 'dart:ui' show lerpDouble;

import 'package:flutter/physics.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/intro/intro_scan_painter.dart';
import 'package:mml_app/components/common/morph_shape_painter.dart';
import 'package:mml_app/theme/wkd_shape.dart';

/// Decorative scene above the intro texts, which follows the pages of the
/// [controller] on a spring, so each change of the scene plays out after the
/// swipe: the welcome shape turns into the scanner, the
/// scanner makes room for the records and the player, and the records gather
/// into a saved playlist.
class IntroStage extends StatefulWidget {
  /// Controller of the intro pages.
  final PageController controller;

  /// Initializes the stage.
  const IntroStage({super.key, required this.controller});

  @override
  State<IntroStage> createState() => _IntroStageState();
}

class _IntroStageState extends State<IntroStage> with TickerProviderStateMixin {
  static const int _lobes = 8;
  static const List<double> _bars = [
    0.35, 0.6, 0.45, 0.8, 0.55, 0.7, 0.4, 0.9, 0.65, 0.5, 0.75, 0.45, //
    0.6, 0.85, 0.5, 0.35, 0.7, 0.55, 0.8, 0.4, 0.6, 0.5, 0.7, 0.35,
  ];

  late final AnimationController _idle = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  );

  late final AnimationController _saved = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  // the page the scene shows, which trails the swiped page
  late final AnimationController _shown = AnimationController.unbounded(
    vsync: this,
    value: widget.controller.initialPage.toDouble(),
  );

  static final SpringDescription _spring = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 120,
    ratio: 0.72,
  );

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onPage);
    _idle.repeat();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onPage);
    _idle.dispose();
    _saved.dispose();
    _shown.dispose();
    super.dispose();
  }

  double get _page {
    final controller = widget.controller;
    return controller.hasClients && controller.position.haveDimensions
        ? controller.page ?? 0
        : controller.initialPage.toDouble();
  }

  void _onPage() {
    final page = _page;
    if (MediaQuery.disableAnimationsOf(context)) {
      _shown.value = page;
    } else {
      _shown.animateWith(
        SpringSimulation(_spring, _shown.value, page, _shown.velocity),
      );
    }
    if (page > 2.95 && _saved.isDismissed) {
      _saved.forward();
    } else if (page < 2.9 && !_saved.isDismissed) {
      _saved.value = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = min(constraints.maxWidth, constraints.maxHeight);
          return Center(
            child: SizedBox.square(
              dimension: size,
              child: AnimatedBuilder(
                animation: Listenable.merge([_shown, _idle, _saved]),
                builder: (context, _) => _scene(context, size),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _scene(BuildContext context, double size) {
    final colors = Theme.of(context).colorScheme;
    final page = _shown.value.clamp(0.0, 3.0);
    final center = Offset(size / 2, size / 2);
    final mosaic = Curves.easeInOut.transform(_between(page, 2, 3));
    final covers = [
      (colors.primaryContainer, colors.onPrimaryContainer, Symbols.mic_rounded),
      (
        colors.secondaryContainer,
        colors.onSecondaryContainer,
        Symbols.music_note_rounded,
      ),
      (
        colors.tertiaryContainer,
        colors.onTertiaryContainer,
        Symbols.graphic_eq_rounded,
      ),
    ];

    Rect at(double x, double y, double width, double height) => Rect.fromCenter(
      center: center + Offset(x * size, y * size),
      width: width * size,
      height: height * size,
    );

    const tile = 0.3;
    const step = 0.165;
    final tiles = [
      at(-step, -step, tile, tile),
      at(step, -step, tile, tile),
      at(-step, step, tile, tile),
      at(step, step, tile, tile),
    ];

    return Stack(
      alignment: Alignment.center,
      children: [
        Center(
          child: SizedBox.square(
            dimension: size * _by(page, [0.8, 0.72, 0.92, 0.92]),
            child: CustomPaint(
              painter: MorphShapePainter(
                bloom: 1 - _between(page, 0, 1),
                rotation: _idle.value * 2 * pi / _lobes,
                color: Color.lerp(
                  colors.primaryContainer,
                  colors.surfaceContainerHigh,
                  _between(page, 0, 1),
                )!,
              ),
            ),
          ),
        ),
        if (_near(page, 0) > 0)
          Opacity(opacity: _near(page, 0), child: _welcome(colors, size, page)),
        if (_soon(page, 1) > 0)
          Center(
            child: Opacity(
              opacity: _soon(page, 1),
              child: CustomPaint(
                size: Size.square(size * 0.62),
                painter: IntroScanPainter(
                  scan: 0.5 - 0.5 * cos(_idle.value * 4 * pi),
                  code: colors.onSurfaceVariant,
                  accent: colors.primary,
                ),
              ),
            ),
          ),
        if (page > 1) ...[
          for (var index = 0; index < covers.length; index++)
            _record(
              colors,
              size,
              Rect.lerp(
                at(0, -0.27 + index * 0.155, 0.7, 0.13).translate(
                  (1 - Curves.easeOutBack.transform(_arrival(page, index))) *
                      size *
                      0.3,
                  0,
                ),
                tiles[index],
                mosaic,
              )!,
              covers[index],
              mosaic,
              opacity: _arrival(page, index),
              playing: index == 1 ? _soon(page, 2) : 0,
            ),
          if (mosaic > 0) _offline(colors, size, tiles[3], mosaic),
          if (_playerOpacity(page) > 0)
            _player(
              colors,
              size,
              at(0, 0.29 + (1 - _playerOpacity(page)) * 0.06, 0.76, 0.17),
              _playerOpacity(page),
            ),
          if (mosaic > 0)
            _star(
              colors,
              size,
              tiles[0].topRight,
              Curves.easeOutBack.transform(_between(page, 2.55, 2.95)),
            ),
        ],
      ],
    );
  }

  Widget _welcome(ColorScheme colors, double size, double page) {
    return Transform.scale(
      scale: 1 - 0.2 * _between(page, 0, 1),
      child: Stack(
        alignment: Alignment.center,
        children: [
          for (var ring = 0; ring < 2; ring++)
            Builder(
              builder: (context) {
                final wave = (_idle.value * 2 + ring / 2) % 1;
                return Container(
                  width: size * (0.38 + 0.22 * wave),
                  height: size * (0.38 + 0.22 * wave),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: colors.primary.withValues(alpha: 0.5 * (1 - wave)),
                      width: size * 0.008,
                    ),
                  ),
                );
              },
            ),
          Container(
            width: size * 0.34,
            height: size * 0.34,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.primary,
            ),
            child: Icon(
              Symbols.headphones_rounded,
              fill: 1,
              size: size * 0.16,
              color: colors.onPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _record(
    ColorScheme colors,
    double size,
    Rect rect,
    (Color, Color, IconData) cover,
    double mosaic, {
    required double opacity,
    required double playing,
  }) {
    final inset = size * 0.02 * (1 - mosaic);
    final coverSide = rect.height - 2 * inset;
    final text = (1 - mosaic * 2.5).clamp(0.0, 1.0);
    return Positioned.fromRect(
      rect: rect,
      child: Opacity(
        opacity: opacity,
        child: Container(
          decoration: BoxDecoration(
            color: colors.surfaceContainerLowest.withValues(alpha: 1 - mosaic),
            borderRadius: BorderRadius.circular(
              lerpDouble(WkdShape.medium, WkdShape.large, mosaic)!,
            ),
            border: Border.all(
              color: colors.primary.withValues(alpha: playing),
              width: size * 0.006,
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                left: inset,
                top: inset,
                width: lerpDouble(coverSide, rect.width, mosaic),
                bottom: inset,
                child: Container(
                  decoration: BoxDecoration(
                    color: cover.$1,
                    borderRadius: BorderRadius.circular(
                      lerpDouble(WkdShape.small, WkdShape.large, mosaic)!,
                    ),
                  ),
                  child: Icon(cover.$3, size: coverSide * 0.5, color: cover.$2),
                ),
              ),
              if (text > 0)
                Positioned(
                  left: coverSide + inset + size * 0.035,
                  top: 0,
                  bottom: 0,
                  child: Opacity(
                    opacity: text,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _bar(colors, size * 0.34, size * 0.022, 0.4),
                        SizedBox(height: size * 0.018),
                        _bar(colors, size * 0.2, size * 0.018, 0.22),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _player(ColorScheme colors, double size, Rect rect, double opacity) {
    const played = 0.42;
    return Positioned.fromRect(
      rect: rect,
      child: Opacity(
        opacity: opacity,
        child: Container(
          padding: EdgeInsets.all(size * 0.025),
          decoration: BoxDecoration(
            color: colors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(WkdShape.large),
          ),
          child: Row(
            children: [
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    for (var bar = 0; bar < _bars.length; bar++)
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: size * 0.003,
                          ),
                          child: FractionallySizedBox(
                            heightFactor: _bars[bar] * 0.7,
                            child: Container(
                              decoration: BoxDecoration(
                                color: bar / _bars.length < played
                                    ? colors.primary
                                    : colors.outlineVariant,
                                borderRadius: BorderRadius.circular(
                                  WkdShape.full,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(width: size * 0.03),
              Container(
                width: size * 0.1,
                height: size * 0.1,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.primary,
                ),
                child: Icon(
                  Symbols.pause_rounded,
                  fill: 1,
                  size: size * 0.06,
                  color: colors.onPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _offline(ColorScheme colors, double size, Rect rect, double opacity) {
    final saved = _saved.value;
    return Positioned.fromRect(
      rect: rect,
      child: Opacity(
        opacity: opacity,
        child: Container(
          decoration: BoxDecoration(
            color: colors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(WkdShape.large),
          ),
          child: Center(
            child: SizedBox.square(
              dimension: rect.width * 0.5,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: saved,
                    strokeWidth: size * 0.01,
                    color: colors.primary,
                    backgroundColor: colors.outlineVariant,
                  ),
                  Icon(
                    saved < 1
                        ? Symbols.download_rounded
                        : Symbols.download_done_rounded,
                    size: rect.width * 0.26,
                    color: colors.primary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _star(ColorScheme colors, double size, Offset corner, double scale) {
    final side = size * 0.11;
    return Positioned.fromRect(
      rect: Rect.fromCenter(
        center: corner - Offset(side * 0.25, -side * 0.25),
        width: side,
        height: side,
      ),
      child: Transform.scale(
        scale: scale,
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colors.primary,
            border: Border.all(color: colors.surface, width: size * 0.008),
          ),
          child: Icon(
            Symbols.star_rounded,
            fill: 1,
            size: side * 0.55,
            color: colors.onPrimary,
          ),
        ),
      ),
    );
  }

  Widget _bar(ColorScheme colors, double width, double height, double alpha) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: colors.onSurfaceVariant.withValues(alpha: alpha),
        borderRadius: BorderRadius.circular(WkdShape.full),
      ),
    );
  }
}

/// Visibility of the scene of page [index]: 1 on its page, 0 a page away.
double _near(double page, int index) =>
    (1 - (page - index).abs()).clamp(0.0, 1.0);

/// Visibility of the scene of page [index], which fades within half a page.
double _soon(double page, int index) =>
    (1 - (page - index).abs() * 2).clamp(0.0, 1.0);

/// Progress of the record [index] gliding in on the way to the third page.
double _arrival(double page, int index) =>
    _between(page, 1.4 + index * 0.08, 1.85 + index * 0.05);

/// Visibility of the player, which shows on the third page only.
double _playerOpacity(double page) =>
    _between(page, 1.55, 1.95) * (1 - _between(page, 2.05, 2.35));

/// Progress of [page] from [from] to [to], from 0 to 1.
double _between(double page, double from, double to) =>
    ((page - from) / (to - from)).clamp(0.0, 1.0);

/// Value at [page] between the [values] of the pages.
double _by(double page, List<double> values) {
  final index = page.floor().clamp(0, values.length - 2);
  return lerpDouble(
    values[index],
    values[index + 1],
    (page - index).clamp(0.0, 1.0),
  )!;
}
