import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:pdf_viewer/models/pdf_file_entry.dart';
import 'package:pdf_viewer/models/reading_history_entry.dart';
import 'package:pdf_viewer/models/scan_result.dart';
import 'package:pdf_viewer/models/storage_folder.dart';
import 'package:pdf_viewer/services/file_actions_service.dart';
import 'package:pdf_viewer/services/pdf_scan_service.dart';
import 'package:pdf_viewer/services/reading_history_service.dart';
import 'package:pdf_viewer/services/storage_permission_service.dart';

enum SortOrder {
  newest('Newest first'),
  oldest('Oldest first'),
  name('Name A–Z'),
  largest('Largest first');

  const SortOrder(this.label);
  final String label;
}

typedef FileStat = PdfFileEntry? Function(String path);

/// One part of the breadcrumb ("Phone storage > Documents").
typedef BreadcrumbPart = ({String label, String path});

/// State for the Files tab, folder screens and search.
class FilesController extends ChangeNotifier {
  FilesController({
    this.permissionService = const StoragePermissionService(),
    this.scanService = const PdfScanService(),
    this.historyService = const ReadingHistoryService(),
    this.fileActions = const FileActionsService(),
    FileStat? statFile,
    this.rootLabel = 'Phone storage',
  }) : _statFile = statFile ?? statPdfFile;

  final StoragePermissionService permissionService;
  final PdfScanService scanService;
  final ReadingHistoryService historyService;
  final FileActionsService fileActions;
  final FileStat _statFile;
  final String rootLabel;

  StorageAccess? _access;
  ScanResult _scan = ScanResult.empty;
  bool _scanning = false;
  bool _hasScanned = false;
  List<ReadingHistoryEntry> _history = [];
  List<PdfFileEntry> _historyFiles = [];
  SortOrder _sort = SortOrder.newest;
  bool _gridLayout = false;
  bool _selectionMode = false;
  final Set<String> _selected = {};
  Future<void>? _init;

  /// Null while the first permission check runs.
  StorageAccess? get access => _access;
  bool get canBrowse => _access == StorageAccess.granted;
  bool get scanning => _scanning;
  bool get hasScanned => _hasScanned;
  SortOrder get sort => _sort;
  bool get gridLayout => _gridLayout;
  bool get selectionMode => _selectionMode;
  Set<String> get selected => Set.unmodifiable(_selected);
  String get rootPath => scanService.rootPath;

  /// All PDFs found on the device, in the chosen order.
  List<PdfFileEntry> get allFiles => sortFiles(_scan.files, _sort);

  /// Opened PDFs that still exist, newest first.
  List<PdfFileEntry> get recentlyOpened => _historyFiles;

  /// The PDF for the "Continue reading" card.
  ReadingHistoryEntry? get continueReading {
    for (final entry in _history) {
      if (_historyFiles.any((f) => f.path == entry.path)) return entry;
    }
    return null;
  }

  ReadingHistoryEntry? historyFor(String path) {
    for (final entry in _history) {
      if (entry.path == path) return entry;
    }
    return null;
  }

  /// Folders the user created this session. They hold no PDFs yet, so the
  /// scan does not list them.
  final Set<String> _createdFolders = {};

  List<StorageFolder> foldersIn(String folderPath) {
    final folders = _scan.foldersIn(folderPath);
    for (final created in _createdFolders) {
      if (p.equals(p.dirname(created), folderPath) &&
          !folders.any((f) => p.equals(f.path, created))) {
        folders.add(StorageFolder(path: created, pdfCount: 0));
      }
    }
    folders.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return folders;
  }

  List<PdfFileEntry> filesIn(String folderPath) =>
      sortFiles(_scan.filesIn(folderPath), _sort);

  List<PdfFileEntry> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    final source = canBrowse ? _scan.files : _historyFiles;
    return sortFiles(
      source.where((f) => f.name.toLowerCase().contains(q)).toList(),
      _sort,
    );
  }

  List<BreadcrumbPart> breadcrumbFor(String folderPath) {
    final parts = <BreadcrumbPart>[(label: rootLabel, path: rootPath)];
    if (!p.isWithin(rootPath, folderPath)) return parts;
    var current = rootPath;
    for (final segment in p.split(p.relative(folderPath, from: rootPath))) {
      current = p.join(current, segment);
      parts.add((label: segment, path: current));
    }
    return parts;
  }

  /// Loads history, checks access and scans. Safe to call more than once.
  Future<void> init() => _init ??= _load();

  Future<void> _load() async {
    _setHistory(await historyService.load());
    notifyListeners();
    await refreshAccess();
  }

  /// Checks access again, e.g. after the user returns from system settings.
  Future<void> refreshAccess() async {
    final access = await permissionService.check();
    _applyAccess(access);
  }

  Future<void> requestAccess() async {
    final access = await permissionService.request();
    _applyAccess(access);
  }

  void _applyAccess(StorageAccess access) {
    final changed = access != _access;
    _access = access;
    notifyListeners();
    if (changed && access == StorageAccess.granted) unawaited(rescan());
  }

  /// Scans storage again. Old results stay on screen until it finishes.
  Future<void> rescan() async {
    if (!canBrowse || _scanning) return;
    _scanning = true;
    notifyListeners();
    try {
      _scan = await scanService.scan();
    } on Exception {
      // Keep the previous result.
    } finally {
      _scanning = false;
      _hasScanned = true;
      notifyListeners();
    }
  }

  void setSort(SortOrder sort) {
    if (sort == _sort) return;
    _sort = sort;
    notifyListeners();
  }

  void toggleLayout() {
    _gridLayout = !_gridLayout;
    notifyListeners();
  }

  // Selection mode -----------------------------------------------------------

  void startSelection([String? path]) {
    _selectionMode = true;
    if (path != null) _selected.add(path);
    notifyListeners();
  }

  void toggleSelected(String path) {
    if (!_selected.remove(path)) _selected.add(path);
    notifyListeners();
  }

  void endSelection() {
    _selectionMode = false;
    _selected.clear();
    notifyListeners();
  }

  // Reading history ----------------------------------------------------------

  /// Called by the viewer when it opens a PDF and when the page changes.
  void recordReading(String path, {required int page, int? pageCount}) {
    final previous = historyFor(path);
    final entry = ReadingHistoryEntry(
      path: path,
      lastPage: page,
      pageCount: pageCount ?? previous?.pageCount,
      openedAt: DateTime.now(),
    );
    _setHistory(upsertHistory(_history, entry));
    notifyListeners();
    unawaited(historyService.save(_history));
  }

  void _setHistory(List<ReadingHistoryEntry> history) {
    final files = <PdfFileEntry>[];
    final kept = <ReadingHistoryEntry>[];
    for (final entry in history) {
      final file = _statFile(entry.path);
      if (file == null) continue;
      files.add(file);
      kept.add(entry);
    }
    _history = kept;
    _historyFiles = files;
  }

  // File actions -------------------------------------------------------------

  Future<void> share(List<String> paths) => fileActions.share(paths);

  Future<String> rename(String path, String newName) async {
    final newPath = await fileActions.rename(path, newName);
    if (historyFor(path) != null) {
      _history = [
        for (final e in _history)
          if (e.path == path)
            ReadingHistoryEntry(
              path: newPath,
              lastPage: e.lastPage,
              pageCount: e.pageCount,
              openedAt: e.openedAt,
            )
          else
            e,
      ];
      _setHistory(_history);
      unawaited(historyService.save(_history));
    }
    await _afterFileChange();
    return newPath;
  }

  Future<void> delete(List<String> paths) async {
    await fileActions.delete(paths);
    _setHistory(_history.where((e) => !paths.contains(e.path)).toList());
    unawaited(historyService.save(_history));
    _selected.removeAll(paths);
    await _afterFileChange();
  }

  /// Creates a folder and returns its path.
  Future<String> createFolder(String parentPath, String name) async {
    final path = await fileActions.createFolder(parentPath, name);
    _createdFolders.add(path);
    notifyListeners();
    return path;
  }

  Future<void> _afterFileChange() async {
    notifyListeners();
    await rescan();
  }
}

List<PdfFileEntry> sortFiles(List<PdfFileEntry> files, SortOrder order) {
  final sorted = [...files];
  switch (order) {
    case SortOrder.newest:
      sorted.sort((a, b) => b.modified.compareTo(a.modified));
    case SortOrder.oldest:
      sorted.sort((a, b) => a.modified.compareTo(b.modified));
    case SortOrder.name:
      sorted.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    case SortOrder.largest:
      sorted.sort((a, b) => b.sizeBytes.compareTo(a.sizeBytes));
  }
  return sorted;
}

/// Reads size and date for [path], or null when the file is gone.
PdfFileEntry? statPdfFile(String path) {
  try {
    final stat = File(path).statSync();
    if (stat.type != FileSystemEntityType.file) return null;
    return PdfFileEntry(path: path, sizeBytes: stat.size, modified: stat.modified);
  } on FileSystemException {
    return null;
  }
}
