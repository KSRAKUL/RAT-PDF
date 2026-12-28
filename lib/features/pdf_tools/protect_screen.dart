import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors/app_exception.dart';
import '../../core/services/pdf_service.dart';
import '../../core/widgets/file_picker_card.dart';
import '../../core/widgets/result_card.dart';
import '../../core/widgets/section_title.dart';
import '../../core/widgets/tool_scaffold.dart';
import '../../core/widgets/tool_state.dart';
import '../../data/models/file_record.dart';
import 'single_pdf_state.dart';

/// Encrypts a copy of a PDF with a password.
class ProtectScreen extends ConsumerStatefulWidget {
  const ProtectScreen({super.key});

  @override
  ConsumerState<ProtectScreen> createState() => _ProtectScreenState();
}

class _ProtectScreenState extends ConsumerState<ProtectScreen>
    with ToolState, SinglePdfState {
  static const _minimumLength = 6;

  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  bool _hidden = true;

  @override
  void dispose() {
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _protect() {
    FocusScope.of(context).unfocus();
    return runTask('Encrypting', () async {
      if (_password.text.length < _minimumLength) {
        throw const AppException('Use at least $_minimumLength characters');
      }
      if (_password.text != _confirmation.text) {
        throw const AppException('The passwords do not match');
      }
      final output = await PdfService.protect(bytes!, _password.text);
      results = [await savePdf(output, 'protected')];
      _password.clear();
      _confirmation.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ToolScaffold(
      title: 'Protect PDF',
      busyMessage: busyMessage,
      actionLabel: 'Protect',
      actionIcon: Icons.lock_outline_rounded,
      onAction: file == null ? null : _protect,
      children: [
        FilePickerCard(
          kind: FileKind.pdf,
          file: file,
          detail: pageLabel,
          onTap: pickPdf,
        ),
        const SectionTitle('Password'),
        TextField(
          controller: _password,
          obscureText: _hidden,
          enableSuggestions: false,
          autocorrect: false,
          decoration: InputDecoration(
            labelText: 'Password',
            suffixIcon: IconButton(
              tooltip: _hidden ? 'Show password' : 'Hide password',
              icon: Icon(
                _hidden
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
              onPressed: () => setState(() => _hidden = !_hidden),
            ),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _confirmation,
          obscureText: _hidden,
          enableSuggestions: false,
          autocorrect: false,
          decoration: const InputDecoration(labelText: 'Repeat password'),
        ),
        const SizedBox(height: 12),
        const Text(
          'RatPDF does not store the password. A forgotten password cannot be '
          'recovered, so keep the original file.',
        ),
        ResultCard(files: results, note: 'Encrypted with AES-256'),
      ],
    );
  }
}
