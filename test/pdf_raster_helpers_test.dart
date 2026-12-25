import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:pdf_viewer/screens/compress_screen.dart';
import 'package:pdf_viewer/services/pdf_raster_service.dart';

void main() {
  test('renderSize scales by dpi and caps the longest side', () {
    expect(renderSize(595, 842, 72), (595, 842));
    expect(renderSize(595, 842, 144), (1190, 1684));
    final big = renderSize(2000, 1000, 300);
    expect(big.$1, PdfRasterService.maxPixels);
    expect(big.$2, PdfRasterService.maxPixels ~/ 2);
  });

  test('pixelRect grows boxes outwards and stays inside the image', () {
    expect(pixelRect(const Rect.fromLTRB(0.25, 0.25, 0.51, 0.5), 100, 100), (25, 25, 51, 50));
    expect(pixelRect(const Rect.fromLTRB(0.101, 0, 1, 1), 10, 10), (1, 0, 9, 9));
  });

  test('worthKeeping needs at least 5% saved', () {
    expect(worthKeeping(1000, 940), isTrue);
    expect(worthKeeping(1000, 960), isFalse);
    expect(worthKeeping(1000, 1200), isFalse);
  });

  test('encodePageImage burns black boxes into the picture', () {
    const w = 8;
    const h = 4;
    final white = Uint8List(w * h * 4)..fillRange(0, w * h * 4, 255);
    final png = encodePageImage(
      PageImageJob(
        bgra: white,
        width: w,
        height: h,
        png: true,
        boxes: const [Rect.fromLTRB(0, 0, 0.5, 1)],
      ),
    );
    final decoded = img.decodePng(png)!;
    expect(decoded.width, w);
    expect(decoded.getPixel(1, 1).r, 0);
    expect(decoded.getPixel(6, 2).r, 255);

    final jpeg = encodePageImage(PageImageJob(bgra: white, width: w, height: h, quality: 50));
    expect(img.decodeJpg(jpeg), isNotNull);
  });

  test('uniqueFolderPath adds a number when the folder exists', () {
    final dir = Directory.systemTemp.createTempSync('pdf_viewer_folders');
    addTearDown(() => dir.deleteSync(recursive: true));
    expect(uniqueFolderPath(dir.path, 'Lease'), p.join(dir.path, 'Lease'));
    Directory(p.join(dir.path, 'Lease')).createSync();
    expect(uniqueFolderPath(dir.path, 'Lease'), p.join(dir.path, 'Lease (2)'));
  });

  test('compressMessage sums sizes and notes skipped files', () {
    const kept = CompressResult(source: '/a.pdf', output: '/a (smaller).pdf', before: 4 << 20, after: 1 << 20);
    const skipped = CompressResult(source: '/b.pdf', before: 50000, after: 60000);
    expect(compressMessage([kept]), 'Was 4 MB, now 1 MB. The original is unchanged.');
    expect(
      compressMessage([kept, skipped]),
      'Was 4 MB, now 1 MB. The originals are unchanged. 1 file was already small, so it was skipped.',
    );
  });
}
