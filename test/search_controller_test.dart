import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_viewer/controllers/files_controller.dart';
import 'package:pdf_viewer/controllers/search_controller.dart';
import 'package:pdf_viewer/services/storage_permission_service.dart';

import 'helpers/fakes.dart';

void main() {
  final lease = pdf('$root/Docs/Lease agreement.pdf');
  final rent = pdf('$root/Docs/Rent receipts.pdf');
  final index = FakeTextIndex({
    lease.path: ['Intro page.', 'The monthly rent is 900 and is due on day one.'],
    rent.path: ['Paid in full.'],
  });

  Future<FileSearchController> make() async {
    final files = FilesController(
      permissionService: FakePermissionService(StorageAccess.granted),
      scanService: FakeScanService(scanOf([lease, rent])),
      historyService: FakeHistoryService(),
      favoritesService: FakeFavoritesService(),
      textIndex: index,
      statFile: pdf,
    );
    await files.init();
    await pumpEventQueue();
    return FileSearchController(files: files, debounce: Duration.zero);
  }

  test('finds words inside PDFs first, then file names', () async {
    final s = await make();
    s.setQuery('rent');
    await s.run();

    expect(s.hits.map((h) => (h.fileTitle, h.where)), [
      ('Lease agreement', 'Page 2'),
      ('Rent receipts', 'File name'),
    ]);
    expect(s.hits.first.match, 'rent');
    expect(s.status, '2 matches');
  });

  test('filter chips show one kind of match', () async {
    final s = await make();
    s.setQuery('RENT');
    await s.run();

    s.setFilter(SearchFilter.name);
    expect(s.hits.single.isFileName, isTrue);
    s.setFilter(SearchFilter.text);
    expect(s.hits.single.page, 2);
  });

  test('reads each file only once', () async {
    final s = await make();
    final before = index.reads;
    s.setQuery('paid');
    await s.run();
    s.setQuery('full');
    await s.run();
    expect(index.reads - before, lessThanOrEqualTo(2));
  });

  test('empty query clears results', () async {
    final s = await make();
    s.setQuery('rent');
    await s.run();
    s.setQuery(' ');
    expect(s.hits, isEmpty);
    expect(s.status, startsWith('Search file names'));
  });

  group('makeSnippet', () {
    test('keeps short text whole', () {
      final r = makeSnippet('rent due', 0, 4);
      expect((r.before, r.match, r.after), ('', 'rent', ' due'));
    });

    test('cuts long text at word breaks', () {
      final text = '${'word ' * 20}rent ${'more ' * 30}';
      final at = text.indexOf('rent');
      final r = makeSnippet(text, at, 4, before: 12, after: 12);
      expect(r.before, startsWith('…'));
      expect(r.after, endsWith('…'));
      expect(r.match, 'rent');
      expect(r.before.substring(1), isNot(startsWith(' ')));
    });
  });
}
