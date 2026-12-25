import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:pdf_viewer/app/theme/app_theme.dart';
import 'package:pdf_viewer/controllers/files_controller.dart';
import 'package:pdf_viewer/screens/file_created_screen.dart';
import 'package:pdf_viewer/services/pdf_raster_service.dart';
import 'package:pdf_viewer/utils/formatters.dart';
import 'package:pdf_viewer/widgets/common/notice_card.dart';
import 'package:pdf_viewer/widgets/common/primary_button.dart';
import 'package:pdf_viewer/widgets/common/progress_dialog.dart';
import 'package:pdf_viewer/widgets/common/sub_screen_header.dart';
import 'package:pdf_viewer/widgets/compress/compress_option_tile.dart';

/// Compress: choose a level, read the warning, then make smaller copies.
class CompressScreen extends StatefulWidget {
  const CompressScreen({super.key, required this.controller, required this.paths});

  final FilesController controller;
  final List<String> paths;

  static Future<void> open(BuildContext context, FilesController controller, List<String> paths) =>
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => CompressScreen(controller: controller, paths: paths)),
      );

  @override
  State<CompressScreen> createState() => _CompressScreenState();
}

class _CompressScreenState extends State<CompressScreen> {
  CompressLevel _level = CompressLevel.balanced;

  FilesController get _c => widget.controller;

  int get _totalBytes => widget.paths.fold(0, (sum, path) => sum + (_c.fileFor(path)?.sizeBytes ?? 0));

  Future<void> _compress() async {
    final paths = widget.paths;
    final progress = ValueNotifier('');
    final results = await runWithProgress(
      context,
      paths.length == 1 ? 'Compressing…' : 'Compressing ${paths.length} files…',
      () async {
        final done = <CompressResult>[];
        for (var i = 0; i < paths.length; i++) {
          final file = paths.length == 1 ? '' : 'File ${i + 1} of ${paths.length}, ';
          done.add(
            await _c.rasterService.compressCopy(
              paths[i],
              _level,
              onProgress: (n, total) => progress.value = '$file${pageProgressText(n, total).toLowerCase()}',
            ),
          );
        }
        return done;
      },
      failure: 'Could not compress this file',
      progress: progress,
    );
    progress.dispose();
    if (results == null || !mounted) return;

    final kept = results.where((r) => r.kept).toList();
    if (kept.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            paths.length == 1
                ? 'This file is already about as small as it gets'
                : 'These files are already about as small as they get',
          ),
        ),
      );
      return;
    }
    for (final r in kept) {
      await _c.fileChanged(r.output!);
    }
    if (!mounted) return;
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => FileCreatedScreen(
          controller: _c,
          path: kept.first.output!,
          extraFiles: kept.length - 1,
          message: compressMessage(results),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final paths = widget.paths;
    return Scaffold(
      body: Column(
        children: [
          SubScreenHeader(
            title: 'Compress',
            subtitle: paths.length == 1 ? p.basename(paths.single) : '${paths.length} files',
            leadingIcon: Icons.close_rounded,
            leadingTooltip: 'Close',
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(AppTheme.pagePadding, 8, AppTheme.pagePadding, 24),
              children: [
                Text('Size now: ${formatBytes(_totalBytes)}', style: AppTheme.label),
                const SizedBox(height: 14),
                for (final level in CompressLevel.values) ...[
                  CompressOptionTile(
                    label: level.label,
                    detail: level.detail,
                    selected: level == _level,
                    onTap: () => setState(() => _level = level),
                  ),
                  const SizedBox(height: 8),
                ],
                const SizedBox(height: 10),
                const NoticeCard(
                  text:
                      'Pages become pictures, so you can\'t select or search the text in the '
                      'smaller copy. Your original file stays as it is.',
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            minimum: const EdgeInsets.fromLTRB(AppTheme.pagePadding, 8, AppTheme.pagePadding, 16),
            child: PrimaryButton(
              label: paths.length == 1 ? 'Make a smaller copy' : 'Make ${paths.length} smaller copies',
              icon: Icons.compress_rounded,
              onPressed: _compress,
            ),
          ),
        ],
      ),
    );
  }
}

/// "Was 4.2 MB, now 1.1 MB. The original is unchanged." and the like.
String compressMessage(List<CompressResult> results) {
  final kept = results.where((r) => r.kept).toList();
  final skipped = results.length - kept.length;
  final before = kept.fold(0, (s, r) => s + r.before);
  final after = kept.fold(0, (s, r) => s + r.after);
  final size = 'Was ${formatBytes(before)}, now ${formatBytes(after)}.';
  final originals = results.length == 1 ? 'The original is unchanged.' : 'The originals are unchanged.';
  final note = skipped == 0
      ? ''
      : skipped == 1
      ? ' 1 file was already small, so it was skipped.'
      : ' $skipped files were already small, so they were skipped.';
  return '$size $originals$note';
}
