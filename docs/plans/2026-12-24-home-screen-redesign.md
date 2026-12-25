# Plan: Home screen redesign

- **Date:** 2026-12-24
- **Status:** Done in code, waiting for a check on a real Android phone (approved 2026-12-24: "yes go ahead with the plan")
- **Reference design:** [assets/home-screen-redesign-reference.png](assets/home-screen-redesign-reference.png)

## 1. The request

> update the home screen wiht new design. i have attached a pictture take this as a reference. in this image it is showing recent pdf files and in top the folders from device so user can select from anywhere.
> first plan how you will do this. which folders and widgets you will create, and what will be the flow from main.dart. and what will be the flow shown as flow diagram.
> create files for yourselves to save teh project status, context, claude md file for rules and intructions.
> whenever i ask you to do a task you will create a plan first save it in docs/plans/ folder separaet file for each new feature. and inside the plan file will have everything i have said to you.

What this means:

1. Replace the current home screen (an empty page with an upload button) with the design in the image.
2. The top of the screen shows folders from the device, so the user can open a PDF from any folder.
3. Below the folders is a list of PDF files on the device, newest first.
4. Before writing code, explain the folder layout, the widgets, the flow from `main.dart`, and draw it as a flow diagram.
5. Add `CLAUDE.md` (rules), `docs/PROJECT_STATUS.md` and `docs/CONTEXT.md`.
6. Every future task starts with a plan in `docs/plans/`, one file per feature, containing everything the user said about it.

## 2. What the reference design contains

From top to bottom:

| # | Part | What it does |
|---|------|--------------|
| 1 | Header: title "Files", a "new folder" button and a "select" button | Page title and actions |
| 2 | "Continue reading" card (dark) | The last PDF opened, a progress bar, "18 of 48" pages and a thumbnail. Tapping it reopens the PDF at that page |
| 3 | Breadcrumb: "Phone storage > Documents" | Shows which folder the folder grid is showing |
| 4 | Folder grid, 2 columns (Home, Study, Receipts, Scans) | Each card shows a folder name and its PDF count. Tapping opens that folder |
| 5 | Sort row: "Newest first ↓" and a grid/list toggle | Changes the order and layout of the file list |
| 6 | File list in a white rounded card | Each row: thumbnail, file name, "12 pages, 1.4 MB, today" and a ⋮ menu |
| 7 | Bottom navigation: Files, Search, Scan, Tools | Files is the active tab |

Visual style: light grey background (`#F4F5F8`), white rounded cards (radius about 20), red accent (`#D0342C`), dark card (`#15171F`), yellow progress (`#FFD43B`), pink folder icons.

## 3. How it will work

### 3.1 Getting PDFs from the device

The app currently has no storage permission. It only uses the system file picker and Android "Open with" / "Share".

To list folders and PDFs across the whole phone, Android needs:

| Android version | Permission |
|---|---|
| 10 and below (API ≤ 29) | `READ_EXTERNAL_STORAGE` |
| 11 and above (API ≥ 30) | `MANAGE_EXTERNAL_STORAGE` ("All files access"). The user turns it on in a system settings page |

There is no narrower permission that shows other apps' PDFs on Android 11 and above. This is how other PDF reader apps work.

> ⚠️ Google Play only allows `MANAGE_EXTERNAL_STORAGE` for some kinds of apps, and asks for a declaration. File managers and document readers are usually accepted. If the app is never published on Play, this does not matter.

If the permission is not given, the home screen still works:

- The "Continue reading" card and a list of recently opened files are still shown, because they come from the app's own history.
- A banner says "Allow access to show all PDFs on this phone", with a button to grant it.
- An "Open a file" button opens the system picker, as today.

On iOS, web and desktop, folder scanning is off. These platforms show the history and the picker button only.

### 3.2 Scanning

- `PdfScanService` walks the storage folders in a background isolate (`compute`), so the UI stays smooth.
- It skips `Android/data`, `Android/obb` and hidden folders (names starting with `.`).
- It returns, for each PDF: path, name, size and date modified. It also returns the PDF count for each folder.
- Results are cached in memory. Pull-to-refresh rescans.
- Page counts and thumbnails are read lazily with `pdfrx`, only for rows on screen, and cached. If a file cannot be read, the row shows a plain PDF icon and no page count.

### 3.3 Folder grid ("select from anywhere")

- The home screen shows the folders in the root of phone storage (`/storage/emulated/0`) that contain PDFs, at any depth, with their PDF count. Folders with no PDFs are hidden.
- Tapping a folder opens `FolderScreen`. It has the same breadcrumb, its subfolders as a grid and its PDFs as a list. The user can go as deep as needed. The breadcrumb parts can be tapped to go back up.
- The breadcrumb on the home screen shows "Phone storage". On the folder screen it grows: "Phone storage > Documents > Study".

### 3.4 Recent PDF list

- All PDFs found by the scan, "Newest first" by date modified. The date reads "today", "yesterday" or "21 Dec".
- Sort options (bottom sheet): newest first, oldest first, name A–Z, size largest first.
- The grid/list toggle switches between rows and a 2-column thumbnail grid.
- ⋮ menu: Open, Share, Rename, Delete, Details. Delete asks for confirmation first. Rename and delete need the storage permission.

### 3.5 Continue reading

- `RecentFilesService` keeps the history in `shared_preferences`: path, name, last page, page count, last opened time. It keeps up to 20 entries.
- `PdfViewerScreen` reports the current page as the user reads, and opens at the saved page.
- The card shows the most recent entry whose file still exists. If there is none, the card is hidden.
- PDFs opened from "Share" or "Open with" are copied to the app cache by the Android code. They are saved in the history too, but are removed when the cached copy is gone.

### 3.6 Header buttons and bottom navigation

- **Select (✓)**: turns on selection mode for the file list, for sharing or deleting several files at once.
- **New folder**: creates a folder in the folder being shown. It needs the storage permission.
- **Bottom navigation**: "Files" is this screen. "Search" filters the scanned PDFs by name. "Scan" and "Tools" show a "Coming soon" page for now. Each can be its own feature with its own plan later.

## 4. Folder and file layout

```text
lib/
├── main.dart                         # (changed) starts the app, intent channel, theme, home: AppShell
├── app/
│   ├── app_shell.dart                # NEW  Scaffold + bottom nav, keeps tabs alive (IndexedStack)
│   └── theme/
│       ├── app_colors.dart           # NEW  colours from the design
│       └── app_theme.dart            # NEW  ThemeData (text, cards, nav bar)
├── models/
│   ├── pdf_file_entry.dart           # NEW  path, name, sizeBytes, modified
│   ├── storage_folder.dart           # NEW  path, name, pdfCount
│   └── reading_history_entry.dart    # NEW  path, name, lastPage, pageCount, openedAt
├── services/
│   ├── storage_permission_service.dart # NEW  check / request storage access
│   ├── pdf_scan_service.dart         # NEW  scan folders in an isolate, cache results
│   ├── pdf_metadata_service.dart     # NEW  page count + thumbnail cache (pdfrx)
│   ├── reading_history_service.dart  # NEW  continue reading history (shared_preferences)
│   └── file_actions_service.dart     # NEW  share / rename / delete / new folder
├── controllers/
│   └── files_controller.dart         # NEW  ChangeNotifier: permission, scan, sort, layout, selection
├── screens/
│   ├── home_screen.dart              # REWRITTEN  the "Files" tab from the design
│   ├── folder_screen.dart            # NEW  inside a folder: subfolders + PDFs
│   ├── search_screen.dart            # NEW  filter PDFs by name
│   ├── coming_soon_screen.dart       # NEW  placeholder for Scan and Tools
│   └── pdf_viewer_screen.dart        # (changed) starting page, reports page changes, app bar
├── utils/
│   └── formatters.dart               # NEW  "1.4 MB", "today", "21 Dec", "12 pages"
└── widgets/
    ├── fast_pdf_scroll_physics.dart  # unchanged
    ├── common/
    │   ├── section_card.dart         # NEW  white rounded container
    │   ├── square_icon_button.dart   # NEW  the white header buttons
    │   ├── empty_state.dart          # NEW  "No PDFs found"
    │   └── permission_banner.dart    # NEW  "Allow access" banner
    └── files/
        ├── files_header.dart         # NEW  "Files" title + 2 buttons
        ├── continue_reading_card.dart# NEW  dark card with progress
        ├── storage_breadcrumb.dart   # NEW  Phone storage > ...
        ├── folder_grid.dart          # NEW  2-column grid
        ├── folder_card.dart          # NEW  one folder
        ├── sort_bar.dart             # NEW  "Newest first" + layout toggle
        ├── pdf_file_list.dart        # NEW  list or grid of files
        ├── pdf_file_tile.dart        # NEW  one row
        ├── pdf_thumbnail.dart        # NEW  first page preview, falls back to an icon
        └── file_actions_sheet.dart   # NEW  ⋮ menu bottom sheet

test/
├── widget_test.dart                  # (changed) checks the new home instead of the upload icon
├── formatters_test.dart              # NEW
├── files_controller_test.dart        # NEW  sorting, filtering, permission states (fake services)
└── reading_history_service_test.dart # NEW
```

Android changes:

- `AndroidManifest.xml`: add `READ_EXTERNAL_STORAGE` (`maxSdkVersion="29"`), `MANAGE_EXTERNAL_STORAGE` and `requestLegacyExternalStorage="true"`.
- `MainActivity.kt`: no change. The `aifile/pdf` channel stays the same.

New packages: `permission_handler`, `shared_preferences`, `share_plus`, `path`. `pdfrx` is already there for thumbnails and page counts.

State management: a single `ChangeNotifier` (`FilesController`), created in `AppShell` and passed down. No new state-management library, because the app is small.

## 5. Flow from `main.dart`

1. `main()` starts Flutter and runs `PDFViewer`.
2. `PDFViewer` (the existing widget) keeps the `aifile/pdf` channel and the navigator key exactly as now. It applies `AppTheme` and sets `home: AppShell()`.
3. `AppShell` creates `FilesController` and shows the bottom navigation with four tabs: Home, Search, Scan, Tools.
4. When `HomeScreen` opens, the controller:
   1. loads the reading history (fast, no permission needed), which draws the "Continue reading" card;
   2. checks the storage permission;
   3. if allowed, starts the scan in an isolate and draws the folders and PDFs when it finishes (a loading state shows until then);
   4. if not allowed, shows the permission banner, the history list and the "Open a file" button.
5. Every way of opening a PDF (file row, folder screen, search, Continue reading, the picker, or an Android intent) goes to `PdfViewerScreen`, which records the PDF in the reading history.
6. When the user comes back from the viewer, the home screen redraws the "Continue reading" card with the new page.

### Flow diagram

```mermaid
flowchart TD
    A[main.dart: main] --> B[PDFViewer root widget<br/>MethodChannel aifile/pdf<br/>navigatorKey + AppTheme]
    B --> C[AppShell<br/>creates FilesController<br/>bottom navigation]

    C --> H[HomeScreen - Files tab]
    C --> S[SearchScreen]
    C --> P[ComingSoonScreen<br/>Scan / Tools]

    H --> L1[ReadingHistoryService.load]
    L1 --> CR[ContinueReadingCard]

    H --> PERM{Storage permission?}
    PERM -- granted --> SCAN[PdfScanService.scan<br/>background isolate]
    SCAN --> FG[FolderGrid + StorageBreadcrumb]
    SCAN --> FL[SortBar + PdfFileList]
    PERM -- denied --> BAN[PermissionBanner<br/>+ history list<br/>+ Open a file picker]
    BAN -- Allow --> REQ[StoragePermissionService.request<br/>system settings page]
    REQ --> PERM

    FG -- tap folder --> FS[FolderScreen<br/>subfolders + PDFs]
    FS -- tap subfolder --> FS

    CR -- tap --> V[PdfViewerScreen]
    FL -- tap file --> V
    FS -- tap file --> V
    S -- tap result --> V
    BAN -- pick file --> V
    B -- Android Open with / Share --> V

    FL -- ⋮ --> ACT[FileActionsSheet<br/>share / rename / delete / details]
    ACT --> SCAN

    V -- page changes --> HIST[ReadingHistoryService.save]
    HIST --> CR
```

## 6. Steps

| # | Step | Done when | Progress |
|---|------|-----------|----------|
| 1 | Add packages, Android permissions, theme and colours | App builds; old screen still works | ✅ done |
| 2 | Models, `formatters.dart` + tests | `flutter test` passes | ✅ done |
| 3 | `ReadingHistoryService` + tests; viewer saves and restores the page | Reopening a PDF opens at the last page | ✅ code done; check on a phone |
| 4 | `StoragePermissionService`, `PdfScanService`, `FilesController` + tests | Scan returns folders and PDFs on a device | ✅ code done; check on a phone |
| 5 | Common widgets and the files widgets | Each widget matches the design | ✅ done |
| 6 | New `HomeScreen`, `AppShell`, change `main.dart` | Home screen looks like the reference on a phone | ✅ code done; check on a phone |
| 7 | `FolderScreen`, breadcrumb navigation | Can browse into any folder and open a PDF | ✅ code done; check on a phone |
| 8 | Sort, grid/list toggle, ⋮ actions, select mode, new folder | All actions work; delete asks first | ✅ code done; check on a phone |
| 9 | `SearchScreen` and the placeholders | Search finds files by name | ✅ done |
| 10 | Update widget tests, README code map, `PROJECT_STATUS.md` | `flutter analyze` and `flutter test` are clean | ✅ done |

## 7. Testing

- Unit tests: formatters, sorting and filtering in the controller (with fake services), saving and loading the reading history.
- Widget tests: the home screen with permission denied (banner shown), with a fake scan result (folders and files shown), and the existing intent-channel tests updated.
- By hand on an Android phone: allow and deny the permission, browse folders, open from the list, from "Continue reading" and from "Open with"; rotate the phone; try a folder with many PDFs.

## 8. Open questions (defaults used unless the user says otherwise)

1. **All files access** (`MANAGE_EXTERNAL_STORAGE`): is the app going on Google Play? Default: use it, with the picker as a fallback.
2. **Scan and Tools tabs**: default is a "Coming soon" page; each will get its own plan later.
3. **Folder grid**: default shows the folders in the root of phone storage that contain PDFs. Alternative: only fixed folders (Documents, Download, ...).
4. **Font**: the design looks like a rounded sans-serif (similar to Figtree). Default: the system font, to avoid adding a font file. A font can be added later.

## 9. Changes from the plan, found while building

| Planned | What was built | Why |
|---|---|---|
| `services/pdf_metadata_service.dart` (page count + thumbnail cache) | `widgets/files/pdf_preview_builder.dart`: each visible row opens its PDF once with `pdfrx` and gets both the thumbnail and the page count from it | One file open per row instead of two; `pdfrx` already caches open documents |
| — | `app/pdf_routes.dart`: `pdfViewerRoute`, `openPdf`, `pickAndOpenPdf` | One place that opens the viewer at the saved page and records progress. `main.dart` uses it for Android intents too |
| — | `models/scan_result.dart` | Holds the scan output and answers "folders in X" / "files in X" |
| — | `widgets/files/pdf_file_card.dart`, `selection_bar.dart`, `widgets/common/text_input_dialog.dart` | Grid layout card, the bar shown in select mode, and the name dialog for rename / new folder |
| — | `test/pdf_scan_service_test.dart`, `test/home_screen_test.dart`, `test/helpers/fakes.dart` | Tests the real folder walk on a temporary folder, and the home screen with fake services |
| Folder grid shows folders that contain PDFs | Same, plus folders the user creates in this session (they hold no PDFs yet). After "New folder" the app opens the new folder | Otherwise a new empty folder would seem to disappear |
| Viewer: no app bar | The viewer now has an app bar with the file name and "page / total" | Needed a back button and page indicator for the reading progress |

Notes:

- `PdfPreviewBuilder.enabled` is set to `false` in widget tests, because the PDF engine does not run there.
- On Android 10 and below, the app asks for `READ_EXTERNAL_STORAGE`. On 11 and above it opens the "All files access" settings page. When the user comes back to the app, it checks again.
- Long-press on a file starts select mode.
- `permission_handler` is `^12.0.1`, not 13: the newest Android part needs SDK platform `android-37`, and the debug APK build failed without it.
