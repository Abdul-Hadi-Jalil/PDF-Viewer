import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:pdf_viewer/app/theme/reader_theme.dart';
import 'package:pdf_viewer/services/file_actions_service.dart';
import 'package:pdf_viewer/services/pdf_edit_service.dart';

void main() {
  test('splitRanges cuts before each chosen page', () {
    expect(splitRanges(6, [3, 5]), [
      [1, 2],
      [3, 4],
      [5, 6],
    ]);
    expect(splitRanges(3, [1, 9]), [
      [1, 2, 3],
    ]);
  });

  test('pageRangeLabel', () {
    expect(pageRangeLabel([4]), 'page 4');
    expect(pageRangeLabel([5, 3, 4]), 'pages 3-5');
    expect(pageRangeLabel([1, 4]), '2 pages');
  });

  test('uniquePdfPath adds a number when the name is taken', () {
    final dir = Directory.systemTemp.createTempSync('pdf_viewer_test');
    addTearDown(() => dir.deleteSync(recursive: true));

    expect(uniquePdfPath(dir.path, 'Merged'), p.join(dir.path, 'Merged.pdf'));
    File(p.join(dir.path, 'Merged.pdf')).writeAsStringSync('x');
    expect(uniquePdfPath(dir.path, 'Merged'), p.join(dir.path, 'Merged (2).pdf'));
  });

  test('pdfFileName adds .pdf and cleans the name', () {
    expect(pdfFileName(' Lease '), 'Lease.pdf');
    expect(pdfFileName('Lease.PDF'), 'Lease.PDF');
  });

  group('ReaderTheme', () {
    test('day has no filter', () {
      expect(ReaderTheme.day.pageFilter, isNull);
      expect(ReaderTheme.day.deskBeforeFilter, ReaderTheme.day.desk);
    });

    for (final theme in [ReaderTheme.sepia, ReaderTheme.night]) {
      test('${theme.name}: the filtered desk shows as the desk colour', () {
        expect(theme.pageFilter, isNotNull);
        final before = theme.deskBeforeFilter;
        double forward(double c, double paper, double ink) =>
            ink + (paper - ink) * c;
        void check(double c, double paper, double ink, double desk) {
          if (c <= 0 || c >= 1) return; // Clamped: desk outside the range.
          expect(forward(c, paper, ink), closeTo(desk, 0.01));
        }

        check(before.r, theme.paper.r, theme.ink.r, theme.desk.r);
        check(before.g, theme.paper.g, theme.ink.g, theme.desk.g);
        check(before.b, theme.paper.b, theme.ink.b, theme.desk.b);
      });
    }
  });
}
