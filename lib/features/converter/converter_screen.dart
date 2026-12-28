import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/file_picking.dart';
import '../../core/utils/file_utils.dart';
import '../../core/widgets/file_picker_card.dart';
import '../../core/widgets/kind_icon.dart';
import '../../core/widgets/result_card.dart';
import '../../core/widgets/section_title.dart';
import '../../core/widgets/tool_scaffold.dart';
import '../../core/widgets/tool_state.dart';
import '../../data/models/file_record.dart';
import '../../providers/file_library_provider.dart';
import 'conversion.dart';

class ConverterScreen extends ConsumerStatefulWidget {
  const ConverterScreen({super.key});

  @override
  ConsumerState<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends ConsumerState<ConverterScreen>
    with ToolState {
  static const _sources = [
    FileKind.image,
    FileKind.text,
    FileKind.word,
    FileKind.pdf,
  ];

  Conversion _conversion = Conversion.imageToPdf;
  List<PickedDocument> _files = [];

  void _select(Conversion conversion) => setState(() {
        if (conversion.source != _conversion.source) _files = [];
        _conversion = conversion;
        results = const [];
      });

  Future<void> _pick() async {
    final files = await pick(
      _conversion.source,
      multiple: _conversion.acceptsMultiple,
    );
    if (files.isEmpty || !mounted) return;
    setState(() {
      _files = files;
      results = const [];
    });
  }

  Future<void> _convert() => runTask('Converting', () async {
        final library = ref.read(fileLibraryProvider.notifier);
        final created = <FileRecord>[];
        await for (final file in _conversion.run(_files, reportProgress)) {
          created.add(
            await library.save(
              folder: file.folder,
              name: file.name,
              extension: file.extension,
              bytes: file.bytes,
              category: 'converted',
            ),
          );
        }
        results = created;
      });

  @override
  Widget build(BuildContext context) {
    final multiple = _conversion.acceptsMultiple;
    return ToolScaffold(
      title: 'Convert',
      busyMessage: busyMessage,
      progress: progress,
      actionLabel: 'Convert to ${_conversion.target.label}',
      actionIcon: Icons.swap_horiz_rounded,
      onAction: _files.isEmpty ? null : _convert,
      children: [
        const SectionTitle('From'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final source in _sources)
              _KindChip(
                kind: source,
                selected: source == _conversion.source,
                onSelected: () => _select(Conversion.from(source).first),
              ),
          ],
        ),
        const SectionTitle('To'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final option in Conversion.from(_conversion.source))
              _KindChip(
                kind: option.target,
                selected: option == _conversion,
                onSelected: () => _select(option),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          _conversion.description,
          style:
              TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
        SectionTitle(
          _files.length > 1 ? '${_files.length} files' : 'File',
          trailing: _files.length > 1
              ? TextButton(onPressed: _pick, child: const Text('Change'))
              : null,
        ),
        if (_files.length <= 1)
          FilePickerCard(
            kind: _conversion.source,
            file: _files.firstOrNull,
            prompt: multiple ? 'Select images' : null,
            onTap: _pick,
          )
        else
          Card(
            child: Column(
              children: [
                for (final (index, file) in _files.indexed) ...[
                  if (index > 0) const Divider(),
                  ListTile(
                    dense: true,
                    leading: Text('${index + 1}'),
                    title: Text(
                      file.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(FileUtils.formatSize(file.size)),
                    trailing: IconButton(
                      tooltip: 'Remove',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => setState(() => _files.removeAt(index)),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ResultCard(files: results),
      ],
    );
  }
}

class _KindChip extends StatelessWidget {
  const _KindChip({
    required this.kind,
    required this.selected,
    required this.onSelected,
  });

  final FileKind kind;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      avatar: Icon(iconForKind(kind), size: 18),
      label: Text(kind.label),
      showCheckmark: false,
      selected: selected,
      onSelected: (_) => onSelected(),
    );
  }
}
