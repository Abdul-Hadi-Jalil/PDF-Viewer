import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:pdf_viewer/app/file_tools.dart';
import 'package:pdf_viewer/app/theme/app_colors.dart';
import 'package:pdf_viewer/app/theme/app_theme.dart';
import 'package:pdf_viewer/controllers/files_controller.dart';
import 'package:pdf_viewer/screens/compress_screen.dart';
import 'package:pdf_viewer/screens/file_created_screen.dart';
import 'package:pdf_viewer/screens/merge_screen.dart';
import 'package:pdf_viewer/screens/organize_pages_screen.dart';
import 'package:pdf_viewer/screens/page_picker_screen.dart';
import 'package:pdf_viewer/screens/redact_screen.dart';
import 'package:pdf_viewer/screens/select_files_screen.dart';
import 'package:pdf_viewer/services/file_actions_service.dart';
import 'package:pdf_viewer/services/pdf_edit_service.dart';
import 'package:pdf_viewer/utils/formatters.dart';
import 'package:pdf_viewer/widgets/common/progress_dialog.dart';
import 'package:pdf_viewer/widgets/common/soon_badge.dart';
import 'package:pdf_viewer/widgets/tools/tool_icon_button.dart';
import 'package:pdf_viewer/widgets/tools/tool_section.dart';
import 'package:pdf_viewer/widgets/tools/tool_tile.dart';

/// The Tools tab. Tools that need more than pdfrx can do show "Soon".
class ToolsScreen extends StatelessWidget {
  const ToolsScreen({super.key, required this.controller});

  final FilesController controller;

  FilesController get _c => controller;

  /// Tools that write files need storage access.
  bool _checkAccess(BuildContext context) {
    if (_c.canBrowse) return true;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Allow storage access on the Files tab first')),
    );
    return false;
  }

  Future<String?> _pickOne(BuildContext context, String title) async {
    if (!_checkAccess(context)) return null;
    final paths = await SelectFilesScreen.pick(context, _c, title: title, single: true);
    return paths?.firstOrNull;
  }

  Future<void> _merge(BuildContext context) async {
    if (!_checkAccess(context)) return;
    final paths = await SelectFilesScreen.pick(
      context,
      _c,
      title: 'Choose files to merge',
      confirmLabel: (n) => n < 2 ? 'Choose at least 2 files' : 'Next: order $n files',
      minSelected: 2,
    );
    if (paths == null || !context.mounted) return;
    await MergeScreen.open(context, _c, paths);
  }

  Future<void> _organize(BuildContext context, String title) async {
    final path = await _pickOne(context, title);
    if (path == null || !context.mounted) return;
    await OrganizePagesScreen.open(context, _c, path);
  }

  Future<void> _extract(BuildContext context) async {
    final path = await _pickOne(context, 'Extract pages from');
    if (path == null || !context.mounted) return;
    final pages = await PagePickerScreen.pick(
      context,
      path: path,
      title: 'Extract pages',
      hint: 'Tap the pages to copy into a new file. The original file is unchanged.',
      confirmLabel: (n) => n == 0 ? 'Choose pages' : 'Extract ${formatPageCount(n)}',
    );
    if (pages == null || !context.mounted) return;
    final out = uniquePdfPath(p.dirname(path), '${baseNameOf(path)} (${pageRangeLabel(pages)})');
    final ok = await runWithProgress(
      context,
      'Extracting pages…',
      () async {
        await _c.editService.extract(path, pages, out);
        return true;
      },
      failure: 'Could not extract these pages',
    );
    if (ok != true || !context.mounted) return;
    await _done(context, out, message: 'The original file is unchanged.');
  }

  Future<void> _split(BuildContext context) async {
    final path = await _pickOne(context, 'Split a file');
    if (path == null || !context.mounted) return;
    final starts = await PagePickerScreen.pick(
      context,
      path: path,
      title: 'Split',
      hint: 'Tap each page that should start a new file.',
      confirmLabel: (n) => n == 0 ? 'Choose where to split' : 'Split into ${n + 1} files',
      firstPageSelectable: false,
    );
    if (starts == null || !context.mounted) return;
    final folder = p.dirname(path);
    final base = baseNameOf(path);
    final outputs = await runWithProgress(
      context,
      'Splitting…',
      () => _c.editService.split(
        path,
        starts,
        (part) => uniquePdfPath(folder, '$base (part $part)'),
      ),
      failure: 'Could not split this file',
    );
    if (outputs == null || outputs.isEmpty || !context.mounted) return;
    for (final out in outputs.skip(1)) {
      _c.textIndex.forget(out);
    }
    await _done(
      context,
      outputs.first,
      extraFiles: outputs.length - 1,
      message: 'The original file is unchanged.',
    );
  }

  /// Picks one file, then runs [tool] on it.
  Future<void> _withOne(
    BuildContext context,
    String title,
    Future<void> Function(BuildContext context, FilesController c, String path) tool,
  ) async {
    final path = await _pickOne(context, title);
    if (path == null || !context.mounted) return;
    await tool(context, _c, path);
  }

  Future<void> _compress(BuildContext context) async {
    if (!_checkAccess(context)) return;
    final paths = await SelectFilesScreen.pick(
      context,
      _c,
      title: 'Choose files to compress',
      confirmLabel: (n) => n == 0 ? 'Choose files' : 'Next: compress ${n == 1 ? '1 file' : '$n files'}',
      minSelected: 1,
    );
    if (paths == null || !context.mounted) return;
    await CompressScreen.open(context, _c, paths);
  }

  Future<void> _fromImages(BuildContext context) async {
    if (!_checkAccess(context)) return;
    final picked = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg'],
    );
    final images = [
      for (final f in picked)
        if (f.path != null && f.path!.isNotEmpty) f.path!,
    ];
    if (images.isEmpty || !context.mounted) return;
    final documents = p.join(_c.rootPath, 'Documents');
    final folder = Directory(documents).existsSync() ? documents : _c.rootPath;
    final now = DateTime.now();
    final out = uniquePdfPath(
      folder,
      'Images ${now.year}-${_two(now.month)}-${_two(now.day)}',
    );
    final ok = await runWithProgress(
      context,
      'Making a PDF…',
      () async {
        await _c.editService.imagesToPdf(images, out);
        return true;
      },
      failure: 'Could not make a PDF from these images',
    );
    if (ok != true || !context.mounted) return;
    await _done(
      context,
      out,
      message: images.length == 1 ? 'Made from 1 image.' : 'Made from ${images.length} images.',
    );
  }

  Future<void> _done(
    BuildContext context,
    String path, {
    String? message,
    int extraFiles = 0,
  }) async {
    await _c.fileChanged(path);
    if (!context.mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FileCreatedScreen(
          controller: _c,
          path: path,
          message: message,
          extraFiles: extraFiles,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    void soon(String name) => showComingSoon(context, name);
    Widget tool(IconData icon, String label, VoidCallback onTap) =>
        ToolIconButton(icon: icon, label: label, onTap: onTap);
    Widget later(IconData icon, String label) =>
        ToolIconButton(icon: icon, label: label, soon: true, onTap: () => soon(label));

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(AppTheme.pagePadding, 16, AppTheme.pagePadding, 24),
          children: [
            const Text('Tools', style: AppTheme.screenTitle),
            const SizedBox(height: 18),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 167 / 68,
              children: [
                ToolTile(
                  icon: Icons.merge_type_rounded,
                  label: 'Merge',
                  background: AppColors.accent,
                  foreground: AppColors.surface,
                  onTap: () => _merge(context),
                ),
                ToolTile(
                  icon: Icons.edit_outlined,
                  label: 'Edit',
                  background: AppColors.yellow,
                  foreground: AppColors.textPrimary,
                  soon: true,
                  onTap: () => soon('Edit'),
                ),
                ToolTile(
                  icon: Icons.gesture_rounded,
                  label: 'Sign',
                  background: AppColors.dark,
                  foreground: AppColors.surface,
                  soon: true,
                  onTap: () => soon('Sign'),
                ),
                ToolTile(
                  icon: Icons.compress_rounded,
                  label: 'Compress',
                  background: AppColors.pink,
                  foreground: AppColors.textPrimary,
                  onTap: () => _compress(context),
                ),
              ],
            ),
            const SizedBox(height: 18),
            ToolSection(
              title: 'Pages',
              tools: [
                tool(Icons.call_split_rounded, 'Split', () => _split(context)),
                tool(Icons.swap_vert_rounded, 'Reorder', () => _organize(context, 'Reorder pages of')),
                tool(Icons.rotate_right_rounded, 'Rotate', () => _organize(context, 'Rotate pages of')),
                tool(Icons.content_copy_rounded, 'Extract', () => _extract(context)),
              ],
            ),
            const SizedBox(height: 18),
            ToolSection(
              title: 'Add and change',
              tools: [
                later(Icons.draw_outlined, 'Annotate'),
                later(Icons.edit_note_rounded, 'Fill form'),
                later(Icons.text_fields_rounded, 'Add text'),
                later(Icons.water_drop_outlined, 'Watermark'),
              ],
            ),
            const SizedBox(height: 18),
            ToolSection(
              title: 'Convert',
              tools: [
                later(Icons.description_outlined, 'To Word'),
                tool(Icons.image_outlined, 'To images', () => _withOne(context, 'Save pages as images', saveAsImages)),
                tool(Icons.add_photo_alternate_outlined, 'From images', () => _fromImages(context)),
                later(Icons.document_scanner_outlined, 'Read scans'),
              ],
            ),
            const SizedBox(height: 18),
            ToolSection(
              title: 'Protect',
              tools: [
                later(Icons.lock_outline_rounded, 'Lock'),
                later(Icons.lock_open_rounded, 'Unlock'),
                tool(Icons.format_strikethrough_rounded, 'Redact', () => _withOne(context, 'Redact a file', RedactScreen.open)),
                tool(Icons.cleaning_services_outlined, 'Remove data', () => _withOne(context, 'Remove hidden details from', removeDetails)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

String _two(int n) => n.toString().padLeft(2, '0');
