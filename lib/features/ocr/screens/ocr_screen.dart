import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/file_utils.dart';
import '../../../core/services/storage_service.dart';

/// OCR screen – extract text from images
class OcrScreen extends StatefulWidget {
  const OcrScreen({super.key});

  @override
  State<OcrScreen> createState() => _OcrScreenState();
}

class _OcrScreenState extends State<OcrScreen> {
  String? _selectedImagePath;
  String _extractedText = '';
  bool _isProcessing = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('OCR - Text Extraction'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (_extractedText.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.copy_rounded),
              onPressed: _copyText,
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image selection
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                width: double.infinity,
                height: 200,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
                  border: Border.all(
                    color: AppColors.iconFgGreen.withValues(alpha: 0.3),
                    width: 2,
                  ),
                  image: _selectedImagePath != null
                      ? DecorationImage(
                          image: FileImage(File(_selectedImagePath!)),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: _selectedImagePath == null
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.image_search_rounded,
                              size: 48,
                              color: AppColors.iconFgGreen),
                          const SizedBox(height: 12),
                          Text(
                            'Select an image for OCR',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.iconFgGreen,
                            ),
                          ),
                        ],
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 20),

            // Extract button
            if (_selectedImagePath != null && !_isProcessing)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _extractText,
                  icon: const Icon(Icons.text_snippet_rounded),
                  label: const Text('Extract Text'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: AppColors.iconFgGreen,
                  ),
                ),
              ),

            if (_isProcessing) ...[
              const SizedBox(height: 20),
              const Center(child: CircularProgressIndicator()),
              const SizedBox(height: 12),
              const Center(child: Text('Extracting text...')),
            ],

            // Extracted text result
            if (_extractedText.isNotEmpty) ...[
              const SizedBox(height: 24),
              const Text(
                'Extracted Text',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                  border: Border.all(
                    color: Theme.of(context)
                        .colorScheme
                        .outline
                        .withValues(alpha: 0.2),
                  ),
                ),
                child: SelectableText(
                  _extractedText,
                  style: const TextStyle(fontSize: 14, height: 1.6),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _copyText,
                      icon: const Icon(Icons.copy_rounded, size: 18),
                      label: const Text('Copy'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _saveAsText,
                      icon: const Icon(Icons.save_rounded, size: 18),
                      label: const Text('Save as TXT'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.image);
    if (result != null && result.files.single.path != null) {
      setState(() {
        _selectedImagePath = result.files.single.path;
        _extractedText = '';
      });
    }
  }

  Future<void> _extractText() async {
    if (_selectedImagePath == null) return;
    setState(() => _isProcessing = true);

    try {
      // ML Kit text recognition will be used here
      // For now, show placeholder behavior
      await Future.delayed(const Duration(seconds: 1));
      setState(() {
        _extractedText =
            'OCR text extraction requires Google ML Kit.\nPlease test on a real device with google_mlkit_text_recognition.';
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('OCR failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  void _copyText() {
    Clipboard.setData(ClipboardData(text: _extractedText));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Text copied to clipboard')),
      );
    }
  }

  Future<void> _saveAsText() async {
    try {
      final name = FileUtils.generateFileName('ocr_result', 'txt');
      final path = '${StorageService.instance.documentsPath}/$name';
      final file = File(path);
      await file.create(recursive: true);
      await file.writeAsString(_extractedText);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Saved to $name')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Save failed: $e')),
        );
      }
    }
  }
}
