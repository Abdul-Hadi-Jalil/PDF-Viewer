import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:pdf_viewer/controllers/files_controller.dart';
import 'package:pdf_viewer/models/search_hit.dart';

enum SearchFilter {
  all('Everything'),
  text('Inside text'),
  name('File names');

  const SearchFilter(this.label);
  final String label;
}

/// State of the Search tab: query, filter chip, results, and progress
/// while PDFs are being read.
class FileSearchController extends ChangeNotifier {
  FileSearchController({
    required this.files,
    this.debounce = const Duration(milliseconds: 300),
  });

  final FilesController files;
  final Duration debounce;

  String _query = '';
  SearchFilter _filter = SearchFilter.all;
  List<SearchHit> _textHits = [];
  List<SearchHit> _nameHits = [];
  int _read = 0;
  int _toRead = 0;
  bool _searching = false;
  int _generation = 0;
  Timer? _timer;

  String get query => _query;
  SearchFilter get filter => _filter;
  bool get searching => _searching;

  /// Words inside PDFs first, then file names (as in the design).
  List<SearchHit> get hits => [
    if (_filter != SearchFilter.name) ..._textHits,
    if (_filter != SearchFilter.text) ..._nameHits,
  ];

  /// The line under the chips.
  String get status {
    if (_query.trim().isEmpty) {
      return 'Search file names and the words inside every PDF';
    }
    final n = hits.length;
    final found = n == 1 ? '1 match' : '$n matches';
    if (_searching && _filter != SearchFilter.name) {
      return '$found so far. Reading PDFs, $_read of $_toRead';
    }
    if (n == 0) return 'Nothing found. Try a shorter word.';
    return found;
  }

  void setQuery(String value) {
    _query = value;
    _timer?.cancel();
    if (value.trim().isEmpty) {
      _generation++;
      _textHits = [];
      _nameHits = [];
      _searching = false;
      notifyListeners();
      return;
    }
    notifyListeners();
    _timer = Timer(debounce, run);
  }

  void setFilter(SearchFilter filter) {
    if (filter == _filter) return;
    _filter = filter;
    notifyListeners();
  }

  /// Searches now. Text search covers every file, whatever the chip, so
  /// switching chips does not search again.
  Future<void> run() async {
    _timer?.cancel();
    final gen = ++_generation;
    final q = _query.trim();
    if (q.isEmpty) return;
    final needle = q.toLowerCase();

    _nameHits = [
      for (final file in files.searchNames(q))
        _nameHit(file.path, file.name, needle),
    ];
    _textHits = [];
    final targets = files.pickableFiles;
    _toRead = targets.length;
    _read = 0;
    _searching = true;
    notifyListeners();

    for (final file in targets) {
      final pages = await files.textIndex.pagesOf(file);
      if (gen != _generation) return; // A newer search started.
      _read++;
      if (pages != null) {
        for (var i = 0; i < pages.length; i++) {
          final at = pages[i].toLowerCase().indexOf(needle);
          if (at < 0) continue;
          final s = makeSnippet(pages[i], at, needle.length);
          _textHits.add(
            SearchHit(
              path: file.path,
              page: i + 1,
              before: s.before,
              match: s.match,
              after: s.after,
            ),
          );
        }
      }
      notifyListeners();
    }
    _searching = false;
    notifyListeners();
  }

  SearchHit _nameHit(String path, String name, String needle) {
    final at = name.toLowerCase().indexOf(needle);
    return SearchHit(
      path: path,
      before: name.substring(0, at),
      match: name.substring(at, at + needle.length),
      after: name.substring(at + needle.length),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _generation++;
    super.dispose();
  }
}

/// Text around a match: up to [before] characters before it and [after]
/// after it, cut at word breaks, with "…" where text was left out.
({String before, String match, String after}) makeSnippet(
  String text,
  int index,
  int length, {
  int before = 40,
  int after = 90,
}) {
  var start = index - before;
  var prefix = '';
  if (start <= 0) {
    start = 0;
  } else {
    final space = text.indexOf(' ', start);
    if (space >= 0 && space < index) start = space + 1;
    prefix = '…';
  }
  var end = index + length + after;
  var suffix = '';
  if (end >= text.length) {
    end = text.length;
  } else {
    final space = text.lastIndexOf(' ', end);
    if (space > index + length) end = space;
    suffix = '…';
  }
  return (
    before: prefix + text.substring(start, index),
    match: text.substring(index, index + length),
    after: text.substring(index + length, end) + suffix,
  );
}
