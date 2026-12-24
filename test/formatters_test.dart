import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_viewer/utils/formatters.dart';

void main() {
  group('formatBytes', () {
    test('uses B, KB, MB and GB', () {
      expect(formatBytes(512), '512 B');
      expect(formatBytes(310 * 1024), '310 KB');
      expect(formatBytes((1.4 * 1024 * 1024).round()), '1.4 MB');
      expect(formatBytes(22 * 1024 * 1024), '22 MB');
      expect(formatBytes(3 * 1024 * 1024 * 1024), '3 GB');
    });
  });

  group('formatRelativeDate', () {
    final now = DateTime(2026, 12, 24, 9);

    test('today and yesterday', () {
      expect(formatRelativeDate(DateTime(2026, 12, 24, 1), now: now), 'today');
      expect(
        formatRelativeDate(DateTime(2026, 12, 23, 23), now: now),
        'yesterday',
      );
    });

    test('day and month, with the year when it differs', () {
      expect(formatRelativeDate(DateTime(2026, 12, 21), now: now), '21 Dec');
      expect(formatRelativeDate(DateTime(2025, 3, 5), now: now), '5 Mar 2025');
    });
  });

  test('formatFileDetails matches the design', () {
    expect(
      formatFileDetails(
        pages: 12,
        sizeBytes: (1.4 * 1024 * 1024).round(),
        modified: DateTime(2026, 12, 24),
        now: DateTime(2026, 12, 24, 18),
      ),
      '12 pages, 1.4 MB, today',
    );
    expect(
      formatFileDetails(
        pages: 1,
        sizeBytes: 310 * 1024,
        modified: DateTime(2026, 12, 18),
        now: DateTime(2026, 12, 24),
      ),
      '1 page, 310 KB, 18 Dec',
    );
    expect(
      formatFileDetails(
        sizeBytes: 2048,
        modified: DateTime(2026, 12, 18),
        now: DateTime(2026, 12, 24),
      ),
      '2 KB, 18 Dec',
    );
  });

  test('formatFileCount', () {
    expect(formatFileCount(1), '1 file');
    expect(formatFileCount(37), '37 files');
  });
}
