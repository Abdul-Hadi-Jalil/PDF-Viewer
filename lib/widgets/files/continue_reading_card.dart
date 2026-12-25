import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:pdf_viewer/app/theme/app_colors.dart';
import 'package:pdf_viewer/app/theme/app_theme.dart';
import 'package:pdf_viewer/models/reading_history_entry.dart';
import 'package:pdf_viewer/widgets/files/pdf_preview_builder.dart';
import 'package:pdf_viewer/widgets/files/pdf_thumbnail.dart';

/// Dark card with the last PDF the user read and how far they got.
class ContinueReadingCard extends StatelessWidget {
  const ContinueReadingCard({
    super.key,
    required this.entry,
    required this.onTap,
  });

  final ReadingHistoryEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const muted = TextStyle(
      fontSize: 13,
      height: 16 / 13,
      color: AppColors.textOnDarkMuted,
      fontFeatures: [FontFeature.tabularFigures()],
    );
    final count = entry.pageCount;
    return Material(
      color: AppColors.dark,
      borderRadius: BorderRadius.circular(AppTheme.cardRadius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Continue reading', style: muted),
                    const SizedBox(height: 8),
                    Text(
                      p.basenameWithoutExtension(entry.path),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 17,
                        height: 22 / 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.surface,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(3),
                            child: LinearProgressIndicator(
                              value: entry.progress ?? 0,
                              minHeight: 6,
                              color: AppColors.yellow,
                              backgroundColor: AppColors.darkTrack,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          count == null
                              ? 'Page ${entry.lastPage}'
                              : '${entry.lastPage} of $count',
                          style: muted,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              PdfPreviewBuilder(
                path: entry.path,
                builder: (context, document) =>
                    PdfThumbnail(document: document, width: 46, height: 60),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
