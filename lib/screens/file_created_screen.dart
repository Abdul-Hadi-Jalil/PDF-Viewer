import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:pdf_viewer/app/pdf_routes.dart';
import 'package:pdf_viewer/app/theme/app_colors.dart';
import 'package:pdf_viewer/app/theme/app_theme.dart';
import 'package:pdf_viewer/controllers/files_controller.dart';
import 'package:pdf_viewer/screens/organize_pages_screen.dart';
import 'package:pdf_viewer/utils/formatters.dart';
import 'package:pdf_viewer/widgets/common/primary_button.dart';
import 'package:pdf_viewer/widgets/common/soon_badge.dart';
import 'package:pdf_viewer/widgets/common/square_icon_button.dart';
import 'package:pdf_viewer/widgets/files/file_actions_sheet.dart';
import 'package:pdf_viewer/widgets/files/pdf_preview_builder.dart';
import 'package:pdf_viewer/widgets/files/pdf_thumbnail.dart';
import 'package:pdfrx/pdfrx.dart';

/// Shown after a tool made a new PDF (the "Merge finished" design).
class FileCreatedScreen extends StatelessWidget {
  const FileCreatedScreen({
    super.key,
    required this.controller,
    required this.path,
    this.message,
    this.extraFiles = 0,
  });

  final FilesController controller;
  final String path;

  /// Second line, e.g. "Your 3 original files are unchanged."
  final String? message;

  /// For Split: how many more files were made next to [path].
  final int extraFiles;

  void _close(BuildContext context) =>
      Navigator.of(context).popUntil((route) => route.isFirst);

  @override
  Widget build(BuildContext context) {
    final file = controller.fileFor(path);
    final folder = p.basename(p.dirname(path));
    return Scaffold(
      body: SafeArea(
        child: PdfPreviewBuilder(
          path: path,
          builder: (context, document) {
            final pages = document?.pages.length;
            final facts = [
              if (pages != null) formatPageCount(pages),
              if (file != null) formatBytes(file.sizeBytes),
            ].join(', ');
            return ListView(
              padding: const EdgeInsets.symmetric(horizontal: AppTheme.pagePadding),
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: SquareIconButton(
                      icon: Icons.close_rounded,
                      tooltip: 'Close',
                      filled: false,
                      onPressed: () => _close(context),
                    ),
                  ),
                ),
                _PageStack(document: document),
                const SizedBox(height: 24),
                Text(
                  p.basename(path),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 28,
                    height: 34 / 28,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.56,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  [
                    '${facts.isEmpty ? '' : '$facts. '}Saved in $folder.',
                    if (extraFiles > 0)
                      '$extraFiles more ${extraFiles == 1 ? 'file' : 'files'} saved next to it.',
                    ?message,
                  ].join('\n'),
                  textAlign: TextAlign.center,
                  style: AppTheme.body,
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: PrimaryButton(
                        label: 'Open',
                        onPressed: () => Navigator.of(context).pushReplacement(
                          pdfViewerRoute(controller, path),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: PrimaryButton(
                        label: 'Share',
                        icon: Icons.ios_share_rounded,
                        secondary: true,
                        onPressed: () => runFileAction(context, () => controller.share([path])),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Do more with this file',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      _MoreRow(
                        icon: Icons.gesture_rounded,
                        label: 'Sign it',
                        soon: true,
                        onTap: () => showComingSoon(context, 'Sign'),
                      ),
                      _MoreRow(
                        icon: Icons.grid_view_outlined,
                        label: 'Organise pages',
                        onTap: () => OrganizePagesScreen.open(context, controller, path),
                      ),
                      _MoreRow(
                        icon: Icons.lock_outline_rounded,
                        label: 'Lock with password',
                        soon: true,
                        onTap: () => showComingSoon(context, 'Lock with password'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// The first pages fanned out, with a yellow tick.
class _PageStack extends StatelessWidget {
  const _PageStack({required this.document});

  final PdfDocument? document;

  @override
  Widget build(BuildContext context) {
    final count = document?.pages.length ?? 1;
    Widget page(int n) => PdfThumbnail(
      document: document,
      pageNumber: n.clamp(1, count),
      width: 128,
      height: 166,
    );
    return SizedBox(
      height: 236,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Positioned(
            top: 30,
            child: Transform.translate(
              offset: const Offset(-44, 0),
              child: Transform.rotate(angle: -0.157, child: page(3)),
            ),
          ),
          Positioned(
            top: 30,
            child: Transform.translate(
              offset: const Offset(44, 0),
              child: Transform.rotate(angle: 0.157, child: page(2)),
            ),
          ),
          Positioned(top: 14, child: page(1)),
          Positioned(
            top: 172,
            child: Transform.translate(
              offset: const Offset(56, 0),
              child: Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(
                  color: AppColors.yellow,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 30,
                  color: AppColors.textPrimary,
                  semanticLabel: 'Done',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MoreRow extends StatelessWidget {
  const _MoreRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.soon = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool soon;

  @override
  Widget build(BuildContext context) {
    final color = soon ? AppColors.textSecondary : AppColors.textPrimary;
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 54,
        child: Row(
          children: [
            Icon(icon, size: 22, color: color),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: color),
              ),
            ),
            if (soon) const SoonBadge() else const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}
