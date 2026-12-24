import 'package:flutter/material.dart';
import 'package:pdf_viewer/models/storage_folder.dart';
import 'package:pdf_viewer/widgets/files/folder_card.dart';

/// Two-column grid of folders, as a sliver.
class FolderGrid extends StatelessWidget {
  const FolderGrid({super.key, required this.folders, required this.onOpen});

  final List<StorageFolder> folders;
  final ValueChanged<StorageFolder> onOpen;

  @override
  Widget build(BuildContext context) {
    return SliverGrid.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        mainAxisExtent: 88,
      ),
      itemCount: folders.length,
      itemBuilder: (context, i) =>
          FolderCard(folder: folders[i], onTap: () => onOpen(folders[i])),
    );
  }
}
