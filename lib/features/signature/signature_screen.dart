import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/services/storage_service.dart';
import '../../core/utils/file_utils.dart';
import '../../core/widgets/tool_state.dart';
import '../../providers/file_library_provider.dart';
import 'place_signature_screen.dart';
import 'widgets/signature_pad.dart';

/// Draw a signature, then save it as an image or place it on a PDF.
class SignatureScreen extends ConsumerStatefulWidget {
  const SignatureScreen({super.key});

  @override
  ConsumerState<SignatureScreen> createState() => _SignatureScreenState();
}

class _SignatureScreenState extends ConsumerState<SignatureScreen>
    with ToolState {
  static const _inks = {
    'Navy ink': Color(0xFF14213D),
    'Black ink': Color(0xFF000000),
    'Blue ink': Color(0xFF1D4ED8),
    'Red ink': Color(0xFFB91C1C),
  };
  static const _widths = {'Fine': 2.0, 'Medium': 3.5, 'Bold': 5.5};

  final _signature = SignatureController();

  @override
  void dispose() {
    _signature.dispose();
    super.dispose();
  }

  Future<void> _saveImage() => runTask('Saving', () async {
        final record = await ref.read(fileLibraryProvider.notifier).save(
              folder: StorageFolder.signatures,
              name: FileUtils.timestampedName('signature'),
              extension: 'png',
              bytes: await _signature.toPng(),
              category: 'signature',
            );
        showMessage('Saved as ${record.name}');
      });

  Future<void> _placeOnPdf() async {
    final Uint8List image = await _signature.toPng();
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PlaceSignatureScreen(signature: image),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: _signature,
      builder: (context, _) {
        final empty = _signature.isEmpty;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Sign'),
            actions: [
              IconButton(
                tooltip: 'Undo',
                icon: const Icon(Icons.undo_rounded),
                onPressed: empty ? null : _signature.undo,
              ),
              IconButton(
                tooltip: 'Clear',
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: empty ? null : _signature.clear,
              ),
            ],
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                children: [
                  Row(
                    children: [
                      for (final MapEntry(key: name, value: ink)
                          in _inks.entries)
                        IconButton(
                          tooltip: name,
                          onPressed: () =>
                              setState(() => _signature.color = ink),
                          icon: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: ink,
                              shape: BoxShape.circle,
                              border: Border.all(
                                width: 3,
                                color: _signature.color == ink
                                    ? colors.primary
                                    : colors.outlineVariant,
                                strokeAlign: BorderSide.strokeAlignOutside,
                              ),
                            ),
                          ),
                        ),
                      const Spacer(),
                      DropdownButton<double>(
                        value: _signature.width,
                        underline: const SizedBox.shrink(),
                        items: [
                          for (final MapEntry(key: label, value: width)
                              in _widths.entries)
                            DropdownMenuItem(value: width, child: Text(label)),
                        ],
                        onChanged: (width) =>
                            setState(() => _signature.width = width!),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Expanded(child: SignaturePad(controller: _signature)),
                  const SizedBox(height: 12),
                  Text(
                    empty ? 'Sign above the line' : 'Ready to use',
                    style: TextStyle(color: colors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed:
                              empty || busyMessage != null ? null : _saveImage,
                          icon: const Icon(Icons.image_outlined, size: 20),
                          label: const Text('Save image'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: empty ? null : _placeOnPdf,
                          icon: const Icon(
                            Icons.picture_as_pdf_outlined,
                            size: 20,
                          ),
                          label: const Text('Add to PDF'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
