import 'package:flutter_test/flutter_test.dart';
import 'package:learnloop_ai/features/analytics/domain/topic_stats.dart';

void main() {
  group('TopicStat', () {
    test('accuracy, wrong count and percent', () {
      final stat = TopicStat(topic: 'osmosis', attempts: 5, correct: 2);
      expect(stat.wrong, 3);
      expect(stat.accuracy, 0.4);
      expect(stat.accuracyPercent, 40);
      expect(stat.isWeak, isTrue);
      expect(stat.isMastered, isFalse);
    });

    test('mastered needs 3 attempts and 80 percent', () {
      expect(
        TopicStat(topic: 'a', attempts: 2, correct: 2).isMastered,
        isFalse,
      );
      expect(
        TopicStat(topic: 'a', attempts: 5, correct: 4).isMastered,
        isTrue,
      );
      expect(
        TopicStat(topic: 'a', attempts: 5, correct: 3).isMastered,
        isFalse,
      );
    });

    test('record adds one attempt and updates last practised', () {
      final now = DateTime(2026, 12, 14);
      final stat = TopicStat(topic: 'a').record(false, now: now);
      expect(stat.attempts, 1);
      expect(stat.correct, 0);
      expect(stat.lastPractised, now);
      final again = stat.record(true, now: now);
      expect(again.attempts, 2);
      expect(again.correct, 1);
    });

    test('json round trip', () {
      final stat = TopicStat(
        topic: 'gravity',
        attempts: 4,
        correct: 3,
        lastPractised: DateTime(2026, 12, 1),
      );
      final restored = TopicStat.fromJson(stat.toJson());
      expect(restored.topic, 'gravity');
      expect(restored.attempts, 4);
      expect(restored.correct, 3);
      expect(restored.lastPractised, DateTime(2026, 12, 1));
    });
  });

  group('sortWeakestFirst', () {
    test('lowest accuracy first, then most attempts, then name', () {
      final sorted = sortWeakestFirst([
        TopicStat(topic: 'strong', attempts: 5, correct: 5),
        TopicStat(topic: 'missed once', attempts: 1, correct: 0),
        TopicStat(topic: 'missed often', attempts: 5, correct: 0),
        TopicStat(topic: 'half', attempts: 4, correct: 2),
      ]);
      expect(
        sorted.map((s) => s.topic).toList(),
        ['missed often', 'missed once', 'half', 'strong'],
      );
    });
  });

  group('AnalyticsSummary', () {
    test('totals, overall accuracy, weak and mastered counts', () {
      final summary = AnalyticsSummary([
        TopicStat(topic: 'weak', attempts: 4, correct: 1),
        TopicStat(topic: 'mastered', attempts: 5, correct: 5),
        TopicStat(topic: 'middle', attempts: 2, correct: 1),
      ]);
      expect(summary.topicCount, 3);
      expect(summary.totalAttempts, 11);
      expect(summary.totalCorrect, 7);
      expect(summary.overallAccuracyPercent, 64);
      expect(summary.weakCount, 1);
      expect(summary.masteredCount, 1);
      expect(summary.weakest!.topic, 'weak');
    });

    test('empty summary is honest zeros', () {
      final summary = AnalyticsSummary([]);
      expect(summary.totalAttempts, 0);
      expect(summary.overallAccuracyPercent, 0);
      expect(summary.weakest, isNull);
    });
  });
}
