import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/services/pdf_service.dart';
import '../../core/utils/page_range.dart';
import '../../core/widgets/file_picker_card.dart';
import '../../core/widgets/result_card.dart';
import '../../core/widgets/section_title.dart';
import '../../core/widgets/tool_scaffold.dart';
import '../../core/widgets/tool_state.dart';
import '../../data/models/file_record.dart';
import 'single_pdf_state.dart';

/// Takes chosen pages out of a PDF, or saves every page separately.
class SplitScreen extends ConsumerStatefulWidget {
  const SplitScreen({super.key});

  @override
  ConsumerState<SplitScreen> createState() => _SplitScreenState();
}

class _SplitScreenState extends ConsumerState<SplitScreen>
    with ToolState, SinglePdfState {
  final _range = TextEditingController();
  bool _everyPage = false;

  @override
  void dispose() {
    _range.dispose();
    super.dispose();
  }

  Future<void> _split() {
    FocusScope.of(context).unfocus();
    return runTask('Splitting', () async {
      if (!_everyPage) {
        final pages = parsePageRange(_range.text, pageCount);
        final output = await PdfService.extractPages(bytes!, pages);
        results = [await savePdf(output, 'pages')];
        return;
      }
      final created = <FileRecord>[];
      for (var page = 0; page < pageCount; page++) {
        final output = await PdfService.extractPages(bytes!, [page]);
        created.add(await savePdf(output, 'page_${page + 1}'));
        reportProgress((page + 1) / pageCount);
      }
      results = created;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ToolScaffold(
      title: 'Split PDF',
      busyMessage: busyMessage,
      progress: progress,
      actionLabel: 'Split',
      actionIcon: Icons.content_cut_rounded,
      onAction: file == null ? null : _split,
      children: [
        FilePickerCard(
          kind: FileKind.pdf,
          file: file,
          detail: pageLabel,
          onTap: pickPdf,
        ),
        const SectionTitle('How to split'),
        SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: false, label: Text('Choose pages')),
            ButtonSegment(value: true, label: Text('Every page')),
          ],
          selected: {_everyPage},
          onSelectionChanged: (selection) => setState(() {
            _everyPage = selection.single;
            results = const [];
          }),
        ),
        const SizedBox(height: 16),
        if (_everyPage)
          const Text('Creates one PDF for each page.')
        else
          TextField(
            controller: _range,
            decoration: const InputDecoration(
              labelText: 'Pages',
              hintText: '1-3, 5',
              helperText: 'The chosen pages are saved together as one PDF',
            ),
          ),
        ResultCard(files: results),
      ],
    );
  }
}
