import 'package:flutter/material.dart';
import 'package:pdf_viewer/app/theme/app_colors.dart';
import 'package:pdf_viewer/app/theme/app_theme.dart';
import 'package:pdf_viewer/models/search_hit.dart';
import 'package:pdf_viewer/widgets/common/section_card.dart';

/// One result: file and place on top, the snippet with the match in yellow.
class SearchHitCard extends StatelessWidget {
  const SearchHitCard({super.key, required this.hit, required this.onTap});

  final SearchHit hit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const snippet = TextStyle(fontSize: 16, height: 23 / 16, color: AppColors.textPrimary);
    return SectionCard(
      radius: AppTheme.rowRadius,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  hit.fileTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14, height: 18 / 14, fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 12),
              Text(hit.where, style: AppTheme.meta.copyWith(fontSize: 14)),
            ],
          ),
          const SizedBox(height: 5),
          Text.rich(
            TextSpan(
              style: snippet,
              children: [
                TextSpan(text: hit.before),
                TextSpan(
                  text: hit.match,
                  style: const TextStyle(backgroundColor: AppColors.yellow),
                ),
                TextSpan(text: hit.after),
              ],
            ),
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
