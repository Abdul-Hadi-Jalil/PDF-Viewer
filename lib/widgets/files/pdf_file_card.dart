import 'package:flutter/material.dart';
import 'package:pdf_viewer/app/theme/app_theme.dart';
import 'package:pdf_viewer/models/pdf_file_entry.dart';
import 'package:pdf_viewer/widgets/files/pdf_preview_builder.dart';
import 'package:pdf_viewer/widgets/files/pdf_thumbnail.dart';

/// One file in the 3-column grid: page picture with the name below.
class PdfFileCard extends StatelessWidget {
  const PdfFileCard({
    super.key,
    required this.file,
    required this.onTap,
    required this.onLongPress,
  });

  final PdfFileEntry file;
  final VoidCallback onTap;

  /// Opens the file actions.
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    return PdfPreviewBuilder(
      path: file.path,
      builder: (context, document) => InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 40 / 52,
              child: LayoutBuilder(
                builder: (context, size) => PdfThumbnail(
                  document: document,
                  width: size.maxWidth,
                  height: size.maxHeight,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              file.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.itemTitle.copyWith(fontSize: 14, height: 18 / 14),
            ),
          ],
        ),
      ),
    );
  }
}
