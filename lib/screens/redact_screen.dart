import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:pdf_viewer/app/theme/app_theme.dart';
import 'package:pdf_viewer/controllers/files_controller.dart';
import 'package:pdf_viewer/controllers/redact_controller.dart';
import 'package:pdf_viewer/screens/file_created_screen.dart';
import 'package:pdf_viewer/services/file_actions_service.dart';
import 'package:pdf_viewer/services/pdf_edit_service.dart';
import 'package:pdf_viewer/widgets/common/primary_button.dart';
import 'package:pdf_viewer/widgets/common/progress_dialog.dart';
import 'package:pdf_viewer/widgets/common/square_icon_button.dart';
import 'package:pdf_viewer/widgets/common/sub_screen_header.dart';
import 'package:pdf_viewer/widgets/files/pdf_preview_builder.dart';
import 'package:pdf_viewer/widgets/redact/redact_page_view.dart';
import 'package:pdfrx/pdfrx.dart';

/// Redact: draw black boxes over pages, then save a copy in which the
/// hidden parts are really gone (those pages become pictures).
class RedactScreen extends StatefulWidget {
  const RedactScreen({super.key, required this.controller, required this.path});

  final FilesController controller;
  final String path;

  static Future<void> open(BuildContext context, FilesController controller, String path) =>
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => RedactScreen(controller: controller, path: path)),
      );

  @override
  State<RedactScreen> createState() => _RedactScreenState();
}

class _RedactScreenState extends State<RedactScreen> {
  RedactController? _redact;

  FilesController get _c => widget.controller;

  @override
  void dispose() {
    _redact?.dispose();
    super.dispose();
  }

  RedactController _controllerFor(PdfDocument? doc) {
    final redact = _redact ??= RedactController(pageCount: 1);
    if (doc != null) redact.setPageCount(doc.pages.length);
    return redact;
  }

  Future<bool> _confirmLeave() async {
    if (!(_redact?.canSave ?? false)) return true;
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave without saving?'),
        content: const Text('Your boxes will be lost.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Keep editing')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Leave')),
        ],
      ),
    );
    return leave ?? false;
  }

  Future<void> _save(RedactController redact) async {
    final out = uniquePdfPath(p.dirname(widget.path), '${baseNameOf(widget.path)} (redacted)');
    final progress = ValueNotifier('');
    final ok = await runWithProgress(
      context,
      'Saving redacted copy…',
      () async {
        await _c.rasterService.redact(
          widget.path,
          out,
          redact.allBoxes,
          onProgress: (n, total) => progress.value = pageProgressText(n, total),
        );
        return true;
      },
      failure: 'Could not save the redacted copy',
      progress: progress,
    );
    progress.dispose();
    if (ok != true || !mounted) return;
    await _c.fileChanged(out);
    if (!mounted) return;
    final pages = redact.pagesChanged;
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => FileCreatedScreen(
          controller: _c,
          path: out,
          message: pages == 1
              ? 'The redacted page is now a picture, so the hidden text is gone. The original is unchanged.'
              : 'The $pages redacted pages are now pictures, so the hidden text is gone. '
                    'The original is unchanged.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PdfPreviewBuilder(
      path: widget.path,
      builder: (context, doc) {
        final redact = _controllerFor(doc);
        return ListenableBuilder(
          listenable: redact,
          builder: (context, _) => PopScope(
            canPop: !redact.canSave,
            onPopInvokedWithResult: (didPop, _) async {
              if (didPop) return;
              final navigator = Navigator.of(context);
              if (await _confirmLeave()) navigator.pop();
            },
            child: Scaffold(
              body: Column(
                children: [
                  SubScreenHeader(
                    title: 'Redact',
                    subtitle: 'Page ${redact.page} of ${redact.pageCount}',
                    leadingIcon: Icons.close_rounded,
                    leadingTooltip: 'Close',
                    onLeading: () => Navigator.maybePop(context),
                    actions: [
                      SquareIconButton(
                        icon: Icons.undo_rounded,
                        tooltip: 'Undo',
                        onPressed: redact.canUndo ? redact.undo : null,
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(AppTheme.pagePadding, 0, AppTheme.pagePadding, 12),
                    child: Text(redact.status, style: AppTheme.meta.copyWith(fontSize: 14)),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppTheme.pagePadding),
                      child: RedactPageView(
                        document: doc,
                        pageNumber: redact.page,
                        boxes: redact.boxesOn(redact.page),
                        onBoxDrawn: redact.addBox,
                      ),
                    ),
                  ),
                  SafeArea(
                    top: false,
                    minimum: const EdgeInsets.fromLTRB(AppTheme.pagePadding, 12, AppTheme.pagePadding, 16),
                    child: Row(
                      children: [
                        SquareIconButton(
                          icon: Icons.chevron_left_rounded,
                          tooltip: 'Previous page',
                          onPressed: redact.canGoBack ? () => redact.goTo(redact.page - 1) : null,
                        ),
                        const SizedBox(width: 8),
                        SquareIconButton(
                          icon: Icons.chevron_right_rounded,
                          tooltip: 'Next page',
                          onPressed: redact.canGoForward ? () => redact.goTo(redact.page + 1) : null,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: PrimaryButton(
                            label: 'Save a copy',
                            icon: Icons.check_rounded,
                            onPressed: redact.canSave ? () => _save(redact) : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
