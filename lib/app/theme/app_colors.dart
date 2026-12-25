import 'package:flutter/material.dart';

/// Colours from the "PDF Viewer App" design
/// (docs/plans/assets/pdf-app-design/).
abstract final class AppColors {
  static const background = Color(0xFFF4F5F8);
  static const surface = Colors.white;

  /// Grey tiles (file actions quick buttons).
  static const tile = Color(0xFFEEF0F5);

  static const accent = Color(0xFFC8322B);
  static const accentDark = Color(0xFF9A2019);

  /// Pink tint: selected rows, secondary buttons.
  static const accentTint = Color(0xFFFCE3E0);
  static const pink = Color(0xFFF8CFCA);

  static const yellow = Color(0xFFFFE04A);

  static const dark = Color(0xFF15181F);
  static const darkTrack = Color(0xFF3A404D);
  static const textOnDarkMuted = Color(0xFFC3C8D4);

  /// Delete label on dark bars.
  static const dangerOnDark = Color(0xFFFFB4A8);

  static const folderBody = Color(0xFFF2A79F);
  static const folderTab = accent;

  static const textPrimary = dark;
  static const textSecondary = Color(0xFF5A6070);
  static const disabled = Color(0xFFB8BDCA);

  static const border = Color(0xFFE1E4EB);
  static const thumbnailBorder = Color(0xFFC9CEDA);
  static const thumbnailLine = Color(0xFF8C93A3);
  static const dashed = Color(0xFF9AA2B5);

  /// Dimmed background behind bottom sheets.
  static const scrim = Color(0x8C15181F);
}
