import 'package:flutter/material.dart';

import '../../data/models/file_record.dart';
import '../utils/file_picking.dart';
import '../utils/file_utils.dart';
import 'kind_icon.dart';

/// Shows the chosen input file, or invites the user to choose one.
class FilePickerCard extends StatelessWidget {
  const FilePickerCard({
    super.key,
    required this.kind,
    required this.onTap,
    this.file,
    this.detail,
    this.prompt,
  });

  final FileKind kind;
  final VoidCallback onTap;
  final PickedDocument? file;

  /// Extra fact shown after the size, such as the number of pages.
  final String? detail;
  final String? prompt;

  String get _defaultPrompt => switch (kind) {
        FileKind.image => 'Select an image',
        FileKind.text => 'Select a TXT file',
        FileKind.word => 'Select a Word file',
        FileKind.pdf || FileKind.other => 'Select a ${kind.label} file',
      };

  @override
  Widget build(BuildContext context) {
    final chosen = file;
    return Card(
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: IconTile(
          chosen == null ? Icons.add_rounded : iconForKind(kind),
        ),
        title: Text(
          chosen?.name ?? prompt ?? _defaultPrompt,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          chosen == null
              ? 'Tap to browse your device'
              : [FileUtils.formatSize(chosen.size), if (detail != null) detail!]
                  .join('  |  '),
        ),
        trailing: chosen == null ? null : const Text('Change'),
      ),
    );
  }
}
