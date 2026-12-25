import 'package:flutter/material.dart';
import 'package:pdfrx/pdfrx.dart';

/// Opens a PDF once and hands the document (or null while loading / on
/// error) to [builder]. Used for thumbnails and page counts.
class PdfPreviewBuilder extends StatelessWidget {
  const PdfPreviewBuilder({
    super.key,
    required this.path,
    required this.builder,
  });

  /// Turned off in widget tests, where the PDF engine is not available.
  static bool enabled = true;

  final String path;
  final Widget Function(BuildContext context, PdfDocument? document) builder;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return builder(context, null);
    return PdfDocumentViewBuilder.file(
      path,
      builder: builder,
      errorBuilder: (context, error, stackTrace) => builder(context, null),
    );
  }
}
