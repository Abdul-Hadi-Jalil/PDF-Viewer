import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:path/path.dart' as p;
import 'package:pdf_viewer/models/page_edit.dart';
import 'package:pdfrx/pdfrx.dart';

/// Makes new PDF files from pages of existing ones, with pdfrx.
/// Writes go to a temporary file first, so a failed save never leaves a
/// broken file behind.
class PdfEditService {
  const PdfEditService();

  Future<int> pageCount(String path) async {
    await pdfrxFlutterInitialize();
    final doc = await PdfDocument.openFile(path);
    try {
      return doc.pages.length;
    } finally {
      await doc.dispose();
    }
  }

  /// Joins [paths] in order into [outPath].
  Future<void> merge(List<String> paths, String outPath) => _assemble(
    paths,
    (docs) => [for (final doc in docs) ...doc.pages],
    outPath,
  );

  /// Writes the pages of [path] in the order and rotation of [edits].
  /// [outPath] may be [path] itself.
  Future<void> applyPageEdits(
    String path,
    List<PageEdit> edits,
    String outPath,
  ) => _assemble([path], (docs) {
    final pages = docs.single.pages;
    return [
      for (final edit in edits)
        _rotate(pages[edit.sourceIndex], edit.quarterTurns),
    ];
  }, outPath);

  /// Copies the 1-based [pageNumbers] of [path] into [outPath].
  Future<void> extract(String path, List<int> pageNumbers, String outPath) =>
      _assemble([path], (docs) {
        final pages = docs.single.pages;
        return [for (final n in pageNumbers) pages[n - 1]];
      }, outPath);

  /// Splits [path] into parts. Each 1-based number in [partStarts] (after
  /// page 1) starts a new part. Returns the new files' paths.
  Future<List<String>> split(
    String path,
    List<int> partStarts,
    String Function(int part) outPathFor,
  ) async {
    final count = await pageCount(path);
    final ranges = splitRanges(count, partStarts);
    final outputs = <String>[];
    for (var i = 0; i < ranges.length; i++) {
      final out = outPathFor(i + 1);
      await extract(path, ranges[i], out);
      outputs.add(out);
    }
    return outputs;
  }

  /// Saves [path] again with only its pages, leaving out the document
  /// details (title, author, creator app, dates). Saved over the file.
  Future<void> removeDetails(String path) =>
      _assemble([path], (docs) => docs.single.pages, path);

  /// One page per JPEG image, sized to an A4 width.
  Future<void> imagesToPdf(List<String> jpegPaths, String outPath) async {
    await pdfrxFlutterInitialize();
    final docs = <PdfDocument>[];
    try {
      for (final path in jpegPaths) {
        final bytes = await File(path).readAsBytes();
        final size = await _imageSize(bytes);
        const width = 595.0; // A4 width in points.
        docs.add(
          await PdfDocument.createFromJpegData(
            bytes,
            width: width,
            height: width * size.height / size.width,
            sourceName: path,
          ),
        );
      }
      await _write(
        outPath,
        (out) => out.pages = [for (final d in docs) ...d.pages],
      );
    } finally {
      for (final doc in docs) {
        await doc.dispose();
      }
    }
  }

  Future<void> _assemble(
    List<String> sources,
    List<PdfPage> Function(List<PdfDocument> docs) pages,
    String outPath,
  ) async {
    await pdfrxFlutterInitialize();
    final docs = <PdfDocument>[];
    try {
      for (final source in sources) {
        docs.add(await PdfDocument.openFile(source));
      }
      await _write(outPath, (out) => out.pages = pages(docs));
    } finally {
      for (final doc in docs) {
        await doc.dispose();
      }
    }
  }

  Future<void> _write(
    String outPath,
    void Function(PdfDocument out) fill,
  ) => writePdfPagesWith(outPath, fill);

  PdfPage _rotate(PdfPage page, int quarterTurns) => switch (quarterTurns % 4) {
    1 => page.rotatedCW90(),
    2 => page.rotated180(),
    3 => page.rotatedCCW90(),
    _ => page,
  };

  Future<ui.Size> _imageSize(Uint8List bytes) async {
    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    final size = ui.Size(
      frame.image.width.toDouble(),
      frame.image.height.toDouble(),
    );
    frame.image.dispose();
    codec.dispose();
    return size;
  }
}

/// Writes [pages] (from any open documents) into a new PDF at [outPath].
Future<void> writePdfPages(String outPath, List<PdfPage> pages) =>
    writePdfPagesWith(outPath, (out) => out.pages = pages);

/// Makes a new document, lets [fill] add its pages, and saves it safely.
Future<void> writePdfPagesWith(
  String outPath,
  void Function(PdfDocument out) fill,
) async {
  final out = await PdfDocument.createNew(sourceName: outPath);
  try {
    fill(out);
    final bytes = await out.encodePdf();
    await writeFileSafely(outPath, bytes);
  } finally {
    await out.dispose();
  }
}

/// Writes to `<path>.tmp` and then renames it over [path].
Future<void> writeFileSafely(String path, List<int> bytes) async {
  final tmp = File('$path.tmp');
  await tmp.writeAsBytes(bytes, flush: true);
  await tmp.rename(path);
}

/// The 1-based pages of each part when a [pageCount]-page file is split
/// before each page in [partStarts].
List<List<int>> splitRanges(int pageCount, List<int> partStarts) {
  final starts = {
    1,
    ...partStarts.where((n) => n > 1 && n <= pageCount),
  }.toList()..sort();
  return [
    for (var i = 0; i < starts.length; i++)
      [
        for (
          var n = starts[i];
          n < (i + 1 < starts.length ? starts[i + 1] : pageCount + 1);
          n++
        )
          n,
      ],
  ];
}

/// "Lease agreement" + range → "Lease agreement (pages 2-5)".
String pageRangeLabel(List<int> pages) {
  if (pages.isEmpty) return '';
  final sorted = [...pages]..sort();
  var contiguous = true;
  for (var i = 1; i < sorted.length; i++) {
    if (sorted[i] != sorted[i - 1] + 1) contiguous = false;
  }
  if (sorted.length == 1) return 'page ${sorted.first}';
  return contiguous
      ? 'pages ${sorted.first}-${sorted.last}'
      : '${sorted.length} pages';
}

/// Base name of a file, for naming new files: "Lease agreement".
String baseNameOf(String path) => p.basenameWithoutExtension(path);
