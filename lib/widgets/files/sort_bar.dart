import 'package:flutter/material.dart';
import 'package:pdf_viewer/app/theme/app_colors.dart';
import 'package:pdf_viewer/controllers/files_controller.dart';

/// "Newest first ↓" button and the list/grid toggle.
class SortBar extends StatelessWidget {
  const SortBar({
    super.key,
    required this.sort,
    required this.gridLayout,
    required this.onSortChanged,
    required this.onToggleLayout,
  });

  final SortOrder sort;
  final bool gridLayout;
  final ValueChanged<SortOrder> onSortChanged;
  final VoidCallback onToggleLayout;

  Future<void> _chooseSort(BuildContext context) async {
    final chosen = await showModalBottomSheet<SortOrder>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final order in SortOrder.values)
              ListTile(
                title: Text(order.label),
                trailing: order == sort
                    ? const Icon(Icons.check_rounded, color: AppColors.accent)
                    : null,
                onTap: () => Navigator.pop(context, order),
              ),
          ],
        ),
      ),
    );
    if (chosen != null) onSortChanged(chosen);
  }

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleMedium?.copyWith(
      fontSize: 18,
      fontWeight: FontWeight.w500,
    );
    return Row(
      children: [
        TextButton.icon(
          onPressed: () => _chooseSort(context),
          style: TextButton.styleFrom(
            foregroundColor: AppColors.textPrimary,
            padding: EdgeInsets.zero,
          ),
          iconAlignment: IconAlignment.end,
          icon: const Icon(Icons.arrow_downward_rounded, size: 22),
          label: Text(sort.label, style: style),
        ),
        const Spacer(),
        IconButton(
          tooltip: gridLayout ? 'Show as list' : 'Show as grid',
          onPressed: onToggleLayout,
          icon: Icon(
            gridLayout ? Icons.view_list_rounded : Icons.grid_view_rounded,
            size: 30,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
