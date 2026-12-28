import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:printing/printing.dart';

import '../../core/errors/app_exception.dart';
import '../../core/services/pdf_renderer.dart';
import '../../core/services/pdf_service.dart';
import '../../core/widgets/file_picker_card.dart';
import '../../core/widgets/immediate_drag.dart';
import '../../core/widgets/result_card.dart';
import '../../core/widgets/tool_scaffold.dart';
import '../../core/widgets/tool_state.dart';
import '../../data/models/file_record.dart';
import '../pdf_tools/single_pdf_state.dart';

/// Lets the user drag the signature into position on a PDF page.
class PlaceSignatureScreen extends ConsumerStatefulWidget {
  const PlaceSignatureScreen({super.key, required this.signature});

  /// Transparent PNG.
  final Uint8List signature;

  @override
  ConsumerState<PlaceSignatureScreen> createState() =>
      _PlaceSignatureScreenState();
}

class _PlaceSignatureScreenState extends ConsumerState<PlaceSignatureScreen>
    with ToolState, SinglePdfState {
  PdfRaster? _preview;
  int _page = 0;

  /// Centre and width of the signature, as fractions of the page.
  Offset _centre = const Offset(0.7, 0.85);
  double _width = 0.35;

  /// Height divided by width.
  double _signatureRatio = 0.4;

  @override
  void initState() {
    super.initState();
    decodeImageFromList(widget.signature).then((image) {
      if (mounted) {
        setState(() => _signatureRatio = image.height / image.width);
      }
      image.dispose();
    });
  }

  Future<void> _pick() async {
    final previous = file;
    await pickPdf();
    if (file == null || file == previous) return;
    await _showPage(0);
  }

  Future<void> _showPage(int page) => runTask('Loading page', () async {
        final rasters =
            await PdfRenderer.render(bytes!, dpi: 110, pages: [page]).toList();
        if (rasters.isEmpty) {
          throw const AppException('This page cannot be displayed');
        }
        _preview = rasters.first;
        _page = page;
      });

  /// Signature area as fractions of the page, kept inside the page.
  Rect get _area {
    final preview = _preview!;
    final height = _width * _signatureRatio * preview.width / preview.height;
    double keepInside(double centre, double size) =>
        size >= 1 ? 0.5 : centre.clamp(size / 2, 1 - size / 2).toDouble();
    return Rect.fromCenter(
      center: Offset(
        keepInside(_centre.dx, _width),
        keepInside(_centre.dy, height),
      ),
      width: _width,
      height: height,
    );
  }

  Future<void> _apply() => runTask('Signing', () async {
        final output = await PdfService.stampImage(
          bytes!,
          widget.signature,
          _page,
          _area,
        );
        results = [await savePdf(output, 'signed')];
      });

  @override
  Widget build(BuildContext context) {
    final preview = _preview;
    return ToolScaffold(
      title: 'Place signature',
      busyMessage: busyMessage,
      actionLabel: 'Sign page ${_page + 1}',
      actionIcon: Icons.draw_outlined,
      onAction: preview == null ? null : _apply,
      children: [
        FilePickerCard(
          kind: FileKind.pdf,
          file: file,
          detail: pageLabel,
          onTap: _pick,
        ),
        ResultCard(files: results),
        if (preview != null) ...[
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                tooltip: 'Previous page',
                icon: const Icon(Icons.chevron_left_rounded),
                onPressed: _page == 0 ? null : () => _showPage(_page - 1),
              ),
              Text('Page ${_page + 1} of $pageCount'),
              IconButton(
                tooltip: 'Next page',
                icon: const Icon(Icons.chevron_right_rounded),
                onPressed:
                    _page + 1 >= pageCount ? null : () => _showPage(_page + 1),
              ),
            ],
          ),
          Row(
            children: [
              const Text('Size'),
              Expanded(
                child: Slider(
                  value: _width,
                  min: 0.1,
                  max: 0.8,
                  onChanged: (value) => setState(() => _width = value),
                ),
              ),
            ],
          ),
          Card(
            color: Colors.white,
            child: AspectRatio(
              aspectRatio: preview.width / preview.height,
              child: LayoutBuilder(builder: _buildPage),
            ),
          ),
          const SizedBox(height: 8),
          const Text('Drag the signature to where it should appear.'),
        ],
      ],
    );
  }

  Widget _buildPage(BuildContext context, BoxConstraints constraints) {
    final size = constraints.biggest;
    final area = _area;
    return Stack(
      children: [
        Positioned.fill(
          child: Image(image: PdfRasterImage(_preview!), fit: BoxFit.fill),
        ),
        Positioned(
          left: area.left * size.width,
          top: area.top * size.height,
          width: area.width * size.width,
          height: area.height * size.height,
          child: ImmediateDrag(
            onStart: (_) => _centre = area.center,
            onMove: (_, delta) => setState(
              () => _centre += delta.scale(1 / size.width, 1 / size.height),
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border.all(
                  color: Theme.of(context).colorScheme.primary,
                  width: 1.5,
                ),
              ),
              child: Image.memory(widget.signature, fit: BoxFit.fill),
            ),
          ),
        ),
      ],
    );
  }
}
