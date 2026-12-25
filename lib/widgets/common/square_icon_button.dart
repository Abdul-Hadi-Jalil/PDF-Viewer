import 'package:flutter/material.dart';
import 'package:pdf_viewer/app/theme/app_colors.dart';
import 'package:pdf_viewer/app/theme/app_theme.dart';

/// 44 px rounded-square icon button. White on the main screens
/// ([filled] = true), transparent in headers.
class SquareIconButton extends StatelessWidget {
  const SquareIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.filled = true,
    this.color,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool filled;

  /// Icon colour; defaults to the text colour around it.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppTheme.buttonRadius);
    return Tooltip(
      message: tooltip,
      child: Material(
        color: filled ? AppColors.surface : Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onPressed,
          child: SizedBox.square(
            dimension: AppTheme.touchTarget,
            child: Icon(
              icon,
              size: 22,
              color: onPressed == null
                  ? AppColors.disabled
                  : color ?? DefaultTextStyle.of(context).style.color,
            ),
          ),
        ),
      ),
    );
  }
}
