import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:pdf_viewer/app/theme/reader_theme.dart';
import 'package:pdf_viewer/controllers/files_controller.dart';
import 'package:pdf_viewer/screens/organize_pages_screen.dart';
import 'package:pdf_viewer/widgets/common/soon_badge.dart';
import 'package:pdf_viewer/widgets/fast_pdf_scroll_physics.dart';
import 'package:pdf_viewer/widgets/files/file_actions_sheet.dart';
import 'package:pdf_viewer/widgets/reader/find_bar.dart';
import 'package:pdf_viewer/widgets/reader/reader_header.dart';
import 'package:pdf_viewer/widgets/reader/reader_panel.dart';
import 'package:pdfrx/pdfrx.dart';

/// The reader, from the "Reader" design: header with bookmark and share,
/// the pages, and a panel with page slider, page colours and tools.
class PdfViewerScreen extends StatefulWidget {
  const PdfViewerScreen({
    super.key,
    required this.controller,
    required this.filePath,
    this.initialPage = 1,
  });

  final FilesController controller;
  final String filePath;
  final int initialPage;

  @override
  State<PdfViewerScreen> createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends State<PdfViewerScreen> {
  final _viewer = PdfViewerController();
  late final _searcher = PdfTextSearcher(_viewer)..addListener(_onSearch);

  ReaderTheme _theme = ReaderTheme.day;
  int _page = 1;
  int _pageCount = 0;
  bool _finding = false;

  /// Changes after "Organise pages" saved, to load the file again.
  int _generation = 0;

  FilesController get _c => widget.controller;

  @override
  void initState() {
    super.initState();
    _page = widget.initialPage < 1 ? 1 : widget.initialPage;
  }

  @override
  void dispose() {
    _searcher.removeListener(_onSearch);
    _searcher.dispose();
    super.dispose();
  }

  void _onSearch() {
    if (mounted) setState(() {});
  }

  void _onViewerReady(PdfDocument document, PdfViewerController controller) {
    setState(() {
      _pageCount = document.pages.length;
      _page = controller.pageNumber ?? _page;
    });
    _record();
  }

  void _onPageChanged(int? page) {
    if (page == null || page == _page) return;
    setState(() => _page = page);
    _record();
  }

  void _record() {
    if (_pageCount > 0) {
      _c.recordReading(widget.filePath, page: _page, pageCount: _pageCount);
    }
  }

  void _seek(int page) {
    if (_viewer.isReady) _viewer.goToPage(pageNumber: page);
  }

  Future<void> _openPages() async {
    final saved = await OrganizePagesScreen.open(context, _c, widget.filePath);
    if (saved == true && mounted) {
      setState(() {
        _generation++;
        _page = 1;
        _pageCount = 0;
      });
    }
  }

  String get _findStatus {
    if (_searcher.isSearching) return 'Searching…';
    if (_searcher.pattern == null || _searcher.pattern == '') return '';
    final n = _searcher.matches.length;
    if (n == 0) return 'No matches';
    return '${(_searcher.currentIndex ?? 0) + 1} of $n';
  }

  void _closeFind() {
    _searcher.resetTextSearch();
    setState(() => _finding = false);
  }

  @override
  Widget build(BuildContext context) {
    final t = _theme;
    final hasMatches = _searcher.matches.isNotEmpty;
    final bookmarked = _c.bookmarksFor(widget.filePath).contains(_page);
    Widget viewer = PdfViewer.file(
      widget.filePath,
      key: ValueKey(_generation),
      controller: _viewer,
      initialPageNumber: _page,
      params: PdfViewerParams(
        backgroundColor: t.deskBeforeFilter,
        margin: 14,
        scrollPhysics: const FastPdfScrollPhysics(speedMultiplier: 2.0),
        onViewerReady: _onViewerReady,
        onPageChanged: _onPageChanged,
        pagePaintCallbacks: [_searcher.pageTextMatchPaintCallback],
      ),
    );
    final filter = t.pageFilter;
    if (filter != null) viewer = ColorFiltered(colorFilter: filter, child: viewer);

    return Scaffold(
      backgroundColor: t.desk,
      body: Column(
        children: [
          if (_finding)
            FindBar(
              theme: t,
              status: _findStatus,
              onChanged: (text) => text.trim().isEmpty
                  ? _searcher.resetTextSearch()
                  : _searcher.startTextSearch(text.trim()),
              onPrevious: hasMatches ? _searcher.goToPrevMatch : null,
              onNext: hasMatches ? _searcher.goToNextMatch : null,
              onClose: _closeFind,
            )
          else
            ListenableBuilder(
              listenable: _c,
              builder: (context, _) => ReaderHeader(
                theme: t,
                title: p.basenameWithoutExtension(widget.filePath),
                bookmarked: bookmarked,
                onBookmark: _pageCount == 0
                    ? null
                    : () => _c.toggleBookmark(widget.filePath, _page),
                onShare: () =>
                    runFileAction(context, () => _c.share([widget.filePath])),
              ),
            ),
          Expanded(child: viewer),
          ReaderPanel(
            theme: t,
            page: _page,
            pageCount: _pageCount,
            onSeek: _seek,
            onTheme: (theme) => setState(() => _theme = theme),
            onMarkUp: () => showComingSoon(context, 'Mark up'),
            onPages: _c.canBrowse && _pageCount > 0 ? _openPages : null,
            onSign: () => showComingSoon(context, 'Sign'),
            onFind: () => setState(() => _finding = true),
          ),
        ],
      ),
    );
  }
}
