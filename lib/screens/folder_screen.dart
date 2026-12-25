import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:pdf_viewer/app/theme/app_theme.dart';
import 'package:pdf_viewer/controllers/files_controller.dart';
import 'package:pdf_viewer/screens/select_files_screen.dart';
import 'package:pdf_viewer/widgets/common/empty_state.dart';
import 'package:pdf_viewer/widgets/common/square_icon_button.dart';
import 'package:pdf_viewer/widgets/common/sub_screen_header.dart';
import 'package:pdf_viewer/widgets/common/text_input_dialog.dart';
import 'package:pdf_viewer/widgets/files/file_actions_sheet.dart';
import 'package:pdf_viewer/widgets/files/folder_grid.dart';
import 'package:pdf_viewer/widgets/files/pdf_file_list.dart';
import 'package:pdf_viewer/widgets/files/sort_bar.dart';
import 'package:pdf_viewer/widgets/files/storage_breadcrumb.dart';

/// Inside one folder: its subfolders and the PDFs stored in it.
class FolderScreen extends StatelessWidget {
  const FolderScreen({
    super.key,
    required this.controller,
    required this.folderPath,
  });

  final FilesController controller;
  final String folderPath;

  static Future<void> open(
    BuildContext context,
    FilesController controller,
    String folderPath,
  ) => Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) =>
          FolderScreen(controller: controller, folderPath: folderPath),
    ),
  );

  /// Asks for a name, creates the folder in [parentPath] and opens it.
  static Future<void> createAndOpen(
    BuildContext context,
    FilesController controller,
    String parentPath,
  ) async {
    final name = await showTextInputDialog(
      context,
      title: 'New folder',
      confirmLabel: 'Create',
      hint: 'Folder name',
    );
    if (name == null || !context.mounted) return;
    String? created;
    final ok = await runFileAction(
      context,
      () async => created = await controller.createFolder(parentPath, name),
    );
    if (ok && created != null && context.mounted) {
      await open(context, controller, created!);
    }
  }

  /// Breadcrumb tap: go back to that folder (each level is one route).
  void _goTo(BuildContext context, BreadcrumbPart part) {
    final depth = controller.breadcrumbFor(folderPath).length;
    final target = controller.breadcrumbFor(part.path).length;
    var pops = depth - target;
    Navigator.of(context).popUntil((_) => pops-- <= 0);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final folders = controller.foldersIn(folderPath);
        final files = controller.filesIn(folderPath);
        return Scaffold(
          body: Column(
            children: [
              SubScreenHeader(
                title: p.basename(folderPath),
                actions: [
                  SquareIconButton(
                    icon: Icons.create_new_folder_outlined,
                    tooltip: 'New folder',
                    filled: false,
                    onPressed: () =>
                        createAndOpen(context, controller, folderPath),
                  ),
                  SquareIconButton(
                    icon: Icons.check_circle_outline_rounded,
                    tooltip: 'Select files',
                    filled: false,
                    onPressed: files.isEmpty
                        ? null
                        : () => SelectFilesScreen.open(context, controller, files),
                  ),
                ],
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: controller.rescan,
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(
                          AppTheme.pagePadding,
                          4,
                          AppTheme.pagePadding,
                          32,
                        ),
                        sliver: SliverMainAxisGroup(
                          slivers: [
                            SliverToBoxAdapter(
                              child: StorageBreadcrumb(
                                parts: controller.breadcrumbFor(folderPath),
                                onTapPart: (part) => _goTo(context, part),
                              ),
                            ),
                            if (folders.isNotEmpty) ...[
                              const SliverToBoxAdapter(child: SizedBox(height: 10)),
                              FolderGrid(
                                folders: folders,
                                onOpen: (f) => open(context, controller, f.path),
                              ),
                            ],
                            const SliverToBoxAdapter(child: SizedBox(height: 20)),
                            if (files.isEmpty)
                              SliverToBoxAdapter(
                                child: EmptyState(
                                  icon: Icons.picture_as_pdf_outlined,
                                  message: folders.isEmpty
                                      ? 'This folder has no PDFs yet.'
                                      : 'No PDFs directly in this folder.',
                                ),
                              )
                            else ...[
                              SliverToBoxAdapter(
                                child: SortBar(
                                  sort: controller.sort,
                                  gridLayout: controller.gridLayout,
                                  onCycleSort: controller.cycleSort,
                                  onToggleLayout: controller.toggleLayout,
                                ),
                              ),
                              const SliverToBoxAdapter(child: SizedBox(height: 6)),
                              PdfFileList(files: files, controller: controller),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
