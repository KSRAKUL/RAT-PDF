import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' show Offset;

import 'package:image/image.dart' as img;

import '../../../core/errors/app_exception.dart';

enum ScanFilter {
  original('Original'),
  enhanced('Enhanced'),
  blackAndWhite('Black & white');

  const ScanFilter(this.label);

  final String label;
}

/// Page corners as fractions of the photo, clockwise from the top left.
class PageCorners {
  const PageCorners(
    this.topLeft,
    this.topRight,
    this.bottomRight,
    this.bottomLeft,
  );

  static const inset = PageCorners(
    Offset(0.06, 0.06),
    Offset(0.94, 0.06),
    Offset(0.94, 0.94),
    Offset(0.06, 0.94),
  );

  final Offset topLeft;
  final Offset topRight;
  final Offset bottomRight;
  final Offset bottomLeft;

  List<Offset> get points => [topLeft, topRight, bottomRight, bottomLeft];

  PageCorners withPoint(int index, Offset value) {
    final updated = points..[index] = value;
    return PageCorners(updated[0], updated[1], updated[2], updated[3]);
  }

  /// False when the outline is folded or almost flat.
  bool get isConvex {
    final corners = points;
    for (var i = 0; i < 4; i++) {
      final a = corners[i];
      final b = corners[(i + 1) % 4] - a;
      final c = corners[(i + 2) % 4] - corners[(i + 1) % 4];
      if (b.dx * c.dy - b.dy * c.dx < 0.005) return false;
    }
    return true;
  }
}

/// Image processing for scanned pages, on a background isolate.
abstract final class ScanProcessor {
  static const _maxSide = 2200;

  /// Applies the camera orientation and limits the size, so later steps work
  /// on an upright JPEG.
  static Future<Uint8List> normalize(Uint8List photo) => Isolate.run(() {
        final decoded = img.decodeImage(photo);
        if (decoded == null) {
          throw const AppException('This image cannot be read');
        }
        var image = img.bakeOrientation(decoded);
        if (max(image.width, image.height) > _maxSide) {
          image = image.width > image.height
              ? img.copyResize(image,
                  width: _maxSide, interpolation: img.Interpolation.average)
              : img.copyResize(image,
                  height: _maxSide, interpolation: img.Interpolation.average);
        }
        return img.encodeJpg(image, quality: 92);
      });

  /// Straightens the area inside [corners] and applies [filter].
  static Future<Uint8List> process(
    Uint8List photo,
    PageCorners corners,
    ScanFilter filter,
  ) =>
      Isolate.run(() {
        final source = img.decodeImage(photo);
        if (source == null) {
          throw const AppException('This image cannot be read');
        }
        final page = _straighten(source.convert(numChannels: 3), corners);
        if (filter != ScanFilter.original) {
          _whitenPaper(page, grey: filter == ScanFilter.blackAndWhite);
        }
        return img.encodeJpg(page, quality: 88);
      });

  static img.Image _straighten(img.Image source, PageCorners corners) {
    final points = [
      for (final c in corners.points)
        Point(c.dx * (source.width - 1), c.dy * (source.height - 1)),
    ];
    final [tl, tr, br, bl] = points;
    final width = max(tl.distanceTo(tr), bl.distanceTo(br)).round();
    final height = max(tl.distanceTo(bl), tr.distanceTo(br)).round();
    if (width < 16 || height < 16) {
      throw const AppException('The selected area is too small');
    }

    // Projective transform from the unit square to the four corners.
    final dx1 = tr.x - br.x, dx2 = bl.x - br.x;
    final dy1 = tr.y - br.y, dy2 = bl.y - br.y;
    final sx = tl.x - tr.x + br.x - bl.x;
    final sy = tl.y - tr.y + br.y - bl.y;
    final det = dx1 * dy2 - dx2 * dy1;
    final g = (sx * dy2 - dx2 * sy) / det;
    final h = (dx1 * sy - sx * dy1) / det;
    final a = tr.x - tl.x + g * tr.x, b = bl.x - tl.x + h * bl.x;
    final d = tr.y - tl.y + g * tr.y, e = bl.y - tl.y + h * bl.y;

    final from = source.toUint8List();
    final to = Uint8List(width * height * 3);
    final stride = source.width * 3;
    var out = 0;
    for (var row = 0; row < height; row++) {
      final v = row / (height - 1);
      for (var column = 0; column < width; column++) {
        final u = column / (width - 1);
        final w = g * u + h * v + 1;
        final x = ((a * u + b * v + tl.x) / w).clamp(0, source.width - 1.001);
        final y = ((d * u + e * v + tl.y) / w).clamp(0, source.height - 1.001);
        final x0 = x.floor(), y0 = y.floor();
        final fx = x - x0, fy = y - y0;
        final i = y0 * stride + x0 * 3;
        for (var channel = 0; channel < 3; channel++) {
          final top = from[i + channel] * (1 - fx) + from[i + channel + 3] * fx;
          final bottom = from[i + channel + stride] * (1 - fx) +
              from[i + channel + stride + 3] * fx;
          to[out++] = (top * (1 - fy) + bottom * fy).round();
        }
      }
    }
    return img.Image.fromBytes(
      width: width,
      height: height,
      bytes: to.buffer,
      numChannels: 3,
    );
  }

  /// Divides by the local paper brightness, which removes shadows, then
  /// stretches the contrast.
  static void _whitenPaper(img.Image page, {required bool grey}) {
    final small = img.gaussianBlur(
      _brightest(page, max(8, max(page.width, page.height) ~/ 80)),
      radius: 2,
    );
    final data = page.toUint8List();
    final paper = small.toUint8List();
    final scaleX = (small.width - 1) / page.width;
    final scaleY = (small.height - 1) / page.height;
    var i = 0;
    for (var y = 0; y < page.height; y++) {
      final py = y * scaleY;
      final y0 = py.floor();
      final fy = py - y0;
      for (var x = 0; x < page.width; x++, i += 3) {
        final px = x * scaleX;
        final x0 = px.floor();
        final fx = px - x0;
        final p0 = (y0 * small.width + x0) * 3;
        final p1 = p0 + (y0 + 1 < small.height ? small.width * 3 : 0);
        final right = x0 + 1 < small.width ? 3 : 0;
        var luminance = 0.0;
        for (var c = 0; c < 3; c++) {
          final background =
              (paper[p0 + c] * (1 - fx) + paper[p0 + c + right] * fx) *
                      (1 - fy) +
                  (paper[p1 + c] * (1 - fx) + paper[p1 + c + right] * fx) * fy;
          final value = data[i + c] / max(background, 32);
          if (grey) {
            luminance += value * const [0.299, 0.587, 0.114][c];
          } else {
            data[i + c] = _contrast(value, 0.15, 0.92);
          }
        }
        if (grey) {
          data[i] = data[i + 1] = data[i + 2] = _contrast(luminance, 0.45, 0.8);
        }
      }
    }
  }

  static int _contrast(double value, double black, double white) =>
      (((value - black) / (white - black)).clamp(0, 1) * 255).round();

  /// Shrinks the page to one pixel per [block], keeping the brightest value of
  /// each channel: an estimate of the paper without its ink.
  static img.Image _brightest(img.Image page, int block) {
    final width = (page.width / block).ceil();
    final height = (page.height / block).ceil();
    final data = page.toUint8List();
    final result = Uint8List(width * height * 3);
    var i = 0;
    for (var y = 0; y < page.height; y++) {
      for (var x = 0; x < page.width; x++) {
        final o = (y ~/ block * width + x ~/ block) * 3;
        for (var c = 0; c < 3; c++, i++) {
          if (data[i] > result[o + c]) result[o + c] = data[i];
        }
      }
    }
    return img.Image.fromBytes(
      width: width,
      height: height,
      bytes: result.buffer,
      numChannels: 3,
    );
  }
}
