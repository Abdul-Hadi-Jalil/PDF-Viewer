import 'package:flutter/material.dart';
import 'package:pdf_viewer/app/pdf_routes.dart';
import 'package:pdf_viewer/app/theme/app_colors.dart';
import 'package:pdf_viewer/app/theme/app_theme.dart';
import 'package:pdf_viewer/controllers/files_controller.dart';
import 'package:pdf_viewer/models/pdf_file_entry.dart';
import 'package:pdf_viewer/widgets/files/file_actions_sheet.dart';
import 'package:pdf_viewer/widgets/files/pdf_file_card.dart';
import 'package:pdf_viewer/widgets/files/pdf_file_tile.dart';

/// The files as a sliver: rows in a white card, or a 2-column grid,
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

  /// Always use rows (e.g. search results).
  final bool forceList;

  void _onTap(BuildContext context, PdfFileEntry file) {
    if (controller.selectionMode) {
      controller.toggleSelected(file.path);
    } else {
      openPdf(context, controller, file.path);
    }
  }

  void _onLongPress(PdfFileEntry file) {
    if (!controller.canBrowse) return;
    controller.selectionMode
        ? controller.toggleSelected(file.path)
        : controller.startSelection(file.path);
  }

  @override
  Widget build(BuildContext context) {
    final selecting = controller.selectionMode;
    final selected = controller.selected;

    if (controller.gridLayout && !forceList) {
      return SliverGrid.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          mainAxisExtent: 260,
        ),
        itemCount: files.length,
        itemBuilder: (context, i) {
          final file = files[i];
          return PdfFileCard(
            key: ValueKey(file.path),
            file: file,
            selecting: selecting,
            selected: selected.contains(file.path),
            onTap: () => _onTap(context, file),
            onLongPress: () => _onLongPress(file),
            onMore: () => showFileActions(context, controller, file),
          );
        },
      );
    }

    return DecoratedSliver(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius + 4),
      ),
      sliver: SliverPadding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        sliver: SliverList.builder(
          itemCount: files.length,
          itemBuilder: (context, i) {
            final file = files[i];
            return PdfFileTile(
              key: ValueKey(file.path),
              file: file,
              selecting: selecting,
              selected: selected.contains(file.path),
              onTap: () => _onTap(context, file),
              onLongPress: () => _onLongPress(file),
              onMore: () => showFileActions(context, controller, file),
            );
          },
        ),
      ),
    );
  }
}
