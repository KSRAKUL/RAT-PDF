import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
import 'compression_service.dart';

class CompressorScreen extends ConsumerStatefulWidget {
  const CompressorScreen({super.key});

  @override
  ConsumerState<CompressorScreen> createState() => _CompressorScreenState();
}

class _CompressorScreenState extends ConsumerState<CompressorScreen>
    with ToolState {
  FileKind _kind = FileKind.pdf;
  CompressionLevel _level = CompressionLevel.balanced;
  PickedDocument? _file;

  Future<void> _pick() async {
    final files = await pick(_kind);
    if (files.isEmpty || !mounted) return;
    setState(() {
      _file = files.first;
      results = const [];
    });
  }

  Future<void> _compress() => runTask('Compressing', () async {
        final file = _file!;
        final bytes = await file.read();
        final isPdf = _kind == FileKind.pdf;
        final output = isPdf
            ? await CompressionService.pdf(bytes, _level, reportProgress)
            : await CompressionService.image(bytes, _level);
        results = [
          await ref.read(fileLibraryProvider.notifier).save(
                folder: StorageFolder.compressed,
                name: FileUtils.derivedName(file.path, 'compressed'),
                extension: isPdf ? 'pdf' : 'jpg',
                bytes: output,
                category: 'compressed',
              ),
        ];
      });

  String? get _saving {
    if (results.isEmpty) return null;
    final before = _file!.size;
    final after = results.first.size;
    return '${FileUtils.formatSize(before)} to ${FileUtils.formatSize(after)}, '
        '${((1 - after / before) * 100).round()}% smaller';
  }

  @override
  Widget build(BuildContext context) {
    return ToolScaffold(
      title: 'Compress',
      busyMessage: busyMessage,
      progress: progress,
      actionLabel: 'Compress',
      actionIcon: Icons.compress_rounded,
      onAction: _file == null ? null : _compress,
      children: [
        const SectionTitle('File type'),
        SegmentedButton<FileKind>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: FileKind.pdf, label: Text('PDF')),
            ButtonSegment(value: FileKind.image, label: Text('Image')),
          ],
          selected: {_kind},
          onSelectionChanged: (selection) => setState(() {
            _kind = selection.single;
            _file = null;
            results = const [];
          }),
        ),
        const SectionTitle('File'),
        FilePickerCard(kind: _kind, file: _file, onTap: _pick),
        const SectionTitle('Compression level'),
        Card(
          child: Column(
            children: [
              for (final level in CompressionLevel.values)
                RadioListTile(
                  value: level,
                  groupValue: _level,
                  title: Text(
                    level.label,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(level.description),
                  onChanged: (value) => setState(() {
                    _level = value!;
                    results = const [];
                  }),
                ),
            ],
          ),
        ),
        ResultCard(files: results, note: _saving),
      ],
    );
  }
}
