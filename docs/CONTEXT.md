# Project context

## What the app is

A Flutter PDF reader, built mainly for Android. Users find PDFs in their phone's folders, continue where they stopped, and open PDFs from other apps with "Open with" and "Share".

- Repository: `Abdul-Hadi-Jalil/PDF-Viewer`
- Package name: `pdf_viewer`. Android application id: `com.example.pdf_viewer`
- Flutter 3.47 (stable), Dart `^3.10.8`

## Architecture

```mermaid
flowchart TD
    Main[main.dart: PDFViewer<br/>channel aifile/pdf, theme] --> Shell[AppShell<br/>bottom navigation]
    Main -- Android intent --> Viewer
    Shell --> Home[HomeScreen] & Search[SearchScreen] & Soon[ComingSoonScreen]
    Home --> Folder[FolderScreen]
    Home & Folder & Search --> Viewer[PdfViewerScreen]
    Controller[FilesController] -.- Home & Folder & Search
    Controller --> Perm[StoragePermissionService] & Scan[PdfScanService] & Hist[ReadingHistoryService] & Act[FileActionsService]
    Viewer -- page changes --> Controller
```

| Path | Role |
|---|---|
| `lib/main.dart` | `PDFViewer` root widget: `MaterialApp`, navigator key, `aifile/pdf` channel, error dialog. Owns the `FilesController` |
| `lib/app/app_shell.dart` | Bottom navigation (Files, Search, Scan, Tools) in an `IndexedStack` |
| `lib/app/pdf_routes.dart` | `pdfViewerRoute` / `openPdf` / `pickAndOpenPdf`: the only way to open the viewer |
| `lib/app/theme/` | `AppColors` (from the design) and `AppTheme` |
| `lib/controllers/files_controller.dart` | `ChangeNotifier`: permission, scan result, sort, layout, selection, reading history, file actions |
| `lib/models/` | `PdfFileEntry`, `StorageFolder`, `ScanResult`, `ReadingHistoryEntry` |
| `lib/services/` | Permission, folder scan (background isolate), history (`shared_preferences`), file actions (rename, delete, share, new folder) |
| `lib/screens/` | Home, folder, search, coming soon, PDF viewer |
| `lib/widgets/common/` | Shared widgets (cards, buttons, empty state, permission banner, name dialog) |
| `lib/widgets/files/` | Widgets for the Files screens, one per part of the design |
| `lib/utils/formatters.dart` | "1.4 MB", "today", "12 pages" |
| `android/app/src/main/kotlin/.../MainActivity.kt` | Reads VIEW / SEND intents, copies `content://` files to the cache, sends the path to Flutter |

### Method channel `aifile/pdf`

| Direction | Method | Meaning |
|---|---|---|
| Flutter → Android | `getInitialPdf` | Path of the PDF the app was started with, or `null` |
| Android → Flutter | `openPdf(path)` | A new PDF arrived while the app was running |
| Android → Flutter | `pdfError(message)` | The incoming PDF could not be read |

`_openPdf` in `main.dart` pushes `pdfViewerRoute(...)` and removes every route above the first one.

## Packages

`pdfrx` (render, thumbnails, page counts), `file_picker` (system picker), `permission_handler`, `shared_preferences`, `share_plus`, `path`, `material_ui`, `cupertino_icons`. Dev: `flutter_lints`, `flutter_launcher_icons`.

## Testing

- Services and the controller take their dependencies in the constructor. Tests use the fakes in `test/helpers/fakes.dart`.
- `PDFViewer(controller: ...)` lets widget tests inject a controller.
- Widget tests set `PdfPreviewBuilder.enabled = false` (the PDF engine does not run in tests) and `SharedPreferences.setMockInitialValues({})`.

## Decisions

| Date | Decision | Why |
|---|---|---|
| 2026-12-24 | Plans go in `docs/plans/`, one file per feature, and are approved before code is written | The user asked for this |
| 2026-12-24 | `ChangeNotifier` controllers, no state-management package | The app is small |
| 2026-12-24 | `MANAGE_EXTERNAL_STORAGE` to list PDFs in every folder, with the picker as a fallback | Android 11+ has no narrower permission that shows other apps' PDFs. Approved with the home redesign plan |
| 2026-12-24 | Scan and Tools tabs are "coming soon" pages | Each will get its own plan |
| 2026-12-24 | System font, no custom font file | Default in the home redesign plan |
| 2026-12-24 | `permission_handler` pinned to `^12.0.1` (Android part 13.0.1, compileSdk 35) | 13.x needs SDK platform `android-37`, which AGP 8.11.1 cannot find in the installed `android-37.0` folder. Upgrade together with AGP later |

## Design reference

The Files screen follows [plans/assets/home-screen-redesign-reference.png](plans/assets/home-screen-redesign-reference.png): light grey background, white rounded cards, red accent, a dark "Continue reading" card, pink folder icons and a 4-tab bottom navigation.
