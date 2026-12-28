import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/models/file_record.dart';
import '../../features/file_manager/file_actions.dart';
import '../constants/app_colors.dart';
import '../utils/file_utils.dart';

/// Shown after a tool finished: what was created and what to do with it.
class ResultCard extends StatefulWidget {
  const ResultCard({super.key, required this.files, this.note});

  final List<FileRecord> files;
  final String? note;

  @override
  State<ResultCard> createState() => _ResultCardState();
}

class _ResultCardState extends State<ResultCard> {
  @override
  void didUpdateWidget(ResultCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.files.isNotEmpty || widget.files.isEmpty) return;
    // Bring a new result into view when the options above fill the screen.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Scrollable.ensureVisible(
        context,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        duration: const Duration(milliseconds: 250),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final files = widget.files;
    final note = widget.note;
    if (files.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final size = files.fold(0, (total, file) => total + file.size);

    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.check_circle, color: AppColors.success),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      files.length == 1
                          ? 'File created'
                          : '${files.length} files created',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  Text(FileUtils.formatSize(size)),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                files.length == 1
                    ? files.first.name
                    : '${files.first.name} and ${files.length - 1} more',
              ),
              if (note != null) ...[
                const SizedBox(height: 4),
                Text(
                  note,
                  style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => Share.shareXFiles(
                        [for (final file in files) XFile(file.path)],
                      ),
                      icon: const Icon(Icons.share_outlined, size: 18),
                      label: const Text('Share'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => openRecord(context, files.first),
                      icon: const Icon(Icons.open_in_full_rounded, size: 18),
                      label: const Text('Open'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
