import 'package:flutter/material.dart';
import 'package:pdf_viewer/app/theme/app_colors.dart';
import 'package:pdfrx/pdfrx.dart';

/// One page with its black boxes. Drag on it to draw a new box.
/// Boxes are given and returned as page fractions (0–1, from the top left).
class RedactPageView extends StatefulWidget {
  const RedactPageView({
    super.key,
    required this.document,
    required this.pageNumber,
    required this.boxes,
    required this.onBoxDrawn,
  });

  /// Null while the file opens (and in tests): a blank page is shown.
  final PdfDocument? document;
  final int pageNumber;
  final List<Rect> boxes;
  final void Function(Offset start, Offset end) onBoxDrawn;

  @override
  State<RedactPageView> createState() => _RedactPageViewState();
}

class _RedactPageViewState extends State<RedactPageView> {
  Offset? _start;
  Offset? _end;

  double get _aspect {
    final doc = widget.document;
    if (doc == null || doc.pages.length < widget.pageNumber) return 1 / 1.414;
    final page = doc.pages[widget.pageNumber - 1];
    return page.width / page.height;
  }

  @override
  Widget build(BuildContext context) {
    final doc = widget.document;
    return Center(
      child: AspectRatio(
        aspectRatio: _aspect,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final size = constraints.biggest;
            Offset frac(Offset local) => Offset(local.dx / size.width, local.dy / size.height);
            return GestureDetector(
              onPanStart: (d) => setState(() => _start = _end = frac(d.localPosition)),
              onPanUpdate: (d) => setState(() => _end = frac(d.localPosition)),
              onPanEnd: (_) {
                final start = _start;
                final end = _end;
                setState(() => _start = _end = null);
                if (start != null && end != null) widget.onBoxDrawn(start, end);
              },
              onPanCancel: () => setState(() => _start = _end = null),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  border: Border.all(color: AppColors.thumbnailBorder),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (doc != null && doc.pages.length >= widget.pageNumber)
                      PdfPageView(
                        document: doc,
                        pageNumber: widget.pageNumber,
                        decoration: const BoxDecoration(color: AppColors.surface),
                      ),
                    CustomPaint(
                      painter: _BoxPainter(
                        boxes: widget.boxes,
                        drawing: _start == null || _end == null
                            ? null
                            : Rect.fromPoints(_start!, _end!),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _BoxPainter extends CustomPainter {
  const _BoxPainter({required this.boxes, this.drawing});

  final List<Rect> boxes;
  final Rect? drawing;

  Rect _scale(Rect r, Size size) =>
      Rect.fromLTRB(r.left * size.width, r.top * size.height, r.right * size.width, r.bottom * size.height);

  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()..color = AppColors.dark;
    for (final box in boxes) {
      canvas.drawRect(_scale(box, size), fill);
    }
    final live = drawing;
    if (live != null) {
      final r = _scale(live, size);
      canvas.drawRect(r, Paint()..color = AppColors.dark.withValues(alpha: 0.55));
      canvas.drawRect(
        r,
        Paint()
          ..color = AppColors.accent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  @override
  bool shouldRepaint(_BoxPainter old) => old.boxes != boxes || old.drawing != drawing;
}
