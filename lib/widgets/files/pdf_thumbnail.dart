import 'package:flutter/material.dart';
import 'package:pdf_viewer/app/theme/app_colors.dart';
import 'package:pdfrx/pdfrx.dart';

/// First page of a PDF, or a plain document icon when it is not loaded.
class PdfThumbnail extends StatelessWidget {
  const PdfThumbnail({
    super.key,
    required this.document,
    this.width = 72,
    this.height = 92,
  });

  final PdfDocument? document;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final doc = document;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.border, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: doc == null || doc.pages.isEmpty
          ? const _Placeholder()
          : PdfPageView(
              document: doc,
              pageNumber: 1,
              maximumDpi: 72,
              decoration: const BoxDecoration(color: AppColors.surface),
            ),
    );
  }
}

/// A drawn page with text lines and a red bar, like the design.
class _Placeholder extends StatelessWidget {
  const _Placeholder();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final f in const [1.0, 0.8, 1.0, 0.9, 0.6])
            Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: FractionallySizedBox(
                widthFactor: f,
                child: Container(height: 2.5, color: AppColors.thumbnailLine),
              ),
            ),
          const Spacer(),
          FractionallySizedBox(
            widthFactor: 0.4,
            child: Container(height: 6, color: AppColors.accent),
          ),
        ],
      ),
    );
  }
}
