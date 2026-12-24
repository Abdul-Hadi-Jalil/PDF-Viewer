import 'package:flutter/material.dart';
import 'package:pdf_viewer/app/theme/app_colors.dart';
import 'package:pdf_viewer/controllers/files_controller.dart';
import 'package:pdf_viewer/widgets/files/file_actions_sheet.dart';

/// Shown at the bottom in selection mode: count, share, delete, cancel.
class SelectionBar extends StatelessWidget {
  const SelectionBar({super.key, required this.controller});

  final FilesController controller;

  @override
  Widget build(BuildContext context) {
    final paths = controller.selected.toList();
    final none = paths.isEmpty;
    return Material(
      color: AppColors.dark,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            children: [
              IconButton(
                tooltip: 'Cancel',
                color: AppColors.surface,
                onPressed: controller.endSelection,
                icon: const Icon(Icons.close_rounded),
              ),
              Expanded(
                child: Text(
                  none ? 'Select files' : '${paths.length} selected',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.surface,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Share',
                color: AppColors.surface,
                onPressed: none
                    ? null
                    : () => runFileAction(context, () => controller.share(paths)),
                icon: const Icon(Icons.share_outlined),
              ),
              IconButton(
                tooltip: 'Delete',
                color: AppColors.surface,
                onPressed: none
                    ? null
                    : () async {
                        if (await confirmAndDelete(context, controller, paths)) {
                          controller.endSelection();
                        }
                      },
                icon: const Icon(Icons.delete_outline_rounded),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
