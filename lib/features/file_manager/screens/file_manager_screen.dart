import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/constants/app_strings.dart';

import '../../../core/utils/file_utils.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/services/database_service.dart';
import '../../../domain/entities/file_entity.dart';
import '../../../presentation/providers/app_provider.dart';
import '../../../presentation/widgets/file_list_tile.dart';

class FileManagerScreen extends ConsumerStatefulWidget {
  const FileManagerScreen({super.key});
  @override
  ConsumerState<FileManagerScreen> createState() => _FileManagerScreenState();
}

class _FileManagerScreenState extends ConsumerState<FileManagerScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _searchCtrl = TextEditingController();
  bool _isSearching = false;
  List<FileEntity> _searchResults = [];
  final _tabs = ['All', 'PDFs', 'Images', 'Audio', 'Video'];
  final _tabTypes = [null, 'pdf', 'image', 'audio', 'video'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                controller: _searchCtrl,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: AppStrings.searchFiles,
                  border: InputBorder.none,
                ),
                onChanged: _onSearch,
              )
            : const Text(AppStrings.files),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close_rounded : Icons.search_rounded),
            onPressed: () => setState(() {
              _isSearching = !_isSearching;
              if (!_isSearching) { _searchCtrl.clear(); _searchResults = []; }
            }),
          ),
        ],
        bottom: _isSearching ? null : TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: _tabs.map((t) => Tab(text: t)).toList(),
        ),
      ),
      body: _isSearching ? _buildSearch() : TabBarView(
        controller: _tabController,
        children: _tabs.asMap().entries.map((e) => _buildList(_tabTypes[e.key])).toList(),
      ),
    );
  }

  Widget _buildList(String? type) {
    final files = ref.watch(allFilesProvider(type));
    return files.when(
      data: (list) => list.isEmpty
          ? _emptyState()
          : ListView.separated(
              padding: const EdgeInsets.all(8),
              itemCount: list.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) => FileListTile(
                name: list[i].name, type: list[i].type,
                size: list[i].size, createdAt: list[i].createdAt,
                onMore: () => _showOptions(list[i]),
              ),
            ),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }

  Widget _buildSearch() {
    if (_searchResults.isEmpty) return _emptyState();
    return ListView.separated(
      padding: const EdgeInsets.all(8),
      itemCount: _searchResults.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (_, i) => FileListTile(
        name: _searchResults[i].name, type: _searchResults[i].type,
        size: _searchResults[i].size, createdAt: _searchResults[i].createdAt,
      ),
    );
  }

  Widget _emptyState() => Center(
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(Icons.folder_open_rounded, size: 64,
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.2)),
      const SizedBox(height: 16),
      const Text('No files yet'),
    ]),
  );

  Future<void> _onSearch(String q) async {
    if (q.isEmpty) { setState(() => _searchResults = []); return; }
    final r = await DatabaseService.instance.searchFiles(q);
    setState(() => _searchResults = r.map((m) => m.toEntity()).toList());
  }

  void _showOptions(FileEntity file) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 40, height: 4, margin: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
          ListTile(leading: const Icon(Icons.share_rounded), title: const Text('Share'),
            onTap: () { Navigator.pop(context); Share.shareXFiles([XFile(file.path)]); }),
          ListTile(leading: const Icon(Icons.edit_rounded), title: const Text('Rename'),
            onTap: () { Navigator.pop(context); _renameFile(file); }),
          ListTile(leading: Icon(Icons.delete_rounded, color: Theme.of(context).colorScheme.error),
            title: Text('Delete', style: TextStyle(color: Theme.of(context).colorScheme.error)),
            onTap: () { Navigator.pop(context); _deleteFile(file); }),
        ]),
      ),
    );
  }

  Future<void> _renameFile(FileEntity file) async {
    final ctrl = TextEditingController(text: FileUtils.getNameWithoutExtension(file.name));
    final name = await showDialog<String>(context: context, builder: (_) => AlertDialog(
      title: const Text('Rename'), content: TextField(controller: ctrl, autofocus: true),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(onPressed: () => Navigator.pop(context, ctrl.text), child: const Text('Rename')),
      ],
    ));
    if (name != null && name.isNotEmpty) {
      await StorageService.instance.renameFile(file.path, name);
      ref.invalidate(allFilesProvider(null));
      ref.invalidate(recentFilesProvider);
    }
  }

  Future<void> _deleteFile(FileEntity file) async {
    final ok = await showDialog<bool>(context: context, builder: (_) => AlertDialog(
      title: const Text('Delete'), content: Text('Delete "${file.name}"?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
          onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
      ],
    ));
    if (ok == true) {
      await StorageService.instance.deleteFile(file.path);
      await DatabaseService.instance.deleteFileRecord(file.id);
      ref.invalidate(allFilesProvider(null));
      ref.invalidate(recentFilesProvider);
    }
  }
}
