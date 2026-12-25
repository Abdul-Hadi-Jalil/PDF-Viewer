import 'package:flutter/material.dart';
import 'package:pdf_viewer/app/theme/app_theme.dart';
import 'package:pdf_viewer/widgets/common/soon_badge.dart';

/// Big coloured tile at the top of Tools (Merge, Edit, Sign, Compress).
class ToolTile extends StatelessWidget {
  const ToolTile({
    super.key,
    required this.icon,
    required this.label,
    required this.background,
    required this.foreground,
    required this.onTap,
    this.soon = false,
  });

  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;
  final bool soon;

  @override
  Widget build(BuildContext context) {
    final dark = background.computeLuminance() < 0.3;
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(AppTheme.cardRadius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 68,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                Icon(icon, color: foreground, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: foreground),
                  ),
                ),
                if (soon) SoonBadge(onDark: dark),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
