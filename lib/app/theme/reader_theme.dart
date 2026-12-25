import 'package:flutter/material.dart';

/// Page colours of the reader (Day / Sepia / Night) from the design.
enum ReaderTheme {
  day(
    label: 'Day',
    desk: Color(0xFFDFE2EA),
    chrome: Color(0xFFFFFFFF),
    chromeInk: Color(0xFF15181F),
    paper: Color(0xFFFFFFFF),
    ink: Color(0xFF15181F),
    accent: Color(0xFFC8322B),
    ring: Color(0xFFC9CEDA),
  ),
  sepia(
    label: 'Sepia',
    desk: Color(0xFFDCCFB4),
    chrome: Color(0xFFF6ECD6),
    chromeInk: Color(0xFF33291A),
    paper: Color(0xFFFAF2E0),
    ink: Color(0xFF33291A),
    accent: Color(0xFF7A4B12),
    ring: Color(0xFFC9CEDA),
  ),
  night(
    label: 'Night',
    desk: Color(0xFF0B0D12),
    chrome: Color(0xFF191D26),
    chromeInk: Color(0xFFE8EAF0),
    paper: Color(0xFF14171F),
    ink: Color(0xFFD9DCE4),
    accent: Color(0xFFFF9A8F),
    ring: Color(0xFF4A5060),
  );

  const ReaderTheme({
    required this.label,
    required this.desk,
    required this.chrome,
    required this.chromeInk,
    required this.paper,
    required this.ink,
    required this.accent,
    required this.ring,
  });

  final String label;

  /// Behind the pages.
  final Color desk;

  /// Header and bottom panel.
  final Color chrome;
  final Color chromeInk;

  /// Page colour (white turns into this) and text colour (black turns into
  /// this).
  final Color paper;
  final Color ink;
  final Color accent;

  /// Border of the unselected theme buttons.
  final Color ring;

  /// Maps black → [ink] and white → [paper], channel by channel.
  /// Null for Day (pages are shown as they are).
  ColorFilter? get pageFilter {
    if (this == day) return null;
    double k(double paper, double ink) => paper - ink;
    return ColorFilter.matrix([
      k(paper.r, ink.r), 0, 0, 0, ink.r * 255, //
      0, k(paper.g, ink.g), 0, 0, ink.g * 255, //
      0, 0, k(paper.b, ink.b), 0, ink.b * 255, //
      0, 0, 0, 1, 0,
    ]);
  }

  /// The viewer background to use under [pageFilter], so that after the
  /// filter it shows as [desk].
  Color get deskBeforeFilter {
    if (this == day) return desk;
    double undo(double desk, double paper, double ink) {
      final range = paper - ink;
      if (range.abs() < 0.001) return 0;
      return ((desk - ink) / range).clamp(0.0, 1.0);
    }

    return Color.from(
      alpha: 1,
      red: undo(desk.r, paper.r, ink.r),
      green: undo(desk.g, paper.g, ink.g),
      blue: undo(desk.b, paper.b, ink.b),
    );
  }
}
