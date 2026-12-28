import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/empty_state.dart';
import '../../data/models/file_record.dart';
import '../../providers/file_library_provider.dart';
import 'widgets/file_tile.dart';

/// All files, with search and a type filter.
class FileManagerScreen extends ConsumerStatefulWidget {
  const FileManagerScreen({super.key});

  @override
  ConsumerState<FileManagerScreen> createState() => _FileManagerScreenState();
}

class _FileManagerScreenState extends ConsumerState<FileManagerScreen> {
  static const _filters = {
    'All': null,
    'PDF': FileKind.pdf,
    'Images': FileKind.image,
    'Text': FileKind.text,
    'Word': FileKind.word,
  };

  String _query = '';
  FileKind? _kind;

  @override
  Widget build(BuildContext context) {
    final files = ref.watch(fileLibraryProvider).valueOrNull;
    final visible = files
        ?.where((file) => _kind == null || file.kind == _kind)
        .where((file) => file.name.toLowerCase().contains(_query.toLowerCase()))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Files')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: TextField(
              onChanged: (value) => setState(() => _query = value.trim()),
              decoration: const InputDecoration(
                hintText: 'Search by name',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                for (final MapEntry(key: label, value: kind)
                    in _filters.entries)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(label),
                      showCheckmark: false,
                      selected: _kind == kind,
                      onSelected: (_) => setState(() => _kind = kind),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: visible == null
                ? const Center(child: CircularProgressIndicator())
                : visible.isEmpty
                    ? EmptyState(
                        icon: Icons.folder_open_outlined,
                        title: files!.isEmpty ? 'No files yet' : 'No matches',
                        message: files.isEmpty
                            ? 'Files you create appear here'
                            : 'Try another name or filter',
                      )
                    : ListView.separated(
                        itemCount: visible.length,
                        separatorBuilder: (_, __) => const Divider(),
                        itemBuilder: (_, index) =>
                            FileTile(file: visible[index]),
                      ),
          ),
        ],
      ),
    );
  }
}
