import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/services/permission_service.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/kind_icon.dart';
import '../../core/widgets/section_title.dart';
import '../../providers/file_library_provider.dart';
import '../../providers/settings_provider.dart';
import '../file_manager/file_manager_screen.dart';
import '../file_manager/widgets/file_tile.dart';
import '../pdf_viewer/pdf_viewer_screen.dart';
import '../scanner/screens/scanner_screen.dart';
import 'tool_catalog.dart';
import 'widgets/appearance_sheet.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  static const _recentCount = 5;

  @override
  void initState() {
    super.initState();
    if (ref.read(storagePromptProvider)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _askForStorage());
    }
  }

  /// Asked once. RatPDF keeps working in private storage when declined.
  Future<void> _askForStorage() async {
    if (await PermissionService.hasSharedStorage() || !mounted) return;
    final allow = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Where should files be saved?'),
        content: const Text(
          'Allow file access to keep your documents in a RatPDF folder that '
          'you can open from any file manager.\n\n'
          'Without access, files stay private inside the app and you can still '
          'share or export them.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep private'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Allow access'),
          ),
        ],
      ),
    );
    ref.read(storagePromptProvider.notifier).markDone();
    if (allow ?? false) {
      await PermissionService.requestSharedStorage();
      await ref.read(storageServiceProvider).refreshRoot();
    }
  }

  void _open(Widget screen) => Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    final files = ref.watch(fileLibraryProvider);
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(AppConstants.logoMark, width: 36),
            ),
            const SizedBox(width: 10),
            const Text(AppConstants.appName),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Files',
            icon: const Icon(Icons.folder_outlined),
            onPressed: () => _open(const FileManagerScreen()),
          ),
          IconButton(
            tooltip: 'Appearance',
            icon: const Icon(Icons.palette_outlined),
            onPressed: () => AppearanceSheet.show(context),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _ScanBanner(onTap: () => _open(const ScannerScreen())),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: const IconTile(Icons.menu_book_outlined),
              title: const Text(
                'Open a PDF',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: const Text('Read, zoom and search'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _open(const PdfViewerScreen()),
            ),
          ),
          const SectionTitle('Tools'),
          GridView.count(
            crossAxisCount: 4,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 0.88,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (final tool in toolCatalog)
                _ToolButton(
                  tool: tool,
                  onTap: () => _open(Builder(builder: tool.builder)),
                ),
            ],
          ),
          SectionTitle(
            'Recent files',
            trailing: TextButton(
              onPressed: () => _open(const FileManagerScreen()),
              child: const Text('View all'),
            ),
          ),
          Card(
            child: files.when(
              skipLoadingOnReload: true,
              data: (list) => list.isEmpty
                  ? const SizedBox(
                      width: double.infinity,
                      child: EmptyState(
                        icon: Icons.description_outlined,
                        title: 'No files yet',
                        message: 'Scan or convert a document to get started',
                      ),
                    )
                  : Column(
                      children: [
                        for (final (index, file)
                            in list.take(_recentCount).indexed) ...[
                          if (index > 0) const Divider(),
                          FileTile(file: file),
                        ],
                      ],
                    ),
              loading: () => const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (_, __) => ListTile(
                title: const Text('Your files could not be loaded'),
                trailing: TextButton(
                  onPressed: () => ref.invalidate(fileLibraryProvider),
                  child: const Text('Retry'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScanBanner extends StatelessWidget {
  const _ScanBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      color: colors.primary,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Icon(
                Icons.document_scanner_outlined,
                size: 36,
                color: colors.onPrimary,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Scan a document',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: colors.onPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Photograph pages and save them as a PDF',
                      style: TextStyle(color: colors.onPrimary),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_rounded, color: colors.onPrimary),
            ],
          ),
        ),
      ),
    );
  }
}

class _ToolButton extends StatelessWidget {
  const _ToolButton({required this.tool, required this.onTap});

  final Tool tool;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconTile(tool.icon, size: 42),
            const SizedBox(height: 8),
            FittedBox(
              child: Text(
                tool.label,
                style:
                    const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
