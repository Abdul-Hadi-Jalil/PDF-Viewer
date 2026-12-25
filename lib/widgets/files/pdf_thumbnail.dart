import 'package:flutter/material.dart';
import 'package:pdf_viewer/app/theme/app_colors.dart';
import 'package:pdfrx/pdfrx.dart';

/// A page of a PDF (page 1 by default), or a drawn page while it loads.
class PdfThumbnail extends StatelessWidget {
  const PdfThumbnail({
    super.key,
    required this.document,
    this.width = 36,
    this.height = 47,
    this.pageNumber = 1,
  });

  final PdfDocument? document;
  final double width;
  final double height;
  final int pageNumber;

  @override
  Widget build(BuildContext context) {
    final doc = document;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: AppColors.thumbnailBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: doc == null || doc.pages.length < pageNumber
          ? const _Placeholder()
          : PdfPageView(
              document: doc,
              pageNumber: pageNumber,
              maximumDpi: 72,
              decoration: const BoxDecoration(color: AppColors.surface),
            ),
    );
  }
}

/// Text lines with a red block, like the design's page drawings.
class _Placeholder extends StatelessWidget {
  const _Placeholder();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, size) {
        final pad = size.maxWidth * 0.12;
        final line = (size.maxHeight * 0.035).clamp(1.0, 3.0);
        return Padding(
          padding: EdgeInsets.all(pad),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final f in const [0.7, 1.0, 1.0, 0.85, 1.0, 0.6])
                FractionallySizedBox(
                  widthFactor: f,
                  child: Container(height: line, color: AppColors.thumbnailLine),
                ),
              FractionallySizedBox(
                widthFactor: 0.45,
                child: Container(height: line * 2.5, color: AppColors.accent),
              ),
            ],
          ),
        );
      },
    );
  }
}
