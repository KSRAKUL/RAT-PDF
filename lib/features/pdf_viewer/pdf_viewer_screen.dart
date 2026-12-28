import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';
import 'package:syncfusion_flutter_core/theme.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

import '../../core/widgets/empty_state.dart';
import '../../core/widgets/tool_state.dart';
import '../../data/models/file_record.dart';

/// Reads a PDF with zoom, page navigation and text search. Protected files
/// ask for their password.
class PdfViewerScreen extends ConsumerStatefulWidget {
  const PdfViewerScreen({super.key, this.path});

  /// The user picks a file when omitted.
  final String? path;

  @override
  ConsumerState<PdfViewerScreen> createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends ConsumerState<PdfViewerScreen>
    with ToolState {
  final _controller = PdfViewerController();
  late String? _path = widget.path;
  PdfTextSearchResult? _search;
  bool _searching = false;
  bool _failed = false;
  int _page = 1;
  int _pageCount = 0;

  @override
  void dispose() {
    _search?.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final files = await pick(FileKind.pdf);
    if (files.isEmpty || !mounted) return;
    setState(() {
      _path = files.first.path;
      _failed = false;
      _pageCount = 0;
    });
  }

  void _find(String text) {
    if (text.trim().isEmpty) return;
    _search?.dispose();
    final result = _controller.searchText(text.trim());
    result.addListener(() {
      if (!mounted || _search != result) return;
      setState(() {});
      if (result.isSearchCompleted && !result.hasResult) {
        showMessage('"${text.trim()}" was not found');
      }
    });
    setState(() => _search = result);
  }

  void _closeSearch() {
    _search?.clear();
    setState(() {
      _searching = false;
      _search = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final path = _path;
    final loaded = path != null && !_failed;
    return PopScope(
      canPop: !_searching,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _closeSearch();
      },
      child: Scaffold(
        appBar: _searching ? _searchBar() : _titleBar(loaded ? path : null),
        body: path == null
            ? EmptyState(
                icon: Icons.menu_book_outlined,
                title: 'No PDF open',
                message: 'Choose a document from your device',
                action: FilledButton.icon(
                  onPressed: _pick,
                  icon: const Icon(Icons.folder_open_outlined),
                  label: const Text('Select PDF'),
                ),
              )
            : _failed
                ? EmptyState(
                    icon: Icons.error_outline_rounded,
                    title: 'Cannot open this PDF',
                    message: 'The file is damaged or no longer available',
                    action: OutlinedButton(
                      onPressed: _pick,
                      child: const Text('Select another PDF'),
                    ),
                  )
                : _viewer(path),
      ),
    );
  }

  Widget _viewer(String path) {
    final theme = Theme.of(context);
    final surface = theme.colorScheme.surface;
    return SfPdfViewerTheme(
      data: SfPdfViewerThemeData(
        backgroundColor: theme.scaffoldBackgroundColor,
        progressBarColor: theme.colorScheme.primary,
        scrollHeadStyle: PdfScrollHeadStyle(backgroundColor: surface),
        passwordDialogStyle: PdfPasswordDialogStyle(backgroundColor: surface),
      ),
      child: SfPdfViewer.file(
        File(path),
        key: ValueKey(path),
        controller: _controller,
        onDocumentLoaded: (details) => setState(
          () => _pageCount = details.document.pages.count,
        ),
        onPageChanged: (details) =>
            setState(() => _page = details.newPageNumber),
        onDocumentLoadFailed: (details) {
          // Wrong passwords are handled by the viewer's dialog.
          if (details.description.toLowerCase().contains('password')) {
            return;
          }
          setState(() => _failed = true);
        },
      ),
    );
  }

  AppBar _titleBar(String? path) => AppBar(
        title: Text(path == null ? 'PDF viewer' : p.basename(path)),
        actions: [
          if (path != null) ...[
            if (_pageCount > 0) Text('$_page / $_pageCount'),
            IconButton(
              tooltip: 'Search text',
              icon: const Icon(Icons.search_rounded),
              onPressed: () => setState(() => _searching = true),
            ),
            IconButton(
              tooltip: 'Share',
              icon: const Icon(Icons.share_outlined),
              onPressed: () => Share.shareXFiles([XFile(path)]),
            ),
          ],
        ],
      );

  AppBar _searchBar() {
    final search = _search;
    final hasResult = search?.hasResult ?? false;
    return AppBar(
      leading: IconButton(
        tooltip: 'Close search',
        icon: const Icon(Icons.close_rounded),
        onPressed: _closeSearch,
      ),
      titleSpacing: 0,
      title: TextField(
        autofocus: true,
        textInputAction: TextInputAction.search,
        onSubmitted: _find,
        decoration: const InputDecoration(
          hintText: 'Search in document',
          isDense: true,
        ),
      ),
      actions: [
        if (hasResult)
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: Text(
              '${search!.currentInstanceIndex}/${search.totalInstanceCount}',
            ),
          ),
        IconButton(
          tooltip: 'Previous result',
          icon: const Icon(Icons.keyboard_arrow_up_rounded),
          onPressed: hasResult ? search!.previousInstance : null,
        ),
        IconButton(
          tooltip: 'Next result',
          icon: const Icon(Icons.keyboard_arrow_down_rounded),
          onPressed: hasResult ? search!.nextInstance : null,
        ),
      ],
    );
  }
}
