import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:pdf_viewer/controllers/files_controller.dart';
import 'package:pdf_viewer/screens/pdf_viewer_screen.dart';

/// The one way to open a PDF: opens at the saved page and records progress.
Route<void> pdfViewerRoute(FilesController controller, String path) {
  final saved = controller.historyFor(path);
  return MaterialPageRoute(
    builder: (_) => PdfViewerScreen(
      filePath: path,
      initialPage: saved?.lastPage ?? 1,
      onProgress: (page, pageCount) =>
          controller.recordReading(path, page: page, pageCount: pageCount),
    ),
  );
}

Future<void> openPdf(
  BuildContext context,
  FilesController controller,
  String path,
) => Navigator.of(context).push(pdfViewerRoute(controller, path));

/// Lets the user choose a PDF with the system picker, then opens it.
Future<void> pickAndOpenPdf(
  BuildContext context,
  FilesController controller,
) async {
  final file = await FilePicker.pickFile(
    type: FileType.custom,
    allowedExtensions: ['pdf'],
  );
  final path = file?.path;
  if (path == null || path.isEmpty || !context.mounted) return;
  await openPdf(context, controller, path);
}
