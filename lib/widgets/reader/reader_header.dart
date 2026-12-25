import 'package:flutter/material.dart';
import 'package:pdf_viewer/app/theme/reader_theme.dart';
import 'package:pdf_viewer/widgets/common/square_icon_button.dart';

/// Reader header: back, title, bookmark and share.
class ReaderHeader extends StatelessWidget {
  const ReaderHeader({
    super.key,
    required this.theme,
    required this.title,
    required this.bookmarked,
    required this.onBookmark,
    required this.onShare,
  });

  final ReaderTheme theme;
  final String title;
  final bool bookmarked;
  final VoidCallback? onBookmark;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: theme.chrome,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: DefaultTextStyle.merge(
            style: TextStyle(color: theme.chromeInk),
            child: Row(
              children: [
                SquareIconButton(
                  icon: Icons.arrow_back_ios_new_rounded,
                  tooltip: 'Back to files',
                  filled: false,
                  color: theme.chromeInk,
                  onPressed: () => Navigator.maybePop(context),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 17,
                      height: 24 / 17,
                      fontWeight: FontWeight.w700,
                      color: theme.chromeInk,
                    ),
                  ),
                ),
                SquareIconButton(
                  icon: bookmarked
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  tooltip: bookmarked
                      ? 'Remove bookmark from this page'
                      : 'Bookmark this page',
                  filled: false,
                  color: bookmarked ? theme.accent : theme.chromeInk,
                  onPressed: onBookmark,
                ),
                SquareIconButton(
                  icon: Icons.ios_share_rounded,
                  tooltip: 'Share',
                  filled: false,
                  color: theme.chromeInk,
                  onPressed: onShare,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
