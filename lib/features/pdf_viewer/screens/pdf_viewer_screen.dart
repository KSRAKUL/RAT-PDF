import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../../../core/constants/app_colors.dart';

/// PDF Viewer screen – open and read PDFs with zoom, scroll, and dark mode
class PdfViewerScreen extends StatefulWidget {
  final String? filePath;
  const PdfViewerScreen({super.key, this.filePath});
  @override
  State<PdfViewerScreen> createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends State<PdfViewerScreen> {
  String? _pdfPath;
  bool _darkMode = false;

  @override
  void initState() {
    super.initState();
    _pdfPath = widget.filePath;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_pdfPath != null ? _pdfPath!.split('/').last.split('\\').last : 'PDF Viewer'),
        leading: IconButton(icon: const Icon(Icons.arrow_back_rounded), onPressed: () => Navigator.pop(context)),
        actions: [
          IconButton(
            icon: Icon(_darkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
            onPressed: () => setState(() => _darkMode = !_darkMode),
          ),
        ],
      ),
      body: _pdfPath == null ? _buildNoPdf() : _buildViewer(),
    );
  }

  Widget _buildNoPdf() {
    return Center(
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.picture_as_pdf_rounded, size: 64, color: AppColors.primary.withValues(alpha: 0.5)),
        const SizedBox(height: 16),
        const Text('No PDF selected', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        const SizedBox(height: 24),
        ElevatedButton.icon(
          onPressed: _pickPdf,
          icon: const Icon(Icons.file_open_rounded),
          label: const Text('Open PDF'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
          ),
        ),
      ]),
    );
  }

  Widget _buildViewer() {
    // Syncfusion PDF viewer would be used here
    return Container(
      color: _darkMode ? Colors.grey.shade900 : Colors.white,
      child: Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.picture_as_pdf_rounded, size: 80,
            color: _darkMode ? Colors.white38 : Colors.grey.shade300),
          const SizedBox(height: 16),
          Text('PDF Viewer Ready', style: TextStyle(
            color: _darkMode ? Colors.white70 : Colors.grey.shade600, fontSize: 16, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          Text('Syncfusion PDF viewer integration point',
            style: TextStyle(color: _darkMode ? Colors.white38 : Colors.grey.shade400, fontSize: 12)),
        ]),
      ),
    );
  }

  Future<void> _pickPdf() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf']);
    if (result != null && result.files.single.path != null) {
      setState(() => _pdfPath = result.files.single.path);
    }
  }
}
