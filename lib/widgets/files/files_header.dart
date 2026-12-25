import 'package:flutter/material.dart';
import 'package:pdf_viewer/app/theme/app_theme.dart';
import 'package:pdf_viewer/widgets/common/square_icon_button.dart';

/// "Files" title with the New folder and Select buttons.
class FilesHeader extends StatelessWidget {
  const FilesHeader({
    super.key,
    required this.onNewFolder,
    required this.onSelect,
  });

  final VoidCallback? onNewFolder;
  final VoidCallback? onSelect;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Text('Files', style: AppTheme.screenTitle)),
        SquareIconButton(
          icon: Icons.create_new_folder_outlined,
          tooltip: 'New folder',
          onPressed: onNewFolder,
        ),
        const SizedBox(width: 8),
        SquareIconButton(
          icon: Icons.check_circle_outline_rounded,
          tooltip: 'Select files',
          onPressed: onSelect,
        ),
      ],
    );
  }
}
