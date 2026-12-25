import 'package:flutter/material.dart';
import 'package:pdf_viewer/app/theme/app_theme.dart';

/// A titled row of four small tools ("Pages", "Convert", …).
class ToolSection extends StatelessWidget {
  const ToolSection({super.key, required this.title, required this.tools});

  final String title;
  final List<Widget> tools;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(header: true, child: Text(title, style: AppTheme.sectionTitle)),
        const SizedBox(height: 10),
        Row(
          children: [for (final tool in tools) Expanded(child: tool)],
        ),
      ],
    );
  }
}
