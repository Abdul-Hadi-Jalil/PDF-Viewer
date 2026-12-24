import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_viewer/models/reading_history_entry.dart';
import 'package:pdf_viewer/services/reading_history_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

ReadingHistoryEntry entry(String path, int minute, {int page = 1}) =>
    ReadingHistoryEntry(
      path: path,
      lastPage: page,
      pageCount: 10,
      openedAt: DateTime(2026, 12, 24, 10, minute),
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('saves and loads entries, newest first', () async {
    const service = ReadingHistoryService();
    await service.save([entry('/a.pdf', 1), entry('/b.pdf', 5, page: 7)]);

    final loaded = await service.load();
    expect(loaded.map((e) => e.path), ['/b.pdf', '/a.pdf']);
    expect(loaded.first.lastPage, 7);
    expect(loaded.first.pageCount, 10);
    expect(loaded.first.progress, closeTo(0.7, 0.001));
  });

  test('returns an empty list for missing or broken data', () async {
    const service = ReadingHistoryService();
    expect(await service.load(), isEmpty);

    SharedPreferences.setMockInitialValues({
      ReadingHistoryService.storageKey: 'not json',
    });
    expect(await service.load(), isEmpty);
  });

  test('upsertHistory moves a file to the top and caps the list', () {
    var history = [
      for (var i = 0; i < ReadingHistoryService.maxEntries; i++)
        entry('/$i.pdf', i),
    ];
    history = upsertHistory(history, entry('/5.pdf', 59, page: 3));
    expect(history.first.path, '/5.pdf');
    expect(history.where((e) => e.path == '/5.pdf'), hasLength(1));

    history = upsertHistory(history, entry('/new.pdf', 59));
    expect(history, hasLength(ReadingHistoryService.maxEntries));
    expect(history.first.path, '/new.pdf');
  });
}
