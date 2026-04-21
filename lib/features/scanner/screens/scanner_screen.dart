import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

/// ProScan-style scanner screen — dark camera UI with mode tabs
class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  int _selectedMode = 2; // 0=Book, 1=ID Card, 2=Document, 3=Business Card, 4=Whiteboard
  bool _flashOn = false;

  final _modes = ['Book', 'ID Card', 'Document', 'Business Card', 'Whiteboard'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scannerBg,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_rounded,
                        color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Spacer(),
                  // Toolbar icons
                  IconButton(
                    icon: const Icon(Icons.bookmark_border_rounded,
                        color: Colors.white, size: 22),
                    onPressed: () {},
                  ),
                  IconButton(
                    icon: const Icon(Icons.auto_fix_high_rounded,
                        color: Colors.white, size: 22),
                    onPressed: () {},
                  ),
                  IconButton(
                    icon: Icon(
                      _flashOn
                          ? Icons.flash_on_rounded
                          : Icons.flash_off_rounded,
                      color: _flashOn ? AppColors.warning : Colors.white,
                      size: 22,
                    ),
                    onPressed: () => setState(() => _flashOn = !_flashOn),
                  ),
                  IconButton(
                    icon: const Icon(Icons.settings_rounded,
                        color: Colors.white, size: 22),
                    onPressed: () {},
                  ),
                ],
              ),
            ),

            // Camera preview area
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.black45,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Stack(
                  children: [
                    // Placeholder camera view
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.document_scanner_rounded,
                              size: 56,
                              color: Colors.white.withValues(alpha: 0.2)),
                          const SizedBox(height: 12),
                          Text('Camera preview here',
                              style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.4),
                                  fontSize: 14)),
                          const SizedBox(height: 4),
                          Text('Point at a document to scan',
                              style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.25),
                                  fontSize: 12)),
                        ],
                      ),
                    ),

                    // Blue corner markers
                    ..._buildCornerMarkers(),
                  ],
                ),
              ),
            ),

            // Mode tabs
            Container(
              height: 42,
              margin: const EdgeInsets.symmetric(horizontal: 16),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _modes.length,
                itemBuilder: (context, index) {
                  final isSelected = index == _selectedMode;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedMode = index),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: isSelected
                            ? AppColors.accent.withValues(alpha: 0.15)
                            : Colors.transparent,
                      ),
                      child: Center(
                        child: Text(
                          _modes[index],
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: isSelected
                                ? AppColors.accent
                                : Colors.white.withValues(alpha: 0.5),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 16),

            // Camera controls
            Padding(
              padding: const EdgeInsets.fromLTRB(40, 0, 40, 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Gallery
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: AppColors.scannerToolbar,
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.1)),
                    ),
                    child: const Icon(Icons.photo_library_rounded,
                        color: Colors.white70, size: 22),
                  ),

                  // Shutter button
                  GestureDetector(
                    onTap: () {
                      // Capture
                    },
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                      ),
                      child: Container(
                        margin: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),

                  // Last capture preview
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: AppColors.scannerToolbar,
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.1)),
                    ),
                    child: const Icon(Icons.crop_original_rounded,
                        color: Colors.white70, size: 22),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildCornerMarkers() {
    const markerSize = 30.0;
    const markerThickness = 3.0;
    const inset = 24.0;
    const color = AppColors.scannerMarker;

    return [
      // Top-left
      Positioned(
        top: inset,
        left: inset,
        child: _cornerMarker(color, markerSize, markerThickness,
            topLeft: true),
      ),
      // Top-right
      Positioned(
        top: inset,
        right: inset,
        child: _cornerMarker(color, markerSize, markerThickness,
            topRight: true),
      ),
      // Bottom-left
      Positioned(
        bottom: inset,
        left: inset,
        child: _cornerMarker(color, markerSize, markerThickness,
            bottomLeft: true),
      ),
      // Bottom-right
      Positioned(
        bottom: inset,
        right: inset,
        child: _cornerMarker(color, markerSize, markerThickness,
            bottomRight: true),
      ),
    ];
  }

  Widget _cornerMarker(Color color, double size, double thickness,
      {bool topLeft = false,
      bool topRight = false,
      bool bottomLeft = false,
      bool bottomRight = false}) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _CornerPainter(
          color: color,
          thickness: thickness,
          topLeft: topLeft,
          topRight: topRight,
          bottomLeft: bottomLeft,
          bottomRight: bottomRight,
        ),
      ),
    );
  }
}

class _CornerPainter extends CustomPainter {
  final Color color;
  final double thickness;
  final bool topLeft, topRight, bottomLeft, bottomRight;

  _CornerPainter({
    required this.color,
    required this.thickness,
    this.topLeft = false,
    this.topRight = false,
    this.bottomLeft = false,
    this.bottomRight = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = thickness
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    if (topLeft) {
      canvas.drawLine(Offset(0, 0), Offset(size.width, 0), paint);
      canvas.drawLine(Offset(0, 0), Offset(0, size.height), paint);
    }
    if (topRight) {
      canvas.drawLine(Offset(0, 0), Offset(size.width, 0), paint);
      canvas.drawLine(
          Offset(size.width, 0), Offset(size.width, size.height), paint);
    }
    if (bottomLeft) {
      canvas.drawLine(Offset(0, size.height), Offset(size.width, size.height),
          paint);
      canvas.drawLine(Offset(0, 0), Offset(0, size.height), paint);
    }
    if (bottomRight) {
      canvas.drawLine(Offset(0, size.height), Offset(size.width, size.height),
          paint);
      canvas.drawLine(
          Offset(size.width, 0), Offset(size.width, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _CornerPainter old) => false;
}
