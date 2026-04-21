import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/database_service.dart';
import '../../data/models/file_model.dart';
import '../providers/theme_provider.dart';
import '../widgets/module_card.dart';
import '../widgets/file_list_tile.dart';
import '../../features/converter/screens/converter_screen.dart';
import '../../features/compressor/screens/compressor_screen.dart';
import '../../features/scanner/screens/scanner_screen.dart';
import '../../features/ocr/screens/ocr_screen.dart';
import '../../features/file_manager/screens/file_manager_screen.dart';
import '../../features/pdf_viewer/screens/pdf_viewer_screen.dart';
import '../../features/signature/screens/signature_screen.dart';
import 'package:open_file/open_file.dart';
import 'package:share_plus/share_plus.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  List<FileModel> _recentFiles = [];

  @override
  void initState() {
    super.initState();
    _loadRecentFiles();
  }

  Future<void> _loadRecentFiles() async {
    try {
      final files = await DatabaseService.instance.getRecentFiles(limit: 5);
      if (mounted) setState(() => _recentFiles = files);
    } catch (_) {}
  }

  void _navigateTo(Widget screen) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, animation, __) => screen,
        transitionsBuilder: (_, animation, __, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1, 0),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            )),
            child: child,
          );
        },
        transitionDuration: AppTheme.animNormal,
      ),
    ).then((_) => _loadRecentFiles());
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(themeModeProvider); // watch to trigger rebuild on toggle
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // ───── App Bar ─────
            SliverAppBar(
              floating: true,
              snap: true,
              elevation: 0,
              toolbarHeight: 60,
              backgroundColor: Colors.transparent,
              title: Row(
                children: [
                  // Logo
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset(
                        'assets/images/logo.png',
                        width: 36,
                        height: 36,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    AppStrings.homeTitle,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? AppColors.textOnDark
                          : AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              actions: [
                // Search
                IconButton(
                  icon: Icon(
                    Icons.search_rounded,
                    color: isDark
                        ? AppColors.textOnDarkSec
                        : AppColors.textSecondary,
                  ),
                  onPressed: () => _navigateTo(const FileManagerScreen()),
                ),
                // Theme toggle
                IconButton(
                  icon: Icon(
                    isDark
                        ? Icons.light_mode_rounded
                        : Icons.dark_mode_rounded,
                    color: isDark
                        ? AppColors.textOnDarkSec
                        : AppColors.textSecondary,
                  ),
                  onPressed: () =>
                      ref.read(themeModeProvider.notifier).toggleTheme(),
                ),
                const SizedBox(width: 4),
              ],
            ),

            // ───── Quick Actions Grid ─────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Row 1
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        QuickActionButton(
                          icon: Icons.transform_rounded,
                          label: AppStrings.convert,
                          iconColor: AppColors.iconFgBlue,
                          bgColor: AppColors.iconBgBlue,
                          onTap: () => _navigateTo(const ConverterScreen()),
                        ),
                        QuickActionButton(
                          icon: Icons.draw_rounded,
                          label: AppStrings.eSignPdf,
                          iconColor: AppColors.iconFgPink,
                          bgColor: AppColors.iconBgPink,
                          onTap: () => _navigateTo(const SignatureScreen()),
                        ),
                        QuickActionButton(
                          icon: Icons.call_split_rounded,
                          label: AppStrings.splitPdf,
                          iconColor: AppColors.iconFgGreen,
                          bgColor: AppColors.iconBgGreen,
                          onTap: () => _navigateTo(const ConverterScreen()),
                        ),
                        QuickActionButton(
                          icon: Icons.merge_type_rounded,
                          label: AppStrings.mergePdf,
                          iconColor: AppColors.iconFgOrange,
                          bgColor: AppColors.iconBgOrange,
                          onTap: () => _navigateTo(const ConverterScreen()),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Row 2
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        QuickActionButton(
                          icon: Icons.text_snippet_rounded,
                          label: AppStrings.ocr,
                          iconColor: AppColors.iconFgPurple,
                          bgColor: AppColors.iconBgPurple,
                          onTap: () => _navigateTo(const OcrScreen()),
                        ),
                        QuickActionButton(
                          icon: Icons.lock_rounded,
                          label: AppStrings.protectPdf,
                          iconColor: AppColors.iconFgTeal,
                          bgColor: AppColors.iconBgTeal,
                          onTap: () => _navigateTo(const PdfViewerScreen()),
                        ),
                        QuickActionButton(
                          icon: Icons.compress_rounded,
                          label: AppStrings.compressPdf,
                          iconColor: AppColors.iconFgRose,
                          bgColor: AppColors.iconBgRose,
                          onTap: () => _navigateTo(const CompressorScreen()),
                        ),
                        QuickActionButton(
                          icon: Icons.apps_rounded,
                          label: AppStrings.allTools,
                          iconColor: AppColors.iconFgSlate,
                          bgColor: AppColors.iconBgSlate,
                          onTap: () => _showAllToolsSheet(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // ───── Recent Files Header ─────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      AppStrings.recentFiles,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? AppColors.textOnDark
                            : AppColors.textPrimary,
                      ),
                    ),
                    TextButton(
                      onPressed: () => _navigateTo(const FileManagerScreen()),
                      child: Text(
                        'View All',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ───── Recent Files List ─────
            if (_recentFiles.isEmpty)
              SliverToBoxAdapter(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.all(40),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.cardDark : AppColors.cardLight,
                    borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
                    border: Border.all(
                      color: isDark
                          ? AppColors.borderDark.withValues(alpha: 0.3)
                          : AppColors.borderLight,
                      width: 0.5,
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.description_outlined,
                        size: 48,
                        color: isDark
                            ? AppColors.textOnDarkSec
                            : AppColors.textTertiary,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        AppStrings.noRecentFiles,
                        style: TextStyle(
                          fontSize: 14,
                          color: isDark
                              ? AppColors.textOnDarkSec
                              : AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Scan or convert a document to get started',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark
                              ? AppColors.textOnDarkSec.withValues(alpha: 0.6)
                              : AppColors.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final file = _recentFiles[index];
                    return FileListTile(
                      name: file.name,
                      type: file.type,
                      size: file.size,
                      createdAt: DateTime.tryParse(file.createdAt) ?? DateTime.now(),
                      onTap: () {
                        if (file.path.isNotEmpty) {
                          OpenFile.open(file.path);
                        }
                      },
                      onShare: () {
                        if (file.path.isNotEmpty) {
                          Share.shareXFiles([XFile(file.path)]);
                        }
                      },
                      onMore: () {},
                    );
                  },
                  childCount: _recentFiles.length,
                ),
              ),

            // Bottom padding
            const SliverToBoxAdapter(
              child: SizedBox(height: 32),
            ),
          ],
        ),
      ),
    );
  }

  void _showAllToolsSheet() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.85,
        minChildSize: 0.4,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
              child: Text(
                AppStrings.allTools,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: isDark
                      ? AppColors.textOnDark
                      : AppColors.textPrimary,
                ),
              ),
            ),
            Expanded(
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  _toolItem(Icons.transform_rounded, AppStrings.convert,
                      'Image, Text → PDF', AppColors.iconFgBlue,
                      () => _navigateTo(const ConverterScreen())),
                  _toolItem(Icons.compress_rounded, AppStrings.compress,
                      'Reduce file size', AppColors.iconFgRose,
                      () => _navigateTo(const CompressorScreen())),
                  _toolItem(Icons.document_scanner_rounded, AppStrings.scan,
                      'Scan documents', AppColors.iconFgPurple,
                      () => _navigateTo(const ScannerScreen())),
                  _toolItem(Icons.text_snippet_rounded, AppStrings.ocr,
                      'Extract text from images', AppColors.iconFgGreen,
                      () => _navigateTo(const OcrScreen())),
                  _toolItem(Icons.folder_rounded, AppStrings.files,
                      'Manage your files', AppColors.iconFgOrange,
                      () => _navigateTo(const FileManagerScreen())),
                  _toolItem(Icons.visibility_rounded, AppStrings.pdfViewer,
                      'View PDF documents', AppColors.iconFgTeal,
                      () => _navigateTo(const PdfViewerScreen())),
                  _toolItem(Icons.draw_rounded, AppStrings.signature,
                      'Sign & annotate', AppColors.iconFgPink,
                      () => _navigateTo(const SignatureScreen())),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _toolItem(IconData icon, String title, String subtitle,
      Color color, VoidCallback onTap) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListTile(
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
      contentPadding: const EdgeInsets.symmetric(vertical: 4),
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: isDark
              ? color.withValues(alpha: 0.12)
              : color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color, size: 22),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w500,
          color: isDark ? AppColors.textOnDark : AppColors.textPrimary,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 12,
          color: isDark ? AppColors.textOnDarkSec : AppColors.textSecondary,
        ),
      ),
      trailing: Icon(
        Icons.chevron_right_rounded,
        color: isDark ? AppColors.textOnDarkSec : AppColors.textTertiary,
      ),
    );
  }
}
