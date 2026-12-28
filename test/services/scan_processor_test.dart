import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:ratpdf/features/scanner/services/scan_processor.dart';

void main() {
  test('normalize limits the size', () async {
    final output = img.decodeJpg(
      await ScanProcessor.normalize(
        img.encodeJpg(img.Image(width: 3000, height: 1500)),
      ),
    )!;
    expect((output.width, output.height), (2200, 1100));
  });

  test('process straightens the page and removes the shadow', () async {
    // Grey paper that gets darker to the right, on a black table, with ink.
    final photo = img.Image(width: 600, height: 800);
    for (final pixel in photo) {
      final onPaper =
          pixel.x >= 60 && pixel.x < 540 && pixel.y >= 80 && pixel.y < 720;
      final ink =
          pixel.y > 380 && pixel.y < 392 && pixel.x > 150 && pixel.x < 450;
      final value = !onPaper ? 0 : (ink ? 25 : 220 - pixel.x ~/ 6);
      pixel.setRgb(value, value, value);
    }
    const corners = PageCorners(
      Offset(0.11, 0.11),
      Offset(0.89, 0.11),
      Offset(0.89, 0.89),
      Offset(0.11, 0.89),
    );
    final page = img.decodeJpg(
      await ScanProcessor.process(
        img.encodeJpg(photo, quality: 95),
        corners,
        ScanFilter.blackAndWhite,
      ),
    )!;

    expect(page.width, closeTo(468, 4));
    expect(page.height, closeTo(623, 4));
    expect(page.getPixel(20, 60).r, greaterThan(235));
    expect(
        page.getPixel(page.width - 20, page.height - 60).r, greaterThan(235));
    expect(
        page.getPixel(page.width ~/ 2, page.height ~/ 2 - 14).r, lessThan(60));
  });

  test('folded outlines are detected', () {
    expect(PageCorners.inset.isConvex, isTrue);
    expect(
      PageCorners.inset.withPoint(0, const Offset(0.95, 0.95)).isConvex,
      isFalse,
    );
  });
}
