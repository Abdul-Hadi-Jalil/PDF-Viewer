import 'package:flutter/material.dart';
import 'package:pdf_viewer/app/theme/app_colors.dart';
import 'package:pdf_viewer/app/theme/app_theme.dart';
import 'package:pdf_viewer/models/pdf_file_entry.dart';
import 'package:pdf_viewer/utils/formatters.dart';
import 'package:pdf_viewer/widgets/files/pdf_preview_builder.dart';
import 'package:pdf_viewer/widgets/files/pdf_thumbnail.dart';

/// One 64 px row in the file list: thumbnail, name, details and ⋮.
class PdfFileTile extends StatelessWidget {
  const PdfFileTile({
    super.key,
    required this.file,
    required this.onTap,
    required this.onLongPress,
    required this.onMore,
    this.starred = false,
  });

  final PdfFileEntry file;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onMore;
  final bool starred;

  @override
  Widget build(BuildContext context) {
    return PdfPreviewBuilder(
      path: file.path,
      builder: (context, document) => SizedBox(
        height: 64,
        child: Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: onTap,
                onLongPress: onLongPress,
                borderRadius: BorderRadius.circular(AppTheme.buttonRadius),
                child: Row(
                  children: [
                    PdfThumbnail(document: document),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  file.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTheme.itemTitle,
                                ),
                              ),
                              if (starred) ...[
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.star_rounded,
                                  size: 16,
                                  color: AppColors.accent,
                                  semanticLabel: 'Starred',
                                ),
                              ],
                            ],
                          ),
                          Text(
                            formatFileDetails(
                              pages: document?.pages.length,
                              sizeBytes: file.sizeBytes,
                              modified: file.modified,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.meta,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            IconButton(
              tooltip: 'More actions',
              onPressed: onMore,
              icon: const Icon(Icons.more_vert_rounded, size: 20),
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
