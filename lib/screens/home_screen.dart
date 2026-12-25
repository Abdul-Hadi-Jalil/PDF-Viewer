import 'package:flutter/material.dart';
import 'package:pdf_viewer/app/pdf_routes.dart';
import 'package:pdf_viewer/app/theme/app_theme.dart';
import 'package:pdf_viewer/controllers/files_controller.dart';
import 'package:pdf_viewer/screens/folder_screen.dart';
import 'package:pdf_viewer/screens/select_files_screen.dart';
import 'package:pdf_viewer/services/storage_permission_service.dart';
import 'package:pdf_viewer/widgets/common/empty_state.dart';
import 'package:pdf_viewer/widgets/common/permission_banner.dart';
import 'package:pdf_viewer/widgets/files/continue_reading_card.dart';
import 'package:pdf_viewer/widgets/files/files_header.dart';
import 'package:pdf_viewer/widgets/files/folder_grid.dart';
import 'package:pdf_viewer/widgets/files/pdf_file_list.dart';
import 'package:pdf_viewer/widgets/files/sort_bar.dart';
import 'package:pdf_viewer/widgets/files/storage_breadcrumb.dart';

/// The "Files" tab: Continue reading, device folders and all PDFs.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.controller});

  final FilesController controller;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  FilesController get _c => widget.controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _c.init();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// The user may have granted access in system settings.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        _c.access == StorageAccess.denied) {
      _c.refreshAccess();
    }
  }

  void _onNewFolder() {
    if (!_c.canBrowse) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Allow storage access to create folders')),
      );
      return;
    }
    FolderScreen.createAndOpen(context, _c, _c.rootPath);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _c,
      builder: (context, _) => Scaffold(
        body: SafeArea(
          bottom: false,
          child: RefreshIndicator(
            onRefresh: _c.canBrowse ? _c.rescan : _c.refreshAccess,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppTheme.pagePadding,
                    16,
                    AppTheme.pagePadding,
                    24,
                  ),
                  sliver: SliverMainAxisGroup(slivers: _slivers(context)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _slivers(BuildContext context) {
    final cont = _c.continueReading;
    final selectable = _c.pickableFiles;
    return [
      SliverToBoxAdapter(
        child: FilesHeader(
          onNewFolder: _onNewFolder,
          onSelect: selectable.isEmpty
              ? null
              : () => SelectFilesScreen.open(context, _c, selectable),
        ),
      ),
      if (cont != null) ...[
        _gap(20),
        SliverToBoxAdapter(
          child: ContinueReadingCard(
            entry: cont,
            onTap: () => openPdf(context, _c, cont.path),
          ),
        ),
      ],
      ...switch (_c.access) {
        null => [_gap(48), _spinner()],
        StorageAccess.granted => _browseSlivers(context),
        _ => _noAccessSlivers(context),
      },
    ];
  }

  /// Folders + all PDFs, when storage access is granted.
  List<Widget> _browseSlivers(BuildContext context) {
    final firstScan = _c.scanning && !_c.hasScanned;
    final folders = _c.foldersIn(_c.rootPath);
    final files = _c.allFiles;
    return [
      _gap(20),
      SliverToBoxAdapter(
        child: StorageBreadcrumb(parts: _c.breadcrumbFor(_c.rootPath)),
      ),
      if (firstScan) ...[
        _gap(40),
        _spinner(),
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.only(top: 12),
            child: Text(
              'Looking for PDFs…',
              textAlign: TextAlign.center,
              style: AppTheme.meta,
            ),
          ),
        ),
      ] else ...[
        if (folders.isNotEmpty) ...[
          _gap(10),
          FolderGrid(
            folders: folders,
            onOpen: (f) => FolderScreen.open(context, _c, f.path),
          ),
        ],
        _gap(20),
        if (files.isEmpty)
          SliverToBoxAdapter(
            child: EmptyState(
              icon: Icons.picture_as_pdf_outlined,
              message: 'No PDFs found on this phone.',
              actionLabel: 'Open a file',
              onAction: () => pickAndOpenPdf(context, _c),
            ),
          )
        else ...[
          SliverToBoxAdapter(
            child: SortBar(
              sort: _c.sort,
              gridLayout: _c.gridLayout,
              onCycleSort: _c.cycleSort,
              onToggleLayout: _c.toggleLayout,
            ),
          ),
          _gap(6),
          PdfFileList(files: files, controller: _c),
        ],
      ],
    ];
  }

  /// Banner + recently opened files, when access is denied or unsupported.
  List<Widget> _noAccessSlivers(BuildContext context) {
    final recent = _c.recentlyOpened;
    return [
      _gap(20),
      SliverToBoxAdapter(
        child: PermissionBanner(
          canRequest: _c.access == StorageAccess.denied,
          onAllow: _c.requestAccess,
          onPickFile: () => pickAndOpenPdf(context, _c),
        ),
      ),
      if (recent.isNotEmpty) ...[
        _gap(24),
        const SliverToBoxAdapter(
          child: Text('Recently opened', style: AppTheme.label),
        ),
        _gap(10),
        PdfFileList(files: recent, controller: _c, forceList: true),
      ],
    ];
  }

  Widget _gap(double height) =>
      SliverToBoxAdapter(child: SizedBox(height: height));

  Widget _spinner() => const SliverToBoxAdapter(
    child: Center(child: CircularProgressIndicator()),
  );
}
