import 'package:flutter/material.dart';
import 'package:pdf_viewer/app/theme/app_colors.dart';
import 'package:pdf_viewer/models/pdf_file_entry.dart';
import 'package:pdf_viewer/utils/formatters.dart';
import 'package:pdf_viewer/widgets/files/pdf_preview_builder.dart';
import 'package:pdf_viewer/widgets/files/pdf_thumbnail.dart';

/// One row in the file list: thumbnail, name, details and a ⋮ menu
/// (or a checkbox in selection mode).
class PdfFileTile extends StatelessWidget {
  const PdfFileTile({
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
      builder: (context, document) => InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 10, 12, 10),
          child: Row(
            children: [
              PdfThumbnail(document: document),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      file.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleMedium?.copyWith(
                        fontSize: 19,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatFileDetails(
                        pages: document?.pages.length,
                        sizeBytes: file.sizeBytes,
                        modified: file.modified,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodyLarge?.copyWith(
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
        ),
      ),
    );
  }
}
