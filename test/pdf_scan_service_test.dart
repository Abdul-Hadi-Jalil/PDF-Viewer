import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:pdf_viewer/services/pdf_scan_service.dart';

void main() {
  late Directory tmp;

  setUp(() => tmp = Directory.systemTemp.createTempSync('pdf_scan_test'));
  tearDown(() => tmp.deleteSync(recursive: true));

  void touch(String relative) {
    final file = File(p.join(tmp.path, relative));
    file.parent.createSync(recursive: true);
    file.writeAsStringSync('%PDF-1.4');
  }

  test('finds PDFs, counts them per folder and skips private folders', () {
    touch('Documents/Study/a.pdf');
    touch('Documents/Study/b.PDF');
    touch('Documents/c.pdf');
    touch('Documents/notes.txt');
    touch('Download/d.pdf');
    touch('.hidden/e.pdf');
    touch('Android/data/com.app/f.pdf');

    final result = scanDirectory(tmp.path);

    expect(
      result.files.map((f) => f.name).toSet(),
      {'a.pdf', 'b.PDF', 'c.pdf', 'd.pdf'},
    );
    final docs = p.join(tmp.path, 'Documents');
    expect(result.pdfCountByFolder[tmp.path], 4);
    expect(result.pdfCountByFolder[docs], 3);
    expect(result.pdfCountByFolder[p.join(docs, 'Study')], 2);

    expect(
      result.foldersIn(tmp.path).map((f) => (f.name, f.pdfCount)),
      [('Documents', 3), ('Download', 1)],
    );
    expect(result.filesIn(docs).map((f) => f.name), ['c.pdf']);
  });

  test('returns an empty result when the root does not exist', () {
    final result = scanDirectory(p.join(tmp.path, 'missing'));
    expect(result.files, isEmpty);
  });
}
