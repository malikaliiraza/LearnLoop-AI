import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/app_constants.dart';
import '../domain/topic_stats.dart';

/// Persists per-topic answer history on the device (SharedPreferences,
/// offline-first), alongside the SM-2 review schedule.
class TopicStatsRepository {
  TopicStatsRepository(this._prefs);

  final SharedPreferences _prefs;

  List<TopicStat> loadStats() {
    final raw = _prefs.getString(AppConstants.topicStatsStorageKey);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => TopicStat.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveStats(List<TopicStat> stats) async {
    final raw = jsonEncode(stats.map((s) => s.toJson()).toList());
    await _prefs.setString(AppConstants.topicStatsStorageKey, raw);
  }

  /// Records one answered question. Topic matching is case-insensitive so
  /// "Photosynthesis" and "photosynthesis" stay one topic.
  Future<void> recordAnswer(
    String topic,
    bool wasCorrect, {
    DateTime? now,
  }) async {
    final stats = loadStats();
    final index = stats.indexWhere(
      (s) => s.topic.toLowerCase() == topic.toLowerCase(),
    );
    if (index >= 0) {
      stats[index] = stats[index].record(wasCorrect, now: now);
    } else {
      stats.add(
        TopicStat(topic: topic).record(wasCorrect, now: now),
      );
    }
    await saveStats(stats);
  }
}
