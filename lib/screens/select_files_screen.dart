import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:pdf_viewer/app/theme/app_colors.dart';
import 'package:pdf_viewer/app/theme/app_theme.dart';
import 'package:pdf_viewer/controllers/files_controller.dart';
import 'package:pdf_viewer/models/pdf_file_entry.dart';
import 'package:pdf_viewer/screens/compress_screen.dart';
import 'package:pdf_viewer/screens/merge_screen.dart';
import 'package:pdf_viewer/utils/formatters.dart';
import 'package:pdf_viewer/widgets/common/dark_action_bar.dart';
import 'package:pdf_viewer/widgets/common/empty_state.dart';
import 'package:pdf_viewer/widgets/common/primary_button.dart';
import 'package:pdf_viewer/widgets/common/sub_screen_header.dart';
import 'package:pdf_viewer/widgets/files/file_actions_sheet.dart';
import 'package:pdf_viewer/widgets/files/folder_picker_sheet.dart';
import 'package:pdf_viewer/widgets/files/pdf_preview_builder.dart';
import 'package:pdf_viewer/widgets/files/pdf_thumbnail.dart';

enum SelectMode {
  /// "Select files": Merge, Share, Move, Compress, Delete.
  actions,

  /// Choose several files and confirm (Merge → "Add more files").
  pickMany,

  /// Choose one file; tapping it returns at once (Tools).
  pickOne,
}

/// Full-screen file selection, from the "Select files" design.
class SelectFilesScreen extends StatefulWidget {
  const SelectFilesScreen({
    super.key,
    required this.controller,
    required this.files,
    this.initialSelected = const {},
    this.mode = SelectMode.actions,
    this.title,
    this.confirmLabel,
    this.minSelected = 1,
  });

  final FilesController controller;
  final List<PdfFileEntry> files;
  final Set<String> initialSelected;
  final SelectMode mode;

  /// Header title in pick modes ("Choose a file").
  final String? title;

  /// Button text in [SelectMode.pickMany], e.g. `(n) => 'Merge $n files'`.
  final String Function(int count)? confirmLabel;
  final int minSelected;

  /// Opens the screen in [SelectMode.actions].
  static Future<void> open(
    BuildContext context,
    FilesController controller,
    List<PdfFileEntry> files, {
    Set<String> selected = const {},
  }) => Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => SelectFilesScreen(
        controller: controller,
        files: files,
        initialSelected: selected,
      ),
    ),
  );

  /// Lets the user choose files. Returns paths in the order they were
  /// chosen, or null when cancelled.
  static Future<List<String>?> pick(
    BuildContext context,
    FilesController controller, {
    required String title,
    List<PdfFileEntry>? files,
    String Function(int count)? confirmLabel,
    int minSelected = 1,
    bool single = false,
  }) => Navigator.of(context).push<List<String>>(
    MaterialPageRoute(
      builder: (_) => SelectFilesScreen(
        controller: controller,
        files: files ?? controller.pickableFiles,
        mode: single ? SelectMode.pickOne : SelectMode.pickMany,
        title: title,
        confirmLabel: confirmLabel,
        minSelected: minSelected,
      ),
    ),
  );

  @override
  State<SelectFilesScreen> createState() => _SelectFilesScreenState();
}

class _SelectFilesScreenState extends State<SelectFilesScreen> {
  late final Set<String> _selected = {...widget.initialSelected};

  FilesController get _c => widget.controller;
  bool get _allSelected =>
      widget.files.isNotEmpty && _selected.length == widget.files.length;

  void _toggle(PdfFileEntry file) {
    if (widget.mode == SelectMode.pickOne) {
      Navigator.pop(context, [file.path]);
      return;
    }
    setState(() {
      if (!_selected.remove(file.path)) _selected.add(file.path);
    });
  }

  void _toggleAll() => setState(() {
    if (_allSelected) {
      _selected.clear();
    } else {
      _selected.addAll(widget.files.map((f) => f.path));
    }
  });

  String get _title {
    if (widget.mode == SelectMode.actions) {
      return _selected.isEmpty ? 'Select files' : '${_selected.length} selected';
    }
    return widget.title ?? 'Choose files';
  }

  Future<void> _merge() async {
    await MergeScreen.open(context, _c, _selected.toList());
  }

  Future<void> _move() async {
    final paths = _selected.toList();
    final folder = await showFolderPicker(
      context,
      rootPath: _c.rootPath,
      rootLabel: _c.rootLabel,
      startPath: p.dirname(paths.first),
    );
    if (folder == null || !mounted) return;
    final ok = await runFileAction(
      context,
      () => _c.move(paths, folder),
      done: paths.length == 1 ? 'Moved' : 'Moved ${paths.length} files',
    );
    if (ok && mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    final ok = await confirmAndDelete(context, _c, _selected.toList());
    if (ok && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final n = _selected.length;
    return Scaffold(
      body: Column(
        children: [
          SubScreenHeader(
            title: _title,
            leadingIcon: Icons.close_rounded,
            leadingTooltip: widget.mode == SelectMode.actions
                ? 'Cancel selection'
                : 'Cancel',
            actions: [
              if (widget.mode != SelectMode.pickOne && widget.files.isNotEmpty)
                TextButton(
                  onPressed: _toggleAll,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.accent,
                    minimumSize: const Size(0, AppTheme.touchTarget),
                    textStyle: const TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: Text(_allSelected ? 'Clear' : 'Select all'),
                ),
            ],
          ),
          Expanded(
            child: widget.files.isEmpty
                ? const EmptyState(
                    icon: Icons.picture_as_pdf_outlined,
                    message: 'No PDFs to choose from.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
                    itemCount: widget.files.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 6),
                    itemBuilder: (context, i) {
                      final file = widget.files[i];
                      return _SelectRow(
                        key: ValueKey(file.path),
                        file: file,
                        selected: _selected.contains(file.path),
                        showCheck: widget.mode != SelectMode.pickOne,
                        onTap: () => _toggle(file),
                      );
                    },
                  ),
          ),
        ],
      ),
      bottomNavigationBar: switch (widget.mode) {
        SelectMode.actions => DarkActionBar(
          actions: [
            DarkAction(
              icon: Icons.merge_type_rounded,
              label: 'Merge',
              onPressed: n >= 2 ? _merge : null,
            ),
            DarkAction(
              icon: Icons.ios_share_rounded,
              label: 'Share',
              onPressed: n == 0
                  ? null
                  : () => runFileAction(context, () => _c.share(_selected.toList())),
            ),
            DarkAction(
              icon: Icons.drive_file_move_outline,
              label: 'Move',
              onPressed: n > 0 && _c.canBrowse ? _move : null,
            ),
            DarkAction(
              icon: Icons.compress_rounded,
              label: 'Compress',
              onPressed: n > 0 && _c.canBrowse
                  ? () => CompressScreen.open(context, _c, _selected.toList())
                  : null,
            ),
            DarkAction(
              icon: Icons.delete_outline_rounded,
              label: 'Delete',
              danger: true,
              onPressed: n > 0 && _c.canBrowse ? _delete : null,
            ),
          ],
        ),
        SelectMode.pickMany => SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: PrimaryButton(
              label: widget.confirmLabel?.call(n) ?? 'Add $n files',
              onPressed: n >= widget.minSelected
                  ? () => Navigator.pop(context, _selected.toList())
                  : null,
            ),
          ),
        ),
        SelectMode.pickOne => null,
      },
    );
  }
}

/// One 76 px row: tick, thumbnail, name and details.
class _SelectRow extends StatelessWidget {
  const _SelectRow({
    super.key,
    required this.file,
    required this.selected,
    required this.showCheck,
    required this.onTap,
  });

  final PdfFileEntry file;
  final bool selected;
  final bool showCheck;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PdfPreviewBuilder(
      path: file.path,
      builder: (context, document) => Semantics(
        selected: selected,
        button: true,
        child: Material(
          color: selected ? AppColors.accentTint : AppColors.surface,
          borderRadius: BorderRadius.circular(AppTheme.rowRadius),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              height: 76,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: [
                    if (showCheck) ...[
                      _Tick(on: selected),
                      const SizedBox(width: 14),
                    ],
                    PdfThumbnail(document: document, width: 36, height: 47),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            file.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.itemTitle,
                          ),
                          Text(
                            formatFileDetails(
                              pages: document?.pages.length,
                              sizeBytes: file.sizeBytes,
                              modified: file.modified,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.meta,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Tick extends StatelessWidget {
  const _Tick({required this.on});

  final bool on;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: on ? AppColors.accent : AppColors.surface,
        border: Border.all(
          color: on ? AppColors.accent : AppColors.thumbnailLine,
          width: 1.5,
        ),
      ),
      child: on
          ? const Icon(Icons.check_rounded, size: 16, color: AppColors.surface)
          : null,
    );
  }
}
