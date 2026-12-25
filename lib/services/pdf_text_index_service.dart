import 'package:pdf_viewer/models/pdf_file_entry.dart';
import 'package:pdfrx/pdfrx.dart';

/// Reads the words inside PDFs, page by page, and keeps them in memory so
/// that later searches are fast. A file is read again when its size or
/// date changes.
class PdfTextIndexService {
  PdfTextIndexService({this.maxPagesPerFile = 300});

  /// Long files are only read up to this page, to keep memory in check.
  final int maxPagesPerFile;

  final Map<String, _IndexedFile> _cache = {};

  /// Whether [file]'s text is already in memory.
  bool isIndexed(PdfFileEntry file) => _cache[file.path]?.matches(file) ?? false;

  /// The text of each page of [file] (whitespace collapsed), or null when
  /// the file cannot be read (damaged, password, …).
  Future<List<String>?> pagesOf(PdfFileEntry file) async {
    final cached = _cache[file.path];
    if (cached != null && cached.matches(file)) return cached.pages;
    final pages = await readPages(file.path);
    _cache[file.path] = _IndexedFile(file.sizeBytes, file.modified, pages);
    return pages;
  }

  /// Reads the text with pdfrx. Override in tests.
  Future<List<String>?> readPages(String path) async {
    try {
      await pdfrxFlutterInitialize();
      final doc = await PdfDocument.openFile(path);
      try {
        final pages = <String>[];
        for (final page in doc.pages.take(maxPagesPerFile)) {
          final text = await page.loadText();
          pages.add(normalizeText(text?.fullText ?? ''));
        }
        return pages;
      } finally {
        await doc.dispose();
      }
    } on Object {
      return null;
    }
  }

  void forget(String path) => _cache.remove(path);
}

class _IndexedFile {
  const _IndexedFile(this.size, this.modified, this.pages);

  final int size;
  final DateTime modified;
  final List<String>? pages;

  bool matches(PdfFileEntry file) =>
      file.sizeBytes == size && file.modified == modified;
}

/// Collapses runs of whitespace (including line breaks) into one space.
String normalizeText(String text) =>
    text.replaceAll(RegExp(r'\s+'), ' ').trim();
