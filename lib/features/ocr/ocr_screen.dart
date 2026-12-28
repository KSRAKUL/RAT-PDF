import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors/app_exception.dart';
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
import '../scanner/services/scan_processor.dart';
import 'ocr_service.dart';

/// Reads the text in a photo or scan. The result can be corrected and saved.
class OcrScreen extends ConsumerStatefulWidget {
  const OcrScreen({super.key});

  @override
  ConsumerState<OcrScreen> createState() => _OcrScreenState();
}

class _OcrScreenState extends ConsumerState<OcrScreen> with ToolState {
  final _text = TextEditingController();
  PickedDocument? _file;
  bool _recognized = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final files = await pick(FileKind.image);
    if (files.isEmpty || !mounted) return;
    setState(() {
      _file = files.first;
      _recognized = false;
      results = const [];
    });
  }

  Future<void> _recognize() => runTask('Reading text', () async {
        final image = await ScanProcessor.normalize(await _file!.read());
        final text = await OcrService.recognize(image);
        if (text.trim().isEmpty) {
          throw const AppException('No text was found in this image');
        }
        _text.text = text;
        _recognized = true;
      });

  Future<void> _save() => runTask('Saving', () async {
        results = [
          await ref.read(fileLibraryProvider.notifier).save(
                folder: StorageFolder.documents,
                name: FileUtils.derivedName(_file!.path, 'text'),
                extension: 'txt',
                bytes: utf8.encode(_text.text),
                category: 'ocr',
              ),
        ];
      });

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: _text.text));
    showMessage('Text copied');
  }

  @override
  Widget build(BuildContext context) {
    return ToolScaffold(
      title: 'Text recognition',
      busyMessage: busyMessage,
      actionLabel: _recognized ? 'Save as TXT' : 'Extract text',
      actionIcon:
          _recognized ? Icons.save_alt_rounded : Icons.text_snippet_outlined,
      onAction: _file == null ? null : (_recognized ? _save : _recognize),
      children: [
        FilePickerCard(kind: FileKind.image, file: _file, onTap: _pick),
        if (_file != null && !_recognized) ...[
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.file(
              File(_file!.path),
              cacheWidth: 1080,
              errorBuilder: (_, __, ___) =>
                  const Text('This image cannot be shown'),
            ),
          ),
        ],
        ResultCard(files: results),
        if (_recognized) ...[
          SectionTitle(
            'Recognised text',
            trailing: TextButton.icon(
              onPressed: _copy,
              icon: const Icon(Icons.copy_rounded, size: 18),
              label: const Text('Copy'),
            ),
          ),
          TextField(
            controller: _text,
            maxLines: null,
            minLines: 6,
            style: const TextStyle(height: 1.5),
          ),
        ],
      ],
    );
  }
}
