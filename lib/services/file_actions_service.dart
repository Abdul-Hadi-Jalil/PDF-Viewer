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
    final name = cleanFileName(newName);
    final fileName = p.extension(name).toLowerCase() == '.pdf'
        ? name
        : '$name.pdf';
    final target = p.join(p.dirname(path), fileName);
    if (target == path) return path;
    if (File(target).existsSync()) {
      throw FileSystemException('A file with this name already exists', target);
    }
    final renamed = await File(path).rename(target);
    return renamed.path;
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
