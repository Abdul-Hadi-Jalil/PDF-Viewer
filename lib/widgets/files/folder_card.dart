import 'package:flutter/material.dart';
import 'package:pdf_viewer/app/theme/app_colors.dart';
import 'package:pdf_viewer/models/storage_folder.dart';
import 'package:pdf_viewer/utils/formatters.dart';
import 'package:pdf_viewer/widgets/common/section_card.dart';

/// One folder: pink icon, name and PDF count.
class FolderCard extends StatelessWidget {
  const FolderCard({super.key, required this.folder, required this.onTap});

  final StorageFolder folder;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SectionCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          const _FolderIcon(),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  folder.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleMedium?.copyWith(fontSize: 18),
                ),
                const SizedBox(height: 2),
                Text(formatFileCount(folder.pdfCount), style: text.bodyLarge?.copyWith(
                  color: AppColors.textSecondary,
                )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Pink folder with a red tab, drawn to match the design.
class _FolderIcon extends StatelessWidget {
  const _FolderIcon();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 44,
      height: 36,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            width: 22,
            height: 12,
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.folderTab,
                borderRadius: BorderRadius.vertical(top: Radius.circular(4)),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 5,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.folderTab,
                borderRadius: BorderRadius.circular(5),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 10,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.folderBody,
                borderRadius: BorderRadius.circular(5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
