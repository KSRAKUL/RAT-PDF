import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_file/open_file.dart';
import 'package:path/path.dart' as p;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/errors/app_exception.dart';
import '../../core/utils/file_utils.dart';
import '../../core/widgets/kind_icon.dart';
import '../../data/models/file_record.dart';
import '../../providers/file_library_provider.dart';
import '../pdf_viewer/pdf_viewer_screen.dart';
import 'preview_screen.dart';

/// Opens PDFs, images and text inside the app, and other files with an
/// installed app.
Future<void> openRecord(BuildContext context, FileRecord file) async {
  switch (file.kind) {
    case FileKind.pdf:
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => PdfViewerScreen(path: file.path),
        ),
      );
    case FileKind.image || FileKind.text:
      await Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => PreviewScreen(file: file)),
      );
    case FileKind.word || FileKind.other:
      final result = await OpenFile.open(file.path);
      if (result.type != ResultType.done && context.mounted) {
        _notify(
          context,
          'No installed app can open this file. Use Share instead.',
        );
      }
  }
}

void _notify(BuildContext context, String message) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));

/// Everything that can be done with one file.
Future<void> showFileActions(
  BuildContext context,
  WidgetRef ref,
  FileRecord file,
) async {
  final action = await showModalBottomSheet<_FileAction>(
    context: context,
    isScrollControlled: true,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: IconTile(iconForKind(file.kind)),
            title: Text(
              file.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(FileUtils.formatSize(file.size)),
          ),
          const Divider(),
          for (final action in _FileAction.values)
            if (action != _FileAction.print || file.kind == FileKind.pdf)
              ListTile(
                leading: Icon(action.icon),
                title: Text(action.label),
                onTap: () => Navigator.pop(context, action),
              ),
        ],
      ),
    ),
  );
  if (action == null || !context.mounted) return;

  final library = ref.read(fileLibraryProvider.notifier);
  try {
    switch (action) {
      case _FileAction.open:
        await openRecord(context, file);
      case _FileAction.share:
        await Share.shareXFiles([XFile(file.path)]);
      case _FileAction.export:
        final saved = await FilePicker.platform.saveFile(
          fileName: file.name,
          bytes: await File(file.path).readAsBytes(),
        );
        if (saved != null && context.mounted) _notify(context, 'Copy saved');
      case _FileAction.print:
        await Printing.layoutPdf(
          name: file.name,
          onLayout: (_) => File(file.path).readAsBytes(),
        );
      case _FileAction.rename:
        final name = await showDialog<String>(
          context: context,
          builder: (_) => _RenameDialog(file.name),
        );
        if (name != null) await library.rename(file, name);
      case _FileAction.delete:
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Delete file?'),
            content: Text('"${file.name}" will be permanently deleted.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Delete'),
              ),
            ],
          ),
        );
        if (confirmed ?? false) await library.delete(file);
    }
  } on AppException catch (e) {
    if (context.mounted) _notify(context, e.message);
  } catch (e) {
    debugPrint('File action failed: $e');
    if (context.mounted) _notify(context, 'That did not work. Try again.');
  }
}

enum _FileAction {
  open('Open', Icons.open_in_full_rounded),
  share('Share', Icons.share_outlined),
  export('Save a copy to device', Icons.save_alt_rounded),
  print('Print', Icons.print_outlined),
  rename('Rename', Icons.edit_outlined),
  delete('Delete', Icons.delete_outline_rounded);

  const _FileAction(this.label, this.icon);

  final String label;
  final IconData icon;
}

class _RenameDialog extends StatefulWidget {
  const _RenameDialog(this.fileName);

  final String fileName;

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final _controller = TextEditingController(
    text: p.basenameWithoutExtension(widget.fileName),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Rename file'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: InputDecoration(suffixText: p.extension(widget.fileName)),
        onSubmitted: (value) => Navigator.pop(context, value),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: const Text('Rename'),
        ),
      ],
    );
  }
}
