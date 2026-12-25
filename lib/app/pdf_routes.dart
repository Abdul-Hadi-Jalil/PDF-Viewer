import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:pdf_viewer/controllers/files_controller.dart';
import 'package:pdf_viewer/screens/pdf_viewer_screen.dart';

/// The one way to open a PDF: the reader opens at [page], or else at the
/// saved page, and records progress.
Route<void> pdfViewerRoute(
  FilesController controller,
  String path, {
  int? page,
}) {
  final saved = controller.historyFor(path);
  return MaterialPageRoute(
    builder: (_) => PdfViewerScreen(
      controller: controller,
      filePath: path,
      initialPage: page ?? saved?.lastPage ?? 1,
    ),
  );
}

Future<void> openPdf(
  BuildContext context,
  FilesController controller,
  String path, {
  int? page,
}) => Navigator.of(context).push(pdfViewerRoute(controller, path, page: page));

/// Lets the user choose a PDF with the system picker, then opens it.
Future<void> pickAndOpenPdf(
  BuildContext context,
  FilesController controller,
) async {
  final path = await pickPdfWithSystemPicker();
  if (path == null || !context.mounted) return;
  await openPdf(context, controller, path);
}

/// The system file picker, for PDFs. Null when cancelled.
Future<String?> pickPdfWithSystemPicker() async {
  final file = await FilePicker.pickFile(
    type: FileType.custom,
    allowedExtensions: ['pdf'],
  );
  final path = file?.path;
  return path == null || path.isEmpty ? null : path;
}
