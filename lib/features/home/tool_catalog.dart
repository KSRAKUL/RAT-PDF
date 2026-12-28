import 'package:flutter/material.dart';

import '../compressor/compressor_screen.dart';
import '../converter/converter_screen.dart';
import '../ocr/ocr_screen.dart';
import '../pdf_tools/merge_screen.dart';
import '../pdf_tools/protect_screen.dart';
import '../pdf_tools/split_screen.dart';
import '../pdf_tools/watermark_screen.dart';
import '../signature/signature_screen.dart';

/// A tool shown on the home screen.
class Tool {
  const Tool(this.label, this.icon, this.builder);

  final String label;
  final IconData icon;
  final WidgetBuilder builder;
}

final List<Tool> toolCatalog = [
  Tool('Convert', Icons.swap_horiz_rounded, (_) => const ConverterScreen()),
  Tool('Compress', Icons.compress_rounded, (_) => const CompressorScreen()),
  Tool('Merge', Icons.library_add_outlined, (_) => const MergeScreen()),
  Tool('Split', Icons.content_cut_rounded, (_) => const SplitScreen()),
  Tool('Sign', Icons.draw_outlined, (_) => const SignatureScreen()),
  Tool('Protect', Icons.lock_outline_rounded, (_) => const ProtectScreen()),
  Tool('Watermark', Icons.branding_watermark_outlined,
      (_) => const WatermarkScreen()),
  Tool('OCR', Icons.text_snippet_outlined, (_) => const OcrScreen()),
];
