import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:pdf_viewer/app/theme/app_colors.dart';
import 'package:pdf_viewer/app/theme/app_theme.dart';
import 'package:pdf_viewer/controllers/files_controller.dart';
import 'package:pdf_viewer/controllers/organize_controller.dart';
import 'package:pdf_viewer/widgets/common/dark_action_bar.dart';
import 'package:pdf_viewer/widgets/common/square_icon_button.dart';
import 'package:pdf_viewer/widgets/common/sub_screen_header.dart';
import 'package:pdf_viewer/widgets/files/pdf_preview_builder.dart';
import 'package:pdf_viewer/widgets/organize/page_thumbnail_tile.dart';
import 'package:pdfrx/pdfrx.dart';

/// "Organise pages": select pages, then rotate, move, duplicate or delete
/// them, and save them back into the file.
class OrganizePagesScreen extends StatefulWidget {
  const OrganizePagesScreen({
    super.key,
    required this.files,
    required this.controller,
  });

  final FilesController files;
  final OrganizeController controller;

  /// Returns true when the file was saved.
  static Future<bool?> open(
    BuildContext context,
    FilesController files,
    String path,
  ) => Navigator.of(context).push<bool>(
    MaterialPageRoute(
      builder: (_) => OrganizePagesScreen(
        files: files,
        controller: OrganizeController(path: path, editService: files.editService),
      ),
    ),
  );

  @override
  State<OrganizePagesScreen> createState() => _OrganizePagesScreenState();
}

class _OrganizePagesScreenState extends State<OrganizePagesScreen> {
  OrganizeController get _c => widget.controller;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = p.basename(_c.path);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Save changes to $name?'),
        content: const Text('The pages in this file will be replaced.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await _c.save();
      await widget.files.fileChanged(_c.path);
      if (!mounted) return;
      messenger.showSnackBar(const SnackBar(content: Text('Pages saved')));
      Navigator.pop(context, true);
    } on Exception {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not save this file')),
      );
    }
  }

  /// Leaving with unsaved changes asks first.
  Future<void> _close() async {
    if (!_c.changed) {
      Navigator.pop(context, false);
      return;
    }
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text('Your page changes have not been saved.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    if (discard == true && mounted) Navigator.pop(context, false);
  }

  @override
  Widget build(BuildContext context) {
    return PdfPreviewBuilder(
      path: _c.path,
      builder: (context, document) {
        if (document != null && !_c.loaded) {
          // Not during build: load() notifies listeners.
          final count = document.pages.length;
          WidgetsBinding.instance.addPostFrameCallback((_) => _c.load(count));
        }
        return ListenableBuilder(
          listenable: _c,
          builder: (context, _) => PopScope(
            canPop: !_c.changed,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) _close();
            },
            child: Scaffold(
              body: Column(
                children: [
                  SubScreenHeader(
                    title: 'Organise pages',
                    subtitle: _c.status,
                    leadingIcon: Icons.close_rounded,
                    leadingTooltip: 'Close',
                    onLeading: _close,
                    actions: [
                      SquareIconButton(
                        icon: Icons.undo_rounded,
                        tooltip: 'Undo',
                        filled: false,
                        onPressed: _c.canUndo ? _c.undo : null,
                      ),
                      const SizedBox(width: 4),
                      _SaveButton(
                        busy: _c.saving,
                        onPressed: _c.canSave ? _save : null,
                      ),
                    ],
                  ),
                  Expanded(child: _grid(document)),
                ],
              ),
              bottomNavigationBar: DarkActionBar(
                actions: [
                  DarkAction(
                    icon: Icons.rotate_right_rounded,
                    label: 'Rotate',
                    onPressed: _c.hasSelection ? _c.rotate : null,
                  ),
                  DarkAction(
                    icon: Icons.arrow_upward_rounded,
                    label: 'Move up',
                    onPressed: _c.hasSelection ? _c.moveUp : null,
                  ),
                  DarkAction(
                    icon: Icons.library_add_outlined,
                    label: 'Duplicate',
                    onPressed: _c.hasSelection ? _c.duplicate : null,
                  ),
                  DarkAction(
                    icon: Icons.delete_outline_rounded,
                    label: 'Delete',
                    danger: true,
                    onPressed: _c.hasSelection ? _c.delete : null,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _grid(PdfDocument? document) {
    if (!_c.loaded) return const Center(child: CircularProgressIndicator());
    final pages = _c.pages;
    if (pages.isEmpty) {
      return const Center(
        child: Text('All pages are deleted. Undo to bring them back.', style: AppTheme.body),
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(AppTheme.pagePadding, 12, AppTheme.pagePadding, 24),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 14,
        crossAxisSpacing: 12,
        mainAxisExtent: 164,
      ),
      itemCount: pages.length,
      itemBuilder: (context, i) {
        final page = pages[i];
        return PageThumbnailTile(
          key: ValueKey(page.id),
          document: document,
          sourcePage: page.sourceIndex + 1,
          number: i + 1,
          quarterTurns: page.quarterTurns,
          selected: _c.isSelected(page),
          onTap: () => _c.toggle(page),
        );
      },
    );
  }
}

class _SaveButton extends StatelessWidget {
  const _SaveButton({required this.busy, required this.onPressed});

  final bool busy;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppTheme.touchTarget,
      child: FilledButton(
        onPressed: busy ? null : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: AppColors.surface,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.buttonRadius),
          ),
          textStyle: const TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        child: busy
            ? const SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.surface),
              )
            : const Text('Save'),
      ),
    );
  }
}
