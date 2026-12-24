import 'package:flutter/material.dart';
import 'package:pdf_viewer/app/pdf_routes.dart';
import 'package:pdf_viewer/app/theme/app_colors.dart';
import 'package:pdf_viewer/controllers/files_controller.dart';
import 'package:pdf_viewer/screens/folder_screen.dart';
import 'package:pdf_viewer/services/storage_permission_service.dart';
import 'package:pdf_viewer/widgets/common/empty_state.dart';
import 'package:pdf_viewer/widgets/common/permission_banner.dart';
import 'package:pdf_viewer/widgets/files/continue_reading_card.dart';
import 'package:pdf_viewer/widgets/files/files_header.dart';
import 'package:pdf_viewer/widgets/files/folder_grid.dart';
import 'package:pdf_viewer/widgets/files/pdf_file_list.dart';
import 'package:pdf_viewer/widgets/files/selection_bar.dart';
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
      builder: (context, _) => PopScope(
        canPop: !_c.selectionMode,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _c.endSelection();
        },
        child: Scaffold(
          bottomNavigationBar: _c.selectionMode
              ? SelectionBar(controller: _c)
              : null,
          body: SafeArea(
            bottom: false,
            child: RefreshIndicator(
              onRefresh: _c.canBrowse ? _c.rescan : _c.refreshAccess,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
                    sliver: SliverMainAxisGroup(slivers: _slivers(context)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _slivers(BuildContext context) {
    final cont = _c.continueReading;
    return [
      SliverToBoxAdapter(
        child: FilesHeader(
          selecting: _c.selectionMode,
          onNewFolder: _onNewFolder,
          onSelect: _c.canBrowse
              ? (_c.selectionMode ? _c.endSelection : _c.startSelection)
              : null,
        ),
      ),
      if (cont != null) ...[
        _gap(28),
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
      _gap(28),
      SliverToBoxAdapter(
        child: StorageBreadcrumb(parts: _c.breadcrumbFor(_c.rootPath)),
      ),
      if (firstScan) ...[
        _gap(40),
        _spinner(),
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.only(top: 12),
            child: Text('Looking for PDFs…', textAlign: TextAlign.center),
          ),
        ),
      ] else ...[
        if (folders.isNotEmpty) ...[
          _gap(16),
          FolderGrid(
            folders: folders,
            onOpen: (f) => FolderScreen.open(context, _c, f.path),
          ),
        ],
        _gap(36),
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
              onSortChanged: _c.setSort,
              onToggleLayout: _c.toggleLayout,
            ),
          ),
          _gap(14),
          PdfFileList(files: files, controller: _c),
        ],
      ],
    ];
  }

  /// Banner + recently opened files, when access is denied or unsupported.
  List<Widget> _noAccessSlivers(BuildContext context) {
    final recent = _c.recentlyOpened;
    return [
      _gap(28),
      SliverToBoxAdapter(
        child: PermissionBanner(
          canRequest: _c.access == StorageAccess.denied,
          onAllow: _c.requestAccess,
          onPickFile: () => pickAndOpenPdf(context, _c),
        ),
      ),
      if (recent.isNotEmpty) ...[
        _gap(32),
        SliverToBoxAdapter(
          child: Text(
            'Recently opened',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontSize: 18,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        _gap(14),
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
