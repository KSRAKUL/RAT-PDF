import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:open_file/open_file.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/loading_overlay.dart';
import '../services/conversion_service.dart';

/// Universal converter – any format to any format
class ConverterScreen extends ConsumerStatefulWidget {
  const ConverterScreen({super.key});

  @override
  ConsumerState<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends ConsumerState<ConverterScreen> {
  // State
  ConvertFormat? _sourceFormat;
  ConversionRoute? _selectedRoute;
  List<String> _selectedFiles = [];
  bool _isConverting = false;
  double _progress = 0;
  String? _resultPath;
  List<String>? _resultPaths; // For PDF→Images (multiple outputs)
  String? _errorMsg;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Convert'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Step 1: Source format
                _buildStepHeader('1', 'Select source format', isDark),
                const SizedBox(height: 12),
                _buildSourceSelector(isDark),
                const SizedBox(height: 24),

                // Step 2: Target format
                if (_sourceFormat != null) ...[
                  _buildStepHeader('2', 'Select target format', isDark),
                  const SizedBox(height: 12),
                  _buildTargetSelector(isDark),
                  const SizedBox(height: 24),
                ],

                // Step 3: File picker
                if (_selectedRoute != null) ...[
                  _buildStepHeader('3', 'Choose file(s)', isDark),
                  const SizedBox(height: 12),
                  _buildFilePicker(isDark),
                  const SizedBox(height: 12),

                  if (_selectedFiles.isNotEmpty) ...[
                    _buildFileList(isDark),
                    const SizedBox(height: 20),
                    if (!_isConverting) _buildConvertButton(),
                  ],
                ],

                // Result
                if (_resultPath != null || _resultPaths != null)
                  _buildResult(isDark),
              ],
            ),
          ),

          if (_isConverting)
            LoadingOverlay(
              message: 'Converting ${_selectedRoute?.label ?? ""}...',
              progress: _progress,
            ),
        ],
      ),
    );
  }

  // ─── Step header ───

  Widget _buildStepHeader(String num, String label, bool isDark) {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: const BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(num,
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 13)),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
            color: isDark ? AppColors.textOnDark : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  // ─── Source format selector ───

  Widget _buildSourceSelector(bool isDark) {
    final sources = ConvertFormat.values;
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: sources.map((fmt) {
        final isSelected = _sourceFormat == fmt;
        return _formatChip(
          label: fmt.label,
          icon: _iconForFormat(fmt),
          color: _colorForFormat(fmt),
          isSelected: isSelected,
          isDark: isDark,
          onTap: () => setState(() {
            _sourceFormat = fmt;
            _selectedRoute = null;
            _selectedFiles = [];
            _resultPath = null;
            _resultPaths = null;
            _errorMsg = null;
          }),
        );
      }).toList(),
    );
  }

  // ─── Target format selector ───

  Widget _buildTargetSelector(bool isDark) {
    final routes = ConversionService.getRoutesForSource(_sourceFormat!);
    if (routes.isEmpty) {
      return _emptyHint('No conversions available for ${_sourceFormat!.label}');
    }

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: routes.map((route) {
        final isSelected = _selectedRoute == route;
        final isMerge = route.source == ConvertFormat.pdf &&
            route.target == ConvertFormat.pdf;
        final label = isMerge ? 'Merge PDFs' : route.target.label;

        return _formatChip(
          label: label,
          icon: _iconForFormat(route.target),
          color: _colorForFormat(route.target),
          isSelected: isSelected,
          isDark: isDark,
          available: route.available,
          onTap: route.available
              ? () => setState(() {
                    _selectedRoute = route;
                    _selectedFiles = [];
                    _resultPath = null;
                    _resultPaths = null;
                    _errorMsg = null;
                  })
              : () => _showComingSoon(),
        );
      }).toList(),
    );
  }

  // ─── Format chip widget ───

  Widget _formatChip({
    required String label,
    required IconData icon,
    required Color color,
    required bool isSelected,
    required bool isDark,
    bool available = true,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppTheme.animFast,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary
              : isDark
                  ? AppColors.cardDark
                  : Colors.white,
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          border: Border.all(
            color: isSelected
                ? AppColors.primary
                : isDark
                    ? AppColors.dividerDark
                    : AppColors.dividerLight,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 20,
              color: isSelected
                  ? Colors.white
                  : !available
                      ? (isDark ? Colors.white24 : Colors.grey.shade400)
                      : color,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isSelected
                    ? Colors.white
                    : !available
                        ? (isDark ? Colors.white24 : Colors.grey.shade400)
                        : isDark
                            ? AppColors.textOnDark
                            : AppColors.textPrimary,
              ),
            ),
            if (!available) ...[
              const SizedBox(width: 6),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  'Soon',
                  style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: AppColors.warning),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ─── File picker ───

  Widget _buildFilePicker(bool isDark) {
    return GestureDetector(
      onTap: _pickFiles,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardDark : Colors.white,
          borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
          border: Border.all(
            color: AppColors.primary.withValues(alpha: 0.3),
            width: 2,
            strokeAlign: BorderSide.strokeAlignInside,
          ),
        ),
        child: Column(
          children: [
            Icon(Icons.cloud_upload_rounded,
                size: 44,
                color: AppColors.primary.withValues(alpha: 0.6)),
            const SizedBox(height: 10),
            Text(
              _selectedFiles.isEmpty ? 'Tap to select files' : 'Tap to change',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.primary.withValues(alpha: 0.8),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _selectedRoute?.description ?? 'Select files',
              style: TextStyle(
                fontSize: 12,
                color: isDark ? AppColors.textOnDarkSec : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Selected files list ───

  Widget _buildFileList(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${_selectedFiles.length} file(s) selected',
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
        ),
        const SizedBox(height: 8),
        ...List.generate(_selectedFiles.length, (i) {
          final name =
              _selectedFiles[i].split('/').last.split('\\').last;
          return Container(
            margin: const EdgeInsets.only(bottom: 6),
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: isDark ? AppColors.cardDark : Colors.grey.shade50,
              borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
            ),
            child: Row(
              children: [
                Icon(
                  _iconForFormat(_selectedRoute!.source),
                  size: 18,
                  color: _colorForFormat(_selectedRoute!.source),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13)),
                ),
                GestureDetector(
                  onTap: () => setState(() => _selectedFiles.removeAt(i)),
                  child: Icon(Icons.close_rounded,
                      size: 18,
                      color: isDark ? Colors.white38 : Colors.grey.shade400),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  // ─── Convert button ───

  Widget _buildConvertButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _convert,
        icon: const Icon(Icons.swap_horiz_rounded),
        label: Text('Convert to ${_selectedRoute?.target.label ?? ""}'),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }

  // ─── Result ───

  Widget _buildResult(bool isDark) {
    final paths = _resultPaths ?? [if (_resultPath != null) _resultPath!];
    final count = paths.length;

    return Container(
      margin: const EdgeInsets.only(top: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          const Icon(Icons.check_circle_rounded,
              color: AppColors.success, size: 44),
          const SizedBox(height: 10),
          Text(
            'Conversion Complete!',
            style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 15,
                color: AppColors.success),
          ),
          const SizedBox(height: 4),
          Text(
            '$count file(s) created',
            style: TextStyle(
                fontSize: 12,
                color: isDark ? AppColors.textOnDarkSec : AppColors.textSecondary),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              OutlinedButton.icon(
                onPressed: () async {
                  await Share.shareXFiles(
                      paths.map((p) => XFile(p)).toList());
                },
                icon: const Icon(Icons.share_rounded, size: 18),
                label: const Text('Share'),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: () {
                  if (paths.isNotEmpty) OpenFile.open(paths.first);
                },
                icon: const Icon(Icons.open_in_new_rounded, size: 18),
                label: const Text('Open'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Empty/hint text ───

  Widget _emptyHint(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(text,
          style: TextStyle(
              fontSize: 13,
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.4))),
    );
  }

  // ─── Coming soon toast ───

  void _showComingSoon() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('This conversion is coming soon!'),
        backgroundColor: AppColors.warning,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  // ─── Format helpers ───

  IconData _iconForFormat(ConvertFormat fmt) {
    switch (fmt) {
      case ConvertFormat.pdf:
        return Icons.picture_as_pdf_rounded;
      case ConvertFormat.image:
        return Icons.image_rounded;
      case ConvertFormat.text:
        return Icons.description_rounded;
      case ConvertFormat.word:
        return Icons.article_rounded;
    }
  }

  Color _colorForFormat(ConvertFormat fmt) {
    switch (fmt) {
      case ConvertFormat.pdf:
        return AppColors.iconFgRed;
      case ConvertFormat.image:
        return AppColors.iconFgGreen;
      case ConvertFormat.text:
        return AppColors.iconFgBlue;
      case ConvertFormat.word:
        return AppColors.iconFgIndigo;
    }
  }

  // ─── File picker ───

  Future<void> _pickFiles() async {
    try {
      FileType fileType;
      List<String>? extensions;
      bool allowMultiple = true;

      switch (_selectedRoute!.source) {
        case ConvertFormat.image:
          fileType = FileType.image;
          break;
        case ConvertFormat.text:
          fileType = FileType.custom;
          extensions = ['txt'];
          allowMultiple = false;
          break;
        case ConvertFormat.word:
          fileType = FileType.custom;
          extensions = ['docx', 'doc'];
          allowMultiple = false;
          break;
        case ConvertFormat.pdf:
          fileType = FileType.custom;
          extensions = ['pdf'];
          // Merge = multiple, others = single
          final isMerge = _selectedRoute!.target == ConvertFormat.pdf;
          allowMultiple = isMerge;
          break;
      }

      final result = await FilePicker.platform.pickFiles(
        type: fileType,
        allowMultiple: allowMultiple,
        allowedExtensions: extensions,
      );

      if (result != null && result.files.isNotEmpty) {
        setState(() {
          _selectedFiles = result.paths.whereType<String>().toList();
          _resultPath = null;
          _resultPaths = null;
          _errorMsg = null;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking files: $e')),
        );
      }
    }
  }

  // ─── Execute conversion ───

  Future<void> _convert() async {
    if (_selectedFiles.isEmpty || _selectedRoute == null) return;

    setState(() {
      _isConverting = true;
      _progress = 0;
      _resultPath = null;
      _resultPaths = null;
      _errorMsg = null;
    });

    try {
      final route = _selectedRoute!;
      final service = ConversionService.instance;

      if (route.source == ConvertFormat.image &&
          route.target == ConvertFormat.pdf) {
        // Image → PDF
        final result = await service.imagesToPdf(
          _selectedFiles,
          onProgress: (p) {
            if (mounted) setState(() => _progress = p);
          },
        );
        _resultPath = result;
      } else if (route.source == ConvertFormat.text &&
          route.target == ConvertFormat.pdf) {
        // Text → PDF
        final text = await File(_selectedFiles.first).readAsString();
        _resultPath = await service.textToPdf(text);
      } else if (route.source == ConvertFormat.word &&
          route.target == ConvertFormat.pdf) {
        // Word → PDF
        _resultPath = await service.docxToPdf(
          _selectedFiles.first,
          onProgress: (p) {
            if (mounted) setState(() => _progress = p);
          },
        );
      } else if (route.source == ConvertFormat.pdf &&
          route.target == ConvertFormat.pdf) {
        // Merge PDFs
        _resultPath = await service.mergePdfs(_selectedFiles);
      } else if (route.source == ConvertFormat.pdf &&
          route.target == ConvertFormat.image) {
        // PDF → Images
        final images = await service.pdfToImages(
          _selectedFiles.first,
          onProgress: (p) {
            if (mounted) setState(() => _progress = p);
          },
        );
        _resultPaths = images;
      } else if (route.source == ConvertFormat.pdf &&
          route.target == ConvertFormat.text) {
        // PDF → Text
        _resultPath = await service.pdfToText(
          _selectedFiles.first,
          onProgress: (p) {
            if (mounted) setState(() => _progress = p);
          },
        );
      }
    } catch (e) {
      _errorMsg = e.toString();
    }

    if (mounted) {
      setState(() {
        _isConverting = false;
        _progress = 1.0;
      });

      if (_resultPath == null && (_resultPaths == null || _resultPaths!.isEmpty)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_errorMsg ?? 'Conversion failed. Please try again.'),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Conversion successful!'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    }
  }
}
