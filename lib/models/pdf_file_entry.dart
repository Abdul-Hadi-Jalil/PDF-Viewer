import 'package:path/path.dart' as p;

/// A PDF file found on the device.
class PdfFileEntry {
  const PdfFileEntry({
    required this.path,
    required this.sizeBytes,
    required this.modified,
  });

  final String path;
  final int sizeBytes;
  final DateTime modified;

  String get name => p.basename(path);
  String get folderPath => p.dirname(path);

  @override
  bool operator ==(Object other) =>
      other is PdfFileEntry &&
      other.path == path &&
      other.sizeBytes == sizeBytes &&
      other.modified == modified;

  @override
  int get hashCode => Object.hash(path, sizeBytes, modified);
}
