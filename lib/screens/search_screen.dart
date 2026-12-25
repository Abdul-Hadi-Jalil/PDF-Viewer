import 'package:flutter/material.dart';
import 'package:pdf_viewer/app/pdf_routes.dart';
import 'package:pdf_viewer/app/theme/app_theme.dart';
import 'package:pdf_viewer/controllers/files_controller.dart';
import 'package:pdf_viewer/controllers/search_controller.dart';
import 'package:pdf_viewer/widgets/search/filter_chips.dart';
import 'package:pdf_viewer/widgets/search/search_field.dart';
import 'package:pdf_viewer/widgets/search/search_hit_card.dart';

/// The Search tab: file names and the words inside every PDF.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, required this.controller});

  final FilesController controller;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _text = TextEditingController();
  late final _search = FileSearchController(files: widget.controller);

  @override
  void dispose() {
    _text.dispose();
    _search.dispose();
    super.dispose();
  }

  void _clear() {
    _text.clear();
    _search.setQuery('');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: _search,
          builder: (context, _) {
            final hits = _search.hits;
            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(AppTheme.pagePadding, 16, AppTheme.pagePadding, 24),
                  sliver: SliverMainAxisGroup(
                    slivers: [
                      const SliverToBoxAdapter(
                        child: Text('Search', style: AppTheme.screenTitle),
                      ),
                      const SliverToBoxAdapter(child: SizedBox(height: 14)),
                      SliverToBoxAdapter(
                        child: SearchField(
                          controller: _text,
                          onChanged: _search.setQuery,
                          onClear: _clear,
                        ),
                      ),
                      const SliverToBoxAdapter(child: SizedBox(height: 14)),
                      SliverToBoxAdapter(
                        child: FilterChips(
                          value: _search.filter,
                          onChanged: _search.setFilter,
                        ),
                      ),
                      const SliverToBoxAdapter(child: SizedBox(height: 18)),
                      SliverToBoxAdapter(
                        child: Semantics(
                          liveRegion: true,
                          child: Text(_search.status, style: AppTheme.meta.copyWith(fontSize: 14)),
                        ),
                      ),
                      const SliverToBoxAdapter(child: SizedBox(height: 14)),
                      SliverList.separated(
                        itemCount: hits.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, i) {
                          final hit = hits[i];
                          return SearchHitCard(
                            hit: hit,
                            onTap: () => openPdf(
                              context,
                              widget.controller,
                              hit.path,
                              page: hit.page,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
