import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/services/pdf_service.dart';
import '../../core/services/storage_service.dart';
import '../../core/utils/file_picking.dart';
import '../../core/utils/file_utils.dart';
import '../../core/widgets/file_picker_card.dart';
import '../../core/widgets/result_card.dart';
import '../../core/widgets/section_title.dart';
import '../../core/widgets/tool_scaffold.dart';
import '../../core/widgets/tool_state.dart';
import '../../data/models/file_record.dart';
import '../../providers/file_library_provider.dart';

/// Joins several PDFs in an order the user sets by dragging.
class MergeScreen extends ConsumerStatefulWidget {
  const MergeScreen({super.key});

  @override
  ConsumerState<MergeScreen> createState() => _MergeScreenState();
}

class _MergeScreenState extends ConsumerState<MergeScreen> with ToolState {
  final List<PickedDocument> _files = [];

  Future<void> _add() async {
    final files = await pick(FileKind.pdf, multiple: true);
    if (files.isEmpty || !mounted) return;
    setState(() {
      _files.addAll(files);
      results = const [];
    });
  }

  Future<void> _merge() => runTask('Merging', () async {
        final merged = await PdfService.merge([
          for (final file in _files) await file.read(),
        ]);
        results = [
          await ref.read(fileLibraryProvider.notifier).save(
                folder: StorageFolder.pdfs,
                name: FileUtils.derivedName(_files.first.path, 'merged'),
                extension: 'pdf',
                bytes: merged,
                category: 'merged',
              ),
        ];
      });

  @override
  Widget build(BuildContext context) {
    return ToolScaffold(
      title: 'Merge PDFs',
      busyMessage: busyMessage,
      actionLabel: _files.length < 2
          ? 'Select at least 2 PDFs'
          : 'Merge ${_files.length} PDFs',
      actionIcon: Icons.library_add_outlined,
      onAction: _files.length < 2 ? null : _merge,
      children: [
        FilePickerCard(
          kind: FileKind.pdf,
          prompt: _files.isEmpty ? 'Select PDF files' : 'Add more PDF files',
          onTap: _add,
        ),
        if (_files.isNotEmpty) ...[
          const SectionTitle('Order: drag to rearrange'),
          Card(
            child: ReorderableListView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              buildDefaultDragHandles: false,
              onReorder: (from, to) => setState(() {
                _files.insert(to > from ? to - 1 : to, _files.removeAt(from));
                results = const [];
              }),
              children: [
                for (final (index, file) in _files.indexed)
                  ListTile(
                    key: ObjectKey(file),
                    leading: ReorderableDragStartListener(
                      index: index,
                      child: const Icon(Icons.drag_handle_rounded),
                    ),
                    title: Text(
                      '${index + 1}. ${file.name}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(FileUtils.formatSize(file.size)),
                    trailing: IconButton(
                      tooltip: 'Remove',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => setState(() {
                        _files.removeAt(index);
                        results = const [];
                      }),
                    ),
                  ),
              ],
            ),
          ),
        ],
        ResultCard(files: results),
      ],
    );
  }
}
