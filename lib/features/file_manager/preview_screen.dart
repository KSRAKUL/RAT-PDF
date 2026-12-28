import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/widgets/empty_state.dart';
import '../../data/models/file_record.dart';

/// Shows an image or text file.
class PreviewScreen extends StatefulWidget {
  const PreviewScreen({super.key, required this.file});

  final FileRecord file;

  @override
  State<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends State<PreviewScreen> {
  late final Future<String> _text = File(widget.file.path)
      .readAsBytes()
      .then((bytes) => utf8.decode(bytes, allowMalformed: true));

  static const _unreadable = EmptyState(
    icon: Icons.error_outline_rounded,
    title: 'Cannot show this file',
    message: 'It may have been moved or damaged',
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.file.name),
        actions: [
          IconButton(
            tooltip: 'Share',
            icon: const Icon(Icons.share_outlined),
            onPressed: () => Share.shareXFiles([XFile(widget.file.path)]),
          ),
        ],
      ),
      body: widget.file.kind == FileKind.image
          ? InteractiveViewer(
              maxScale: 6,
              child: Center(
                child: Image.file(
                  File(widget.file.path),
                  errorBuilder: (_, __, ___) => _unreadable,
                ),
              ),
            )
          : FutureBuilder(
              future: _text,
              builder: (context, snapshot) {
                if (snapshot.hasError) return _unreadable;
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: SelectableText(
                    snapshot.data!,
                    style: const TextStyle(fontSize: 15, height: 1.5),
                  ),
                );
              },
            ),
    );
  }
}
