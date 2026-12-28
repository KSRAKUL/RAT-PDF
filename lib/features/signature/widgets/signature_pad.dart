import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../core/widgets/immediate_drag.dart';

/// One continuous line with the colour and width it was drawn with.
class SignatureStroke {
  SignatureStroke(this.color, this.width, Offset start) : points = [start];

  final Color color;
  final double width;
  final List<Offset> points;
}

/// Strokes of a signature, and their export as a transparent PNG.
class SignatureController extends ChangeNotifier {
  final List<SignatureStroke> _strokes = [];

  Color color = const Color(0xFF14213D);
  double width = 3.5;

  bool get isEmpty => _strokes.isEmpty;

  void begin(Offset point) {
    _strokes.add(SignatureStroke(color, width, point));
    notifyListeners();
  }

  void extend(Offset point) {
    _strokes.last.points.add(point);
    notifyListeners();
  }

  void undo() {
    if (_strokes.isNotEmpty) _strokes.removeLast();
    notifyListeners();
  }

  void clear() {
    _strokes.clear();
    notifyListeners();
  }

  void paint(Canvas canvas) {
    for (final stroke in _strokes) {
      final paint = Paint()
        ..color = stroke.color
        ..strokeWidth = stroke.width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;
      final points = stroke.points;
      if (points.length == 1) {
        canvas.drawCircle(
          points.first,
          stroke.width / 2,
          paint..style = PaintingStyle.fill,
        );
        continue;
      }
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (var i = 1; i < points.length - 1; i++) {
        final middle = (points[i] + points[i + 1]) / 2;
        path.quadraticBezierTo(
          points[i].dx,
          points[i].dy,
          middle.dx,
          middle.dy,
        );
      }
      path.lineTo(points.last.dx, points.last.dy);
      canvas.drawPath(path, paint);
    }
  }

  /// PNG cropped to the drawing, with a transparent background.
  Future<Uint8List> toPng() async {
    const scale = 3.0;
    final points = _strokes.expand((stroke) => stroke.points);
    var bounds = Rect.fromCircle(center: points.first, radius: 1);
    for (final point in points) {
      bounds =
          bounds.expandToInclude(Rect.fromCircle(center: point, radius: 1));
    }
    bounds = bounds.inflate(8);

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)
      ..scale(scale)
      ..translate(-bounds.left, -bounds.top);
    paint(canvas);
    final picture = recorder.endRecording();
    final image = await picture.toImage(
      (bounds.width * scale).ceil(),
      (bounds.height * scale).ceil(),
    );
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    picture.dispose();
    return data!.buffer.asUint8List();
  }
}

/// White area to sign on.
class SignaturePad extends StatelessWidget {
  const SignaturePad({super.key, required this.controller});

  final SignatureController controller;

  @override
  Widget build(BuildContext context) {
    return Card(
      // Paper stays white in both themes because PDF pages are white.
      color: Colors.white,
      child: ImmediateDrag(
        onStart: controller.begin,
        onMove: (position, _) => controller.extend(position),
        child: CustomPaint(
          painter: _StrokePainter(controller),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _StrokePainter extends CustomPainter {
  _StrokePainter(this.controller) : super(repaint: controller);

  final SignatureController controller;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..drawLine(
        Offset(24, size.height * 0.75),
        Offset(size.width - 24, size.height * 0.75),
        Paint()..color = const Color(0xFFD5DAE1),
      )
      ..clipRect(Offset.zero & size);
    controller.paint(canvas);
  }

  @override
  bool shouldRepaint(_StrokePainter old) => old.controller != controller;
}
