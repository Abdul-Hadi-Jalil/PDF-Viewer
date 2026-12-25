import 'package:flutter/material.dart';
import 'package:pdf_viewer/app/theme/app_colors.dart';

/// Small "Soon" label for actions that come in a later phase.
class SoonBadge extends StatelessWidget {
  const SoonBadge({super.key, this.onDark = false});

  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: onDark ? AppColors.darkTrack : AppColors.tile,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        'Soon',
        style: TextStyle(
          fontSize: 11,
          height: 14 / 11,
          fontWeight: FontWeight.w700,
          color: onDark ? AppColors.textOnDarkMuted : AppColors.textSecondary,
        ),
      ),
    );
  }
}

/// Tells the user an action is not available yet.
void showComingSoon(BuildContext context, String feature) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text('$feature is coming soon')));
}
