# CLAUDE.md

Rules and instructions for Claude when working on this repository.

## Read first, every session

1. `docs/PROJECT_STATUS.md`: what is done, in progress and next.
2. `docs/CONTEXT.md`: what the app is, how it is built, and decisions already made.
3. The plan in `docs/plans/` for the feature being worked on.

## Workflow: plan before code

Every new task or feature starts with a plan. No code is written until the plan is saved.

1. Create `docs/plans/YYYY-MM-DD-<feature-slug>.md`, one file per feature.
2. The plan must contain **everything the user said about the task**. Quote the user's message(s) word for word in a "The request" section, then restate it clearly. Save any images the user attaches in `docs/plans/assets/` and link them.
3. The plan must also contain:
   - what will be built, and how;
   - new and changed files (folder tree);
   - the flow from `lib/main.dart`, as steps and as a Mermaid flow diagram;
   - numbered steps, each with a "done when" check;
   - a testing plan;
   - open questions, each with the default that will be used.
4. Show the plan to the user and wait for approval before writing code, unless the user said to go ahead.
5. When the user adds or changes requirements later, add them to the same plan file (quoted, with the date) and update the plan.
6. During work, set the plan's **Status** line (`Planned`, `In progress`, `Done`) and tick off its steps.
7. After each task, update `docs/PROJECT_STATUS.md`. Update `docs/CONTEXT.md` when an architecture decision changes.

Small fixes (a typo, a one-line bug) do not need a plan, but still go into `PROJECT_STATUS.md`.

## Project rules

- Flutter / Dart `^3.10.8`. Android is the main platform; other platforms must still build.
- Keep the method channel name `aifile/pdf` and its methods (`getInitialPdf`, `openPdf`, `pdfError`). `MainActivity.kt` depends on them.
- Every way of opening a PDF goes to `PdfViewerScreen`.
- Folder layout under `lib/`:
  - `app/`: app shell and theme
  - `models/`: plain data classes
  - `services/`: device, file and storage access (no widgets)
  - `controllers/`: `ChangeNotifier` state
  - `screens/`: full pages
  - `widgets/common/`: shared widgets; `widgets/<feature>/`: widgets for one feature
  - `utils/`: pure helper functions
- One public widget per file. Keep `build` methods short: split big parts into their own widget files.
- Use colours and text styles from `lib/app/theme/`, not hard-coded values in widgets.
- Heavy work (folder scans, file reads) runs off the UI thread (`compute` / isolates).
- No new state-management library without asking. Use `ChangeNotifier` + `ListenableBuilder`.
- Ask before adding a package or an Android permission, unless the approved plan already names it.

## Before saying a task is done

```sh
flutter analyze
flutter test
```

Both must pass. If something can only be checked on a device (permissions, file scanning), say so plainly in the summary and in `PROJECT_STATUS.md`.

## Git

- Do not commit or push unless the user asks.
- If asked to commit while on `main`, create a branch first (`feature/<slug>` or `fix/<slug>`).
