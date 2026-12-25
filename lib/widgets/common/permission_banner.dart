import 'package:flutter/material.dart';
import 'package:pdf_viewer/app/theme/app_colors.dart';
import 'package:pdf_viewer/widgets/common/section_card.dart';

/// Asks for storage access, or offers the file picker when scanning is not
/// available on this platform.
class PermissionBanner extends StatelessWidget {
  const PermissionBanner({
    super.key,
    required this.canRequest,
    required this.onAllow,
    required this.onPickFile,
  });

  /// False on platforms where folders cannot be scanned.
  final bool canRequest;
  final VoidCallback onAllow;
  final VoidCallback onPickFile;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SectionCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.folder_open_rounded, color: AppColors.accent, size: 32),
          const SizedBox(height: 12),
          Text(
            canRequest
                ? 'Allow access to show all PDFs on this phone'
                : 'Open a PDF from your device',
            style: text.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(
            canRequest
                ? 'The app needs "All files access" to list your folders and '
                      'PDFs. You can still open a single file without it.'
                : 'Choose a file to start reading.',
            style: text.bodyMedium,
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              if (canRequest)
                FilledButton(onPressed: onAllow, child: const Text('Allow access')),
              OutlinedButton.icon(
                onPressed: onPickFile,
                icon: const Icon(Icons.upload_file_rounded),
                label: const Text('Open a file'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
