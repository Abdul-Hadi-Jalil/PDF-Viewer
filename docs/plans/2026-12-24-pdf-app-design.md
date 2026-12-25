# Plan: Implement the "PDF Viewer App" design

- **Date:** 2026-12-24
- **Status:** Done, Phase 1 (approved 2026-12-24: "yes go ahead with phase 1"). Needs a check on a real Android phone. Phase 2 not started.
- **Branch:** `feature/home-screen-redesign` (current). Work will continue on a new branch, `feature/pdf-app-design`, made from it.
- **Design:** https://claude.ai/code/artifact/5ab707fb-36bd-455c-be57-6d08a5bb8987 (a Design canvas called "PDF Viewer App"). A copy of its source files is in [assets/pdf-app-design/](assets/pdf-app-design/).

## 1. The request

> Implement this design in this codebase:
> https://claude.ai/code/artifact/5ab707fb-36bd-455c-be57-6d08a5bb8987
>
> Read the design's files from that link. Match how it looks, using this codebase's own components and conventions.

What this means:

1. Read every screen of the design.
2. Make the app look like it: same colours, font, sizes, spacing, wording and layouts.
3. Build it with this repo's structure and rules (`CLAUDE.md`): theme in `lib/app/theme/`, one widget per file, `ChangeNotifier` controllers, services without widgets, tests.
4. As always, plan first (this file), then wait for approval.

## 2. What the design contains

The canvas has 12 phone screens (390 × 844), in three groups.

### Browse files

| Screen | What it shows | Compared with the app today |
|---|---|---|
| **Files (home)** (`Main`) | "Files" title + New folder + Select buttons; Continue reading card; breadcrumb; 2-column folder grid; sort button + list/grid toggle; file list in a white card; bottom navigation | Same parts as today, but **smaller and tighter** (phone scale): 34 px title, 44 px buttons, 64 px rows, 36 × 47 thumbnails, **3-column grid view**. Sort button **cycles** Newest first → Name → Largest first, instead of opening a sheet |
| **Search** | Search box (red border) for "File name or words inside"; chips **Everything / Inside text / File names**; "N matches"; result cards with file name, "Page 3" or "File name", and a snippet with the match highlighted in yellow | Today we only search file names. **New: search the words inside PDFs** |
| **Select files** | Full screen: ✕, "3 selected", "Select all"/"Clear"; 76 px rows with a red tick and pink background when chosen; dark bottom bar **Merge / Share / Move / Compress / Delete** | Today: checkboxes inside the list + a small bar. **New: a separate screen**, Move, Compress, Merge |
| **File actions** | Bottom sheet over a dimmed screen: thumbnail, name, "12 pages, 1.4 MB, opened today", ✕; 4 grey tiles **Share / Star / Rename / Copy**; list **Edit and annotate, Organise pages (12 pages), Sign, Compress (1.4 MB), Lock with password, Move to folder (Documents), Delete** | Today: a plain list. **New:** Star (favourites), Copy, Move to folder, links to the tools |

### Read and mark up

| Screen | What it shows | Compared with the app today |
|---|---|---|
| **Reader** | Header: back, title, **Bookmark**, **Share**. Page on a grey "desk". Bottom panel: **page slider "18 of 48"**, page colours **Day / Sepia / Night**, tools **Mark up / Pages / Sign / Find** | Today: plain app bar + "18 / 48". **New:** bookmark, share, slider, page colours, tool bar, find in document |
| **Mark up** (`Edit`) | Undo, Redo, Save; tools **Highlight / Pen / Text / Note / Erase**; colours Yellow / Green / Blue / Pink | **New.** Needs writing marks into the PDF file |
| **Organise pages** | 3-column page thumbnails, tap to select (red), "2 selected", Undo, **Save**; dark bar **Rotate / Move up / Duplicate / Delete** | **New** |
| **Sign** | Last page of the document with a signature box; "Your signatures" (2 saved); **Draw / Type / Photo**; Finish | **New.** Needs writing a signature image into the PDF file |

### Tools

| Screen | What it shows | Compared with the app today |
|---|---|---|
| **Tools** | 4 big coloured tiles **Merge (red) / Edit (yellow) / Sign (dark) / Compress (pink)**; sections **Pages** (Split, Reorder, Rotate, Extract), **Add and change** (Annotate, Fill form, Add text, Watermark), **Convert** (To Word, To images, From images, Read scans), **Protect** (Lock, Unlock, Redact, Remove data) | Today: "Coming soon" |
| **Merge** | "Merge files"; text "Files join from top to bottom…"; file cards with "Becomes pages 1 to 12" and ↑ ↓; dashed "Add more files"; "Name of the new file" field; bottom: "New file: 20 pages, about 2.6 MB" + red **Merge 3 files** | **New** |
| **Merge finished** (`Done`) | Stacked page pictures + yellow tick; "Moving paperwork.pdf"; "20 pages, 2.6 MB. Saved in Documents. Your 3 original files are unchanged."; **Open** + **Share**; "Do more with this file": Sign it, Organise pages, Lock with password | **New** |
| **Scan** | Full-screen camera, ✕, "Scan to PDF", flash; "Page found, hold still"; modes Document / Receipt / ID card / Book; shutter; "2 pages" + **Save** | Today: "Coming soon". **New:** camera + edge detection |

### Look (from the design files)

| Token | Value |
|---|---|
| Font | **Hanken Grotesk** (400–800) |
| Background | `#F4F5F8` |
| Ink / muted text | `#15181F` / `#5A6070` |
| Accent (red) / pressed red text | `#C8322B` / `#9A2019` |
| Yellow (progress, highlight, tile) | `#FFE04A` |
| Pink tints | `#FCE3E0` (selected row, Share button), `#F8CFCA` (Compress tile), `#F2A79F` (folder body) |
| Grey tiles / borders / lines | `#EEF0F5` / `#E1E4EB`, `#C9CEDA` / `#8C93A3` |
| Dark bars | `#15181F`; on them muted `#C3C8D4`, track `#3A404D`, delete text `#FFB4A8` |
| Radii | 12 (icon buttons), 14 (rows, folder cards, tiles), 16 (cards), 24 (sheet top) |
| Sizes | Screen title 34/800; sub-screen title 19/700; body 16; meta 13; buttons 44 px; main buttons 54 px |
| Reader page colours | Day: paper `#FFFFFF`, desk `#DFE2EA`. Sepia: paper `#FAF2E0`, ink `#33291A`. Night: paper `#14171F`, ink `#D9DCE4`, chrome `#191D26` |

## 3. What can be built, and how

`pdfrx` (already used) can: open and render PDFs, read the text of each page, **make a new PDF from pages of other PDFs, reorder / rotate / delete / duplicate pages, and save it** (`PdfDocument.createNew`, `pages =`, `rotatedBy`, `encodePdf`), and make a PDF from JPEG images (`createFromJpegData`).

It **cannot** add drawings, highlights, text or a signature to a page, compress a file, add a password, or convert to Word. Those need another PDF library (or our own PDFium calls) and are much bigger jobs.

So the work splits into two phases.

### Phase 1 (this plan): everything `pdfrx` can do

| # | Part | How |
|---|---|---|
| A | **Look**: font, colours, sizes | Bundle Hanken Grotesk font files (OFL licence) in `assets/fonts/`, so it works offline. Update `AppColors` + `AppTheme` with the tokens above. Resize every existing widget to the design's sizes |
| B | **Files (home)** | Match `Main`: tighter sizes, sort button cycles 3 orders, 3-column grid view, new thumbnail size |
| C | **Select files** screen | New `SelectFilesScreen` (replaces the in-list checkboxes and `SelectionBar`). Bar: Merge (opens Merge with the chosen files), Share, Move (pick a folder), **Compress (disabled, "Coming soon")**, Delete |
| D | **File actions** sheet | Rebuild to match. Share, **Star** (saved list of favourite paths), Rename, **Copy** (makes "Name (copy).pdf"), Organise pages, Move to folder, Delete work. **Edit and annotate, Sign, Compress, Lock with password: shown with a "Soon" label, disabled** |
| E | **Reader** | Custom header (back, title, Bookmark, Share); bottom panel with page slider, Day / Sepia / Night (colour filter over the pages and panel colours), tool bar: **Pages** (opens Organise), **Find** (search inside this PDF with `PdfTextSearcher`, matches highlighted), **Mark up / Sign: "Soon"**. Bookmarks saved per file |
| F | **Search** | Chips Everything / Inside text / File names. "Inside text" reads the text of each PDF with `pdfrx`, in the background, and keeps it in a cache file so later searches are fast. Results show file, page and a snippet with the match highlighted. Shows progress while PDFs are still being read |
| G | **Organise pages** | Page thumbnail grid, select, Rotate / Move up / Duplicate / Delete, Undo, **Save** (writes the file back with `encodePdf`; asks before overwriting? see question 3) |
| H | **Tools** | Screen as designed. Working tiles: **Merge**; Pages: **Reorder, Rotate** (open Organise), **Split, Extract** (choose pages → new file); Convert: **From images** (choose photos → PDF). All others shown with a "Soon" label, disabled |
| I | **Merge + Merge finished** | Choose files (Select screen), reorder with ↑ ↓, "Becomes pages X to Y", name field, size estimate, Merge → new PDF saved next to the first file, original files unchanged. Finished screen with Open, Share, and Organise pages |
| J | **Bottom navigation** | Files / Search / Scan / Tools as designed. Scan stays "Coming soon" in Phase 1 |

### Phase 2 (each its own plan later)

| Feature | Why later |
|---|---|
| **Scan** (camera, edge detection, modes, flash) | Needs camera + document-detection packages and camera permission |
| **Mark up** (highlight, pen, text, note, erase) and **Sign** (draw / type / photo) | Need writing new content into PDF pages: a second PDF library or direct PDFium calls |
| **Compress, Lock / Unlock, Redact, Remove data, Watermark, Fill form, Add text, To Word, To images, Read scans (OCR)** | Each needs new libraries or services |

## 4. Folder and file layout (Phase 1)

```text
assets/fonts/HankenGrotesk-*.ttf          # NEW  font files (OFL) + OFL.txt
lib/
├── main.dart                            # unchanged flow
├── app/
│   ├── app_shell.dart                   # (changed) design's bottom navigation, Tools tab
│   ├── pdf_routes.dart                  # (changed) routes for reader, select, merge, organise
│   └── theme/
│       ├── app_colors.dart              # (changed) design tokens
│       ├── app_theme.dart               # (changed) font, sizes
│       └── reader_theme.dart            # NEW  Day / Sepia / Night colours
├── models/
│   ├── search_hit.dart                  # NEW  file, page, snippet, match range
│   └── page_edit.dart                   # NEW  page id + source page + rotation (organise)
├── services/
│   ├── favorites_service.dart           # NEW  starred files + bookmarks (shared_preferences)
│   ├── pdf_text_index_service.dart      # NEW  reads PDF text, caches it, searches it
│   └── pdf_edit_service.dart            # NEW  merge, save organised pages, split/extract, images→PDF
├── controllers/
│   ├── files_controller.dart            # (changed) star, copy, move, merge entry points
│   ├── search_controller.dart           # NEW  query, filter chip, results, indexing progress
│   ├── reader_controller.dart           # NEW  page, theme, bookmarks, find
│   ├── organize_controller.dart         # NEW  page list, selection, undo, save
│   └── merge_controller.dart            # NEW  file order, name, estimate, run
├── screens/
│   ├── home_screen.dart                 # (changed) design sizes, opens Select screen
│   ├── folder_screen.dart               # (changed) same look
│   ├── search_screen.dart               # (rewritten) design
│   ├── select_files_screen.dart         # NEW
│   ├── pdf_viewer_screen.dart           # (rewritten) the Reader design
│   ├── organize_pages_screen.dart       # NEW
│   ├── tools_screen.dart                # NEW
│   ├── merge_screen.dart                # NEW
│   ├── merge_done_screen.dart           # NEW
│   └── coming_soon_screen.dart          # kept for Scan
└── widgets/
    ├── common/
    │   ├── icon_square_button.dart      # (renamed from square_icon_button.dart) 44 px, radius 12
    │   ├── sub_screen_header.dart       # NEW  back/close + 19 px title + actions
    │   ├── dark_action_bar.dart         # NEW  dark bar with icon+label buttons (Select, Organise)
    │   ├── primary_button.dart          # NEW  54 px red button (+ pink variant)
    │   └── soon_badge.dart              # NEW  "Soon" label for Phase 2 actions
    ├── files/                           # (changed) sizes; file_actions_sheet.dart rebuilt
    ├── reader/                          # NEW  reader_header, reader_panel, page_slider, theme_picker, find_bar
    ├── search/                          # NEW  search_field, filter_chips, search_hit_card
    ├── tools/                           # NEW  tool_tile (big), tool_icon_button (small), tool_section
    └── organize/                        # NEW  page_thumbnail_tile
test/   new tests for each controller and service; widget tests per screen
```

`selection_bar.dart` is removed (replaced by the Select screen).

## 5. Flow

```mermaid
flowchart TD
    M[main.dart] --> S[AppShell]
    S --> H[Files / HomeScreen]
    S --> Q[SearchScreen]
    S --> SC[Scan: coming soon]
    S --> T[ToolsScreen]

    H -- tap file / Continue reading --> R[Reader]
    H -- ⋮ --> FA[File actions sheet]
    H -- Select --> SEL[SelectFilesScreen]
    H -- folder --> F[FolderScreen] --> R

    Q -- tap hit --> R
    R -- Find --> RF[find in this PDF]
    R -- Pages --> O[OrganizePagesScreen]
    FA -- Organise pages --> O
    FA -- Move / Copy / Star / Rename / Delete --> H

    SEL -- Merge --> MG[MergeScreen]
    T -- Merge --> SEL
    T -- Reorder / Rotate --> O
    T -- Split / Extract / From images --> NEW[new PDF] --> D
    MG -- Merge --> D[MergeDoneScreen]
    D -- Open --> R
    D -- Organise pages --> O
    O -- Save --> R

    A[Android Open with / Share] --> R
```

## 6. Steps

| # | Step | Done when | ✓ |
|---|------|-----------|---|
| 1 | Branch, font files, colours, theme, common widgets | App builds with the new font and colours | ✅ |
| 2 | Files (home) + folder screen at design sizes; sort cycle; 3-column grid | Matches `Main` | ✅ |
| 3 | Select files screen (Share, Move, Delete; Merge link) | Works with tests | ✅ |
| 4 | File actions sheet (Star, Copy, Move, Rename, Share, Delete; Soon items) | Matches `FileActions` | ✅ |
| 5 | Reader: header, slider, Day/Sepia/Night, bookmarks, share, Find | Matches `Reader` | ✅ |
| 6 | Text index service + Search screen with chips and snippets | Finds words inside PDFs | ✅ |
| 7 | `PdfEditService` + Organise pages screen | Rotate / move / duplicate / delete / undo / save work on a phone | ✅ |
| 8 | Merge + Merge finished screens | Merged file opens and has the right pages | ✅ |
| 9 | Tools screen; Split, Extract, From images | Each working tool makes a correct file | ✅ |
| 10 | Tests, `flutter analyze`, docs (status, context, README) | All clean | ✅ |

## 7. Testing

- Unit tests: favourites/bookmarks, text index search (snippets, chips), organise controller (rotate, move up, duplicate, delete, undo), merge controller (order, page ranges, name), file copy / move.
- Widget tests with fakes for each new screen.
- `pdfrx` file writing (merge, organise save, split, images → PDF) can only be checked on a device; the checklist goes into `PROJECT_STATUS.md`.

## 8. Open questions (defaults used unless the user says otherwise)

1. **Scope:** default is **Phase 1 only** (all screens except Scan, Mark up and Sign, which show "Soon"). Phase 2 features get their own plans.
2. **Font:** default is to **bundle Hanken Grotesk** in the app (works offline, about 300 KB). Alternative: the `google_fonts` package, which downloads it on first run.
3. **Saving organised pages:** default is to **save over the original file** after a confirmation ("Save changes to Lease agreement.pdf?"). Alternative: always save a copy.
4. **Where merged / split / converted files go:** default is the **same folder as the first file**, as the design says ("Saved in Documents").
5. **Sort:** the design cycles through 3 orders on tap; default is to follow the design and drop "Oldest first".

## 9. Notes from building Phase 1 (2026-12-24)

Changes from the layout in section 4:

- **No `reader_controller.dart`.** The Reader's state (page, theme, panel, find) stays in `PdfViewerScreen`'s `State`. Bookmarks live in `FilesController`. Find uses pdfrx's own `PdfTextSearcher`.
- **`square_icon_button.dart` kept its name** instead of being renamed to `icon_square_button.dart`, to keep the diff small.
- **`merge_done_screen.dart` became `file_created_screen.dart`**, because Merge, Split, Extract and From images all end on the same "finished" screen.
- **Extra files:**
  - `screens/page_picker_screen.dart`: choose pages for Split and Extract.
  - `widgets/files/folder_picker_sheet.dart`: Move to folder.
  - `widgets/common/dashed_button.dart`: "Add files" in Merge.
  - `widgets/common/progress_dialog.dart`: "Working…" while a tool runs.
- **The reader controls are in `reader_header`, `find_bar` and `reader_panel`.** The page slider and theme picker are part of `reader_panel.dart`, not separate files.
- **Search inside PDFs is kept in memory only.** The index is lost when the app closes. Saving it on disk needs `path_provider`, which is a new package, so that waits for approval.
- **Split names its parts "Name (part 1)", "Name (part 2)", … and Extract uses "Name (pages 2-5)".** Both save next to the original file.
- **From images accepts JPEG only.** pdfrx builds PDF pages from JPEG data, so PNG and HEIC would need converting first. Files go to `Documents`, or to phone storage if that folder is missing.
- **Tools that change files need "All files access".** Without it the app shows a message.

