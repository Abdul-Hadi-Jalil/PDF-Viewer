import 'package:flutter/material.dart';
import 'package:pdf_viewer/app/theme/app_colors.dart';
import 'package:pdf_viewer/app/theme/app_theme.dart';
import 'package:pdf_viewer/widgets/files/pdf_thumbnail.dart';
import 'package:pdfrx/pdfrx.dart';

/// A page picture with its number; red when selected.
class PageThumbnailTile extends StatelessWidget {
  const PageThumbnailTile({
    super.key,
    required this.document,
    required this.sourcePage,
    required this.number,
    required this.selected,
    required this.onTap,
    this.quarterTurns = 0,
  });

  final PdfDocument? document;

  /// 1-based page in [document] to draw.
  final int sourcePage;

  /// Number shown under the picture (position in the new order).
  final int number;
  final bool selected;
  final VoidCallback onTap;
  final int quarterTurns;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      label: 'Page $number',
      excludeSemantics: true,
      child: Material(
        color: selected ? AppColors.accent : Colors.transparent,
        borderRadius: BorderRadius.circular(AppTheme.rowRadius),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppTheme.rowRadius),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
            child: Column(
              children: [
                SizedBox(
                  height: 124,
                  child: Center(
                    child: AnimatedRotation(
                      turns: quarterTurns / 4,
                      duration: const Duration(milliseconds: 200),
                      child: PdfThumbnail(
                        document: document,
                        pageNumber: sourcePage,
                        width: 84,
                        height: 110,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$number',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: selected ? AppColors.surface : AppColors.textPrimary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
