import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:pdf_viewer/app/theme/app_colors.dart';
import 'package:pdf_viewer/app/theme/app_theme.dart';
import 'package:pdf_viewer/controllers/files_controller.dart';
import 'package:pdf_viewer/models/pdf_file_entry.dart';
import 'package:pdf_viewer/screens/compress_screen.dart';
import 'package:pdf_viewer/screens/organize_pages_screen.dart';
import 'package:pdf_viewer/utils/formatters.dart';
import 'package:pdf_viewer/widgets/common/soon_badge.dart';
import 'package:pdf_viewer/widgets/common/square_icon_button.dart';
import 'package:pdf_viewer/widgets/common/text_input_dialog.dart';
import 'package:pdf_viewer/widgets/files/folder_picker_sheet.dart';
import 'package:pdf_viewer/widgets/files/pdf_preview_builder.dart';
import 'package:pdf_viewer/widgets/files/pdf_thumbnail.dart';

/// The ⋮ menu for one file, from the "File actions" design.
Future<void> showFileActions(
  BuildContext context,
  FilesController controller,
  PdfFileEntry file,
) async {
  final action = await showModalBottomSheet<_Action>(
    context: context,
    isScrollControlled: true,
    builder: (context) => _FileActionsSheet(controller: controller, file: file),
  );
  if (action == null || !context.mounted) return;
  await _run(context, controller, file, action);
}

enum _Action { share, star, rename, copy, organize, move, compress, delete, soon }

Future<void> _run(
  BuildContext context,
  FilesController c,
  PdfFileEntry file,
  _Action action,
) async {
  switch (action) {
    case _Action.share:
      await runFileAction(context, () => c.share([file.path]));
    case _Action.star:
      c.toggleStar(file.path);
    case _Action.rename:
      final name = await showTextInputDialog(
        context,
        title: 'Rename',
        confirmLabel: 'Rename',
        initialValue: p.basenameWithoutExtension(file.path),
      );
      if (name == null || !context.mounted) return;
      await runFileAction(context, () => c.rename(file.path, name), done: 'Renamed');
    case _Action.copy:
      await runFileAction(context, () => c.copy(file.path), done: 'Copy made');
    case _Action.organize:
      await OrganizePagesScreen.open(context, c, file.path);
    case _Action.move:
      final folder = await showFolderPicker(
        context,
        rootPath: c.rootPath,
        rootLabel: c.rootLabel,
        startPath: file.folderPath,
      );
      if (folder == null || !context.mounted) return;
      await runFileAction(context, () => c.move([file.path], folder), done: 'Moved');
    case _Action.compress:
      await CompressScreen.open(context, c, [file.path]);
    case _Action.delete:
      await confirmAndDelete(context, c, [file.path]);
    case _Action.soon:
      break;
  }
}

class _FileActionsSheet extends StatelessWidget {
  const _FileActionsSheet({required this.controller, required this.file});

  final FilesController controller;
  final PdfFileEntry file;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final canEdit = c.canBrowse;
    final starred = c.isStarred(file.path);
    void pick(_Action a) => Navigator.pop(context, a);
    void soon(String feature) {
      Navigator.pop(context, _Action.soon);
      showComingSoon(context, feature);
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: PdfPreviewBuilder(
          path: file.path,
          builder: (context, document) {
            final pages = document?.pages.length;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    PdfThumbnail(document: document, width: 40, height: 52),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            file.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.subScreenTitle.copyWith(height: 25 / 19),
                          ),
                          Text(
                            _details(pages),
                            style: AppTheme.meta.copyWith(fontSize: 14, height: 20 / 14),
                          ),
                        ],
                      ),
                    ),
                    SquareIconButton(
                      icon: Icons.close_rounded,
                      tooltip: 'Close',
                      filled: false,
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _QuickTile(
                      icon: Icons.ios_share_rounded,
                      label: 'Share',
                      onTap: () => pick(_Action.share),
                    ),
                    const SizedBox(width: 8),
                    _QuickTile(
                      icon: starred ? Icons.star_rounded : Icons.star_outline_rounded,
                      label: starred ? 'Starred' : 'Star',
                      onTap: () => pick(_Action.star),
                    ),
                    const SizedBox(width: 8),
                    _QuickTile(
                      icon: Icons.edit_outlined,
                      label: 'Rename',
                      onTap: canEdit ? () => pick(_Action.rename) : null,
                    ),
                    const SizedBox(width: 8),
                    _QuickTile(
                      icon: Icons.copy_rounded,
                      label: 'Copy',
                      onTap: canEdit ? () => pick(_Action.copy) : null,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _ActionRow(
                  icon: Icons.draw_outlined,
                  label: 'Edit and annotate',
                  soon: true,
                  onTap: () => soon('Edit and annotate'),
                ),
                _ActionRow(
                  icon: Icons.grid_view_outlined,
                  label: 'Organise pages',
                  detail: pages == null ? null : formatPageCount(pages),
                  onTap: canEdit ? () => pick(_Action.organize) : null,
                ),
                _ActionRow(
                  icon: Icons.gesture_rounded,
                  label: 'Sign',
                  soon: true,
                  onTap: () => soon('Sign'),
                ),
                _ActionRow(
                  icon: Icons.compress_rounded,
                  label: 'Compress',
                  detail: formatBytes(file.sizeBytes),
                  onTap: canEdit ? () => pick(_Action.compress) : null,
                ),
                _ActionRow(
                  icon: Icons.lock_outline_rounded,
                  label: 'Lock with password',
                  soon: true,
                  onTap: () => soon('Lock with password'),
                ),
                _ActionRow(
                  icon: Icons.drive_file_move_outline,
                  label: 'Move to folder',
                  detail: p.basename(file.folderPath),
                  onTap: canEdit ? () => pick(_Action.move) : null,
                ),
                _ActionRow(
                  icon: Icons.delete_outline_rounded,
                  label: 'Delete',
                  color: AppColors.accent,
                  onTap: canEdit ? () => pick(_Action.delete) : null,
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  String _details(int? pages) {
    final opened = controller.historyFor(file.path)?.openedAt;
    return [
      if (pages != null) formatPageCount(pages),
      formatBytes(file.sizeBytes),
      opened != null
          ? 'opened ${formatRelativeDate(opened)}'
          : formatRelativeDate(file.modified),
    ].join(', ');
  }
}

/// Grey 72 px tile: Share, Star, Rename, Copy.
class _QuickTile extends StatelessWidget {
  const _QuickTile({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = onTap == null ? AppColors.disabled : AppColors.textPrimary;
    return Expanded(
      child: Material(
        color: AppColors.tile,
        borderRadius: BorderRadius.circular(AppTheme.rowRadius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 72,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 22, color: color),
                const SizedBox(height: 6),
                Text(label, style: AppTheme.iconLabel.copyWith(color: color)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 50 px list row: icon, label, grey detail on the right.
class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.detail,
    this.soon = false,
    this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final String? detail;
  final bool soon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final ink = onTap == null
        ? AppColors.disabled
        : soon
        ? AppColors.textSecondary
        : color ?? AppColors.textPrimary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.buttonRadius),
      child: SizedBox(
        height: 50,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: [
              Icon(icon, size: 22, color: ink),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: ink),
                ),
              ),
              if (soon)
                const SoonBadge()
              else if (detail != null)
                Text(detail!, style: AppTheme.meta.copyWith(fontSize: 14)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Asks first, then deletes. Returns true when files were deleted.
Future<bool> confirmAndDelete(
  BuildContext context,
  FilesController controller,
  List<String> paths,
) async {
  final count = paths.length;
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(count == 1 ? 'Delete this PDF?' : 'Delete $count PDFs?'),
      content: const Text('The file will be removed from your phone.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  if (ok != true || !context.mounted) return false;
  return runFileAction(
    context,
    () => controller.delete(paths),
    done: count == 1 ? 'Deleted' : 'Deleted $count files',
  );
}

/// Runs [action] and shows a message when it ends or fails.
Future<bool> runFileAction(
  BuildContext context,
  Future<Object?> Function() action, {
  String? done,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    await action();
    if (done != null) messenger.showSnackBar(SnackBar(content: Text(done)));
    return true;
  } on FormatException catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(e.message)));
  } on FileSystemException catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(e.message)));
  } on Exception {
    messenger.showSnackBar(
      const SnackBar(content: Text('Something went wrong')),
    );
  }
  return false;
}
