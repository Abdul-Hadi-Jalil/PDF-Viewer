import 'dart:io';
import 'dart:isolate';

import 'package:path/path.dart' as p;
import 'package:pdf_viewer/models/pdf_file_entry.dart';
import 'package:pdf_viewer/models/scan_result.dart';

/// Finds every PDF under the phone's storage root.
class PdfScanService {
  const PdfScanService({this.rootPath = defaultRootPath});

  static const defaultRootPath = '/storage/emulated/0';

  final String rootPath;

  /// Runs in a background isolate so the UI stays smooth.
  Future<ScanResult> scan() {
    final root = rootPath;
    return Isolate.run(() => scanDirectory(root));
  }
}

/// Walks [rootPath] and collects PDFs. Skips hidden folders and
/// `Android/data` + `Android/obb` (other apps' private files).
/// Public so it can be tested with a temporary folder.
ScanResult scanDirectory(String rootPath) {
  final root = Directory(rootPath);
  if (!root.existsSync()) return ScanResult.empty;

  final skipped = {
    p.join(rootPath, 'Android', 'data'),
    p.join(rootPath, 'Android', 'obb'),
  };
  final files = <PdfFileEntry>[];
  final counts = <String, int>{};
  final pending = <Directory>[root];

  while (pending.isNotEmpty) {
    final dir = pending.removeLast();
    final List<FileSystemEntity> children;
    try {
      children = dir.listSync(followLinks: false);
    } on FileSystemException {
      continue; // No access to this folder.
    }
    for (final entity in children) {
      final name = p.basename(entity.path);
      if (name.startsWith('.')) continue;
      if (entity is Directory) {
        if (!skipped.contains(entity.path)) pending.add(entity);
      } else if (entity is File && name.toLowerCase().endsWith('.pdf')) {
        try {
          final stat = entity.statSync();
          files.add(
            PdfFileEntry(
              path: entity.path,
              sizeBytes: stat.size,
              modified: stat.modified,
            ),
          );
        } on FileSystemException {
          continue;
        }
        // Count this PDF for its folder and every parent up to the root.
        var folder = p.dirname(entity.path);
        while (true) {
          counts[folder] = (counts[folder] ?? 0) + 1;
          if (p.equals(folder, rootPath) || !p.isWithin(rootPath, folder)) {
            break;
          }
          folder = p.dirname(folder);
        }
      }
    }
  }

  return ScanResult(rootPath: rootPath, files: files, pdfCountByFolder: counts);
}
