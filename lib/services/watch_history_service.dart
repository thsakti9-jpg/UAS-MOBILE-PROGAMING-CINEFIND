import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/movie.dart';

/// One record of a movie opened by the user.
class WatchHistoryEntry {
  final Movie movie;
  final DateTime viewedAt;

  const WatchHistoryEntry({
    required this.movie,
    required this.viewedAt,
  });

  Map<String, dynamic> toJson() => {
        'movie': movie.toJson(),
        'viewedAt': viewedAt.toIso8601String(),
      };

  factory WatchHistoryEntry.fromJson(Map<String, dynamic> json) {
    final rawMovie = json['movie'];
    if (rawMovie is! Map) {
      throw const FormatException('Data film pada riwayat tidak valid.');
    }

    final viewedAt = DateTime.tryParse('${json['viewedAt'] ?? ''}');
    if (viewedAt == null) {
      throw const FormatException('Waktu riwayat tidak valid.');
    }

    return WatchHistoryEntry(
      movie: Movie.fromJson(Map<String, dynamic>.from(rawMovie)),
      viewedAt: viewedAt,
    );
  }
}

/// Stores the most recently opened movies on this device.
class WatchHistoryService {
  static const String _storageKey = 'cinefind_watch_history';
  static const int maxHistoryItems = 50;

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<List<WatchHistoryEntry>> getHistory() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return [];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];

      final entries = <WatchHistoryEntry>[];
      for (final item in decoded) {
        if (item is Map) {
          try {
            entries.add(
              WatchHistoryEntry.fromJson(
                Map<String, dynamic>.from(item),
              ),
            );
          } catch (_) {
            // Ignore a damaged record without losing other valid history.
          }
        }
      }

      entries.sort((a, b) => b.viewedAt.compareTo(a.viewedAt));
      return entries;
    } on FormatException {
      return [];
    }
  }

  /// Adds a movie to the top of the history and refreshes its viewed time.
  Future<List<WatchHistoryEntry>> addMovie(Movie movie) async {
    final entries = await getHistory();

    entries.removeWhere((entry) => entry.movie.id == movie.id);
    entries.insert(
      0,
      WatchHistoryEntry(movie: movie, viewedAt: DateTime.now()),
    );

    if (entries.length > maxHistoryItems) {
      entries.removeRange(maxHistoryItems, entries.length);
    }

    await _save(entries);
    return entries;
  }

  Future<List<WatchHistoryEntry>> removeMovie(int movieId) async {
    final entries = await getHistory();
    entries.removeWhere((entry) => entry.movie.id == movieId);
    await _save(entries);
    return entries;
  }

  Future<void> clearHistory() async {
    final prefs = await _prefs;
    await prefs.remove(_storageKey);
  }

  Future<void> _save(List<WatchHistoryEntry> entries) async {
    final prefs = await _prefs;
    final encoded = jsonEncode(
      entries.map((entry) => entry.toJson()).toList(),
    );
    await prefs.setString(_storageKey, encoded);
  }
}
