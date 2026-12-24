import 'package:flutter/material.dart';
import 'package:pdf_viewer/widgets/common/empty_state.dart';

/// Placeholder for tabs that are planned but not built yet (Scan, Tools).
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({super.key, required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
              child: Text(title, style: Theme.of(context).textTheme.displaySmall),
            ),
            Expanded(
              child: Center(
                child: EmptyState(icon: icon, message: '$title is coming soon.'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
