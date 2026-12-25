import 'dart:convert';

import 'package:pdf_viewer/models/reading_history_entry.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Stores which PDFs were opened and on which page the user stopped.
class ReadingHistoryService {
  const ReadingHistoryService();

  static const storageKey = 'reading_history_v1';
  static const maxEntries = 20;

  /// Newest first. Returns an empty list if storage is not available.
  Future<List<ReadingHistoryEntry>> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(storageKey);
      if (raw == null) return [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      final entries = decoded
          .map(ReadingHistoryEntry.fromJson)
          .whereType<ReadingHistoryEntry>()
          .toList();
      entries.sort((a, b) => b.openedAt.compareTo(a.openedAt));
      return entries;
    } on Exception {
      return [];
    }
  }

  Future<void> save(List<ReadingHistoryEntry> entries) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final kept = entries.take(maxEntries).map((e) => e.toJson()).toList();
      await prefs.setString(storageKey, jsonEncode(kept));
    } on Exception {
      // History is a convenience; failing to save must not break reading.
    }
  }
}

/// Puts [entry] first in [history], replacing an older entry for the same
/// file, and keeps at most [ReadingHistoryService.maxEntries].
List<ReadingHistoryEntry> upsertHistory(
  List<ReadingHistoryEntry> history,
  ReadingHistoryEntry entry,
) => [
  entry,
  ...history.where((e) => e.path != entry.path),
].take(ReadingHistoryService.maxEntries).toList();
