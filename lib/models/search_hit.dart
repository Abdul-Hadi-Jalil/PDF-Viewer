import 'package:path/path.dart' as p;

/// One search result: a file name match, or words found on a page.
class SearchHit {
  const SearchHit({
    required this.path,
    required this.before,
    required this.match,
    required this.after,
    this.page,
  });

  final String path;

  /// 1-based page number; null when the file name matched.
  final int? page;

  /// Snippet text around the match.
  final String before;
  final String match;
  final String after;

  bool get isFileName => page == null;

  /// "Lease agreement" (no extension), as in the design.
  String get fileTitle => p.basenameWithoutExtension(path);

  /// "Page 3" or "File name".
  String get where => page == null ? 'File name' : 'Page $page';
}
