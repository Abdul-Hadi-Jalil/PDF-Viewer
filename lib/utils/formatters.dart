const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// "310 KB", "1.4 MB", "22 MB".
String formatBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  const units = ['KB', 'MB', 'GB', 'TB'];
  var value = bytes / 1024;
  var unit = 0;
  while (value >= 1024 && unit < units.length - 1) {
    value /= 1024;
    unit++;
  }
  final text = value < 10 ? value.toStringAsFixed(1) : value.round().toString();
  return '${text.endsWith('.0') ? text.substring(0, text.length - 2) : text} '
      '${units[unit]}';
}

/// "today", "yesterday", "21 Dec", or "21 Dec 2025" for another year.
String formatRelativeDate(DateTime date, {DateTime? now}) {
  final today = _dayOnly(now ?? DateTime.now());
  final day = _dayOnly(date);
  final diff = today.difference(day).inDays;
  if (diff == 0) return 'today';
  if (diff == 1) return 'yesterday';
  final text = '${date.day} ${_months[date.month - 1]}';
  return date.year == today.year ? text : '$text ${date.year}';
}

/// "1 page", "12 pages".
String formatPageCount(int pages) => pages == 1 ? '1 page' : '$pages pages';

/// "12 pages, 1.4 MB, today". The page count is left out when unknown.
String formatFileDetails({
  int? pages,
  required int sizeBytes,
  required DateTime modified,
  DateTime? now,
}) => [
  if (pages != null) formatPageCount(pages),
  formatBytes(sizeBytes),
  formatRelativeDate(modified, now: now),
].join(', ');

/// "1 file", "37 files".
String formatFileCount(int count) => count == 1 ? '1 file' : '$count files';

DateTime _dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);
