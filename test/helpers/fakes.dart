import 'package:pdf_viewer/models/pdf_file_entry.dart';
import 'package:pdf_viewer/models/reading_history_entry.dart';
import 'package:pdf_viewer/models/scan_result.dart';
import 'package:pdf_viewer/services/favorites_service.dart';
import 'package:pdf_viewer/services/file_actions_service.dart';
import 'package:pdf_viewer/services/pdf_text_index_service.dart';
import 'package:pdf_viewer/services/pdf_scan_service.dart';
import 'package:pdf_viewer/services/reading_history_service.dart';
import 'package:pdf_viewer/services/storage_permission_service.dart';

const root = '/storage/emulated/0';

PdfFileEntry pdf(String path, {int size = 1000, DateTime? modified}) =>
    PdfFileEntry(
      path: path,
      sizeBytes: size,
      modified: modified ?? DateTime(2026, 12, 20),
    );

class FakePermissionService extends StoragePermissionService {
  FakePermissionService(this.access, {this.afterRequest});

  StorageAccess access;
  final StorageAccess? afterRequest;
  int requests = 0;

  @override
  bool get isSupported => access != StorageAccess.unsupported;

  @override
  Future<StorageAccess> check() async => access;

  @override
  Future<StorageAccess> request() async {
    requests++;
    access = afterRequest ?? access;
    return access;
  }
}

class FakeScanService extends PdfScanService {
  FakeScanService(this.result) : super(rootPath: root);

  final ScanResult result;
  int scans = 0;

  @override
  Future<ScanResult> scan() async {
    scans++;
    return result;
  }
}

class FakeHistoryService extends ReadingHistoryService {
  FakeHistoryService([List<ReadingHistoryEntry>? initial])
    : saved = [...?initial];

  List<ReadingHistoryEntry> saved;

  @override
  Future<List<ReadingHistoryEntry>> load() async => [...saved];

  @override
  Future<void> save(List<ReadingHistoryEntry> entries) async {
    saved = [...entries];
  }
}

class FakeFavoritesService extends FavoritesService {
  FakeFavoritesService([this.saved = const Favorites()]);

  Favorites saved;

  @override
  Future<Favorites> load() async => saved;

  @override
  Future<void> save(Favorites favorites) async {
    saved = Favorites(
      starred: {...favorites.starred},
      bookmarks: {
        for (final e in favorites.bookmarks.entries) e.key: {...e.value},
      },
    );
  }
}

/// Records file actions instead of touching the disk.
class FakeFileActions extends FileActionsService {
  final List<String> log = [];

  @override
  Future<void> share(List<String> paths) async => log.add('share $paths');

  @override
  Future<String> copy(String path) async {
    log.add('copy $path');
    return path.replaceFirst('.pdf', ' (copy).pdf');
  }

  @override
  Future<List<String>> move(List<String> paths, String folder) async {
    log.add('move $paths');
    return [for (final p in paths) '$folder/${p.split('/').last}'];
  }

  @override
  Future<String> rename(String path, String newName) async {
    log.add('rename $path');
    return '${path.substring(0, path.lastIndexOf('/'))}/$newName';
  }

  @override
  Future<void> delete(List<String> paths) async => log.add('delete $paths');
}

/// Page text from a map instead of real PDFs.
class FakeTextIndex extends PdfTextIndexService {
  FakeTextIndex(this.text);

  final Map<String, List<String>> text;
  int reads = 0;

  @override
  Future<List<String>?> readPages(String path) async {
    reads++;
    return text[path];
  }
}

/// Builds a [ScanResult] from file paths, counting PDFs per folder the same
/// way the real scanner does.
ScanResult scanOf(List<PdfFileEntry> files) {
  final counts = <String, int>{};
  for (final f in files) {
    var folder = f.folderPath;
    while (true) {
      counts[folder] = (counts[folder] ?? 0) + 1;
      if (folder == root) break;
      folder = folder.substring(0, folder.lastIndexOf('/'));
    }
  }
  return ScanResult(rootPath: root, files: files, pdfCountByFolder: counts);
}
