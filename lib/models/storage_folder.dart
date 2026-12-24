import 'package:path/path.dart' as p;

/// A folder that contains PDFs, directly or in its subfolders.
class StorageFolder {
  const StorageFolder({required this.path, required this.pdfCount});

  final String path;

  /// PDFs in this folder and all of its subfolders.
  final int pdfCount;

  String get name => p.basename(path);
}
