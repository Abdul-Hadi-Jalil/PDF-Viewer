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
    Shell --> Home[HomeScreen] & Search[SearchScreen] & Soon[Scan: ComingSoonScreen] & Tools[ToolsScreen]
    Home --> Folder[FolderScreen]
    Home --> Select[SelectFilesScreen]
    Home & Folder & Search --> Viewer[PdfViewerScreen: the Reader]
    Select & Tools --> Merge[MergeScreen]
    Viewer & Tools --> Organise[OrganizePagesScreen]
    Tools --> Picker[PagePickerScreen]
    Merge & Tools --> Done[FileCreatedScreen]
    Controller[FilesController] -.- Home & Folder & Search & Tools
    Controller --> Perm[StoragePermissionService] & Scan[PdfScanService] & Hist[ReadingHistoryService] & Act[FileActionsService] & Fav[FavoritesService] & Edit[PdfEditService] & Index[PdfTextIndexService]
    Viewer -- page changes --> Controller
```

| Path | Role |
|---|---|
| `lib/main.dart` | `PDFViewer` root widget: `MaterialApp`, navigator key, `aifile/pdf` channel, error dialog. Owns the `FilesController` |
| `lib/app/app_shell.dart` | Bottom navigation (Files, Search, Scan, Tools) in an `IndexedStack` |
| `lib/app/pdf_routes.dart` | `pdfViewerRoute` / `openPdf` / `pickAndOpenPdf`: the only way to open the viewer |
| `lib/app/theme/` | `AppColors` (design tokens), `AppTheme` (Hanken Grotesk, sizes, text styles), `ReaderTheme` (Day / Sepia / Night) |
| `lib/controllers/files_controller.dart` | `ChangeNotifier`: permission, scan result, sort, layout, reading history, stars, bookmarks, file actions |
| `lib/controllers/{search,organize,merge}_controller.dart` | State of one screen each: Search (query, chips, hits), Organise pages (pages, selection, undo), Merge (order, name) |
| `lib/models/` | `PdfFileEntry`, `StorageFolder`, `ScanResult`, `ReadingHistoryEntry`, `SearchHit`, `PageEdit` |
| `lib/services/` | Rendering pages to pictures (`pdf_raster_service`: To images, Compress, Redact). Permission, folder scan (background isolate), history and favourites (`shared_preferences`), file actions (rename, copy, move, delete, share, new folder), PDF editing (merge, split, extract, page edits, images → PDF, with `pdfrx`), text index (words inside PDFs, in memory) |
| `lib/screens/` | Home, folder, search, select files, reader, organise pages, page picker, merge, file created, tools, coming soon |
| `lib/widgets/common/` | Shared widgets (cards, buttons, empty state, permission banner, name dialog) |
| `lib/widgets/files/`, `reader/`, `search/`, `organize/`, `tools/` | Widgets for one feature each, one per part of the design |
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

`pdfrx` (render, thumbnails, page counts, text, find, merge / split / rotate and save), `image` (PNG / JPEG encoding for To images, Compress, Redact), `file_picker` (system picker), `permission_handler`, `shared_preferences`, `share_plus`, `path`, `material_ui`, `cupertino_icons`. Dev: `flutter_lints`, `flutter_launcher_icons`.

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
| 2026-12-24 | Scan and Tools tabs are "coming soon" pages | Each will get its own plan. **Changed** by the PDF app design plan: Tools is built; Scan is still coming soon |
| 2026-12-24 | ~~System font~~ → Hanken Grotesk bundled in `assets/fonts/` (OFL) | The PDF app design uses it; bundled so it works offline |
| 2026-12-24 | PDF app design, Phase 1 only: anything pdfrx cannot do (annotate, sign, compress, lock, convert to Word, scan) shows "Soon" | pdfrx cannot write annotations or compress. Phase 2 needs new packages, each with its own plan |
| 2026-12-24 | Organise pages saves over the original after a confirmation. New files from tools go next to the first file | Defaults in the PDF app design plan |
| 2026-12-24 | Sort cycles Newest first → Name → Largest first; "Oldest first" removed | Follows the design |
| 2026-12-25 | Phase 2 in three parts: A (pdfrx + `image`), B (Google ML Kit scanner and text recognition), C (`syncfusion_flutter_pdf`) | The user approved it, and confirmed the organisation qualifies for Syncfusion's community licence |
| 2026-12-25 | Compress and Redact turn pages into JPEG pictures and always save a copy | pdfrx can't recompress images or delete text. Making pictures is the only offline way, and it really removes redacted text |
| 2026-12-24 | Search inside PDFs is cached in memory only | Saving it on disk needs `path_provider` (not approved yet) |
| 2026-12-24 | `permission_handler` pinned to `^12.0.1` (Android part 13.0.1, compileSdk 35) | 13.x needs SDK platform `android-37`, which AGP 8.11.1 cannot find in the installed `android-37.0` folder. Upgrade together with AGP later |

## Design reference

The whole app follows the "PDF Viewer App" design; a copy of its 12 screens is in [plans/assets/pdf-app-design/](plans/assets/pdf-app-design/). Colours are in `AppColors`, sizes in `AppTheme`.

Before that, the Files screen followed [plans/assets/home-screen-redesign-reference.png](plans/assets/home-screen-redesign-reference.png): light grey background, white rounded cards, red accent, a dark "Continue reading" card, pink folder icons and a 4-tab bottom navigation.
