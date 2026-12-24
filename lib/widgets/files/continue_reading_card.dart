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
    final text = Theme.of(context).textTheme;
    final count = entry.pageCount;
    return Material(
      color: AppColors.dark,
      borderRadius: BorderRadius.circular(AppTheme.cardRadius + 4),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 20, 20),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Continue reading',
                      style: text.bodyLarge?.copyWith(
                        color: AppColors.textOnDarkMuted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      p.basenameWithoutExtension(entry.path),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleLarge?.copyWith(
                        color: AppColors.surface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: entry.progress ?? 0,
                              minHeight: 8,
                              color: AppColors.progress,
                              backgroundColor: AppColors.darkTrack,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Text(
                          count == null
                              ? 'Page ${entry.lastPage}'
                              : '${entry.lastPage} of $count',
                          style: text.bodyLarge?.copyWith(
                            color: AppColors.textOnDarkMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              PdfPreviewBuilder(
                path: entry.path,
                builder: (context, document) =>
                    PdfThumbnail(document: document, width: 72, height: 96),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
