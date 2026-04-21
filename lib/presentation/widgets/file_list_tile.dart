import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/file_utils.dart';

/// ProScan-style file list tile with thumbnail, name, date, share + menu
class FileListTile extends StatelessWidget {
  final String name;
  final String type;
  final int size;
  final DateTime createdAt;
  final VoidCallback? onTap;
  final VoidCallback? onShare;
  final VoidCallback? onMore;

  const FileListTile({
    super.key,
    required this.name,
    required this.type,
    required this.size,
    required this.createdAt,
    this.onTap,
    this.onShare,
    this.onMore,
  });

  IconData _getIcon() {
    switch (type) {
      case 'pdf':
        return Icons.picture_as_pdf_rounded;
      case 'image':
        return Icons.image_rounded;
      case 'video':
        return Icons.videocam_rounded;
      case 'audio':
        return Icons.audiotrack_rounded;
      default:
        return Icons.insert_drive_file_rounded;
    }
  }

  Color _getIconColor() {
    switch (type) {
      case 'pdf':
        return AppColors.iconFgRose;
      case 'image':
        return AppColors.iconFgBlue;
      case 'video':
        return AppColors.iconFgPurple;
      case 'audio':
        return AppColors.iconFgOrange;
      default:
        return AppColors.iconFgSlate;
    }
  }

  Color _getIconBgColor() {
    switch (type) {
      case 'pdf':
        return AppColors.iconBgRose;
      case 'image':
        return AppColors.iconBgBlue;
      case 'video':
        return AppColors.iconBgPurple;
      case 'audio':
        return AppColors.iconBgOrange;
      default:
        return AppColors.iconBgSlate;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final iconColor = _getIconColor();
    final bgColor = isDark
        ? iconColor.withValues(alpha: 0.12)
        : _getIconBgColor();

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(
          children: [
            // Thumbnail
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(_getIcon(), color: iconColor, size: 24),
            ),
            const SizedBox(width: 14),

            // Name + date
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: isDark
                          ? AppColors.textOnDark
                          : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${_formatDate(createdAt)}  ${FileUtils.formatFileSize(size)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark
                          ? AppColors.textOnDarkSec
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            // Share button
            if (onShare != null)
              IconButton(
                icon: Icon(
                  Icons.share_outlined,
                  size: 20,
                  color: isDark
                      ? AppColors.textOnDarkSec
                      : AppColors.textTertiary,
                ),
                onPressed: onShare,
                splashRadius: 20,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
              ),

            // More menu
            IconButton(
              icon: Icon(
                Icons.more_vert_rounded,
                size: 20,
                color: isDark
                    ? AppColors.textOnDarkSec
                    : AppColors.textTertiary,
              ),
              onPressed: onMore,
              splashRadius: 20,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    final y = date.year;
    final h = date.hour.toString().padLeft(2, '0');
    final min = date.minute.toString().padLeft(2, '0');
    return '$m/$d/$y  $h:$min';
  }
}
