import 'package:flutter/material.dart';
import 'package:pdf_viewer/widgets/common/square_icon_button.dart';

/// "Files" title with the new-folder and select buttons.
class FilesHeader extends StatelessWidget {
  const FilesHeader({
    super.key,
    required this.onNewFolder,
    required this.onSelect,
    required this.selecting,
  });

  final VoidCallback? onNewFolder;
  final VoidCallback? onSelect;
  final bool selecting;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text('Files', style: Theme.of(context).textTheme.displaySmall),
        ),
        SquareIconButton(
          icon: Icons.create_new_folder_outlined,
          tooltip: 'New folder',
          onPressed: onNewFolder,
        ),
        const SizedBox(width: 12),
        SquareIconButton(
          icon: Icons.check_circle_outline_rounded,
          tooltip: selecting ? 'Cancel selection' : 'Select files',
          onPressed: onSelect,
          selected: selecting,
        ),
      ],
    );
  }
}
