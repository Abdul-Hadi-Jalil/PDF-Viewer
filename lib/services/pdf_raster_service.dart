import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' show Rect;

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:pdf_viewer/services/file_actions_service.dart';
import 'package:pdf_viewer/services/pdf_edit_service.dart';
import 'package:pdfrx/pdfrx.dart';

/// Called after each page: (pages done, total pages).
typedef PageProgress = void Function(int done, int total);

/// How hard Compress squeezes. Lower settings make smaller, blurrier pages.
enum CompressLevel {
  small('Smallest file', 'Fine for reading on a phone', dpi: 72, quality: 45),
  balanced('Balanced', 'Good for sharing and email', dpi: 110, quality: 60),
  best('Best quality', 'Sharp enough to print', dpi: 150, quality: 80);

  const CompressLevel(this.label, this.detail, {required this.dpi, required this.quality});

  final String label;
  final String detail;
  final double dpi;
  final int quality;
}

/// Turns pages into pictures: To images, Compress and Redact.
/// pdfrx renders each page. Encoding runs in a background isolate.
class PdfRasterService {
  const PdfRasterService();

  /// Longest side of a rendered page, to keep memory in check.
  static const maxPixels = 3000;

  /// Saves every page of [path] as `page-001.png`, … in [folder].
  /// Returns how many images were written.
  Future<int> toImages(
    String path,
    String folder, {
    double dpi = 150,
    PageProgress? onProgress,
  }) async {
    await pdfrxFlutterInitialize();
    final doc = await PdfDocument.openFile(path);
    try {
      await Directory(folder).create(recursive: true);
      final total = doc.pages.length;
      final digits = math.max(3, '$total'.length);
      for (var i = 0; i < total; i++) {
        final job = await _render(doc.pages[i], dpi);
        final png = await compute(encodePageImage, job.copyWith(png: true));
        final name = 'page-${'${i + 1}'.padLeft(digits, '0')}.png';
        await writeFileSafely(p.join(folder, name), png);
        onProgress?.call(i + 1, total);
      }
      return total;
    } finally {
      await doc.dispose();
    }
  }

  /// Writes [path] to [outPath] with every page as a JPEG picture.
  Future<void> compress(
    String path,
    String outPath,
    CompressLevel level, {
    PageProgress? onProgress,
  }) => rasterize(
    path,
    outPath,
    dpi: level.dpi,
    quality: level.quality,
    onProgress: onProgress,
  );

  /// Makes "Name (smaller).pdf" next to [path]. The copy is deleted again
  /// when it would not save enough (see [worthKeeping]).
  Future<CompressResult> compressCopy(
    String path,
    CompressLevel level, {
    PageProgress? onProgress,
  }) async {
    final before = await File(path).length();
    final out = uniquePdfPath(p.dirname(path), '${baseNameOf(path)} (smaller)');
    await compress(path, out, level, onProgress: onProgress);
    final after = await File(out).length();
    if (worthKeeping(before, after)) {
      return CompressResult(source: path, output: out, before: before, after: after);
    }
    await File(out).delete();
    return CompressResult(source: path, before: before, after: after);
  }

  /// Writes [path] to [outPath] with black [boxes] burned into their pages.
  /// Only pages with boxes become pictures; the others are copied as they are.
  /// Boxes are fractions of the page (0–1, from the top left).
  Future<void> redact(
    String path,
    String outPath,
    Map<int, List<Rect>> boxes, {
    PageProgress? onProgress,
  }) => rasterize(
    path,
    outPath,
    dpi: 150,
    quality: 85,
    onlyPages: {
      for (final e in boxes.entries)
        if (e.value.isNotEmpty) e.key,
    },
    boxes: boxes,
    onProgress: onProgress,
  );

  /// Rebuilds [path] into [outPath], turning pages into JPEGs.
  /// [onlyPages] (1-based) limits which pages change; null means all.
  Future<void> rasterize(
    String path,
    String outPath, {
    required double dpi,
    required int quality,
    Set<int>? onlyPages,
    Map<int, List<Rect>> boxes = const {},
    PageProgress? onProgress,
  }) async {
    await pdfrxFlutterInitialize();
    final src = await PdfDocument.openFile(path);
    final made = <PdfDocument>[];
    try {
      final total = src.pages.length;
      final pages = <PdfPage>[];
      for (var i = 0; i < total; i++) {
        final page = src.pages[i];
        final number = i + 1;
        if (onlyPages != null && !onlyPages.contains(number)) {
          pages.add(page);
        } else {
          final job = await _render(page, dpi);
          final jpeg = await compute(
            encodePageImage,
            job.copyWith(quality: quality, boxes: boxes[number] ?? const []),
          );
          final doc = await PdfDocument.createFromJpegData(
            jpeg,
            width: page.width,
            height: page.height,
            sourceName: '$path#$number',
          );
          made.add(doc);
          pages.add(doc.pages.first);
        }
        onProgress?.call(number, total);
      }
      await writePdfPages(outPath, pages);
    } finally {
      for (final doc in made) {
        await doc.dispose();
      }
      await src.dispose();
    }
  }

  Future<PageImageJob> _render(PdfPage page, double dpi) async {
    final size = renderSize(page.width, page.height, dpi);
    final image = await page.render(
      width: size.$1,
      height: size.$2,
      fullWidth: size.$1.toDouble(),
      fullHeight: size.$2.toDouble(),
      backgroundColor: 0xFFFFFFFF,
    );
    if (image == null) throw StateError('Page could not be drawn');
    try {
      // Copy: the pixels live in native memory freed by dispose().
      return PageImageJob(
        bgra: Uint8List.fromList(image.pixels),
        width: image.width,
        height: image.height,
      );
    } finally {
      image.dispose();
    }
  }
}

/// What Compress did with one file.
@immutable
class CompressResult {
  const CompressResult({
    required this.source,
    required this.before,
    required this.after,
    this.output,
  });

  final String source;

  /// The smaller copy, or null when it was not worth keeping.
  final String? output;
  final int before;
  final int after;

  bool get kept => output != null;
}

/// Pixel size of a page of [width] × [height] points at [dpi], with the
/// longest side capped at [PdfRasterService.maxPixels].
(int, int) renderSize(double width, double height, double dpi) {
  var scale = dpi / 72;
  final longest = math.max(width, height) * scale;
  if (longest > PdfRasterService.maxPixels) {
    scale *= PdfRasterService.maxPixels / longest;
  }
  return (
    math.max(1, (width * scale).round()),
    math.max(1, (height * scale).round()),
  );
}

/// A rendered page on its way to the encoder isolate.
@immutable
class PageImageJob {
  const PageImageJob({
    required this.bgra,
    required this.width,
    required this.height,
    this.png = false,
    this.quality = 80,
    this.boxes = const [],
  });

  final Uint8List bgra;
  final int width;
  final int height;
  final bool png;
  final int quality;

  /// Black boxes, as fractions of the page.
  final List<Rect> boxes;

  PageImageJob copyWith({bool? png, int? quality, List<Rect>? boxes}) =>
      PageImageJob(
        bgra: bgra,
        width: width,
        height: height,
        png: png ?? this.png,
        quality: quality ?? this.quality,
        boxes: boxes ?? this.boxes,
      );
}

/// Encodes a rendered page as PNG or JPEG, after painting its black boxes.
/// Runs in a background isolate (see `compute`).
Uint8List encodePageImage(PageImageJob job) {
  var image = img.Image.fromBytes(
    width: job.width,
    height: job.height,
    bytes: job.bgra.buffer,
    bytesOffset: job.bgra.offsetInBytes,
    numChannels: 4,
    order: img.ChannelOrder.bgra,
  ).convert(numChannels: 3);
  for (final box in job.boxes) {
    final r = pixelRect(box, job.width, job.height);
    image = img.fillRect(
      image,
      x1: r.$1,
      y1: r.$2,
      x2: r.$3,
      y2: r.$4,
      color: img.ColorRgb8(0, 0, 0),
    );
  }
  return job.png
      ? img.encodePng(image, level: 6)
      : img.encodeJpg(image, quality: job.quality);
}

/// A box given as page fractions, in whole pixels, grown outwards so that
/// it always covers at least what was marked.
(int, int, int, int) pixelRect(Rect box, int width, int height) {
  int clampX(double v) => v.clamp(0, width - 1).toInt();
  int clampY(double v) => v.clamp(0, height - 1).toInt();
  return (
    clampX((box.left * width).floorToDouble()),
    clampY((box.top * height).floorToDouble()),
    clampX((box.right * width).ceilToDouble()),
    clampY((box.bottom * height).ceilToDouble()),
  );
}

/// Keep a compressed copy only when it saves at least 5 %.
bool worthKeeping(int before, int after) => after < before * 0.95;

/// [base] in [parent], or "base (2)", "base (3)", … if that folder exists.
String uniqueFolderPath(String parent, String base) {
  var candidate = p.join(parent, base);
  for (var n = 2; FileSystemEntity.typeSync(candidate) != FileSystemEntityType.notFound; n++) {
    candidate = p.join(parent, '$base ($n)');
  }
  return candidate;
}
