import 'package:flutter/material.dart';
import 'package:pdf_viewer/app/theme/app_theme.dart';
import 'package:pdf_viewer/widgets/common/square_icon_button.dart';

/// Header of sub-screens: back or close button, a 19 px title with an
/// optional subtitle, and actions on the right.
class SubScreenHeader extends StatelessWidget {
  const SubScreenHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.leadingIcon = Icons.arrow_back_ios_new_rounded,
    this.leadingTooltip = 'Back',
    this.onLeading,
    this.actions = const [],
  });

  final String title;
  final String? subtitle;
  final IconData leadingIcon;
  final String leadingTooltip;

  /// Defaults to closing the screen.
  final VoidCallback? onLeading;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        child: Row(
          children: [
            SquareIconButton(
              icon: leadingIcon,
              tooltip: leadingTooltip,
              filled: false,
              onPressed: onLeading ?? () => Navigator.maybePop(context),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.subScreenTitle,
                  ),
                  if (subtitle != null)
                    Text(subtitle!, style: AppTheme.meta.copyWith(height: 16 / 13)),
                ],
              ),
            ),
            ...actions,
          ],
        ),
      ),
    );
  }
}
