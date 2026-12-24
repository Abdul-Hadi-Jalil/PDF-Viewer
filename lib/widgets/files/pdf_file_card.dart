import 'package:flutter/material.dart';
import 'package:pdf_viewer/app/theme/app_colors.dart';
import 'package:pdf_viewer/models/pdf_file_entry.dart';
import 'package:pdf_viewer/utils/formatters.dart';
import 'package:pdf_viewer/widgets/common/section_card.dart';
import 'package:pdf_viewer/widgets/files/pdf_preview_builder.dart';
import 'package:pdf_viewer/widgets/files/pdf_thumbnail.dart';

/// One file in grid layout: large thumbnail with the name below.
class PdfFileCard extends StatelessWidget {
  const PdfFileCard({
    super.key,
    required this.file,
    required this.onTap,
    required this.onLongPress,
    required this.onMore,
    this.selecting = false,
    this.selected = false,
  });

  final PdfFileEntry file;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onMore;
  final bool selecting;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return PdfPreviewBuilder(
      path: file.path,
      builder: (context, document) => SectionCard(
        onTap: onTap,
        onLongPress: onLongPress,
        padding: const EdgeInsets.fromLTRB(12, 12, 4, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: LayoutBuilder(
                  builder: (context, size) => PdfThumbnail(
                    document: document,
                    width: size.maxWidth,
                    height: size.maxHeight,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        file.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleSmall,
                      ),
                      Text(
                        '${formatBytes(file.sizeBytes)}, '
                        '${formatRelativeDate(file.modified)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (selecting)
                  Checkbox(value: selected, onChanged: (_) => onTap())
                else
                  IconButton(
                    tooltip: 'More options',
                    onPressed: onMore,
                    icon: const Icon(Icons.more_vert_rounded),
                    color: AppColors.textSecondary,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
