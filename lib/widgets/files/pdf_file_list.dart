import 'package:flutter/material.dart';
import 'package:pdf_viewer/app/pdf_routes.dart';
import 'package:pdf_viewer/app/theme/app_colors.dart';
import 'package:pdf_viewer/app/theme/app_theme.dart';
import 'package:pdf_viewer/controllers/files_controller.dart';
import 'package:pdf_viewer/models/pdf_file_entry.dart';
import 'package:pdf_viewer/screens/select_files_screen.dart';
import 'package:pdf_viewer/widgets/files/file_actions_sheet.dart';
import 'package:pdf_viewer/widgets/files/pdf_file_card.dart';
import 'package:pdf_viewer/widgets/files/pdf_file_tile.dart';

/// The files as a sliver: 64 px rows in a white card, or a 3-column grid,
/// depending on [FilesController.gridLayout].
class PdfFileList extends StatelessWidget {
  const PdfFileList({
    super.key,
    required this.files,
    required this.controller,
    this.forceList = false,
  });

  final List<PdfFileEntry> files;
  final FilesController controller;

  /// Always use rows (e.g. recently opened files).
  final bool forceList;

  /// Long-press: open "Select files" with this file chosen.
  void _select(BuildContext context, PdfFileEntry file) =>
      SelectFilesScreen.open(context, controller, files, selected: {file.path});

  @override
  Widget build(BuildContext context) {
    if (controller.gridLayout && !forceList) {
      return SliverGrid.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 16,
          crossAxisSpacing: 12,
          // Page picture (40:52) plus two lines of name.
          childAspectRatio: 0.56,
        ),
        itemCount: files.length,
        itemBuilder: (context, i) {
          final file = files[i];
          return PdfFileCard(
            key: ValueKey(file.path),
            file: file,
            onTap: () => openPdf(context, controller, file.path),
            onLongPress: () => showFileActions(context, controller, file),
          );
        },
      );
    }

    return DecoratedSliver(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
      ),
      sliver: SliverPadding(
        padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
        sliver: SliverList.builder(
          itemCount: files.length,
          itemBuilder: (context, i) {
            final file = files[i];
            return PdfFileTile(
              key: ValueKey(file.path),
              file: file,
              starred: controller.isStarred(file.path),
              onTap: () => openPdf(context, controller, file.path),
              onLongPress: () => _select(context, file),
              onMore: () => showFileActions(context, controller, file),
            );
          },
        ),
      ),
    );
  }
}
