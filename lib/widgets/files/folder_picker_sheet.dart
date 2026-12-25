import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:pdf_viewer/app/theme/app_colors.dart';
import 'package:pdf_viewer/app/theme/app_theme.dart';
import 'package:pdf_viewer/widgets/common/primary_button.dart';
import 'package:pdf_viewer/widgets/common/square_icon_button.dart';

/// Lets the user browse folders under [rootPath] and choose one.
/// Returns the chosen folder, or null when cancelled.
Future<String?> showFolderPicker(
  BuildContext context, {
  required String rootPath,
  required String rootLabel,
  String? startPath,
  String confirmLabel = 'Move here',
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    builder: (context) => FractionallySizedBox(
      heightFactor: 0.75,
      child: _FolderPicker(
        rootPath: rootPath,
        rootLabel: rootLabel,
        startPath: startPath ?? rootPath,
        confirmLabel: confirmLabel,
      ),
    ),
  );
}

class _FolderPicker extends StatefulWidget {
  const _FolderPicker({
    required this.rootPath,
    required this.rootLabel,
    required this.startPath,
    required this.confirmLabel,
  });

  final String rootPath;
  final String rootLabel;
  final String startPath;
  final String confirmLabel;

  @override
  State<_FolderPicker> createState() => _FolderPickerState();
}

class _FolderPickerState extends State<_FolderPicker> {
  late String _path = widget.startPath;
  List<String> _children = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  bool get _atRoot => p.equals(_path, widget.rootPath);

  void _load() {
    List<String> dirs;
    try {
      dirs = [
        for (final e in Directory(_path).listSync(followLinks: false))
          if (e is Directory && !p.basename(e.path).startsWith('.')) e.path,
      ]..sort((a, b) => p.basename(a).toLowerCase().compareTo(p.basename(b).toLowerCase()));
    } on FileSystemException {
      dirs = [];
    }
    setState(() => _children = dirs);
  }

  void _go(String path) {
    _path = path;
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                SquareIconButton(
                  icon: Icons.arrow_back_ios_new_rounded,
                  tooltip: 'Up one folder',
                  filled: false,
                  onPressed: _atRoot ? null : () => _go(p.dirname(_path)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Move to folder', style: AppTheme.meta),
                      Text(
                        _atRoot ? widget.rootLabel : p.basename(_path),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.subScreenTitle,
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
            const SizedBox(height: 8),
            Expanded(
              child: _children.isEmpty
                  ? const Center(
                      child: Text('No folders here', style: AppTheme.body),
                    )
                  : ListView.builder(
                      itemCount: _children.length,
                      itemBuilder: (context, i) => ListTile(
                        leading: const Icon(Icons.folder_rounded, color: AppColors.folderBody),
                        title: Text(p.basename(_children[i]), style: AppTheme.itemTitle),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => _go(_children[i]),
                      ),
                    ),
            ),
            const SizedBox(height: 8),
            PrimaryButton(
              label: widget.confirmLabel,
              onPressed: () => Navigator.pop(context, _path),
            ),
          ],
        ),
      ),
    );
  }
}
