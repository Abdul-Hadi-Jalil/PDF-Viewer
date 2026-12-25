import 'package:flutter/material.dart';
import 'package:pdf_viewer/app/theme/app_colors.dart';
import 'package:pdf_viewer/controllers/files_controller.dart';
import 'package:pdf_viewer/screens/coming_soon_screen.dart';
import 'package:pdf_viewer/screens/home_screen.dart';
import 'package:pdf_viewer/screens/search_screen.dart';
import 'package:pdf_viewer/screens/tools_screen.dart';

/// Bottom navigation with the Files, Search, Scan and Tools tabs.
/// Tabs stay alive when switching (IndexedStack).
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.controller});

  final FilesController controller;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          HomeScreen(controller: widget.controller),
          SearchScreen(controller: widget.controller),
          const ComingSoonScreen(
            title: 'Scan',
            icon: Icons.document_scanner_outlined,
          ),
          ToolsScreen(controller: widget.controller),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.folder_outlined), label: 'Files'),
            NavigationDestination(icon: Icon(Icons.search_rounded), label: 'Search'),
            NavigationDestination(
              icon: Icon(Icons.document_scanner_outlined),
              label: 'Scan',
            ),
            NavigationDestination(icon: Icon(Icons.widgets_outlined), label: 'Tools'),
          ],
        ),
      ),
    );
  }
}
