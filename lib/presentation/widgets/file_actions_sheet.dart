import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// ProScan-style bottom sheet with all file operations
class FileActionsSheet extends StatelessWidget {
  final String fileName;
  final String? fileDate;
  final VoidCallback? onSaveToDevice;
  final VoidCallback? onExportTo;
  final VoidCallback? onAddWatermark;
  final VoidCallback? onAddSignature;
  final VoidCallback? onSplitPdf;
  final VoidCallback? onMergePdf;
  final VoidCallback? onProtectPdf;
  final VoidCallback? onCompressPdf;
  final VoidCallback? onRename;
  final VoidCallback? onMoveToFolder;
  final VoidCallback? onPrint;
  final VoidCallback? onDelete;

  const FileActionsSheet({
    super.key,
    required this.fileName,
    this.fileDate,
    this.onSaveToDevice,
    this.onExportTo,
    this.onAddWatermark,
    this.onAddSignature,
    this.onSplitPdf,
    this.onMergePdf,
    this.onProtectPdf,
    this.onCompressPdf,
    this.onRename,
    this.onMoveToFolder,
    this.onPrint,
    this.onDelete,
  });

  static Future<void> show(BuildContext context, {
    required String fileName,
    String? fileDate,
    VoidCallback? onSaveToDevice,
    VoidCallback? onExportTo,
    VoidCallback? onAddWatermark,
    VoidCallback? onAddSignature,
    VoidCallback? onSplitPdf,
    VoidCallback? onMergePdf,
    VoidCallback? onProtectPdf,
    VoidCallback? onCompressPdf,
    VoidCallback? onRename,
    VoidCallback? onMoveToFolder,
    VoidCallback? onPrint,
    VoidCallback? onDelete,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.65,
        maxChildSize: 0.9,
        minChildSize: 0.4,
        expand: false,
        builder: (context, controller) => FileActionsSheet(
          fileName: fileName,
          fileDate: fileDate,
          onSaveToDevice: onSaveToDevice,
          onExportTo: onExportTo,
          onAddWatermark: onAddWatermark,
          onAddSignature: onAddSignature,
          onSplitPdf: onSplitPdf,
          onMergePdf: onMergePdf,
          onProtectPdf: onProtectPdf,
          onCompressPdf: onCompressPdf,
          onRename: onRename,
          onMoveToFolder: onMoveToFolder,
          onPrint: onPrint,
          onDelete: onDelete,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        // File info header
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.iconFgBlue.withValues(alpha: 0.12)
                      : AppColors.iconBgBlue,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.insert_drive_file_rounded,
                    color: AppColors.iconFgBlue, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fileName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? AppColors.textOnDark
                            : AppColors.textPrimary,
                      ),
                    ),
                    if (fileDate != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        fileDate!,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark
                              ? AppColors.textOnDarkSec
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        Divider(color: isDark ? AppColors.dividerDark : AppColors.dividerLight),

        // Action items
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: 4),
            children: [
              _actionItem(context, Icons.save_alt_rounded, 'Save to Device',
                  onSaveToDevice),
              _actionItem(context, Icons.upload_file_rounded, 'Export to...',
                  onExportTo, hasChevron: true),
              _divider(isDark),
              _actionItem(context, Icons.branding_watermark_rounded,
                  'Add Watermark', onAddWatermark),
              _actionItem(context, Icons.draw_rounded,
                  'Add Digital Signature', onAddSignature),
              _divider(isDark),
              _actionItem(context, Icons.call_split_rounded, 'Split PDF',
                  onSplitPdf),
              _actionItem(context, Icons.merge_type_rounded, 'Merge PDF',
                  onMergePdf),
              _actionItem(context, Icons.lock_rounded, 'Protect PDF',
                  onProtectPdf),
              _actionItem(context, Icons.compress_rounded, 'Compress PDF',
                  onCompressPdf),
              _divider(isDark),
              _actionItem(context, Icons.edit_rounded, 'Rename', onRename),
              _actionItem(context, Icons.drive_file_move_rounded,
                  'Move to Folder', onMoveToFolder),
              _actionItem(context, Icons.print_rounded, 'Print', onPrint),
              _divider(isDark),
              _actionItem(context, Icons.delete_rounded, 'Delete', onDelete,
                  isDestructive: true),
            ],
          ),
        ),
      ],
    );
  }

  Widget _actionItem(BuildContext context, IconData icon, String label,
      VoidCallback? onTap, {bool hasChevron = false, bool isDestructive = false}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = isDestructive
        ? AppColors.error
        : isDark
            ? AppColors.textOnDark
            : AppColors.textPrimary;
    final iconColor = isDestructive
        ? AppColors.error
        : isDark
            ? AppColors.textOnDarkSec
            : AppColors.textSecondary;

    return ListTile(
      onTap: onTap != null
          ? () {
              Navigator.pop(context);
              onTap();
            }
          : null,
      leading: Icon(icon, size: 22, color: iconColor),
      title: Text(label,
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w400, color: color)),
      trailing: hasChevron
          ? Icon(Icons.chevron_right_rounded, size: 20, color: iconColor)
          : null,
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
    );
  }

  Widget _divider(bool isDark) {
    return Divider(
      height: 1,
      indent: 20,
      endIndent: 20,
      color: isDark ? AppColors.dividerDark : AppColors.dividerLight,
    );
  }
}
