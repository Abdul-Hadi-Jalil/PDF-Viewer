import 'package:flutter/material.dart';
import 'package:pdf_viewer/app/theme/app_colors.dart';
import 'package:pdf_viewer/app/theme/app_theme.dart';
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
    return SectionCard(
      onTap: onTap,
      radius: AppTheme.rowRadius,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          const FolderIcon(),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  folder.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.label,
                ),
                Text(
                  formatFileCount(folder.pdfCount),
                  style: AppTheme.meta.copyWith(height: 16 / 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Pink folder with a red tab, drawn to match the design (34 × 30).
class FolderIcon extends StatelessWidget {
  const FolderIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 34,
      height: 30,
      child: Stack(
        children: [
          Positioned(
            left: 2,
            top: 2,
            width: 16,
            height: 10,
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.folderTab,
                borderRadius: BorderRadius.vertical(top: Radius.circular(3)),
              ),
            ),
          ),
          Positioned(
            left: 2,
            right: 2,
            top: 5,
            height: 8,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.folderTab,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          Positioned(
            left: 2,
            right: 2,
            top: 9,
            bottom: 2,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.folderBody,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
