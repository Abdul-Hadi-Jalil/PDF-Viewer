import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:pdf_viewer/widgets/fast_pdf_scroll_physics.dart';
import 'package:pdfrx/pdfrx.dart';

/// Called when the viewer is ready and whenever the page changes.
typedef ReadingProgressCallback = void Function(int page, int pageCount);

class PdfViewerScreen extends StatefulWidget {
  const PdfViewerScreen({
    super.key,
    required this.filePath,
    this.initialPage = 1,
    this.onProgress,
  });

  final String filePath;
  final int initialPage;
  final ReadingProgressCallback? onProgress;

  @override
  State<PdfViewerScreen> createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends State<PdfViewerScreen> {
  final _page = ValueNotifier<int?>(null);
  int _pageCount = 0;

  void _onViewerReady(PdfDocument document, PdfViewerController controller) {
    _pageCount = document.pages.length;
    final page = controller.pageNumber ?? widget.initialPage;
    _page.value = page;
    widget.onProgress?.call(page, _pageCount);
  }

  void _onPageChanged(int? page) {
    if (page == null || page == _page.value) return;
    _page.value = page;
    if (_pageCount > 0) widget.onProgress?.call(page, _pageCount);
  }

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          p.basename(widget.filePath),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          ValueListenableBuilder<int?>(
            valueListenable: _page,
            builder: (context, page, _) => page == null || _pageCount == 0
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: Center(child: Text('$page / $_pageCount')),
                  ),
          ),
        ],
      ),
      body: PdfViewer.file(
        widget.filePath,
        initialPageNumber: widget.initialPage < 1 ? 1 : widget.initialPage,
        params: PdfViewerParams(
          scrollPhysics: const FastPdfScrollPhysics(speedMultiplier: 2.0),
          // Keep pinch zoom independent of the scrolling boost.
          //scrollPhysicsScale: ClampingScrollPhysics(),
          onViewerReady: _onViewerReady,
          onPageChanged: _onPageChanged,
        ),
      ),
    );
  }
}
