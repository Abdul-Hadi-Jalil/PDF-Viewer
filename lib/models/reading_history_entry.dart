import 'package:path/path.dart' as p;

/// A PDF the user opened, with the page they were on.
class ReadingHistoryEntry {
  const ReadingHistoryEntry({
    required this.path,
    required this.lastPage,
    required this.openedAt,
    this.pageCount,
  });

  final String path;
  final int lastPage;
  final int? pageCount;
  final DateTime openedAt;

  String get name => p.basename(path);

  /// 0.0 to 1.0, or null when the page count is not known yet.
  double? get progress {
    final count = pageCount;
    if (count == null || count <= 0) return null;
    return (lastPage / count).clamp(0.0, 1.0);
  }

  ReadingHistoryEntry copyWith({
    int? lastPage,
    int? pageCount,
    DateTime? openedAt,
  }) => ReadingHistoryEntry(
    path: path,
    lastPage: lastPage ?? this.lastPage,
    pageCount: pageCount ?? this.pageCount,
    openedAt: openedAt ?? this.openedAt,
  );

  Map<String, Object?> toJson() => {
    'path': path,
    'lastPage': lastPage,
    'pageCount': pageCount,
    'openedAt': openedAt.millisecondsSinceEpoch,
  };

  static ReadingHistoryEntry? fromJson(Object? json) {
    if (json is! Map) return null;
    final path = json['path'];
    final lastPage = json['lastPage'];
    final openedAt = json['openedAt'];
    final pageCount = json['pageCount'];
    if (path is! String || lastPage is! int || openedAt is! int) return null;
    return ReadingHistoryEntry(
      path: path,
      lastPage: lastPage,
      pageCount: pageCount is int ? pageCount : null,
      openedAt: DateTime.fromMillisecondsSinceEpoch(openedAt),
    );
  }
}
