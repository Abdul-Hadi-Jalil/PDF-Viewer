import 'package:flutter/material.dart';
import 'package:pdf_viewer/app/theme/reader_theme.dart';
import 'package:pdf_viewer/widgets/common/square_icon_button.dart';

/// Replaces the reader header while finding words in the document.
class FindBar extends StatefulWidget {
  const FindBar({
    super.key,
    required this.theme,
    required this.status,
    required this.onChanged,
    required this.onPrevious,
    required this.onNext,
    required this.onClose,
  });

  final ReaderTheme theme;

  /// "3 of 12", "Searching…", "No matches".
  final String status;
  final ValueChanged<String> onChanged;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final VoidCallback onClose;

  @override
  State<FindBar> createState() => _FindBarState();
}

class _FindBarState extends State<FindBar> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.theme;
    return ColoredBox(
      color: t.chrome,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Row(
            children: [
              SquareIconButton(
                icon: Icons.close_rounded,
                tooltip: 'Close find',
                filled: false,
                color: t.chromeInk,
                onPressed: widget.onClose,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: TextField(
                  controller: _text,
                  autofocus: true,
                  onChanged: widget.onChanged,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => widget.onNext?.call(),
                  style: TextStyle(fontSize: 17, color: t.chromeInk),
                  cursorColor: t.accent,
                  decoration: InputDecoration(
                    hintText: 'Find in document',
                    hintStyle: TextStyle(color: t.chromeInk.withValues(alpha: 0.6)),
                    border: InputBorder.none,
                    isDense: true,
                  ),
                ),
              ),
              Text(
                widget.status,
                style: TextStyle(
                  fontSize: 13,
                  color: t.chromeInk.withValues(alpha: 0.75),
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              SquareIconButton(
                icon: Icons.keyboard_arrow_up_rounded,
                tooltip: 'Previous match',
                filled: false,
                color: t.chromeInk,
                onPressed: widget.onPrevious,
              ),
              SquareIconButton(
                icon: Icons.keyboard_arrow_down_rounded,
                tooltip: 'Next match',
                filled: false,
                color: t.chromeInk,
                onPressed: widget.onNext,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
