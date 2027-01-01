import 'package:material_ui/material_ui.dart';
import 'package:mml_app/theme/wkd_space.dart';

/// Row of a freshly loaded list, which glides in after a short delay
/// depending on its [index], if [play] is set. Without motion or [play] it
/// shows at once.
class ListEntrance extends StatefulWidget {
  /// Position of the row among the first rows.
  final int index;

  /// Whether the row glides in.
  final bool play;

  /// The row.
  final Widget child;

  /// Initializes the entrance.
  const ListEntrance({
    super.key,
    required this.index,
    required this.play,
    required this.child,
  });

  @override
  State<ListEntrance> createState() => _ListEntranceState();
}

class _ListEntranceState extends State<ListEntrance>
    with SingleTickerProviderStateMixin {
  static const int _glide = 550;

  static const int _stagger = 45;

  // the delay is the start of the curve, so no timer waits for it
  late final int _delay = _stagger * widget.index;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: _delay + _glide),
    value: widget.play ? 0 : 1,
  );

  late final Animation<double> _curve = CurvedAnimation(
    parent: _controller,
    curve: Interval(_delay / (_delay + _glide), 1, curve: Curves.easeOutCubic),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else if (_controller.isDismissed) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _curve,
      child: AnimatedBuilder(
        animation: _curve,
        builder: (context, child) => Transform.translate(
          offset: Offset(0, (1 - _curve.value) * WkdSpace.s4),
          child: child,
        ),
        child: widget.child,
      ),
    );
  }
}
