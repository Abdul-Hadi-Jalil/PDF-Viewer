import 'package:flutter/material.dart';
import 'package:pdf_viewer/app/theme/app_colors.dart';
import 'package:pdf_viewer/app/theme/app_theme.dart';

/// One button of a [DarkActionBar].
class DarkAction {
  const DarkAction({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.danger = false,
  });

  final IconData icon;
  final String label;

  /// Null shows the action disabled.
  final VoidCallback? onPressed;

  /// Pink label, for Delete.
  final bool danger;
}

/// Dark bar of icon + label buttons at the bottom of Select files and
/// Organise pages.
class DarkActionBar extends StatelessWidget {
  const DarkActionBar({super.key, required this.actions});

  final List<DarkAction> actions;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.dark,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: Row(
            children: [
              for (final action in actions)
                Expanded(child: _DarkActionButton(action: action)),
            ],
          ),
        ),
      ),
    );
  }
}

class _DarkActionButton extends StatelessWidget {
  const _DarkActionButton({required this.action});

  final DarkAction action;

  @override
  Widget build(BuildContext context) {
    final enabled = action.onPressed != null;
    final color = !enabled
        ? AppColors.textSecondary
        : action.danger
        ? AppColors.dangerOnDark
        : AppColors.surface;
    return InkWell(
      onTap: action.onPressed,
      borderRadius: BorderRadius.circular(AppTheme.buttonRadius),
      child: SizedBox(
        height: 60,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(action.icon, color: color, size: 22),
            const SizedBox(height: 5),
            Text(action.label, style: AppTheme.iconLabel.copyWith(color: color)),
          ],
        ),
      ),
    );
  }
}
