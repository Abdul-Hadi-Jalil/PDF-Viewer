import 'package:flutter/material.dart';
import 'package:pdf_viewer/app/theme/app_colors.dart';
import 'package:pdf_viewer/app/theme/app_theme.dart';
import 'package:pdf_viewer/controllers/files_controller.dart';
import 'package:pdf_viewer/controllers/merge_controller.dart';
import 'package:pdf_viewer/screens/file_created_screen.dart';
import 'package:pdf_viewer/screens/select_files_screen.dart';
import 'package:pdf_viewer/widgets/common/dashed_button.dart';
import 'package:pdf_viewer/widgets/common/primary_button.dart';
import 'package:pdf_viewer/widgets/common/square_icon_button.dart';
import 'package:pdf_viewer/widgets/common/sub_screen_header.dart';
import 'package:pdf_viewer/widgets/files/pdf_preview_builder.dart';
import 'package:pdf_viewer/widgets/files/pdf_thumbnail.dart';

/// "Merge files": order the files, name the result, merge.
class MergeScreen extends StatefulWidget {
  const MergeScreen({super.key, required this.files, required this.controller});

  final FilesController files;
  final MergeController controller;

  static Future<void> open(
    BuildContext context,
    FilesController files,
    List<String> paths,
  ) => Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => MergeScreen(
        files: files,
        controller: MergeController(
          items: _itemsFor(files, paths),
          editService: files.editService,
        ),
      ),
    ),
  );

  static List<MergeItem> _itemsFor(FilesController files, List<String> paths) => [
    for (final path in paths)
      MergeItem(path: path, sizeBytes: files.fileFor(path)?.sizeBytes ?? 0),
  ];

  @override
  State<MergeScreen> createState() => _MergeScreenState();
}

class _MergeScreenState extends State<MergeScreen> {
  MergeController get _c => widget.controller;
  late final _name = TextEditingController(text: _c.name);

  @override
  void initState() {
    super.initState();
    _c.countPages();
  }

  @override
  void dispose() {
    _name.dispose();
    _c.dispose();
    super.dispose();
  }

  Future<void> _addMore() async {
    final current = _c.items.map((i) => i.path).toSet();
    final paths = await SelectFilesScreen.pick(
      context,
      widget.files,
      title: 'Add files',
      files: widget.files.pickableFiles
          .where((f) => !current.contains(f.path))
          .toList(),
      confirmLabel: (n) => n == 1 ? 'Add 1 file' : 'Add $n files',
    );
    if (paths == null || paths.isEmpty) return;
    _c.addAll(MergeScreen._itemsFor(widget.files, paths));
    _c.countPages();
  }

  Future<void> _merge() async {
    final messenger = ScaffoldMessenger.of(context);
    final count = _c.items.length;
    try {
      final out = await _c.merge();
      await widget.files.fileChanged(out);
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => FileCreatedScreen(
            controller: widget.files,
            path: out,
            message: 'Your $count original files are unchanged.',
          ),
        ),
      );
    } on FormatException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } on Exception {
      messenger.showSnackBar(
        const SnackBar(content: Text('These files could not be merged')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _c,
      builder: (context, _) {
        final items = _c.items;
        return Scaffold(
          body: Column(
            children: [
              const SubScreenHeader(title: 'Merge files'),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(AppTheme.pagePadding, 8, AppTheme.pagePadding, 20),
                  children: [
                    const Text(
                      'Files join from top to bottom. Use the arrows to change the order.',
                      style: AppTheme.body,
                    ),
                    const SizedBox(height: 14),
                    for (var i = 0; i < items.length; i++) ...[
                      _MergeRow(
                        key: ValueKey(items[i].path),
                        item: items[i],
                        range: _c.rangeLabel(i),
                        onUp: i > 0 ? () => _c.moveUp(i) : null,
                        onDown: i < items.length - 1 ? () => _c.moveDown(i) : null,
                      ),
                      const SizedBox(height: 8),
                    ],
                    const SizedBox(height: 6),
                    DashedButton(
                      label: 'Add more files',
                      icon: Icons.add_rounded,
                      onPressed: _c.merging ? null : _addMore,
                    ),
                    const SizedBox(height: 20),
                    const Text('Name of the new file', style: AppTheme.label),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _name,
                      onChanged: _c.setName,
                      style: const TextStyle(fontSize: 17, color: AppColors.textPrimary),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppColors.surface,
                        suffixText: '.pdf',
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppTheme.rowRadius),
                          borderSide: const BorderSide(color: AppColors.thumbnailLine, width: 1.5),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppTheme.rowRadius),
                          borderSide: const BorderSide(color: AppColors.accent, width: 2),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      const Text('New file', style: TextStyle(fontSize: 15, color: AppColors.textSecondary)),
                      const Spacer(),
                      Text(_c.summary, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  PrimaryButton(
                    label: items.length < 2
                        ? 'Choose at least 2 files'
                        : 'Merge ${items.length} files',
                    busy: _c.merging,
                    onPressed: _c.canMerge ? _merge : null,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// 88 px card: thumbnail, name, "Becomes pages 1 to 12", ↑ ↓.
class _MergeRow extends StatelessWidget {
  const _MergeRow({
    super.key,
    required this.item,
    required this.range,
    required this.onUp,
    required this.onDown,
  });

  final MergeItem item;
  final String range;
  final VoidCallback? onUp;
  final VoidCallback? onDown;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 88,
      padding: const EdgeInsets.fromLTRB(14, 0, 6, 0),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
      ),
      child: Row(
        children: [
          PdfPreviewBuilder(
            path: item.path,
            builder: (context, doc) => PdfThumbnail(document: doc, width: 46, height: 60),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.itemTitle.copyWith(height: 20 / 16),
                ),
                Text(range, style: AppTheme.meta),
              ],
            ),
          ),
          SquareIconButton(
            icon: Icons.arrow_upward_rounded,
            tooltip: 'Move up',
            filled: false,
            onPressed: onUp,
          ),
          SquareIconButton(
            icon: Icons.arrow_downward_rounded,
            tooltip: 'Move down',
            filled: false,
            onPressed: onDown,
          ),
        ],
      ),
    );
  }
}
