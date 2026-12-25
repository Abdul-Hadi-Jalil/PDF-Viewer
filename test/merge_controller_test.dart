import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:pdf_viewer/controllers/merge_controller.dart';
import 'package:pdf_viewer/services/pdf_edit_service.dart';

class _FakeEdit extends PdfEditService {
  _FakeEdit(this.pages);

  final Map<String, int> pages;
  List<String>? merged;
  String? out;

  @override
  Future<int> pageCount(String path) async => pages[path]!;

  @override
  Future<void> merge(List<String> paths, String outPath) async {
    merged = paths;
    out = outPath;
  }
}

void main() {
  const a = MergeItem(path: '/docs/Lease.pdf', sizeBytes: 1000000);
  const b = MergeItem(path: '/docs/Bill.pdf', sizeBytes: 600000);
  final edit = _FakeEdit({a.path: 12, b.path: 8});

  test('default name names the first file', () {
    expect(defaultMergeName([a.path, b.path]), 'Lease and 1 more');
    expect(defaultMergeName([]), 'Merged file');
  });

  test('counts pages and shows where each file lands', () async {
    final c = MergeController(items: [a, b], editService: edit);
    expect(c.rangeLabel(1), 'Counting pages…');

    await c.countPages();
    expect(c.totalPages, 20);
    expect(c.rangeLabel(0), 'Becomes pages 1 to 12');
    expect(c.rangeLabel(1), 'Becomes pages 13 to 20');
    expect(c.summary, startsWith('20 pages, about'));

    c.moveDown(0);
    expect(c.items.first.path, b.path);
    expect(c.rangeLabel(1), 'Becomes pages 9 to 20');
  });

  test('adds only new files and merges in order', () async {
    final c = MergeController(items: [a, b], editService: edit, name: 'Both');
    c.addAll([a]);
    expect(c.items, hasLength(2));

    final out = await c.merge();
    expect(p.basename(out), 'Both.pdf');
    expect(p.dirname(out), '/docs');
    expect(edit.merged, [a.path, b.path]);
  });

  test('needs two files and a name', () {
    final c = MergeController(items: [a, b], editService: edit);
    expect(c.canMerge, isTrue);
    c.setName('  ');
    expect(c.canMerge, isFalse);
    expect(MergeController(items: [a], editService: edit).canMerge, isFalse);
  });
}
