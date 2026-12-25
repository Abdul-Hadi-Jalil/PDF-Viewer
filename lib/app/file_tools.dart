import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:pdf_viewer/controllers/files_controller.dart';
import 'package:pdf_viewer/services/pdf_edit_service.dart';
import 'package:pdf_viewer/services/pdf_raster_service.dart';
import 'package:pdf_viewer/widgets/common/progress_dialog.dart';

/// Tool flows that need no screen of their own. Used by the Tools tab and
/// the file actions sheet.

/// Saves every page of [path] as a PNG in `Pictures/<file name>/`.
Future<void> saveAsImages(BuildContext context, FilesController c, String path) async {
  final pictures = p.join(c.rootPath, 'Pictures');
  final folder = uniqueFolderPath(pictures, baseNameOf(path));
  final messenger = ScaffoldMessenger.of(context);
  final progress = ValueNotifier('');
  final count = await runWithProgress(
    context,
    'Saving pages as images…',
    () => c.rasterService.toImages(
      path,
      folder,
      onProgress: (n, total) => progress.value = pageProgressText(n, total),
    ),
    failure: 'Could not save the pages as images',
    progress: progress,
  );
  progress.dispose();
  if (count == null) return;
  final where = p.relative(folder, from: c.rootPath);
  messenger.showSnackBar(
    SnackBar(content: Text(count == 1 ? 'Saved 1 image in $where' : 'Saved $count images in $where')),
  );
}

/// Asks, then saves [path] again without its title, author and other details.
Future<void> removeDetails(BuildContext context, FilesController c, String path) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Remove hidden details?'),
      content: Text(
        'The title, author, the app that made it and other details are removed from '
        '${p.basename(path)}. The pages stay exactly the same.',
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
        TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Remove')),
      ],
    ),
  );
  if (ok != true || !context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  final done = await runWithProgress(
    context,
    'Removing details…',
    () async {
      await c.editService.removeDetails(path);
      return true;
    },
    failure: 'Could not change this file',
  );
  if (done != true) return;
  await c.fileChanged(path);
  messenger.showSnackBar(const SnackBar(content: Text('Hidden details removed')));
}
