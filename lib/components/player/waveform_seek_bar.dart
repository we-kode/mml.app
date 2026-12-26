import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/player/waveform_painter.dart';
import 'package:mml_app/theme/wkd_motion.dart';
import 'package:mml_app/theme/wkd_space.dart';

/// Seek bar drawn as waveform of the loudness [peaks] of a record. The played
/// part blends from the primary to the tertiary color, the rest is drawn in
/// the outline variant color, so the progress stands out clearly.
///
/// The played position stays in the middle and the waveform moves along to
/// the left, with at most [secondsPerBar] per bar. While [playing], it moves
/// on evenly with the [speed] between the reported positions, one device
/// pixel at a time. A horizontal drag moves the waveform and seeks to the
/// time, which ends up in the middle; a tap seeks to the touched time.
class WaveformSeekBar extends StatefulWidget {
  /// Loudness of equally long parts of the record from 0 to 255.
  final List<int> peaks;

  /// Played position in milliseconds.
  final double value;

  /// Duration of the record in milliseconds.
  final double max;

  /// Called when the user starts to drag.
  final VoidCallback? onChangeStart;

  /// Called with the position while the user drags.
  final ValueChanged<double> onChanged;

  /// Called with the position, at which the user stops.
  final ValueChanged<double> onChangeEnd;

  /// Text read by screen readers for the [value].
  final String? semanticValue;

  /// Whether the record plays on, so the position moves on between the
  /// reported [value]s.
  final bool playing;

  /// Speed of the playback, 1 for the normal speed.
  final double speed;

  /// Initializes the seek bar.
  const WaveformSeekBar({
    super.key,
    required this.peaks,
    required this.value,
    required this.max,
    required this.onChanged,
    required this.onChangeEnd,
    this.onChangeStart,
    this.semanticValue,
    this.playing = false,
    this.speed = 1,
  });

  /// Height of the waveform (4rem).
  static const double height = WkdSpace.s16;

  /// Seconds of the record shown by one bar at most, as many as the server
  /// measures per peak; a record gets a little less per bar, so its bars
  /// fill whole parts.
  static const int secondsPerBar = 2;

  static final Stopwatch _stopwatch = Stopwatch()..start();

  /// Returns the time, which moves the position on while playing.
  @visibleForTesting
  static Duration Function() elapsed = () => _stopwatch.elapsed;

  @override
  State<WaveformSeekBar> createState() => _WaveformSeekBarState();
}

class _WaveformSeekBarState extends State<WaveformSeekBar> {
  static const double _step = 0.05;

  static const int _partBars = 32;

  final ScrollController _scroll = ScrollController();

  double _drag = 0;

  bool _dragging = false;

  // whether the waveform was moved to the played position once
  bool _placed = false;

  @override
  void dispose() {
    _ticker?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  double get _progress =>
      widget.max > 0 ? (_played() / widget.max).clamp(0.0, 1.0) : 0.0;

  // the last known position, the shown one at a time and its rate
  double? _known;

  double _from = 0;

  Duration _fromAt = Duration.zero;

  double _rate = 0;

  // a position, that is not reported again, moves on at most that far
  static const Duration _ahead = Duration(milliseconds: 1500);

  // a smaller difference to a reported position is caught up evenly within
  // a second instead of a jump
  static const double _catchUp = 1500;

  bool get _running => widget.playing && !_dragging;

  double _shownAt(Duration now) =>
      _from + (now - _fromAt).inMicroseconds / 1000 * _rate;

  // the position from the last known one and the time since, while playing
  double _played() {
    final known = _dragging ? _drag : _sought ?? widget.value;
    final now = WaveformSeekBar.elapsed();
    if (!_running) {
      _known = known;
      _from = known;
      _fromAt = now;
      _rate = 0;
      return known;
    }

    if (known != _known || _rate == 0) {
      final shown = _shownAt(now);
      final difference = known - shown;
      _from = shown;
      _fromAt = now;
      _rate = widget.speed + difference / 1000;
      if (_known == null || difference.abs() > _catchUp || _rate <= 0) {
        _from = known;
        _rate = widget.speed;
      }
      _known = known;
    }

    return min(
      _shownAt(now),
      min(known + _ahead.inMilliseconds * widget.speed, widget.max),
    );
  }

  // the chosen position stays shown, until the player reached it, so the
  // played part does not jump back, while a long record is still loading
  double? _sought;

  DateTime? _soughtAt;

  static const Duration _soughtFor = Duration(seconds: 3);

  /// Distance in milliseconds, from which the player counts as arrived.
  static const double _reached = 2000;

  void _end(double position) {
    setState(() {
      _sought = position;
      _soughtAt = DateTime.now();
    });
    widget.onChangeEnd(position);
  }

  @override
  void didUpdateWidget(WaveformSeekBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final sought = _sought;
    if (sought != null &&
        ((widget.value - sought).abs() < min(_reached, widget.max * 0.02) ||
            DateTime.now().difference(_soughtAt!) > _soughtFor)) {
      _sought = null;
    }
  }

  void _seekBy(double share) {
    final target = (widget.value + share * widget.max).clamp(0.0, widget.max);
    _end(target);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      slider: true,
      value: widget.semanticValue,
      onIncrease: () => _seekBy(_step),
      onDecrease: () => _seekBy(-_step),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: WkdSpace.s6),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final bars = (widget.max / 1000 / WaveformSeekBar.secondsPerBar)
                .ceil();
            // whole parts, so every part is equally wide
            return _scrolled(
              context,
              scheme,
              constraints.maxWidth,
              max(1, (bars / _partBars).ceil()) * _partBars,
            );
          },
        ),
      ),
    );
  }

  // parts of a few bars side by side, so only the visible ones are painted
  Widget _scrolled(
    BuildContext context,
    ColorScheme scheme,
    double width,
    int bars,
  ) {
    final total = bars * WaveformPainter.slot;
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _follow(context, width, total),
    );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapUp: (details) =>
          _end(_at(_offset + details.localPosition.dx - width / 2, total)),
      onHorizontalDragStart: (_) {
        widget.onChangeStart?.call();
        setState(() {
          _dragging = true;
          _drag = _at(_offset, total);
        });
      },
      onHorizontalDragUpdate: (details) => _dragBy(details.delta.dx, total),
      onHorizontalDragEnd: (_) => _dragEnd(),
      onHorizontalDragCancel: _dragEnd,
      child: SizedBox(
        height: WaveformSeekBar.height,
        child: ListView.builder(
          controller: _scroll,
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          // the start and the end of the waveform reach the middle
          padding: EdgeInsets.symmetric(horizontal: width / 2),
          itemCount: bars ~/ _partBars,
          itemExtent: _partBars * WaveformPainter.slot,
          itemBuilder: (context, index) {
            final first = index * _partBars;
            // the played part ends exactly in the middle
            return RepaintBoundary(
              child: ListenableBuilder(
                listenable: _scroll,
                builder: (context, _) => CustomPaint(
                  size: Size(
                    _partBars * WaveformPainter.slot,
                    WaveformSeekBar.height,
                  ),
                  painter: _painter(
                    scheme,
                    progress: _scroll.hasClients
                        ? (_scroll.offset / total).clamp(0.0, 1.0)
                        : _progress,
                    count: bars,
                    first: first,
                    last: first + _partBars,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  WaveformPainter _painter(
    ColorScheme scheme, {
    required double progress,
    int? count,
    int first = 0,
    int? last,
  }) => WaveformPainter(
    peaks: widget.peaks,
    progress: progress,
    played: scheme.primary,
    playedEnd: scheme.tertiary,
    rest: scheme.outlineVariant,
    count: count,
    first: first,
    last: last,
  );

  double get _offset => _scroll.hasClients ? _scroll.offset : 0.0;

  // time at the given distance from the start of the waveform
  double _at(double offset, double total) =>
      (offset / total).clamp(0.0, 1.0) * widget.max;

  // the waveform follows the finger, the time in the middle is sought
  void _dragBy(double delta, double total) {
    if (!_scroll.hasClients) {
      return;
    }

    _scroll.jumpTo((_scroll.offset - delta).clamp(0.0, total));
    _drag = _at(_scroll.offset, total);
    widget.onChanged(_drag);
  }

  void _dragEnd() {
    if (_dragging) {
      setState(() => _dragging = false);
      _end(_drag);
    }
  }

  Timer? _ticker;

  double _pixelRatio = 1;

  double _total = 1;

  // how long to wait, when the waveform does not move on by itself
  static const Duration _idle = Duration(milliseconds: 100);

  // keeps the played position in the middle: a jump to another time glides
  // there, while playing the waveform moves on by one device pixel at a
  // time, so only as many frames are drawn as it visibly moves
  void _follow(BuildContext context, double width, double total) {
    if (!mounted || !_scroll.hasClients) {
      return;
    }

    _pixelRatio = MediaQuery.devicePixelRatioOf(context);
    _total = total;
    if (!_dragging) {
      final target = _progress * total;
      if (_placed &&
          (target - _scroll.offset).abs() > width / 4 &&
          !MediaQuery.disableAnimationsOf(context)) {
        _scroll.animateTo(
          target,
          duration: WkdMotion.medium,
          curve: WkdMotion.change,
        );
      } else {
        _moveTo(target);
      }
      _placed = true;
    }
    _scheduleTick();
  }

  // the next step comes, when the waveform reaches the next device pixel,
  // so every step takes the same time
  void _scheduleTick() {
    _ticker?.cancel();
    _ticker = null;
    if (!mounted || !_running || widget.max <= 0) {
      return;
    }

    final played = _played();
    // ahead of the last known position, the waveform waits for the next
    final waits = _shownAt(WaveformSeekBar.elapsed()) > played + 1;
    final pixels = played / widget.max * _total * _pixelRatio;
    final perMillisecond = _rate * _total / widget.max * _pixelRatio;
    final wait = perMillisecond > 0 && !waits
        ? Duration(
            microseconds: max(
              1000,
              ((pixels.floor() + 1 - pixels) / perMillisecond * 1000).ceil(),
            ),
          )
        : _idle;
    _ticker = Timer(wait > _idle * 10 ? _idle : wait, _onTick);
  }

  void _onTick() {
    if (!mounted || !_scroll.hasClients) {
      return;
    }

    if (!_dragging && !_scroll.position.isScrollingNotifier.value) {
      _moveTo(_progress * _total);
    }
    _scheduleTick();
  }

  // moves to the device pixel, which the offset reached
  void _moveTo(double offset) {
    final pixel = (offset * _pixelRatio + 0.001).floor() / _pixelRatio;
    if (pixel != _scroll.offset) {
      _scroll.jumpTo(pixel);
    }
  }
}
