import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:pdf_viewer/services/file_actions_service.dart';
import 'package:pdf_viewer/services/pdf_edit_service.dart';
import 'package:pdf_viewer/utils/formatters.dart';

/// One file in the merge list.
class MergeItem {
  const MergeItem({required this.path, required this.sizeBytes, this.pages});

  final String path;
  final int sizeBytes;

  /// Null until counted.
  final int? pages;

  String get name => p.basename(path);
}

/// State of "Merge files": order, new name, and the merge itself.
class MergeController extends ChangeNotifier {
  MergeController({
    required List<MergeItem> items,
    this.editService = const PdfEditService(),
    String? name,
  }) : _items = [...items],
       _name = name ?? defaultMergeName(items.map((i) => i.path).toList());

  final PdfEditService editService;
  List<MergeItem> _items;
  String _name;
  bool _merging = false;

  List<MergeItem> get items => List.unmodifiable(_items);
  String get name => _name;
  bool get merging => _merging;
  bool get canMerge => _items.length >= 2 && _name.trim().isNotEmpty && !_merging;

  /// Total pages, or null while some are not counted.
  int? get totalPages {
    var total = 0;
    for (final item in _items) {
      final n = item.pages;
      if (n == null) return null;
      total += n;
    }
    return total;
  }

  int get totalBytes => _items.fold(0, (sum, i) => sum + i.sizeBytes);

  /// "20 pages, about 2.6 MB".
  String get summary {
    final pages = totalPages;
    final size = 'about ${formatBytes(totalBytes)}';
    return pages == null ? size : '${formatPageCount(pages)}, $size';
  }

  /// "Becomes pages 1 to 12" for the item at [index].
  String rangeLabel(int index) {
    var start = 1;
    for (var i = 0; i < index; i++) {
      final n = _items[i].pages;
      if (n == null) return 'Counting pages…';
      start += n;
    }
    final n = _items[index].pages;
    if (n == null) return 'Counting pages…';
    return n == 1 ? 'Becomes page $start' : 'Becomes pages $start to ${start + n - 1}';
  }

  /// Counts the pages of every file that is not counted yet.
  Future<void> countPages() async {
    for (var i = 0; i < _items.length; i++) {
      final item = _items[i];
      if (item.pages != null) continue;
      int? pages;
      try {
        pages = await editService.pageCount(item.path);
      } on Object {
        pages = 0;
      }
      final at = _items.indexWhere((x) => x.path == item.path);
      if (at < 0) continue;
      _items = [..._items]
        ..[at] = MergeItem(path: item.path, sizeBytes: item.sizeBytes, pages: pages);
      notifyListeners();
    }
  }

  void moveUp(int index) => _swap(index, index - 1);
  void moveDown(int index) => _swap(index, index + 1);

  void _swap(int a, int b) {
    if (a < 0 || b < 0 || a >= _items.length || b >= _items.length) return;
    final next = [..._items];
    final t = next[a];
    next[a] = next[b];
    next[b] = t;
    _items = next;
    notifyListeners();
  }

  /// Adds files that are not in the list yet, at the end.
  void addAll(List<MergeItem> more) {
    final known = _items.map((i) => i.path).toSet();
    _items = [..._items, ...more.where((m) => known.add(m.path))];
    notifyListeners();
  }

  void setName(String value) {
    _name = value;
    notifyListeners();
  }

  /// Merges into a new file next to the first one and returns its path.
  Future<String> merge() async {
    final folder = p.dirname(_items.first.path);
    final out = uniquePdfPath(folder, _name);
    _merging = true;
    notifyListeners();
    try {
      await editService.merge(_items.map((i) => i.path).toList(), out);
      return out;
    } finally {
      _merging = false;
      notifyListeners();
    }
  }
}

/// "Lease agreement and 2 more".
String defaultMergeName(List<String> paths) {
  if (paths.isEmpty) return 'Merged file';
  final first = p.basenameWithoutExtension(paths.first);
  final others = paths.length - 1;
  return others == 0 ? first : '$first and $others more';
}
