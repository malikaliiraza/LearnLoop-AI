import 'package:flutter_test/flutter_test.dart';
import 'package:learnloop_ai/core/app_constants.dart';
import 'package:learnloop_ai/features/analytics/data/topic_stats_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('records answers and persists them across loads', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repo = TopicStatsRepository(prefs);
    await repo.recordAnswer('osmosis', false);
    await repo.recordAnswer('osmosis', true);
    await repo.recordAnswer('gravity', true);

    final loaded = TopicStatsRepository(prefs).loadStats();
    expect(loaded.length, 2);
    final osmosis = loaded.firstWhere((s) => s.topic == 'osmosis');
    expect(osmosis.attempts, 2);
    expect(osmosis.correct, 1);
  });

  test('topic matching is case-insensitive', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repo = TopicStatsRepository(prefs);
    await repo.recordAnswer('Photosynthesis', true);
    await repo.recordAnswer('photosynthesis', false);
    final loaded = repo.loadStats();
    expect(loaded.length, 1);
    expect(loaded.single.attempts, 2);
    expect(loaded.single.correct, 1);
  });

  test('corrupt stored data loads as empty, never crashes', () async {
    SharedPreferences.setMockInitialValues({
      AppConstants.topicStatsStorageKey: 'not json',
    });
    final prefs = await SharedPreferences.getInstance();
    expect(TopicStatsRepository(prefs).loadStats(), isEmpty);
  });
}
