import 'package:flutter/material.dart';

import '../../data/models/file_record.dart';

/// Tinted square icon.
class IconTile extends StatelessWidget {
  const IconTile(this.icon, {super.key, this.size = 44});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(size * 0.27),
      ),
      child: Icon(icon, size: size * 0.52, color: colors.primary),
    );
  }
}

IconData iconForKind(FileKind kind) => switch (kind) {
      FileKind.pdf => Icons.picture_as_pdf_outlined,
      FileKind.image => Icons.image_outlined,
      FileKind.text => Icons.notes_rounded,
      FileKind.word => Icons.article_outlined,
      FileKind.other => Icons.insert_drive_file_outlined,
    };
