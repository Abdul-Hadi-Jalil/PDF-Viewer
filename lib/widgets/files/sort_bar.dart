import 'package:flutter/material.dart';
import 'package:pdf_viewer/app/theme/app_colors.dart';
import 'package:pdf_viewer/app/theme/app_theme.dart';
import 'package:pdf_viewer/controllers/files_controller.dart';

/// "Newest first ↓" (tap for the next order) and the list/grid toggle.
class SortBar extends StatelessWidget {
  const SortBar({
    super.key,
    required this.sort,
    required this.gridLayout,
    required this.onCycleSort,
    required this.onToggleLayout,
  });

  final SortOrder sort;
  final bool gridLayout;
  final VoidCallback onCycleSort;
  final VoidCallback onToggleLayout;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Semantics(
          button: true,
          label: 'Sort: ${sort.label}. Tap for ${sort.next.label}',
          excludeSemantics: true,
          child: InkWell(
            onTap: onCycleSort,
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              height: AppTheme.touchTarget,
              child: Row(
                children: [
                  Text(sort.label, style: AppTheme.label),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.arrow_downward_rounded,
                    size: 16,
                    color: AppColors.textPrimary,
                  ),
                ],
              ),
            ),
          ),
        ),
        const Spacer(),
        IconButton(
          tooltip: gridLayout ? 'Show as list' : 'Show as grid',
          onPressed: onToggleLayout,
          icon: Icon(
            gridLayout ? Icons.view_list_rounded : Icons.grid_view_rounded,
            size: 22,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
