import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/file_utils.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/services/database_service.dart';
import '../../../core/widgets/loading_overlay.dart';
import '../../../data/models/file_model.dart';

/// Compressor screen – compress images and PDFs
class CompressorScreen extends StatefulWidget {
  const CompressorScreen({super.key});

  @override
  State<CompressorScreen> createState() => _CompressorScreenState();
}

class _CompressorScreenState extends State<CompressorScreen> {
  String? _selectedFilePath;
  String? _fileName;
  int? _originalSize;
  int? _compressedSize;
  bool _isCompressing = false;
  String? _resultPath;
  int _qualityLevel = 1; // 0=Low, 1=Medium, 2=High

  final _qualityLabels = [
    AppStrings.compressionLow,
    AppStrings.compressionMedium,
    AppStrings.compressionHigh,
  ];
  final _qualityValues = [30, 60, 85];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.compress),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // File selection
                _buildFileSelector(),
                const SizedBox(height: 24),

                // Quality slider
                if (_selectedFilePath != null) ...[
                  _buildQualitySelector(),
                  const SizedBox(height: 20),

                  // Size prediction
                  _buildSizePrediction(),
                  const SizedBox(height: 24),

                  // Compress button
                  if (!_isCompressing) _buildCompressButton(),
                ],

                // Result
                if (_resultPath != null) ...[
                  const SizedBox(height: 24),
                  _buildResult(),
                ],
              ],
            ),
          ),

          if (_isCompressing)
            const LoadingOverlay(message: 'Compressing...'),
        ],
      ),
    );
  }

  Widget _buildFileSelector() {
    return GestureDetector(
      onTap: _pickFile,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
          border: Border.all(
            color: AppColors.iconFgTeal.withValues(alpha: 0.3),
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Icon(
              _selectedFilePath != null
                  ? Icons.check_circle_rounded
                  : Icons.add_photo_alternate_rounded,
              size: 48,
              color: _selectedFilePath != null
                  ? AppColors.success
                  : AppColors.iconFgTeal,
            ),
            const SizedBox(height: 12),
            Text(
              _fileName ?? 'Select Image to Compress',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurface,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (_originalSize != null) ...[
              const SizedBox(height: 4),
              Text(
                'Original: ${FileUtils.formatFileSize(_originalSize!)}',
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.5),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildQualitySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Compression Level',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
        ),
        const SizedBox(height: 12),
        Row(
          children: List.generate(3, (i) {
            final isSelected = i == _qualityLevel;
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _qualityLevel = i),
                child: AnimatedContainer(
                  duration: AppTheme.animFast,
                  margin: EdgeInsets.only(right: i < 2 ? 10 : 0),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    gradient: isSelected
                        ? const LinearGradient(
                            colors: [AppColors.iconFgTeal, AppColors.primary])
                        : null,
                    color: isSelected
                        ? null
                        : Theme.of(context).colorScheme.surface,
                    borderRadius:
                        BorderRadius.circular(AppTheme.radiusMedium),
                    border: Border.all(
                      color: isSelected
                          ? Colors.transparent
                          : Theme.of(context)
                              .colorScheme
                              .outline
                              .withValues(alpha: 0.2),
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        _qualityLabels[i],
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? Colors.white
                              : Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_qualityValues[i]}%',
                        style: TextStyle(
                          fontSize: 11,
                          color: isSelected
                              ? Colors.white70
                              : Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withValues(alpha: 0.5),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildSizePrediction() {
    if (_originalSize == null) return const SizedBox();
    final estimated =
        (_originalSize! * _qualityValues[_qualityLevel] / 100).round();
    final savings = _originalSize! - estimated;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.info.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatColumn(
              'Original', FileUtils.formatFileSize(_originalSize!)),
          Container(
              width: 1,
              height: 36,
              color: AppColors.info.withValues(alpha: 0.2)),
          _buildStatColumn(
              'Estimated', FileUtils.formatFileSize(estimated)),
          Container(
              width: 1,
              height: 36,
              color: AppColors.info.withValues(alpha: 0.2)),
          _buildStatColumn(
            'Savings',
            FileUtils.formatFileSize(savings),
            color: AppColors.success,
          ),
        ],
      ),
    );
  }

  Widget _buildStatColumn(String label, String value, {Color? color}) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Theme.of(context)
                .colorScheme
                .onSurface
                .withValues(alpha: 0.5),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: color ?? Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    );
  }

  Widget _buildCompressButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _compress,
        icon: const Icon(Icons.compress_rounded),
        label: const Text('Compress Now'),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          backgroundColor: AppColors.iconFgTeal,
        ),
      ),
    );
  }

  Widget _buildResult() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          const Icon(Icons.check_circle_rounded,
              color: AppColors.success, size: 48),
          const SizedBox(height: 12),
          const Text(
            'Compression Complete!',
            style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 16,
                color: AppColors.success),
          ),
          if (_compressedSize != null && _originalSize != null) ...[
            const SizedBox(height: 8),
            Text(
              '${FileUtils.formatFileSize(_originalSize!)} → ${FileUtils.formatFileSize(_compressedSize!)}',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.image);
    if (result != null && result.files.single.path != null) {
      final path = result.files.single.path!;
      final size = await FileUtils.getFileSize(path);
      setState(() {
        _selectedFilePath = path;
        _fileName = result.files.single.name;
        _originalSize = size;
        _resultPath = null;
        _compressedSize = null;
      });
    }
  }

  Future<void> _compress() async {
    if (_selectedFilePath == null) return;

    setState(() => _isCompressing = true);

    try {
      final outputName =
          FileUtils.generateFileName('compressed', 'jpg');
      final outputPath =
          '${StorageService.instance.compressedPath}/$outputName';

      final result = await FlutterImageCompress.compressAndGetFile(
        _selectedFilePath!,
        outputPath,
        quality: _qualityValues[_qualityLevel],
      );

      if (result != null) {
        final compressedSize = await result.length();

        // Save to database
        await DatabaseService.instance.insertFile(
          FileModel(
            id: const Uuid().v4(),
            name: outputName,
            path: result.path,
            size: compressedSize,
            type: 'image',
            category: 'compressed',
            createdAt: DateTime.now().toIso8601String(),
          ),
        );

        setState(() {
          _resultPath = result.path;
          _compressedSize = compressedSize;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Compression failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isCompressing = false);
    }
  }
}
