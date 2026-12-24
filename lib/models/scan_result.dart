import 'package:path/path.dart' as p;
import 'package:pdf_viewer/models/pdf_file_entry.dart';
import 'package:pdf_viewer/models/storage_folder.dart';

/// Everything a storage scan found.
class ScanResult {
  const ScanResult({
    required this.rootPath,
    required this.files,
    required this.pdfCountByFolder,
  });

  static const empty = ScanResult(
    rootPath: '',
    files: [],
    pdfCountByFolder: {},
  );

  final String rootPath;
  final List<PdfFileEntry> files;

  /// For every folder that holds PDFs (at any depth): how many it holds.
  final Map<String, int> pdfCountByFolder;

  /// Direct subfolders of [folderPath] that hold PDFs, sorted by name.
  List<StorageFolder> foldersIn(String folderPath) {
    final folders = [
      for (final entry in pdfCountByFolder.entries)
        if (entry.key != folderPath && p.equals(p.dirname(entry.key), folderPath))
          StorageFolder(path: entry.key, pdfCount: entry.value),
    ];
    folders.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return folders;
  }

  /// PDFs stored directly in [folderPath].
  List<PdfFileEntry> filesIn(String folderPath) => [
    for (final file in files)
      if (p.equals(file.folderPath, folderPath)) file,
  ];
}
