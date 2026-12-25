import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';

/// Changes files on disk and shares them with other apps.
class FileActionsService {
  const FileActionsService();

  Future<void> share(List<String> paths) async {
    if (paths.isEmpty) return;
    await SharePlus.instance.share(
      ShareParams(files: [for (final path in paths) XFile(path)]),
    );
  }

  /// Renames the file in place and returns its new path.
  /// Adds ".pdf" when the new name has no extension.
  Future<String> rename(String path, String newName) async {
    final target = p.join(p.dirname(path), pdfFileName(newName));
    if (target == path) return path;
    if (File(target).existsSync()) {
      throw FileSystemException('A file with this name already exists', target);
    }
    final renamed = await File(path).rename(target);
    return renamed.path;
  }

  /// Makes "Name (copy).pdf" next to the file and returns its path.
  Future<String> copy(String path) async {
    final base = '${p.basenameWithoutExtension(path)} (copy)';
    final target = uniquePdfPath(p.dirname(path), base);
    final copied = await File(path).copy(target);
    return copied.path;
  }

  /// Moves files into [folder] and returns their new paths, in order.
  /// A name that is taken gets " (2)" and so on.
  Future<List<String>> move(List<String> paths, String folder) async {
    final moved = <String>[];
    for (final path in paths) {
      if (p.equals(p.dirname(path), folder)) {
        moved.add(path);
        continue;
      }
      final target = uniquePdfPath(folder, p.basenameWithoutExtension(path));
      try {
        moved.add((await File(path).rename(target)).path);
      } on FileSystemException {
        // Different storage volume: copy, then delete.
        await File(path).copy(target);
        await File(path).delete();
        moved.add(target);
      }
    }
    return moved;
  }

  Future<void> delete(List<String> paths) async {
    for (final path in paths) {
      final file = File(path);
      if (file.existsSync()) await file.delete();
    }
  }

  Future<String> createFolder(String parentPath, String name) async {
    final target = p.join(parentPath, cleanFileName(name));
    if (Directory(target).existsSync()) {
      throw FileSystemException('This folder already exists', target);
    }
    final dir = await Directory(target).create();
    return dir.path;
  }
}

/// Trims [name] and rejects names that cannot be used for a file or folder.
String cleanFileName(String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty ||
      trimmed == '.' ||
      trimmed == '..' ||
      trimmed.contains(RegExp(r'[\\/:*?"<>|]'))) {
    throw const FormatException('Enter a valid name');
  }
  return trimmed;
}

/// "Report" or "Report.pdf" → "Report.pdf".
String pdfFileName(String name) {
  final clean = cleanFileName(name);
  return p.extension(clean).toLowerCase() == '.pdf' ? clean : '$clean.pdf';
}

/// A path in [folder] for "[baseName].pdf" that does not exist yet:
/// "Report.pdf", then "Report (2).pdf", "Report (3).pdf", …
String uniquePdfPath(String folder, String baseName) {
  final clean = p.basenameWithoutExtension(pdfFileName(baseName));
  var candidate = p.join(folder, '$clean.pdf');
  for (var n = 2; File(candidate).existsSync(); n++) {
    candidate = p.join(folder, '$clean ($n).pdf');
  }
  return candidate;
}
