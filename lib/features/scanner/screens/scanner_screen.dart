import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/pdf_builder.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/utils/file_utils.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/result_card.dart';
import '../../../core/widgets/section_title.dart';
import '../../../core/widgets/tool_scaffold.dart';
import '../../../core/widgets/tool_state.dart';
import '../../../data/models/file_record.dart';
import '../../../providers/file_library_provider.dart';
import '../services/scan_processor.dart';
import 'adjust_page_screen.dart';
import 'capture_screen.dart';

/// Collects scanned pages and saves them as one PDF.
class ScannerScreen extends ConsumerStatefulWidget {
  const ScannerScreen({super.key});

  @override
  ConsumerState<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends ConsumerState<ScannerScreen> with ToolState {
  final List<Uint8List> _pages = [];

  Future<void> _capture() async {
    final photo = await Navigator.of(context).push(
      MaterialPageRoute<XFile>(builder: (_) => const CaptureScreen()),
    );
    if (photo != null) await _addPage(await photo.readAsBytes());
  }

  Future<void> _import() async {
    for (final file in await pick(FileKind.image, multiple: true)) {
      if (!mounted) return;
      await _addPage(await file.read());
    }
  }

  Future<void> _addPage(Uint8List photo) async {
    Uint8List? upright;
    await runTask('Preparing page', () async {
      upright = await ScanProcessor.normalize(photo);
    });
    if (upright == null || !mounted) return;
    final page = await Navigator.of(context).push(
      MaterialPageRoute<Uint8List>(
        builder: (_) => AdjustPageScreen(photo: upright!),
      ),
    );
    if (page != null && mounted) setState(() => _pages.add(page));
  }

  Future<void> _save() => runTask('Saving PDF', () async {
        results = [
          await ref.read(fileLibraryProvider.notifier).save(
                folder: StorageFolder.scans,
                name: FileUtils.timestampedName('scan'),
                extension: 'pdf',
                bytes: await PdfBuilder.fromImages(_pages),
                category: 'scanned',
              ),
        ];
        _pages.clear();
      });

  Future<void> _confirmExit() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard scanned pages?'),
        content: const Text('These pages have not been saved as a PDF yet.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep scanning'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    if ((leave ?? false) && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _pages.isEmpty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && busyMessage == null) _confirmExit();
      },
      child: ToolScaffold(
        title: 'Scan document',
        busyMessage: busyMessage,
        actionLabel: _pages.isEmpty
            ? null
            : 'Save ${_pages.length} '
                '${_pages.length == 1 ? 'page' : 'pages'} as PDF',
        actionIcon: Icons.picture_as_pdf_outlined,
        onAction: _save,
        children: [
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _capture,
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: const Text('Camera'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _import,
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Gallery'),
                ),
              ),
            ],
          ),
          ResultCard(files: results),
          if (_pages.isEmpty && results.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 60),
              child: EmptyState(
                icon: Icons.document_scanner_outlined,
                title: 'No pages yet',
                message: 'Photograph a page or import photos, then adjust the '
                    'corners and choose a filter',
              ),
            ),
          if (_pages.isNotEmpty) ...[
            SectionTitle('Pages (${_pages.length})'),
            GridView.count(
              crossAxisCount: 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 0.72,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                for (final (index, page) in _pages.indexed)
                  _PageThumbnail(
                    page: page,
                    number: index + 1,
                    onRemove: () => setState(() => _pages.removeAt(index)),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _PageThumbnail extends StatelessWidget {
  const _PageThumbnail({
    required this.page,
    required this.number,
    required this.onRemove,
  });

  final Uint8List page;
  final int number;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.memory(page, fit: BoxFit.cover, cacheWidth: 360),
          Positioned(
            left: 6,
            bottom: 6,
            child: CircleAvatar(radius: 13, child: Text('$number')),
          ),
          Positioned(
            right: 2,
            top: 2,
            child: IconButton.filledTonal(
              tooltip: 'Remove page $number',
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.close_rounded, size: 18),
              onPressed: onRemove,
            ),
          ),
        ],
      ),
    );
  }
}
