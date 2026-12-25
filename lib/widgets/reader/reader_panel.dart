import 'package:flutter/material.dart';
import 'package:pdf_viewer/app/theme/app_theme.dart';
import 'package:pdf_viewer/app/theme/reader_theme.dart';

/// Bottom panel of the reader: page slider, page colours and the
/// document tools (Mark up, Pages, Sign, Find).
class ReaderPanel extends StatefulWidget {
  const ReaderPanel({
    super.key,
    required this.theme,
    required this.page,
    required this.pageCount,
    required this.onSeek,
    required this.onTheme,
    required this.onMarkUp,
    required this.onPages,
    required this.onSign,
    required this.onFind,
  });

  final ReaderTheme theme;
  final int page;
  final int pageCount;
  final ValueChanged<int> onSeek;
  final ValueChanged<ReaderTheme> onTheme;
  final VoidCallback onMarkUp;
  final VoidCallback? onPages;
  final VoidCallback onSign;
  final VoidCallback onFind;

  @override
  State<ReaderPanel> createState() => _ReaderPanelState();
}

class _ReaderPanelState extends State<ReaderPanel> {
  /// Page under the thumb while dragging.
  double? _dragging;

  @override
  Widget build(BuildContext context) {
    final t = widget.theme;
    final count = widget.pageCount;
    final shown = (_dragging?.round() ?? widget.page).clamp(1, count < 1 ? 1 : count);
    return ColoredBox(
      color: t.chrome,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 32,
                child: Row(
                  children: [
                    SizedBox(
                      width: 74,
                      child: Text(
                        count == 0 ? '' : '$shown of $count',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: t.chromeInk,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    if (count > 1)
                      Expanded(
                        child: SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            activeTrackColor: t.accent,
                            thumbColor: t.accent,
                            inactiveTrackColor: t.ring,
                            overlayShape: SliderComponentShape.noOverlay,
                          ),
                          child: Slider(
                            min: 1,
                            max: count.toDouble(),
                            value: (_dragging ?? widget.page.toDouble())
                                .clamp(1, count.toDouble()),
                            semanticFormatterCallback: (v) =>
                                'Page ${v.round()} of $count',
                            onChanged: (v) => setState(() => _dragging = v),
                            onChangeEnd: (v) {
                              setState(() => _dragging = null);
                              widget.onSeek(v.round());
                            },
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Semantics(
                container: true,
                label: 'Page colour',
                child: Row(
                  children: [
                    for (final option in ReaderTheme.values) ...[
                      if (option != ReaderTheme.values.first) const SizedBox(width: 6),
                      Expanded(child: _ThemeButton(option: option, current: t, onTap: widget.onTheme)),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _Tool(icon: Icons.draw_outlined, label: 'Mark up', theme: t, onTap: widget.onMarkUp),
                  _Tool(icon: Icons.grid_view_outlined, label: 'Pages', theme: t, onTap: widget.onPages),
                  _Tool(icon: Icons.gesture_rounded, label: 'Sign', theme: t, onTap: widget.onSign),
                  _Tool(icon: Icons.search_rounded, label: 'Find', theme: t, onTap: widget.onFind),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThemeButton extends StatelessWidget {
  const _ThemeButton({required this.option, required this.current, required this.onTap});

  final ReaderTheme option;
  final ReaderTheme current;
  final ValueChanged<ReaderTheme> onTap;

  @override
  Widget build(BuildContext context) {
    final on = option == current;
    return Semantics(
      selected: on,
      button: true,
      child: Material(
        color: option.paper,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.buttonRadius),
          side: BorderSide(color: on ? current.accent : current.ring, width: 2),
        ),
        child: InkWell(
          onTap: () => onTap(option),
          borderRadius: BorderRadius.circular(AppTheme.buttonRadius),
          child: SizedBox(
            height: AppTheme.touchTarget,
            child: Center(
              child: Text(
                option.label,
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: option.ink),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Tool extends StatelessWidget {
  const _Tool({required this.icon, required this.label, required this.theme, required this.onTap});

  final IconData icon;
  final String label;
  final ReaderTheme theme;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = onTap == null
        ? theme.chromeInk.withValues(alpha: 0.4)
        : theme.chromeInk;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.buttonRadius),
        child: SizedBox(
          height: 56,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 22, color: color),
              const SizedBox(height: 4),
              Text(label, style: AppTheme.iconLabel.copyWith(color: color)),
            ],
          ),
        ),
      ),
    );
  }
}
