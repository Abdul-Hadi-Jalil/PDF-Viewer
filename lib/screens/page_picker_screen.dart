import 'package:flutter/material.dart';
import 'package:pdf_viewer/app/theme/app_colors.dart';
import 'package:pdf_viewer/app/theme/app_theme.dart';
import 'package:pdf_viewer/widgets/common/primary_button.dart';
import 'package:pdf_viewer/widgets/common/sub_screen_header.dart';
import 'package:pdf_viewer/widgets/files/pdf_preview_builder.dart';
import 'package:pdf_viewer/widgets/organize/page_thumbnail_tile.dart';

/// Choose pages of a PDF (Extract, Split). Returns the chosen 1-based page
/// numbers in order, or null when cancelled.
class PagePickerScreen extends StatefulWidget {
  const PagePickerScreen({
    super.key,
    required this.path,
    required this.title,
    required this.hint,
    required this.confirmLabel,
    this.minSelected = 1,
    this.firstPageSelectable = true,
  });

  final String path;
  final String title;

  /// Explains what tapping a page does.
  final String hint;
  final String Function(int count) confirmLabel;
  final int minSelected;

  /// False for Split, where page 1 always starts the first part.
  final bool firstPageSelectable;

  static Future<List<int>?> pick(
    BuildContext context, {
    required String path,
    required String title,
    required String hint,
    required String Function(int count) confirmLabel,
    bool firstPageSelectable = true,
  }) => Navigator.of(context).push<List<int>>(
    MaterialPageRoute(
      builder: (_) => PagePickerScreen(
        path: path,
        title: title,
        hint: hint,
        confirmLabel: confirmLabel,
        firstPageSelectable: firstPageSelectable,
      ),
    ),
  );

  @override
  State<PagePickerScreen> createState() => _PagePickerScreenState();
}

class _PagePickerScreenState extends State<PagePickerScreen> {
  final Set<int> _selected = {};

  @override
  Widget build(BuildContext context) {
    final n = _selected.length;
    return Scaffold(
      body: Column(
        children: [
          SubScreenHeader(
            title: widget.title,
            subtitle: n == 0 ? 'Tap pages to choose them' : '$n chosen',
            leadingIcon: Icons.close_rounded,
            leadingTooltip: 'Cancel',
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppTheme.pagePadding, 0, AppTheme.pagePadding, 4),
            child: Text(widget.hint, style: AppTheme.body),
          ),
          Expanded(
            child: PdfPreviewBuilder(
              path: widget.path,
              builder: (context, document) {
                if (document == null) {
                  return const Center(child: CircularProgressIndicator());
                }
                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(AppTheme.pagePadding, 12, AppTheme.pagePadding, 24),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 12,
                    mainAxisExtent: 164,
                  ),
                  itemCount: document.pages.length,
                  itemBuilder: (context, i) {
                    final page = i + 1;
                    final selectable = widget.firstPageSelectable || page > 1;
                    return Opacity(
                      opacity: selectable ? 1 : 0.5,
                      child: PageThumbnailTile(
                        document: document,
                        sourcePage: page,
                        number: page,
                        selected: _selected.contains(page),
                        onTap: selectable
                            ? () => setState(() {
                                if (!_selected.remove(page)) _selected.add(page);
                              })
                            : () {},
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: PrimaryButton(
            label: widget.confirmLabel(n),
            onPressed: n >= widget.minSelected
                ? () => Navigator.pop(context, _selected.toList()..sort())
                : null,
          ),
        ),
      ),
    );
  }
}
