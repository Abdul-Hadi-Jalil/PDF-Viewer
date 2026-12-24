import 'dart:io';

import 'package:flutter/material.dart';
import 'package:pdf_viewer/app/pdf_routes.dart';
import 'package:pdf_viewer/app/theme/app_colors.dart';
import 'package:pdf_viewer/controllers/files_controller.dart';
import 'package:pdf_viewer/models/pdf_file_entry.dart';
import 'package:pdf_viewer/utils/formatters.dart';
import 'package:pdf_viewer/widgets/common/text_input_dialog.dart';

enum _FileAction { open, share, rename, delete, details }

/// The ⋮ menu for one file.
Future<void> showFileActions(
  BuildContext context,
  FilesController controller,
  PdfFileEntry file,
) async {
  final canEdit = controller.canBrowse;
  final action = await showModalBottomSheet<_FileAction>(
    context: context,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Text(
              file.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          _item(context, _FileAction.open, Icons.open_in_new_rounded, 'Open'),
          _item(context, _FileAction.share, Icons.share_outlined, 'Share'),
          if (canEdit)
            _item(context, _FileAction.rename, Icons.edit_outlined, 'Rename'),
          if (canEdit)
            _item(
              context,
              _FileAction.delete,
              Icons.delete_outline_rounded,
              'Delete',
              color: AppColors.accent,
            ),
          _item(context, _FileAction.details, Icons.info_outline_rounded, 'Details'),
        ],
      ),
    ),
  );
  if (action == null || !context.mounted) return;

  switch (action) {
    case _FileAction.open:
      await openPdf(context, controller, file.path);
    case _FileAction.share:
      await runFileAction(context, () => controller.share([file.path]));
    case _FileAction.rename:
      final name = await showTextInputDialog(
        context,
        title: 'Rename',
        confirmLabel: 'Rename',
        initialValue: file.name,
      );
      if (name == null || !context.mounted) return;
      await runFileAction(
        context,
        () => controller.rename(file.path, name),
        done: 'Renamed',
      );
    case _FileAction.delete:
      await confirmAndDelete(context, controller, [file.path]);
    case _FileAction.details:
      await _showDetails(context, file);
  }
}

Widget _item(
  BuildContext context,
  _FileAction action,
  IconData icon,
  String label, {
  Color? color,
}) => ListTile(
  leading: Icon(icon, color: color),
  title: Text(label, style: TextStyle(color: color)),
  onTap: () => Navigator.pop(context, action),
);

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

Future<void> _showDetails(BuildContext context, PdfFileEntry file) {
  final rows = {
    'Name': file.name,
    'Size': formatBytes(file.sizeBytes),
    'Modified': formatRelativeDate(file.modified),
    'Location': file.folderPath,
  };
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Details'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final row in rows.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(row.key, style: Theme.of(context).textTheme.labelMedium),
                  SelectableText(row.value),
                ],
              ),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    ),
  );
}
