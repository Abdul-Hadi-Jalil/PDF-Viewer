import 'package:flutter/material.dart';
import 'package:pdf_viewer/app/theme/app_colors.dart';
import 'package:pdf_viewer/app/theme/app_theme.dart';
import 'package:pdf_viewer/controllers/files_controller.dart';

/// "Phone storage > Documents". Earlier parts are red and can be tapped.
class StorageBreadcrumb extends StatelessWidget {
  const StorageBreadcrumb({super.key, required this.parts, this.onTapPart});

  final List<BreadcrumbPart> parts;
  final ValueChanged<BreadcrumbPart>? onTapPart;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: 'Location',
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        reverse: true, // Keep the current folder visible.
        child: Row(
          children: [
            for (var i = 0; i < parts.length; i++) ...[
              if (i > 0)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6),
                  child: Icon(
                    Icons.chevron_right_rounded,
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
                ),
              if (i == parts.length - 1)
                Text(parts[i].label, style: AppTheme.label)
              else
                InkWell(
                  borderRadius: BorderRadius.circular(6),
                  onTap: onTapPart == null ? null : () => onTapPart!(parts[i]),
                  child: Text(
                    parts[i].label,
                    style: AppTheme.label.copyWith(color: AppColors.accent),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
