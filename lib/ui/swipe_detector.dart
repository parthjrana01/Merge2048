import 'package:material_ui/material_ui.dart';

import '../engine/game_engine.dart';

/// Turns a drag gesture into a single [Direction].
///
/// We add up the drag distance and decide on release, using the dominant
/// axis. This works for slow drags too (unlike relying on fling velocity).
class SwipeDetector extends StatefulWidget {
  const SwipeDetector({super.key, required this.onSwipe, required this.child});

  final ValueChanged<Direction> onSwipe;
  final Widget child;

  @override
  State<SwipeDetector> createState() => _SwipeDetectorState();
}

class _SwipeDetectorState extends State<SwipeDetector> {
  static const _minDistance = 24.0;
  Offset _drag = Offset.zero;

  void _onPanEnd(DragEndDetails _) {
    final d = _drag;
    _drag = Offset.zero;
    if (d.distance < _minDistance) return;

    if (d.dx.abs() > d.dy.abs()) {
      widget.onSwipe(d.dx > 0 ? Direction.right : Direction.left);
    } else {
      widget.onSwipe(d.dy > 0 ? Direction.down : Direction.up);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanStart: (_) => _drag = Offset.zero,
      onPanUpdate: (details) => _drag += details.delta,
      onPanEnd: _onPanEnd,
      child: widget.child,
    );
  }
}
