import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Starred files and bookmarked pages.
class Favorites {
  const Favorites({this.starred = const {}, this.bookmarks = const {}});

  final Set<String> starred;

  /// File path → bookmarked 1-based page numbers.
  final Map<String, Set<int>> bookmarks;
}

/// Saves [Favorites] in shared_preferences.
class FavoritesService {
  const FavoritesService();

  static const starredKey = 'starred_v1';
  static const bookmarksKey = 'bookmarks_v1';

  Future<Favorites> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final starred = prefs.getStringList(starredKey)?.toSet() ?? {};
      final raw = prefs.getString(bookmarksKey);
      final bookmarks = <String, Set<int>>{};
      if (raw != null) {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          for (final entry in decoded.entries) {
            final pages = entry.value;
            if (entry.key is String && pages is List) {
              bookmarks[entry.key as String] = pages.whereType<int>().toSet();
            }
          }
        }
      }
      return Favorites(starred: starred, bookmarks: bookmarks);
    } on Exception {
      return const Favorites();
    }
  }

  Future<void> save(Favorites favorites) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(starredKey, favorites.starred.toList());
      await prefs.setString(
        bookmarksKey,
        jsonEncode({
          for (final e in favorites.bookmarks.entries)
            if (e.value.isNotEmpty) e.key: (e.value.toList()..sort()),
        }),
      );
    } on Exception {
      // Not critical.
    }
  }
}
