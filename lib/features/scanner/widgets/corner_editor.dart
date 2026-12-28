import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../core/widgets/immediate_drag.dart';
import '../services/scan_processor.dart';

/// Photo with four draggable corner handles.
class CornerEditor extends StatefulWidget {
  const CornerEditor({
    super.key,
    required this.photo,
    required this.corners,
    required this.onChanged,
  });

  final Uint8List photo;
  final PageCorners corners;
  final ValueChanged<PageCorners> onChanged;

  @override
  State<CornerEditor> createState() => _CornerEditorState();
}

class _CornerEditorState extends State<CornerEditor> {
  final _imageKey = GlobalKey();
  int? _active;

  Size get _size =>
      (_imageKey.currentContext?.findRenderObject() as RenderBox?)?.size ??
      Size.zero;

  void _begin(Offset position) {
    final size = _size;
    if (size.isEmpty) return;
    // Take the closest handle, so a small target is easy to grab.
    var closest = 0;
    var distance = double.infinity;
    for (final (index, corner) in widget.corners.points.indexed) {
      final d = (corner.scale(size.width, size.height) - position).distance;
      if (d < distance) {
        distance = d;
        closest = index;
      }
    }
    _active = distance < 72 ? closest : null;
  }

  void _move(Offset _, Offset delta) {
    final active = _active;
    if (active == null) return;
    final size = _size;
    final moved = widget.corners.points[active] +
        delta.scale(1 / size.width, 1 / size.height);
    widget.onChanged(
      widget.corners.withPoint(
        active,
        Offset(moved.dx.clamp(0, 1), moved.dy.clamp(0, 1)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ImmediateDrag(
        onStart: _begin,
        onMove: _move,
        child: CustomPaint(
          foregroundPainter: _OutlinePainter(
            widget.corners,
            Theme.of(context).colorScheme.primary,
          ),
          child: Image.memory(widget.photo, key: _imageKey),
        ),
      ),
    );
  }
}

class _OutlinePainter extends CustomPainter {
  const _OutlinePainter(this.corners, this.color);

  final PageCorners corners;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final points = [
      for (final corner in corners.points)
        corner.scale(size.width, size.height),
    ];
    final outline = Path()..addPolygon(points, true);
    canvas
      ..drawPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(Offset.zero & size)
          ..addPath(outline, Offset.zero),
        Paint()..color = Colors.black38,
      )
      ..drawPath(
        outline,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
    for (final point in points) {
      canvas
        ..drawCircle(point, 13, Paint()..color = Colors.white)
        ..drawCircle(point, 9, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(_OutlinePainter old) =>
      old.corners != corners || old.color != color;
}
