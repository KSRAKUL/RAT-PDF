import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/errors/app_exception.dart';
import '../../core/services/pdf_service.dart';
import '../../core/widgets/file_picker_card.dart';
import '../../core/widgets/result_card.dart';
import '../../core/widgets/section_title.dart';
import '../../core/widgets/tool_scaffold.dart';
import '../../core/widgets/tool_state.dart';
import '../../data/models/file_record.dart';
import 'single_pdf_state.dart';

/// Adds diagonal text to every page.
class WatermarkScreen extends ConsumerStatefulWidget {
  const WatermarkScreen({super.key});

  @override
  ConsumerState<WatermarkScreen> createState() => _WatermarkScreenState();
}

class _WatermarkScreenState extends ConsumerState<WatermarkScreen>
    with ToolState, SinglePdfState {
  static const _suggestions = ['CONFIDENTIAL', 'DRAFT', 'COPY', 'SAMPLE'];

  final _text = TextEditingController(text: _suggestions.first);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _apply() {
    FocusScope.of(context).unfocus();
    return runTask('Adding watermark', () async {
      final text = _text.text.trim();
      if (text.isEmpty) throw const AppException('Enter the watermark text');
      final font = await rootBundle.load(AppConstants.fontBold);
      final output = await PdfService.watermark(
        bytes!,
        text,
        font.buffer.asUint8List(font.offsetInBytes, font.lengthInBytes),
      );
      results = [await savePdf(output, 'watermarked')];
    });
  }

  @override
  Widget build(BuildContext context) {
    return ToolScaffold(
      title: 'Watermark PDF',
      busyMessage: busyMessage,
      actionLabel: 'Add watermark',
      actionIcon: Icons.branding_watermark_outlined,
      onAction: file == null ? null : _apply,
      children: [
        FilePickerCard(
          kind: FileKind.pdf,
          file: file,
          detail: pageLabel,
          onTap: pickPdf,
        ),
        const SectionTitle('Watermark text'),
        TextField(controller: _text, maxLength: 40),
        Wrap(
          spacing: 8,
          children: [
            for (final suggestion in _suggestions)
              ActionChip(
                label: Text(suggestion),
                onPressed: () => setState(() => _text.text = suggestion),
              ),
          ],
        ),
        ResultCard(files: results),
      ],
    );
  }
}
