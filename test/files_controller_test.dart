import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_viewer/controllers/files_controller.dart';
import 'package:pdf_viewer/models/reading_history_entry.dart';
import 'package:pdf_viewer/services/storage_permission_service.dart';

import 'helpers/fakes.dart';

void main() {
  final lease = pdf(
    '$root/Documents/Home/Lease agreement.pdf',
    size: 1400000,
    modified: DateTime(2026, 12, 24),
  );
  final guide = pdf(
    '$root/Documents/Study/Field Guide to Rivers.pdf',
    size: 22000000,
    modified: DateTime(2026, 12, 23),
  );
  final bill = pdf(
    '$root/Download/Electricity bill.pdf',
    size: 310000,
    modified: DateTime(2026, 12, 21),
  );
  final scan = scanOf([bill, lease, guide]);

  FilesController make({
    StorageAccess access = StorageAccess.granted,
    StorageAccess? afterRequest,
    List<ReadingHistoryEntry>? history,
    Set<String>? existing,
    FakeFavoritesService? favorites,
    FakeFileActions? actions,
  }) => FilesController(
    permissionService: FakePermissionService(access, afterRequest: afterRequest),
    scanService: FakeScanService(scan),
    historyService: FakeHistoryService(history),
    favoritesService: favorites ?? FakeFavoritesService(),
    fileActions: actions ?? FakeFileActions(),
    statFile: (path) =>
        existing == null || existing.contains(path) ? pdf(path) : null,
  );

  test('scans when access is granted and sorts newest first', () async {
    final c = make();
    await c.init();
    await pumpEventQueue();

    expect(c.canBrowse, isTrue);
    expect(c.allFiles.map((f) => f.name), [
      'Lease agreement.pdf',
      'Field Guide to Rivers.pdf',
      'Electricity bill.pdf',
    ]);
    expect(c.foldersIn(root).map((f) => (f.name, f.pdfCount)), [
      ('Documents', 2),
      ('Download', 1),
    ]);
  });

  test('sort button cycles newest, name, largest', () async {
    final c = make();
    await c.init();
    await pumpEventQueue();

    expect(c.sort, SortOrder.newest);
    c.cycleSort();
    expect(c.sort, SortOrder.name);
    expect(c.allFiles.first.name, 'Electricity bill.pdf');
    c.cycleSort();
    expect(c.sort, SortOrder.largest);
    expect(c.allFiles.first.name, 'Field Guide to Rivers.pdf');
    c.cycleSort();
    expect(c.sort, SortOrder.newest);
  });

  test('does not scan without access, and scans after access is given',
      () async {
    final c = make(
      access: StorageAccess.denied,
      afterRequest: StorageAccess.granted,
    );
    await c.init();
    await pumpEventQueue();
    expect(c.canBrowse, isFalse);
    expect(c.allFiles, isEmpty);

    await c.requestAccess();
    await pumpEventQueue();
    expect(c.canBrowse, isTrue);
    expect(c.allFiles, hasLength(3));
  });

  test('search matches names, ignoring case', () async {
    final c = make();
    await c.init();
    await pumpEventQueue();

    expect(c.searchNames('RIVER').map((f) => f.name), ['Field Guide to Rivers.pdf']);
    expect(c.searchNames('  '), isEmpty);
  });

  test('continue reading skips files that no longer exist', () async {
    final c = make(
      existing: {guide.path},
      history: [
        ReadingHistoryEntry(
          path: '/gone.pdf',
          lastPage: 2,
          openedAt: DateTime(2026, 12, 24),
        ),
        ReadingHistoryEntry(
          path: guide.path,
          lastPage: 18,
          pageCount: 48,
          openedAt: DateTime(2026, 12, 23),
        ),
      ],
    );
    await c.init();

    expect(c.continueReading?.path, guide.path);
    expect(c.continueReading?.lastPage, 18);
    expect(c.recentlyOpened.map((f) => f.path), [guide.path]);
  });

  test('recordReading puts the file first and keeps its page count', () async {
    final history = FakeHistoryService();
    final c = FilesController(
      permissionService: FakePermissionService(StorageAccess.unsupported),
      scanService: FakeScanService(scan),
      historyService: history,
      favoritesService: FakeFavoritesService(),
      statFile: pdf,
    );
    await c.init();

    c.recordReading(lease.path, page: 1, pageCount: 12);
    c.recordReading(guide.path, page: 3, pageCount: 48);
    c.recordReading(lease.path, page: 5);

    expect(c.continueReading?.path, lease.path);
    expect(c.continueReading?.lastPage, 5);
    expect(c.continueReading?.pageCount, 12);
    expect(history.saved.map((e) => e.path), [lease.path, guide.path]);
  });

  test('breadcrumb lists each folder from the root', () {
    final c = make();
    expect(c.breadcrumbFor('$root/Documents/Study').map((b) => b.label), [
      'Phone storage',
      'Documents',
      'Study',
    ]);
    expect(c.breadcrumbFor(root).map((b) => b.label), ['Phone storage']);
  });

  test('stars and bookmarks are saved and loaded', () async {
    final favorites = FakeFavoritesService();
    final c = make(favorites: favorites);
    await c.init();

    c.toggleStar(lease.path);
    c.toggleBookmark(lease.path, 3);
    c.toggleBookmark(lease.path, 7);
    c.toggleBookmark(lease.path, 3);
    expect(c.isStarred(lease.path), isTrue);
    expect(c.bookmarksFor(lease.path), {7});
    expect(favorites.saved.starred, {lease.path});

    final again = make(favorites: favorites);
    await again.init();
    expect(again.isStarred(lease.path), isTrue);
    expect(again.bookmarksFor(lease.path), {7});
  });

  test('moving a file keeps its star, bookmarks and history', () async {
    final actions = FakeFileActions();
    final c = make(
      actions: actions,
      history: [
        ReadingHistoryEntry(
          path: lease.path,
          lastPage: 4,
          openedAt: DateTime(2026, 12, 24),
        ),
      ],
    );
    await c.init();
    c.toggleStar(lease.path);
    c.toggleBookmark(lease.path, 2);

    final moved = await c.move([lease.path], '$root/Download');
    final newPath = '$root/Download/Lease agreement.pdf';
    expect(moved, [newPath]);
    expect(c.isStarred(newPath), isTrue);
    expect(c.isStarred(lease.path), isFalse);
    expect(c.bookmarksFor(newPath), {2});
    expect(c.continueReading?.path, newPath);
    expect(actions.log, ['move [${lease.path}]']);
  });

  test('deleting a file forgets its star and history', () async {
    final c = make(
      history: [
        ReadingHistoryEntry(
          path: bill.path,
          lastPage: 1,
          openedAt: DateTime(2026, 12, 24),
        ),
      ],
    );
    await c.init();
    c.toggleStar(bill.path);

    await c.delete([bill.path]);
    expect(c.isStarred(bill.path), isFalse);
    expect(c.continueReading, isNull);
  });
}
