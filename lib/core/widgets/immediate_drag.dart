import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// Reports a one-finger drag from the first touch.
///
/// A normal pan gesture waits until the finger has moved some distance and can
/// lose to a scrolling parent, which makes small, precise moves impossible.
class ImmediateDrag extends StatefulWidget {
  const ImmediateDrag({
    super.key,
    required this.child,
    required this.onMove,
    this.onStart,
  });

  final Widget child;
  final void Function(Offset position)? onStart;
  final void Function(Offset position, Offset delta) onMove;

  @override
  State<ImmediateDrag> createState() => _ImmediateDragState();
}

class _ImmediateDragState extends State<ImmediateDrag> {
  int? _pointer;

  void _release(PointerEvent event) {
    if (event.pointer == _pointer) _pointer = null;
  }

  @override
  Widget build(BuildContext context) {
    return RawGestureDetector(
      behavior: HitTestBehavior.opaque,
      gestures: {
        EagerGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<EagerGestureRecognizer>(
          EagerGestureRecognizer.new,
          (_) {},
        ),
      },
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (event) {
          if (_pointer != null) return;
          _pointer = event.pointer;
          widget.onStart?.call(event.localPosition);
        },
        onPointerMove: (event) {
          if (event.pointer == _pointer) {
            widget.onMove(event.localPosition, event.localDelta);
          }
        },
        onPointerUp: _release,
        onPointerCancel: _release,
        child: widget.child,
      ),
    );
  }
}
