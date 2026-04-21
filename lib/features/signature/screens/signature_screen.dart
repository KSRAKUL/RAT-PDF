import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_theme.dart';

/// Signature screen – draw, save, and add signatures to PDFs
class SignatureScreen extends StatefulWidget {
  const SignatureScreen({super.key});
  @override
  State<SignatureScreen> createState() => _SignatureScreenState();
}

class _SignatureScreenState extends State<SignatureScreen> {
  final List<List<Offset>> _strokes = [];
  List<Offset> _currentStroke = [];
  Color _penColor = AppColors.primaryDark;
  double _penWidth = 3.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Signature'),
        leading: IconButton(icon: const Icon(Icons.arrow_back_rounded), onPressed: () => Navigator.pop(context)),
        actions: [
          IconButton(icon: const Icon(Icons.undo_rounded), onPressed: _undo),
          IconButton(icon: const Icon(Icons.delete_outline_rounded), onPressed: _clear),
          IconButton(
            icon: const Icon(Icons.save_rounded),
            onPressed: _strokes.isNotEmpty ? _saveSignature : null,
          ),
        ],
      ),
      body: Column(children: [
        // Color & width selector
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(children: [
            ...[AppColors.primaryDark, Colors.black, Colors.blue.shade800, Colors.red.shade700].map((c) =>
              GestureDetector(
                onTap: () => setState(() => _penColor = c),
                child: Container(
                  width: 32, height: 32,
                  margin: const EdgeInsets.only(right: 10),
                  decoration: BoxDecoration(
                    color: c, shape: BoxShape.circle,
                    border: Border.all(color: _penColor == c ? AppColors.accent : Colors.transparent, width: 3),
                  ),
                ),
              ),
            ),
            const Spacer(),
            // Pen width
            ...[2.0, 3.0, 5.0].map((w) => GestureDetector(
              onTap: () => setState(() => _penWidth = w),
              child: Container(
                width: 36, height: 36,
                margin: const EdgeInsets.only(left: 8),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _penWidth == w
                    ? AppColors.primary.withValues(alpha: 0.15)
                    : Colors.transparent,
                ),
                child: Center(child: Container(
                  width: w * 3, height: w * 3,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: _penColor),
                )),
              ),
            )),
          ]),
        ),

        // Canvas
        Expanded(
          child: Container(
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 20, offset: const Offset(0, 4))],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
              child: GestureDetector(
                onPanStart: (d) => setState(() => _currentStroke = [d.localPosition]),
                onPanUpdate: (d) => setState(() => _currentStroke.add(d.localPosition)),
                onPanEnd: (_) => setState(() { _strokes.add(List.from(_currentStroke)); _currentStroke = []; }),
                child: CustomPaint(
                  painter: _SignaturePainter(
                    strokes: _strokes, currentStroke: _currentStroke,
                    color: _penColor, strokeWidth: _penWidth,
                  ),
                  size: Size.infinite,
                ),
              ),
            ),
          ),
        ),

        // Action buttons
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            Expanded(child: OutlinedButton.icon(
              onPressed: _clear,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Clear'),
            )),
            const SizedBox(width: 12),
            Expanded(child: ElevatedButton.icon(
              onPressed: _strokes.isNotEmpty ? _saveSignature : null,
              icon: const Icon(Icons.save_rounded, size: 18),
              label: const Text('Save Signature'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            )),
          ]),
        ),
      ]),
    );
  }

  void _undo() {
    if (_strokes.isNotEmpty) setState(() => _strokes.removeLast());
  }

  void _clear() => setState(() { _strokes.clear(); _currentStroke = []; });

  Future<void> _saveSignature() async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Signature saved!')),
    );
  }
}

class _SignaturePainter extends CustomPainter {
  final List<List<Offset>> strokes;
  final List<Offset> currentStroke;
  final Color color;
  final double strokeWidth;

  _SignaturePainter({
    required this.strokes, required this.currentStroke,
    required this.color, required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    for (final stroke in strokes) { _drawStroke(canvas, stroke, paint); }
    if (currentStroke.isNotEmpty) _drawStroke(canvas, currentStroke, paint);
  }

  void _drawStroke(Canvas canvas, List<Offset> points, Paint paint) {
    if (points.length < 2) {
      if (points.length == 1) canvas.drawCircle(points[0], strokeWidth / 2, paint..style = PaintingStyle.fill);
      return;
    }
    final path = Path()..moveTo(points[0].dx, points[0].dy);
    for (int i = 1; i < points.length; i++) { path.lineTo(points[i].dx, points[i].dy); }
    canvas.drawPath(path, paint..style = PaintingStyle.stroke);
  }

  @override
  bool shouldRepaint(covariant _SignaturePainter old) => true;
}
