import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/file_utils.dart';
import '../../../core/widgets/kind_icon.dart';
import '../../../data/models/file_record.dart';
import '../file_actions.dart';

/// One file in a list: tap to open, menu for everything else.
class FileTile extends ConsumerWidget {
  const FileTile({super.key, required this.file});

  final FileRecord file;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      contentPadding: const EdgeInsets.only(left: 16, right: 4),
      leading: IconTile(iconForKind(file.kind)),
      title: Text(
        file.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        '${FileUtils.formatDate(file.createdAt)}  |  '
        '${FileUtils.formatSize(file.size)}',
      ),
      trailing: IconButton(
        tooltip: 'More actions',
        icon: const Icon(Icons.more_vert_rounded),
        onPressed: () => showFileActions(context, ref, file),
      ),
      onTap: () => openRecord(context, file),
    );
  }
}
